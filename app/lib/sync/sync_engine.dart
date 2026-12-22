import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart';
import 'package:family_core/family_core.dart';
import 'package:path/path.dart' as p;

import '../data/change_recorder.dart';
import '../data/database.dart';
import '../data/family_repository.dart';
import '../platform/photo_storage.dart';
import 'remote_store.dart';

/// One row change from a device's change log, as it travels through Drive.
class SyncOp {
  SyncOp({required this.entity, required this.key, required this.op, required this.fields, required this.hlc, required this.device});

  factory SyncOp.fromJson(Map<String, Object?> j, String device) => SyncOp(
    entity: j['entity'] as String,
    key: j['key'] as String,
    op: j['op'] as String,
    fields: (j['fields'] as Map).cast<String, Object?>(),
    hlc: j['hlc'] as String,
    device: device,
  );

  final String entity;
  final String key;
  final String op;
  final Map<String, Object?> fields;
  final String hlc;
  final String device;

  Map<String, Object?> toJson() => {'entity': entity, 'key': key, 'op': op, 'fields': fields, 'hlc': hlc};
}

class SyncReport {
  const SyncReport({
    this.pushed = 0,
    this.pulled = 0,
    this.photosUp = 0,
    this.photosDown = 0,
    this.snapshot = false,
    this.review = const [],
  });
  final int pushed;
  final int pulled;
  final int photosUp;
  final int photosDown;
  final bool snapshot;
  final List<String> review;
}

class RemoteManifest {
  const RemoteManifest({
    required this.snapshot,
    required this.writtenAt,
    required this.schemaVersion,
    required this.people,
    required this.photos,
    required this.included,
  });

  factory RemoteManifest.fromJson(Map<String, Object?> j) => RemoteManifest(
    snapshot: j['snapshot'] as String,
    writtenAt: DateTime.parse(j['written_at'] as String),
    schemaVersion: j['schema_version'] as int,
    people: j['people'] as int? ?? 0,
    photos: j['photos'] as int? ?? 0,
    included: ((j['included'] as List?) ?? const []).cast<String>(),
  );

  final String snapshot;
  final DateTime writtenAt;
  final int schemaVersion;
  final int people;
  final int photos;

  /// Change files already folded into the snapshot.
  final List<String> included;
}

/// Keeps every device's full copy in step through one hidden Drive folder: each device pushes its
/// change log as files, pulls the others', and merges field by field with hybrid logical clocks.
/// Snapshots in the same folder double as the backup.
class SyncEngine {
  SyncEngine({required this.db, required this.changes, required this.remote, required this.storage, this.snapshotEvery = 50});

  final AppDatabase db;
  final ChangeRecorder changes;
  final RemoteStore remote;
  final PhotoStorage storage;

  /// Write a new snapshot after this many change files since the last one.
  final int snapshotEvery;

  static const manifestName = 'manifest.json';
  static const keepSnapshots = 5;

  String get _device => changes.deviceId;

  // ---- Whole run -------------------------------------------------------------------------------

  static const _lockFor = Duration(minutes: 15);

  /// [sync], unless the app or the background backup is already syncing: then null.
  Future<SyncReport?> syncIfFree({bool forceSnapshot = false}) async {
    final now = DateTime.now().toUtc();
    final taken = await db.transaction(() async {
      final held = await (db.select(db.appMeta)..where((t) => t.key.equals('sync_lock'))).getSingleOrNull();
      if (held != null && (DateTime.tryParse(held.value)?.isAfter(now) ?? false)) return false;
      await _setMeta('sync_lock', now.add(_lockFor).toIso8601String());
      return true;
    });
    if (!taken) return null;
    try {
      await changes.catchUp();
      return await sync(forceSnapshot: forceSnapshot);
    } finally {
      await (db.delete(db.appMeta)..where((t) => t.key.equals('sync_lock'))).go();
    }
  }

  Future<SyncReport> sync({bool forceSnapshot = false}) async {
    final pushed = await push();
    final pulled = await pull();
    final up = await uploadPhotos();
    final down = await downloadPhotos();
    var snap = forceSnapshot;
    if (!snap) {
      final manifest = await readManifest();
      final changeFiles = await remote.list('changes/');
      snap = manifest == null || changeFiles.where((f) => !manifest.included.contains(f)).length >= snapshotEvery;
    }
    if (snap) await writeSnapshot();
    final review = await _review();
    await _setMeta('last_sync_at', DateTime.now().toUtc().toIso8601String());
    return SyncReport(pushed: pushed, pulled: pulled, photosUp: up, photosDown: down, snapshot: snap, review: review);
  }

  // ---- Push ------------------------------------------------------------------------------------

  /// Uploads local edits not yet pushed as one change file. Returns the number of ops.
  Future<int> push() async {
    final rows =
        await (db.select(db.changeLog)
              ..where((t) => t.pushed.equals(false))
              ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
            .get();
    if (rows.isEmpty) return 0;
    final ops = [
      for (final r in rows)
        SyncOp(
          entity: r.entity,
          key: r.rowKey,
          op: r.op,
          fields: (jsonDecode(r.fields) as Map).cast<String, Object?>(),
          hlc: r.hlc,
          device: _device,
        ),
    ];
    final name = 'changes/$_device/${rows.first.seq.toString().padLeft(9, '0')}-${rows.last.seq.toString().padLeft(9, '0')}.json.gz';
    final body = utf8.encode(jsonEncode({'device': _device, 'ops': ops.map((o) => o.toJson()).toList()}));
    await remote.write(name, Uint8List.fromList(gzip.encode(body)));
    await db.transaction(() async {
      // Our own writes set the clocks too, so an older remote edit can't overwrite them.
      for (final o in ops) {
        if (o.op == 'delete') {
          await _setTombstone(o.entity, o.key, o.hlc);
        } else {
          for (final f in o.fields.keys) {
            await _setClock(o.entity, o.key, f, o.hlc);
          }
        }
      }
      await (db.update(
        db.changeLog,
      )..where((t) => t.seq.isSmallerOrEqualValue(rows.last.seq))).write(const ChangeLogCompanion(pushed: Value(true)));
      await db.into(db.appliedFiles).insertOnConflictUpdate(AppliedFilesCompanion.insert(name: name));
    });
    return ops.length;
  }

  // ---- Pull ------------------------------------------------------------------------------------

  /// Downloads other devices' change files and applies them in clock order. Returns the op count.
  Future<int> pull() async {
    final applied = (await db.select(db.appliedFiles).get()).map((r) => r.name).toSet();
    final names = (await remote.list('changes/')).where((n) => !n.startsWith('changes/$_device/') && !applied.contains(n)).toList();
    if (names.isEmpty) return 0;
    final ops = <SyncOp>[];
    for (final n in names) {
      final bytes = await remote.read(n);
      if (bytes == null) continue;
      final j = jsonDecode(utf8.decode(gzip.decode(bytes))) as Map<String, Object?>;
      final device = j['device'] as String;
      ops.addAll(((j['ops'] as List).cast<Map<String, Object?>>()).map((o) => SyncOp.fromJson(o, device)));
    }
    ops.sort((a, b) => a.hlc.compareTo(b.hlc));
    await applyOps(ops);
    await db.transaction(() async {
      for (final n in names) {
        await db.into(db.appliedFiles).insertOnConflictUpdate(AppliedFilesCompanion.insert(name: n));
      }
    });
    return ops.length;
  }

  Future<void> applyOps(List<SyncOp> ops) async {
    if (ops.isEmpty) return;
    await db.transaction(() async {
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final o in ops) {
        await _apply(o);
      }
    });
    await changes.observe(ops.last.hlc);
  }

  Future<void> _apply(SyncOp o) async {
    final spec = _specs[o.entity];
    if (spec == null) return;
    final tomb = await _tombstone(o.entity, o.key);
    if (o.op == 'delete') {
      if (tomb != null && tomb.compareTo(o.hlc) >= 0) return;
      await spec.delete(db, o.key);
      await _setTombstone(o.entity, o.key, o.hlc);
      return;
    }
    if (tomb != null && tomb.compareTo(o.hlc) >= 0) return;
    if (tomb != null) await (db.delete(db.tombstones)..where((t) => t.entity.equals(o.entity) & t.rowKey.equals(o.key))).go();

    final winners = <String, Object?>{};
    for (final e in o.fields.entries) {
      final clock = await _clock(o.entity, o.key, e.key);
      if (clock == null || clock.compareTo(o.hlc) < 0) winners[e.key] = e.value;
    }
    final cols = <String, Object?>{};
    for (final e in winners.entries) {
      cols.addAll(spec.columns(e.key, e.value));
    }
    cols['updated_at'] = o.hlc;
    cols['updated_by'] = o.device;
    final keyCols = spec.keyColumns(o.key);
    final exists =
        (await db
                .customSelect(
                  'SELECT 1 FROM ${spec.table} WHERE ${keyCols.keys.map((k) => '$k = ?').join(' AND ')}',
                  variables: keyCols.values.map(_variable).toList(),
                )
                .get())
            .isNotEmpty;
    if (exists) {
      if (winners.isEmpty) return;
      await db.customStatement(
        'UPDATE ${spec.table} SET ${cols.keys.map((c) => '$c = ?').join(', ')} WHERE ${keyCols.keys.map((k) => '$k = ?').join(' AND ')}',
        [...cols.values, ...keyCols.values],
      );
    } else {
      final all = {...spec.defaults(), ...keyCols, ...cols};
      try {
        await db.customStatement(
          'INSERT INTO ${spec.table} (${all.keys.join(', ')}) VALUES (${List.filled(all.length, '?').join(', ')})',
          all.values.toList(),
        );
      } on Object {
        // An update for a row this device never had (its creation predates the snapshot it joined
        // from, or a required field is missing); skip it rather than fail the whole merge.
        return;
      }
    }
    for (final f in winners.keys) {
      await _setClock(o.entity, o.key, f, o.hlc);
    }
  }

  Variable<Object> _variable(Object? v) => Variable(v);

  // ---- Photos ----------------------------------------------------------------------------------

  Future<int> uploadPhotos() async {
    final remoteNames = (await remote.list('photos/')).toSet();
    var n = 0;
    for (final ph in await db.select(db.photos).get()) {
      final name = 'photos/${ph.fileName}';
      if (remoteNames.contains(name)) continue;
      final f = File(storage.originalPath(ph.fileName));
      if (!await f.exists()) continue;
      await remote.write(name, await f.readAsBytes());
      n++;
    }
    return n;
  }

  /// Fetches originals this device lacks, newest first; missing ones show as placeholders meanwhile.
  Future<int> downloadPhotos() async {
    final rows = await (db.select(db.photos)..orderBy([(t) => OrderingTerm.desc(t.takenAt)])).get();
    var n = 0;
    for (final ph in rows) {
      final f = File(storage.originalPath(ph.fileName));
      if (await f.exists()) continue;
      final bytes = await remote.read('photos/${ph.fileName}');
      if (bytes == null) continue;
      await storage.writeOriginal(ph.fileName, bytes);
      try {
        await storage.writeThumbnail(ph.sha256, bytes);
      } on Object {
        // Thumbnails need the platform codec; the gallery falls back to the original.
      }
      n++;
    }
    for (final person in await (db.select(db.people)..where((t) => t.profileFaceId.isNotNull())).get()) {
      final faceId = person.profileFaceId!;
      if (await File(storage.avatarPath(faceId)).exists()) continue;
      final face = await (db.select(db.faces)..where((t) => t.id.equals(faceId))).getSingleOrNull();
      final photo = face == null ? null : await (db.select(db.photos)..where((t) => t.id.equals(face.photoId))).getSingleOrNull();
      if (face == null || photo == null || !await File(storage.thumbPath(photo.sha256)).exists()) continue;
      try {
        await storage.writeAvatar(faceId, photo.sha256, ui.Rect.fromLTWH(face.boxX, face.boxY, face.boxW, face.boxH));
      } on Object {
        continue;
      }
    }
    return n;
  }

  // ---- Snapshots and restore -------------------------------------------------------------------

  Future<RemoteManifest?> readManifest() async {
    final bytes = await remote.read(manifestName);
    if (bytes == null) return null;
    return RemoteManifest.fromJson(jsonDecode(utf8.decode(bytes)) as Map<String, Object?>);
  }

  /// A consistent copy of the database, compressed, then the manifest written last, so a run that
  /// fails part way leaves the previous snapshot usable.
  Future<void> writeSnapshot() async {
    final tmp = Directory.systemTemp.createTempSync('snap');
    final file = File(p.join(tmp.path, 'tree.db'));
    await db.customStatement('VACUUM INTO ?', [file.path]);
    final name = 'snapshots/tree-${DateTime.now().toUtc().millisecondsSinceEpoch}.db.gz';
    await remote.write(name, Uint8List.fromList(gzip.encode(await file.readAsBytes())));
    await tmp.delete(recursive: true);

    final applied = (await db.select(db.appliedFiles).get()).map((r) => r.name).toList();
    final people = await db.customSelect("SELECT COUNT(*) AS n FROM people WHERE status = 'active'").getSingle();
    final photos = await db.customSelect('SELECT COUNT(*) AS n FROM photos').getSingle();
    final manifest = {
      'format': 1,
      'schema_version': db.schemaVersion,
      'snapshot': name,
      'written_at': DateTime.now().toUtc().toIso8601String(),
      'written_by': _device,
      'people': people.read<int>('n'),
      'photos': photos.read<int>('n'),
      'included': applied,
    };
    await remote.write(manifestName, Uint8List.fromList(utf8.encode(jsonEncode(manifest))));

    final snaps = await remote.list('snapshots/');
    for (final old in snaps.take(snaps.length > keepSnapshots ? snaps.length - keepSnapshots : 0)) {
      await remote.delete(old);
    }
    await _setMeta('last_snapshot_at', DateTime.now().toUtc().toIso8601String());
  }

  static const _copyTables = [
    'people',
    'parent_children',
    'partnerships',
    'sibling_links',
    'friendships',
    'photos',
    'albums',
    'album_photos',
    'faces',
    'relation_overrides',
    'field_clocks',
    'tombstones',
  ];

  /// Replaces this device's tree with the latest snapshot, then replays newer change files.
  /// The caller takes a local safety snapshot first when a tree already exists.
  Future<SyncReport> restore() async {
    final manifest = await readManifest();
    if (manifest == null) throw RemoteStoreException(RemoteError.other, 'No backup was found in your Google Drive.');
    final bytes = await remote.read(manifest.snapshot);
    if (bytes == null) throw RemoteStoreException(RemoteError.other, 'The backup snapshot is missing from Drive.');
    final tmp = Directory.systemTemp.createTempSync('restore');
    final file = File(p.join(tmp.path, 'snap.db'));
    await file.writeAsBytes(gzip.decode(bytes), flush: true);

    await db.customStatement('ATTACH DATABASE ? AS snap', [file.path]);
    try {
      final check = await db.customSelect('PRAGMA snap.integrity_check').getSingle();
      if (check.data.values.first != 'ok') throw RemoteStoreException(RemoteError.other, 'The backup in Drive is damaged.');
      final me = await db.customSelect("SELECT value FROM snap.app_meta WHERE key = 'me_person_id'").getSingleOrNull();
      await db.transaction(() async {
        await db.customStatement('PRAGMA defer_foreign_keys = ON');
        for (final t in _copyTables.reversed) {
          await db.customStatement('DELETE FROM main.$t');
        }
        for (final t in _copyTables) {
          final snapCols = (await db.customSelect('PRAGMA snap.table_info($t)').get()).map((r) => r.read<String>('name')).toSet();
          if (snapCols.isEmpty) continue;
          final mainCols = (await db.customSelect('PRAGMA main.table_info($t)').get()).map((r) => r.read<String>('name'));
          final cols = mainCols.where(snapCols.contains).join(', ');
          await db.customStatement('INSERT INTO main.$t ($cols) SELECT $cols FROM snap.$t');
        }
        await db.delete(db.appliedFiles).go();
        for (final n in manifest.included) {
          await db.into(db.appliedFiles).insertOnConflictUpdate(AppliedFilesCompanion.insert(name: n));
        }
        await (db.update(db.changeLog)).write(const ChangeLogCompanion(pushed: Value(true)));
        if (me != null) await _setMeta('me_person_id', me.read<String>('value'));
      });
    } finally {
      await db.customStatement('DETACH DATABASE snap');
      await tmp.delete(recursive: true);
    }
    // This device's own earlier files are in the snapshot or about to be replayed like anyone's.
    final own = await remote.list('changes/$_device/');
    for (final n in own) {
      await db.into(db.appliedFiles).insertOnConflictUpdate(AppliedFilesCompanion.insert(name: n));
    }
    return sync();
  }

  // ---- Needs review ----------------------------------------------------------------------------

  /// Rules a merge can break (two devices each adding a different birth mother) go to a list for a
  /// person to resolve, rather than being dropped silently.
  Future<List<String>> _review() async {
    final graph = await FamilyRepository(db, changes).loadGraph();
    final issues = GraphValidator(graph).checkAll().map((e) => e.message).toList();
    await _setMeta('needs_review', jsonEncode(issues));
    return issues;
  }

  // ---- Bookkeeping -----------------------------------------------------------------------------

  Future<String?> _clock(String entity, String key, String field) async => (await (db.select(
    db.fieldClocks,
  )..where((t) => t.entity.equals(entity) & t.rowKey.equals(key) & t.field.equals(field))).getSingleOrNull())?.hlc;

  Future<void> _setClock(String entity, String key, String field, String hlc) async {
    final current = await _clock(entity, key, field);
    if (current != null && current.compareTo(hlc) >= 0) return;
    await db.into(db.fieldClocks).insertOnConflictUpdate(FieldClocksCompanion.insert(entity: entity, rowKey: key, field: field, hlc: hlc));
  }

  Future<String?> _tombstone(String entity, String key) async =>
      (await (db.select(db.tombstones)..where((t) => t.entity.equals(entity) & t.rowKey.equals(key))).getSingleOrNull())?.hlc;

  Future<void> _setTombstone(String entity, String key, String hlc) =>
      db.into(db.tombstones).insertOnConflictUpdate(TombstonesCompanion.insert(entity: entity, rowKey: key, hlc: hlc));

  Future<void> _setMeta(String key, String value) =>
      db.into(db.appMeta).insertOnConflictUpdate(AppMetaCompanion.insert(key: key, value: value));
}

// ---- How each entity's change-log fields map onto table columns -----------------------------------

int _secs(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

Map<String, Object?> _fuzzy(String prefix, Object? v, {bool full = true}) {
  final d = FuzzyDate.fromJson(v);
  return {
    '${prefix}_year': d?.year,
    '${prefix}_month': d?.month,
    '${prefix}_day': d?.day,
    if (full) '${prefix}_qualifier': d?.qualifier.name,
    if (full) '${prefix}_year2': d?.year2,
    if (full) '${prefix}_sort': d?.sortKey,
  };
}

class _Spec {
  const _Spec({required this.table, required this.keyColumns, required this.columns, required this.defaults, required this.delete});
  final String table;
  final Map<String, Object?> Function(String key) keyColumns;
  final Map<String, Object?> Function(String field, Object? value) columns;
  final Map<String, Object?> Function() defaults;
  final Future<void> Function(AppDatabase db, String key) delete;
}

Map<String, Object?> _direct(String field, Object? value) => {field: value};

Map<String, Object?> _pair(String key, String a, String b) {
  final parts = key.split('|');
  return {a: parts[0], b: parts[1]};
}

Map<String, Object?> _stamp() => {'updated_at': '', 'updated_by': ''};

final _specs = <String, _Spec>{
  'person': _Spec(
    table: 'people',
    keyColumns: (k) => {'id': k},
    columns: (f, v) => switch (f) {
      'birth' => _fuzzy('birth', v),
      'death' => _fuzzy('death', v),
      'deleted_at' => {'deleted_at': v == null ? null : _secs(DateTime.parse(v as String))},
      _ => _direct(f, v),
    },
    defaults: () => {'given_name': '', 'created_at': _secs(DateTime.now()), ..._stamp()},
    delete: (db, k) async {
      for (final t in ['parent_children WHERE parent_id = ?1 OR child_id = ?1', 'partnerships WHERE person_a = ?1 OR person_b = ?1']) {
        await db.customStatement('DELETE FROM $t', [k]);
      }
      for (final t in ['sibling_links', 'friendships']) {
        await db.customStatement('DELETE FROM $t WHERE person_a = ?1 OR person_b = ?1', [k]);
      }
      await db.customStatement('DELETE FROM relation_overrides WHERE person_id = ?', [k]);
      await db.customStatement("UPDATE faces SET person_id = NULL, state = 'detected' WHERE person_id = ?", [k]);
      await db.customStatement('DELETE FROM people WHERE id = ?', [k]);
    },
  ),
  'parent_child': _Spec(
    table: 'parent_children',
    keyColumns: (k) => _pair(k, 'parent_id', 'child_id'),
    columns: _direct,
    defaults: _stamp,
    delete: (db, k) => db.customStatement('DELETE FROM parent_children WHERE parent_id = ? AND child_id = ?', k.split('|')),
  ),
  'partnership': _Spec(
    table: 'partnerships',
    keyColumns: (k) => {'id': k},
    columns: (f, v) => f == 'start' ? _fuzzy('start', v, full: false) : _direct(f, v),
    defaults: _stamp,
    delete: (db, k) => db.customStatement('DELETE FROM partnerships WHERE id = ?', [k]),
  ),
  'sibling': _Spec(
    table: 'sibling_links',
    keyColumns: (k) => _pair(k, 'person_a', 'person_b'),
    columns: _direct,
    defaults: _stamp,
    delete: (db, k) {
      final ab = k.split('|');
      return db.customStatement(
        'DELETE FROM sibling_links WHERE (person_a = ?1 AND person_b = ?2) OR (person_a = ?2 AND person_b = ?1)',
        ab,
      );
    },
  ),
  'friendship': _Spec(
    table: 'friendships',
    keyColumns: (k) => {'id': k},
    columns: _direct,
    defaults: _stamp,
    delete: (db, k) => db.customStatement('DELETE FROM friendships WHERE id = ?', [k]),
  ),
  'photo': _Spec(
    table: 'photos',
    keyColumns: (k) => {'id': k},
    columns: (f, v) => f == 'taken_at' ? {'taken_at': v == null ? null : _secs(DateTime.parse(v as String))} : _direct(f, v),
    // Only the importing device runs face detection; the others receive its boxes.
    defaults: () => {'imported_at': _secs(DateTime.now()), 'faces_scanned': 1, ..._stamp()},
    delete: (db, k) async {
      await db.customStatement('DELETE FROM faces WHERE photo_id = ?', [k]);
      await db.customStatement('DELETE FROM album_photos WHERE photo_id = ?', [k]);
      await db.customStatement('DELETE FROM photos WHERE id = ?', [k]);
    },
  ),
  'face': _Spec(
    table: 'faces',
    keyColumns: (k) => {'id': k},
    columns: (f, v) {
      if (f != 'box') return _direct(f, v);
      final b = (v as List).cast<num>();
      return {'box_x': b[0], 'box_y': b[1], 'box_w': b[2], 'box_h': b[3]};
    },
    defaults: _stamp,
    delete: (db, k) => db.customStatement('DELETE FROM faces WHERE id = ?', [k]),
  ),
  'album': _Spec(
    table: 'albums',
    keyColumns: (k) => {'id': k},
    columns: _direct,
    defaults: () => {'created_at': _secs(DateTime.now()), ..._stamp()},
    delete: (db, k) async {
      await db.customStatement('DELETE FROM album_photos WHERE album_id = ?', [k]);
      await db.customStatement('DELETE FROM albums WHERE id = ?', [k]);
    },
  ),
  'album_photo': _Spec(
    table: 'album_photos',
    keyColumns: (k) => _pair(k, 'album_id', 'photo_id'),
    columns: _direct,
    defaults: _stamp,
    delete: (db, k) => db.customStatement('DELETE FROM album_photos WHERE album_id = ? AND photo_id = ?', k.split('|')),
  ),
  'relation_override': _Spec(
    table: 'relation_overrides',
    keyColumns: (k) => _pair(k, 'person_id', 'language'),
    columns: _direct,
    defaults: _stamp,
    delete: (db, k) => db.customStatement('DELETE FROM relation_overrides WHERE person_id = ? AND language = ?', k.split('|')),
  ),
};
