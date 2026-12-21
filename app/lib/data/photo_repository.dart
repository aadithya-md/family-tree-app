import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:exif/exif.dart';
import 'package:family_core/family_core.dart';

import '../platform/face_detector.dart';
import '../platform/photo_storage.dart';
import 'change_recorder.dart';
import 'database.dart';
import 'face_overlap.dart';
import 'family_repository.dart';

class FaceBox {
  const FaceBox(this.row, this.photo);
  final FaceRow row;
  final PhotoRow photo;
  ui.Rect get box => ui.Rect.fromLTWH(row.boxX, row.boxY, row.boxW, row.boxH);
}

class AlbumSummary {
  const AlbumSummary(this.album, this.count, this.cover);
  final AlbumRow album;
  final int count;
  final PhotoRow? cover;
}

class PhotoRepository {
  PhotoRepository(this.db, this.changes, this.storage, this.detector, this.family);

  final AppDatabase db;
  final ChangeRecorder changes;
  final PhotoStorage storage;
  final FaceDetector detector;
  final FamilyRepository family;

  // ---- Import --------------------------------------------------------------------------------

  /// Copies each file into app storage under its hash (which also removes duplicates), makes a
  /// thumbnail, reads the taken date from EXIF and runs face detection. Returns new photo ids.
  Future<List<String>> importFiles(List<String> paths, {String? albumId, void Function(int done, int total)? progress}) async {
    final ids = <String>[];
    for (var i = 0; i < paths.length; i++) {
      final id = await _importOne(paths[i]);
      if (id != null) {
        ids.add(id);
        if (albumId != null) await addToAlbum(albumId, [id]);
      }
      progress?.call(i + 1, paths.length);
    }
    for (final id in ids) {
      await detectFaces(id);
    }
    return ids;
  }

  Future<String?> _importOne(String path) async {
    final bytes = await File(path).readAsBytes();
    final sha = sha256.convert(bytes).toString();
    final existing = await (db.select(db.photos)..where((t) => t.sha256.equals(sha))).getSingleOrNull();
    if (existing != null) return null;

    final ext = path.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    final fileName = '$sha.$ext';
    await storage.writeOriginal(fileName, bytes);
    await storage.writeThumbnail(sha, bytes);

    final (takenAt, rotated) = await _readExif(bytes);
    final dims = await _dimensions(bytes);
    final width = rotated ? dims.$2 : dims.$1;
    final height = rotated ? dims.$1 : dims.$2;

    final id = uuidV7();
    final now = DateTime.now();
    await db.transaction(() async {
      final hlc = changes.tick();
      await db
          .into(db.photos)
          .insert(
            PhotosCompanion.insert(
              id: id,
              sha256: sha,
              fileName: fileName,
              takenAt: Value(takenAt ?? now),
              width: Value(width),
              height: Value(height),
              importedAt: now,
              updatedAt: hlc,
              updatedBy: changes.deviceId,
            ),
          );
      await changes.record('photo', id, 'upsert', {
        'sha256': sha,
        'file_name': fileName,
        'taken_at': (takenAt ?? now).toIso8601String(),
        'width': width,
        'height': height,
      }, hlc);
    });
    return id;
  }

  Future<(DateTime?, bool)> _readExif(Uint8List bytes) async {
    try {
      final tags = await readExifFromBytes(bytes);
      final orientation = tags['Image Orientation']?.values.firstAsInt();
      final rotated = orientation != null && orientation >= 5 && orientation <= 8;
      final raw = (tags['EXIF DateTimeOriginal'] ?? tags['Image DateTime'])?.printable;
      if (raw == null || raw.length < 19) return (null, rotated);
      final iso = '${raw.substring(0, 10).replaceAll(':', '-')}T${raw.substring(11, 19)}';
      return (DateTime.tryParse(iso), rotated);
    } catch (_) {
      return (null, false);
    }
  }

  Future<(int, int)> _dimensions(Uint8List bytes) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final desc = await ui.ImageDescriptor.encoded(buffer);
    final dims = (desc.width, desc.height);
    desc.dispose();
    buffer.dispose();
    return dims;
  }

  /// Runs on the device that imported the photo; other devices get the boxes through sync.
  Future<int> detectFaces(String photoId) async {
    final photo = await (db.select(db.photos)..where((t) => t.id.equals(photoId))).getSingleOrNull();
    if (photo == null || photo.facesScanned || !detector.isAvailable) return 0;
    List<ui.Rect> boxes;
    try {
      boxes = distinctFaces(
        await detector.detect(storage.originalPath(photo.fileName), width: photo.width ?? 0, height: photo.height ?? 0),
      );
    } catch (_) {
      boxes = const [];
    }
    await db.transaction(() async {
      for (final b in boxes) {
        await _insertFace(photoId, b, 'mlkit');
      }
      await (db.update(db.photos)..where((t) => t.id.equals(photoId))).write(const PhotosCompanion(facesScanned: Value(true)));
    });
    return boxes.length;
  }

  Future<String> _insertFace(String photoId, ui.Rect b, String source, {String? personId}) async {
    final id = uuidV7();
    final hlc = changes.tick();
    final state = personId == null ? 'detected' : 'tagged';
    await db
        .into(db.faces)
        .insert(
          FacesCompanion.insert(
            id: id,
            photoId: photoId,
            boxX: b.left,
            boxY: b.top,
            boxW: b.width,
            boxH: b.height,
            personId: Value(personId),
            state: Value(state),
            source: Value(source),
            updatedAt: hlc,
            updatedBy: changes.deviceId,
          ),
        );
    await changes.record('face', id, 'upsert', {
      'photo_id': photoId,
      'box': [b.left, b.top, b.width, b.height],
      'person_id': personId,
      'state': state,
      'source': source,
    }, hlc);
    return id;
  }

  /// Adds a tag for someone the detector missed, as a box in the middle of the photo.
  Future<String> addManualTag(String photoId, String personId) async {
    final existing = await (db.select(db.faces)..where((t) => t.photoId.equals(photoId) & t.personId.equals(personId))).get();
    if (existing.isNotEmpty) return existing.first.id;
    return db.transaction(() => _insertFace(photoId, const ui.Rect.fromLTWH(0.4, 0.35, 0.2, 0.25), 'manual', personId: personId));
  }

  // ---- Reads ---------------------------------------------------------------------------------

  Stream<List<PhotoRow>> watchPhotos() => (db.select(db.photos)..orderBy([(t) => OrderingTerm.desc(t.takenAt)])).watch();

  Stream<PhotoRow?> watchPhoto(String id) => (db.select(db.photos)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Stream<List<FaceRow>> watchFaces(String photoId) =>
      (db.select(db.faces)..where((t) => t.photoId.equals(photoId) & t.state.isNotValue('skipped'))).watch();

  Stream<List<FaceBox>> watchUntagged() {
    final q = db.select(db.faces).join([innerJoin(db.photos, db.photos.id.equalsExp(db.faces.photoId))])
      ..where(db.faces.state.equals('detected'))
      ..orderBy([OrderingTerm.desc(db.photos.takenAt)]);
    return q.watch().map((rows) => rows.map((r) => FaceBox(r.readTable(db.faces), r.readTable(db.photos))).toList());
  }

  Stream<List<PhotoRow>> watchPhotosOf(String personId) {
    final q = db.select(db.photos).join([innerJoin(db.faces, db.faces.photoId.equalsExp(db.photos.id))])
      ..where(db.faces.personId.equals(personId))
      ..orderBy([OrderingTerm.desc(db.photos.takenAt)]);
    return q.watch().map((rows) {
      final seen = <String>{};
      return [
        for (final r in rows)
          if (seen.add(r.readTable(db.photos).id)) r.readTable(db.photos),
      ];
    });
  }

  Stream<List<FaceBox>> watchTaggedFacesOf(String personId) {
    final q = db.select(db.faces).join([innerJoin(db.photos, db.photos.id.equalsExp(db.faces.photoId))])
      ..where(db.faces.personId.equals(personId))
      ..orderBy([OrderingTerm.desc(db.photos.takenAt)]);
    return q.watch().map((rows) => rows.map((r) => FaceBox(r.readTable(db.faces), r.readTable(db.photos))).toList());
  }

  Future<FaceBox?> face(String faceId) async {
    final q = db.select(db.faces).join([innerJoin(db.photos, db.photos.id.equalsExp(db.faces.photoId))])..where(db.faces.id.equals(faceId));
    final r = await q.getSingleOrNull();
    return r == null ? null : FaceBox(r.readTable(db.faces), r.readTable(db.photos));
  }

  // ---- Tagging -------------------------------------------------------------------------------

  /// Tags a face. A person is tagged once per photo, so an earlier tag there moves to this face.
  Future<void> tagFace(String faceId, String personId) async {
    final target = await face(faceId);
    if (target == null) return;
    final earlier = await (db.select(
      db.faces,
    )..where((t) => t.photoId.equals(target.photo.id) & t.personId.equals(personId) & t.id.equals(faceId).not())).get();
    final profile = (await family.person(personId))?.profileFaceId;
    for (final f in earlier) {
      await untagFace(f.id);
    }
    await _setFace(faceId, personId: personId, state: 'tagged');
    if (profile == null || earlier.any((f) => f.id == profile)) await setProfileFace(personId, faceId);
    await _removeDuplicates(target.photo.id);
  }

  /// Clears repeat detections of one face left by earlier versions or another device.
  Future<int> removeDuplicateFaces() async {
    var n = 0;
    for (final p in await db.select(db.photos).get()) {
      n += await _removeDuplicates(p.id);
    }
    return n;
  }

  /// Keeps the profile face, then a tagged one, then the largest. Two overlapping boxes tagged as
  /// different people are both kept, because someone chose those names.
  Future<int> _removeDuplicates(String photoId) async {
    final rows = await (db.select(
      db.faces,
    )..where((t) => t.photoId.equals(photoId) & t.source.equals('mlkit') & t.state.equals('skipped').not())).get();
    if (rows.length < 2) return 0;
    final profiles = (await (db.select(
      db.people,
    )..where((t) => t.profileFaceId.isIn(rows.map((r) => r.id)))).get()).map((p) => p.profileFaceId).toSet();
    int rank(FaceRow r) => profiles.contains(r.id) ? 0 : (r.personId != null ? 1 : 2);
    rows.sort((a, b) {
      final c = rank(a).compareTo(rank(b));
      return c != 0 ? c : (b.boxW * b.boxH).compareTo(a.boxW * a.boxH);
    });
    ui.Rect box(FaceRow r) => ui.Rect.fromLTWH(r.boxX, r.boxY, r.boxW, r.boxH);
    final kept = <FaceRow>[];
    final drop = <FaceRow>[];
    for (final r in rows) {
      final repeat =
          !profiles.contains(r.id) && kept.any((k) => sameFace(box(k), box(r)) && (r.personId == null || r.personId == k.personId));
      (repeat ? drop : kept).add(r);
    }
    if (drop.isEmpty) return 0;
    await db.transaction(() async {
      for (final r in drop) {
        final hlc = changes.tick();
        await (db.delete(db.faces)..where((t) => t.id.equals(r.id))).go();
        await changes.record('face', r.id, 'delete', const {}, hlc);
      }
    });
    return drop.length;
  }

  /// A manual tag has no real face box, so removing the tag removes the row.
  Future<void> untagFace(String faceId) async {
    final f = await face(faceId);
    if (f == null) return;
    if (f.row.source != 'manual') return _setFace(faceId, personId: null, state: 'detected');
    await db.transaction(() async {
      final hlc = changes.tick();
      final users = await (db.select(db.people)..where((t) => t.profileFaceId.equals(faceId))).get();
      for (final u in users) {
        await (db.update(db.people)..where((t) => t.id.equals(u.id))).write(
          PeopleCompanion(profileFaceId: const Value(null), updatedAt: Value(hlc), updatedBy: Value(changes.deviceId)),
        );
        await changes.record('person', u.id, 'upsert', {'profile_face_id': null}, hlc);
      }
      await (db.delete(db.faces)..where((t) => t.id.equals(faceId))).go();
      await changes.record('face', faceId, 'delete', const {}, hlc);
    });
  }

  /// The largest detected face in a photo, if any.
  Future<String?> largestFace(String photoId) async {
    final rows =
        await (db.select(db.faces)
              ..where((t) => t.photoId.equals(photoId) & t.source.equals('mlkit'))
              ..orderBy([(t) => OrderingTerm.desc(t.boxW)]))
            .get();
    return rows.isEmpty ? null : rows.first.id;
  }

  Future<void> skipFace(String faceId) => _setFace(faceId, personId: null, state: 'skipped');

  Future<void> _setFace(String faceId, {required String? personId, required String state}) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      await (db.update(db.faces)..where((t) => t.id.equals(faceId))).write(
        FacesCompanion(personId: Value(personId), state: Value(state), updatedAt: Value(hlc), updatedBy: Value(changes.deviceId)),
      );
      await changes.record('face', faceId, 'upsert', {'person_id': personId, 'state': state}, hlc);
    });
  }

  /// Profile photos are crops of a tagged face, so changing one is picking another face.
  Future<void> setProfileFace(String personId, String faceId) async {
    final f = await face(faceId);
    if (f == null) return;
    await storage.writeAvatar(faceId, f.photo.sha256, f.box);
    final p = await family.person(personId);
    if (p != null) await family.updatePerson(p.copyWith(profileFaceId: () => faceId));
  }

  /// Ranks people for an untagged face: tagged within 12 hours, then same album, then often
  /// tagged together with people already in this photo. Excludes people already in the photo,
  /// anyone born after it was taken and anyone who died well before.
  Future<List<String>> suggestionsFor(String faceId) async {
    final f = await face(faceId);
    if (f == null) return const [];
    final taken = f.photo.takenAt ?? f.photo.importedAt;
    final graph = await family.loadGraph();
    final inPhoto = (await (db.select(
      db.faces,
    )..where((t) => t.photoId.equals(f.photo.id) & t.personId.isNotNull())).get()).map((r) => r.personId!).toSet();

    final scores = <String, double>{};
    void add(String? id, double s) {
      if (id == null || inPhoto.contains(id)) return;
      scores[id] = (scores[id] ?? 0) + s;
    }

    final from = taken.subtract(const Duration(hours: 12));
    final to = taken.add(const Duration(hours: 12));
    final sameDay = db.select(db.faces).join([innerJoin(db.photos, db.photos.id.equalsExp(db.faces.photoId))])
      ..where(db.faces.personId.isNotNull() & db.photos.takenAt.isBetweenValues(from, to));
    for (final r in await sameDay.get()) {
      add(r.readTable(db.faces).personId, 100);
    }

    final albums = (await (db.select(db.albumPhotos)..where((t) => t.photoId.equals(f.photo.id))).get()).map((r) => r.albumId).toList();
    if (albums.isNotEmpty) {
      final sameAlbum = db.select(db.faces).join([innerJoin(db.albumPhotos, db.albumPhotos.photoId.equalsExp(db.faces.photoId))])
        ..where(db.faces.personId.isNotNull() & db.albumPhotos.albumId.isIn(albums));
      for (final r in await sameAlbum.get()) {
        add(r.readTable(db.faces).personId, 10);
      }
    }

    if (inPhoto.isNotEmpty) {
      final photosWithThem = (await (db.select(db.faces)..where((t) => t.personId.isIn(inPhoto))).get()).map((r) => r.photoId).toSet();
      final together = await (db.select(db.faces)..where((t) => t.photoId.isIn(photosWithThem) & t.personId.isNotNull())).get();
      for (final r in together) {
        add(r.personId, 1);
      }
    }

    bool plausible(String id) {
      final p = graph[id];
      if (p == null || p.status != PersonStatus.active) return false;
      if (p.birth != null && p.birth!.year > taken.year) return false;
      if (p.death != null && p.death!.year < taken.year - 1) return false;
      return true;
    }

    final ranked = scores.keys.where(plausible).toList()..sort((a, b) => scores[b]!.compareTo(scores[a]!));
    return ranked;
  }

  // ---- Albums --------------------------------------------------------------------------------

  Future<String> createAlbum(String name) async {
    final id = uuidV7();
    await db.transaction(() async {
      final hlc = changes.tick();
      await db
          .into(db.albums)
          .insert(
            AlbumsCompanion.insert(id: id, name: name.trim(), createdAt: DateTime.now(), updatedAt: hlc, updatedBy: changes.deviceId),
          );
      await changes.record('album', id, 'upsert', {'name': name.trim()}, hlc);
    });
    return id;
  }

  Future<void> renameAlbum(String id, String name) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      await (db.update(db.albums)..where((t) => t.id.equals(id))).write(
        AlbumsCompanion(name: Value(name.trim()), updatedAt: Value(hlc), updatedBy: Value(changes.deviceId)),
      );
      await changes.record('album', id, 'upsert', {'name': name.trim()}, hlc);
    });
  }

  Future<void> deleteAlbum(String id) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      await (db.delete(db.albumPhotos)..where((t) => t.albumId.equals(id))).go();
      await (db.delete(db.albums)..where((t) => t.id.equals(id))).go();
      await changes.record('album', id, 'delete', const {}, hlc);
    });
  }

  Future<void> addToAlbum(String albumId, List<String> photoIds) async {
    await db.transaction(() async {
      for (final pid in photoIds) {
        final hlc = changes.tick();
        await db
            .into(db.albumPhotos)
            .insertOnConflictUpdate(
              AlbumPhotosCompanion.insert(albumId: albumId, photoId: pid, updatedAt: hlc, updatedBy: changes.deviceId),
            );
        await changes.record('album_photo', '$albumId|$pid', 'upsert', const {}, hlc);
      }
    });
  }

  Future<void> removeFromAlbum(String albumId, String photoId) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      await (db.delete(db.albumPhotos)..where((t) => t.albumId.equals(albumId) & t.photoId.equals(photoId))).go();
      await changes.record('album_photo', '$albumId|$photoId', 'delete', const {}, hlc);
    });
  }

  Stream<List<AlbumSummary>> watchAlbums() {
    return db
        .tableUpdates(TableUpdateQuery.onAllTables([db.albums, db.albumPhotos, db.photos]))
        .asyncMap((_) => _albums())
        .startWith(_albums());
  }

  Future<List<AlbumSummary>> _albums() async {
    final albums = await (db.select(db.albums)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();
    final result = <AlbumSummary>[];
    for (final a in albums) {
      final q = db.select(db.photos).join([innerJoin(db.albumPhotos, db.albumPhotos.photoId.equalsExp(db.photos.id))])
        ..where(db.albumPhotos.albumId.equals(a.id))
        ..orderBy([OrderingTerm.desc(db.photos.takenAt)]);
      final photos = (await q.get()).map((r) => r.readTable(db.photos)).toList();
      result.add(AlbumSummary(a, photos.length, photos.isEmpty ? null : photos.first));
    }
    return result;
  }

  Stream<List<PhotoRow>> watchAlbumPhotos(String albumId) {
    final q = db.select(db.photos).join([innerJoin(db.albumPhotos, db.albumPhotos.photoId.equalsExp(db.photos.id))])
      ..where(db.albumPhotos.albumId.equals(albumId))
      ..orderBy([OrderingTerm.desc(db.photos.takenAt)]);
    return q.watch().map((rows) => rows.map((r) => r.readTable(db.photos)).toList());
  }

  Future<void> setTitle(String photoId, String title) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      await (db.update(db.photos)..where((t) => t.id.equals(photoId))).write(
        PhotosCompanion(title: Value(title.trim()), updatedAt: Value(hlc), updatedBy: Value(changes.deviceId)),
      );
      await changes.record('photo', photoId, 'upsert', {'title': title.trim()}, hlc);
    });
  }

  Future<void> deletePhoto(String photoId) async {
    final photo = await (db.select(db.photos)..where((t) => t.id.equals(photoId))).getSingleOrNull();
    if (photo == null) return;
    final faceIds = (await (db.select(db.faces)..where((t) => t.photoId.equals(photoId))).get()).map((f) => f.id).toSet();
    await db.transaction(() async {
      final hlc = changes.tick();
      final users = await (db.select(db.people)..where((t) => t.profileFaceId.isIn(faceIds))).get();
      for (final u in users) {
        await (db.update(db.people)..where((t) => t.id.equals(u.id))).write(
          PeopleCompanion(profileFaceId: const Value(null), updatedAt: Value(hlc), updatedBy: Value(changes.deviceId)),
        );
        await changes.record('person', u.id, 'upsert', {'profile_face_id': null}, hlc);
      }
      await (db.delete(db.faces)..where((t) => t.photoId.equals(photoId))).go();
      await (db.delete(db.albumPhotos)..where((t) => t.photoId.equals(photoId))).go();
      await (db.delete(db.photos)..where((t) => t.id.equals(photoId))).go();
      await changes.record('photo', photoId, 'delete', const {}, hlc);
    });
    await storage.deleteFiles(photo.fileName, photo.sha256);
  }
}

extension<T> on Stream<T> {
  Stream<T> startWith(Future<T> first) async* {
    yield await first;
    yield* this;
  }
}
