import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:family_core/family_core.dart';
import 'package:path/path.dart' as p;

import '../platform/photo_storage.dart';
import 'database.dart';

class TreeFileOptions {
  const TreeFileOptions({this.includePhotos = true, this.hideLivingDetails = false, this.fullBackup = false});

  final bool includePhotos;

  /// Keeps only a living person's name and relationships.
  final bool hideLivingDetails;

  /// A backup keeps hidden and recently deleted people; a shared copy drops them.
  final bool fullBackup;
}

class TreeFileSummary {
  const TreeFileSummary({required this.exportedAt, required this.people, required this.photos, required this.schemaVersion});
  final DateTime exportedAt;
  final int people;
  final int photos;
  final int schemaVersion;
}

class TreeFileException implements Exception {
  TreeFileException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// The .familytree file: a zip of manifest.json, tree.json in a versioned schema and optional photos.
/// A received copy does not sync with the sender's tree.
class TreeFileService {
  TreeFileService(this.db, this.storage);

  final AppDatabase db;
  final PhotoStorage storage;

  static const formatVersion = 1;
  static const extension = 'familytree';

  Future<File> export(Directory outDir, TreeFileOptions options) async {
    final now = DateTime.now();
    final people = await db.select(db.people).get();
    final keep = <String>{
      for (final r in people)
        if (options.fullBackup || r.status == PersonStatus.active.name) r.id,
    };
    final pc = (await db.select(db.parentChildren).get()).where((e) => keep.contains(e.parentId) && keep.contains(e.childId));
    final ps = (await db.select(db.partnerships).get()).where((e) => keep.contains(e.personA) && keep.contains(e.personB));
    final sl = (await db.select(db.siblingLinks).get()).where((e) => keep.contains(e.personA) && keep.contains(e.personB));
    final fr = (await db.select(db.friendships).get()).where((e) => keep.contains(e.personA) && keep.contains(e.personB));
    final photos = options.includePhotos ? await db.select(db.photos).get() : <PhotoRow>[];
    final photoIds = photos.map((r) => r.id).toSet();
    final faces = (await db.select(db.faces).get())
        .where((f) => photoIds.contains(f.photoId))
        .map((f) => f.personId != null && !keep.contains(f.personId) ? f.copyWith(personId: const Value(null), state: 'detected') : f);
    final albums = options.includePhotos ? await db.select(db.albums).get() : <AlbumRow>[];
    final albumPhotos = (await db.select(db.albumPhotos).get()).where((r) => photoIds.contains(r.photoId));
    final overrides = (await db.select(db.relationOverrides).get()).where((r) => keep.contains(r.personId));
    final me = (await (db.select(db.appMeta)..where((t) => t.key.equals('me_person_id'))).getSingleOrNull())?.value;

    Map<String, Object?> personJson(PersonRow r) {
      final json = r.toJson(serializer: const _Iso());
      final living = r.toPersonLiving(now);
      if (options.hideLivingDetails && living) {
        for (final k in [
          'birthYear',
          'birthMonth',
          'birthDay',
          'birthQualifier',
          'birthYear2',
          'birthSort',
          'birthPlace',
          'phone',
          'notes',
        ]) {
          json.remove(k);
        }
      }
      return json;
    }

    final tree = {
      'format': 'familytree',
      'version': formatVersion,
      'schema_version': db.schemaVersion,
      'me_person_id': keep.contains(me) ? me : null,
      'people': [
        for (final r in people)
          if (keep.contains(r.id)) personJson(r),
      ],
      'parent_child': [for (final r in pc) r.toJson(serializer: const _Iso())],
      'partnerships': [for (final r in ps) r.toJson(serializer: const _Iso())],
      'siblings': [for (final r in sl) r.toJson(serializer: const _Iso())],
      'friendships': [for (final r in fr) r.toJson(serializer: const _Iso())],
      'photos': [for (final r in photos) r.toJson(serializer: const _Iso())],
      'faces': [for (final r in faces) r.toJson(serializer: const _Iso())],
      'albums': [for (final r in albums) r.toJson(serializer: const _Iso())],
      'album_photos': [for (final r in albumPhotos) r.toJson(serializer: const _Iso())],
      'relation_overrides': [for (final r in overrides) r.toJson(serializer: const _Iso())],
    };
    final manifest = {
      'format': 'familytree',
      'version': formatVersion,
      'schema_version': db.schemaVersion,
      'exported_at': now.toUtc().toIso8601String(),
      'people': keep.length,
      'photos': photos.length,
      'hide_living_details': options.hideLivingDetails,
      'full_backup': options.fullBackup,
    };

    final archive = Archive();
    void addJson(String name, Object json) {
      final bytes = utf8.encode(const JsonEncoder.withIndent(' ').convert(json));
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }

    addJson('manifest.json', manifest);
    addJson('tree.json', tree);
    for (final ph in photos) {
      final f = File(storage.originalPath(ph.fileName));
      if (!await f.exists()) continue;
      final bytes = await f.readAsBytes();
      archive.addFile(ArchiveFile.noCompress('photos/${ph.fileName}', bytes.length, bytes));
    }
    final stamp = now.toIso8601String().substring(0, 10);
    final out = File(p.join(outDir.path, 'family-tree-$stamp.$extension'));
    await out.writeAsBytes(ZipEncoder().encode(archive), flush: true);
    return out;
  }

  Future<TreeFileSummary> inspect(File file) async {
    final archive = ZipDecoder().decodeBytes(await file.readAsBytes());
    final m = archive.findFile('manifest.json');
    if (m == null) throw TreeFileException('This isn’t a family tree file.');
    final json = jsonDecode(utf8.decode(m.content as List<int>)) as Map<String, Object?>;
    if (json['format'] != 'familytree') throw TreeFileException('This isn’t a family tree file.');
    if ((json['version'] as int) > formatVersion) {
      throw TreeFileException('This file was made by a newer version of the app. Update the app first.');
    }
    return TreeFileSummary(
      exportedAt: DateTime.parse(json['exported_at'] as String),
      people: json['people'] as int,
      photos: json['photos'] as int,
      schemaVersion: json['schema_version'] as int,
    );
  }

  /// Copies the live database aside before a replace, so it can be recovered for 7 days.
  Future<File> safetySnapshot() async {
    final dir = Directory(p.join(storage.root.path, 'safety'));
    await dir.create(recursive: true);
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    await for (final f in dir.list()) {
      if (f is File && (await f.lastModified()).isBefore(cutoff)) await f.delete();
    }
    final out = File(p.join(dir.path, 'tree-${DateTime.now().millisecondsSinceEpoch}.db'));
    await db.customStatement('VACUUM INTO ?', [out.path]);
    return out;
  }

  /// Replaces the whole tree with the file's contents, after a safety snapshot.
  Future<void> importReplacing(File file) async {
    await inspect(file);
    final archive = ZipDecoder().decodeBytes(await file.readAsBytes());
    final tree = jsonDecode(utf8.decode(archive.findFile('tree.json')!.content as List<int>)) as Map<String, Object?>;
    List<Map<String, Object?>> rows(String key) => ((tree[key] as List?) ?? const []).cast<Map<String, Object?>>();

    await safetySnapshot();
    await storage.deleteAll();
    for (final f in archive.files) {
      if (!f.isFile || !f.name.startsWith('photos/')) continue;
      final name = p.basename(f.name);
      final bytes = Uint8List.fromList(f.content as List<int>);
      await storage.writeOriginal(name, bytes);
      await storage.writeThumbnail(p.basenameWithoutExtension(name), bytes);
    }

    // Avatars are crops cached on the device. They are ready before the rows below reach the screen.
    for (final f in rows('faces')) {
      final id = f['id'] as String;
      if (!rows('people').any((pj) => pj['profileFaceId'] == id)) continue;
      final photo = rows('photos').firstWhere((ph) => ph['id'] == f['photoId'], orElse: () => const {});
      if (photo.isEmpty) continue;
      try {
        await storage.writeAvatar(
          id,
          photo['sha256'] as String,
          Rect.fromLTWH(
            (f['boxX'] as num).toDouble(),
            (f['boxY'] as num).toDouble(),
            (f['boxW'] as num).toDouble(),
            (f['boxH'] as num).toDouble(),
          ),
        );
      } catch (_) {}
    }

    await db.transaction(() async {
      for (final t in <TableInfo>[
        db.faces,
        db.albumPhotos,
        db.albums,
        db.photos,
        db.relationOverrides,
        db.friendships,
        db.siblingLinks,
        db.partnerships,
        db.parentChildren,
        db.people,
      ]) {
        await db.delete(t).go();
      }
      await (db.delete(db.appMeta)..where((t) => t.key.equals('me_person_id'))).go();
      await db.batch((b) {
        b.insertAll(db.people, rows('people').map((j) => PersonRow.fromJson(_fillPerson(j), serializer: const _Iso())));
        b.insertAll(db.parentChildren, rows('parent_child').map((j) => ParentChildRow.fromJson(j, serializer: const _Iso())));
        b.insertAll(db.partnerships, rows('partnerships').map((j) => PartnershipRow.fromJson(j, serializer: const _Iso())));
        b.insertAll(db.siblingLinks, rows('siblings').map((j) => SiblingRow.fromJson(j, serializer: const _Iso())));
        b.insertAll(db.friendships, rows('friendships').map((j) => FriendshipRow.fromJson(j, serializer: const _Iso())));
        b.insertAll(db.photos, rows('photos').map((j) => PhotoRow.fromJson(j, serializer: const _Iso())));
        b.insertAll(db.albums, rows('albums').map((j) => AlbumRow.fromJson(j, serializer: const _Iso())));
        b.insertAll(db.albumPhotos, rows('album_photos').map((j) => AlbumPhotoRow.fromJson(j, serializer: const _Iso())));
        b.insertAll(db.faces, rows('faces').map((j) => FaceRow.fromJson(j, serializer: const _Iso())));
        b.insertAll(db.relationOverrides, rows('relation_overrides').map((j) => RelationOverrideRow.fromJson(j, serializer: const _Iso())));
      });
      final me = tree['me_person_id'] as String?;
      if (me != null) {
        await db.into(db.appMeta).insert(AppMetaCompanion.insert(key: 'me_person_id', value: me));
      }
      // Local history no longer describes these rows; v2 sync starts from a fresh snapshot.
      await db.delete(db.changeLog).go();
    });
  }

  Map<String, Object?> _fillPerson(Map<String, Object?> j) => {
    'nameInitials': '',
    'middleName': '',
    'birthPlace': '',
    'phone': '',
    'notes': '',
    ...j,
  };
}

extension on PersonRow {
  bool toPersonLiving(DateTime now) {
    if (living == 'yes') return true;
    if (living == 'no' || deathYear != null) return false;
    if (birthYear == null) return true;
    return now.year - birthYear! < 100;
  }
}

class _Iso extends ValueSerializer {
  const _Iso();

  @override
  T fromJson<T>(dynamic json) {
    if (json == null) return null as T;
    if (_isType<T, DateTime>() || _isType<T, DateTime?>()) return DateTime.parse(json as String) as T;
    if (_isType<T, double>() || _isType<T, double?>()) return (json as num).toDouble() as T;
    return json as T;
  }

  @override
  dynamic toJson<T>(T value) {
    if (value is DateTime) return value.toUtc().toIso8601String();
    return value;
  }

  bool _isType<A, B>() => <A>[] is List<B>;
}
