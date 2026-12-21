import 'dart:io';
import 'dart:ui' show Rect;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:family_core/family_core.dart';
import 'package:family_tree/data/change_recorder.dart';
import 'package:family_tree/data/database.dart';
import 'package:family_tree/data/face_overlap.dart';
import 'package:family_tree/data/family_repository.dart';
import 'package:family_tree/data/photo_repository.dart';
import 'package:family_tree/platform/face_detector.dart';
import 'package:family_tree/platform/photo_storage.dart';
import 'package:flutter_test/flutter_test.dart';

// One portrait detected three times, as reported from a phone.
const whole = Rect.fromLTWH(0.256, 0.134, 0.409, 0.419);
const left = Rect.fromLTWH(0.252, 0.221, 0.31, 0.231);
const right = Rect.fromLTWH(0.397, 0.178, 0.317, 0.252);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late FamilyRepository family;
  late PhotoRepository photos;
  late String ravi, mohan;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final changes = await ChangeRecorder.open(db);
    family = FamilyRepository(db, changes);
    photos = PhotoRepository(db, changes, PhotoStorage(Directory.systemTemp), const NoFaceDetector(), family);
    // A profile face is already set, so tagging doesn't need to crop an image here.
    ravi = await family.createPerson(const Person(id: '', givenName: 'Ravi'));
    mohan = await family.createPerson(const Person(id: '', givenName: 'Mohan'));
    for (final id in [ravi, mohan]) {
      await family.updatePerson((await family.person(id))!.copyWith(profileFaceId: () => 'elsewhere-$id'));
    }
    await db
        .into(db.photos)
        .insert(PhotosCompanion.insert(id: 'p', sha256: 's', fileName: 's.jpg', importedAt: DateTime(2026), updatedAt: '', updatedBy: ''));
  });
  tearDown(() => db.close());

  Future<void> face(String id, Rect b, {String? person}) => db
      .into(db.faces)
      .insert(
        FacesCompanion.insert(
          id: id,
          photoId: 'p',
          boxX: b.left,
          boxY: b.top,
          boxW: b.width,
          boxH: b.height,
          personId: Value(person),
          state: Value(person == null ? 'detected' : 'tagged'),
          updatedAt: '',
          updatedBy: '',
        ),
      );
  Future<Map<String, String?>> faces() async => {for (final f in await db.select(db.faces).get()) f.id: f.personId};

  test('repeat detections collapse to the whole face; neighbours stay', () {
    expect(distinctFaces([left, right, whole]), [whole]);
    const a = Rect.fromLTWH(0.1, 0.1, 0.2, 0.2), b = Rect.fromLTWH(0.25, 0.12, 0.2, 0.2);
    expect(distinctFaces([a, b]), hasLength(2));
  });

  test('existing duplicates are cleaned up and the removal is synced', () async {
    await face('whole', whole, person: ravi);
    await face('left', left, person: ravi);
    await face('right', right);
    expect(await photos.removeDuplicateFaces(), 2);
    expect(await faces(), {'whole': ravi});
    final log = await db.select(db.changeLog).get();
    expect(log.where((c) => c.entity == 'face' && c.op == 'delete').map((c) => c.rowKey).toSet(), {'left', 'right'});
    expect(await photos.removeDuplicateFaces(), 0);
  });

  test('a tagged box is kept over a larger untagged one, and different names are never dropped', () async {
    await face('whole', whole);
    await face('left', left, person: ravi);
    await photos.removeDuplicateFaces();
    expect(await faces(), {'left': ravi});
    await face('other', whole, person: mohan);
    await photos.removeDuplicateFaces();
    expect(await faces(), {'left': ravi, 'other': mohan});
  });

  test('tagging someone again in a photo moves the tag', () async {
    await face('one', const Rect.fromLTWH(0.1, 0.1, 0.2, 0.2), person: ravi);
    await face('two', const Rect.fromLTWH(0.6, 0.1, 0.2, 0.2));
    await photos.tagFace('two', ravi);
    expect(await faces(), {'one': null, 'two': ravi});
    expect(await photos.addManualTag('p', ravi), 'two');
    expect(await faces(), hasLength(2));
  });
}
