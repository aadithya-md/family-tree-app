import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';

import 'package:drift/native.dart';
import 'package:family_core/family_core.dart';
import 'package:family_tree/data/change_recorder.dart';
import 'package:family_tree/data/database.dart';
import 'package:family_tree/data/family_repository.dart';
import 'package:family_tree/data/tree_file.dart';
import 'package:family_tree/platform/photo_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late FamilyRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = FamilyRepository(db, await ChangeRecorder.open(db));
  });
  tearDown(() => db.close());

  Future<String> add(String name, Gender g, {bool me = false, int? born}) => repo.createPerson(
    Person(
      id: '',
      givenName: name,
      gender: g,
      birth: born == null ? null : FuzzyDate(year: born),
    ),
    asMe: me,
  );

  test('onboarding sets me, and every write lands in the change log', () async {
    final me = await add('Aadi', Gender.male, me: true);
    expect(await repo.meId(), me);
    final dad = await add('Ravi', Gender.male);
    await repo.addParent(childId: me, parentId: dad);
    final log = await db.select(db.changeLog).get();
    expect(log.map((c) => c.entity), containsAll(['person', 'parent_child']));
    expect(log.every((c) => c.hlc.isNotEmpty && c.deviceId.isNotEmpty), isTrue);
    final hlcs = log.map((c) => c.hlc).toList();
    expect([...hlcs]..sort(), hlcs, reason: 'clock values increase with each write');
  });

  test('rejects a third birth parent with a reason', () async {
    final me = await add('Aadi', Gender.male, me: true);
    await repo.addParent(childId: me, parentId: await add('Ravi', Gender.male));
    await repo.addParent(childId: me, parentId: await add('Lakshmi', Gender.female));
    final extra = await add('Someone', Gender.female);
    expect(() => repo.addParent(childId: me, parentId: extra), throwsA(isA<RelationValidationException>()));
    await repo.addParent(childId: me, parentId: extra, type: ParentType.step);
    final g = await repo.loadGraph();
    expect(g.parentsOf(me).length, 3);
  });

  test('a sibling link dissolves into shared parents once a parent is added', () async {
    final me = await add('Aadi', Gender.male, me: true);
    final bro = await add('Arjun', Gender.male);
    await repo.addSibling(me, bro);
    expect((await repo.loadGraph()).siblingLinks(me), hasLength(1));
    final dad = await add('Ravi', Gender.male);
    await repo.addParent(childId: me, parentId: dad);
    final g = await repo.loadGraph();
    expect(g.siblingLinks(me), isEmpty);
    expect(g.parentsOf(bro), [dad]);
    expect(g.siblingsOf(me).keys, [bro]);
  });

  test('adding a sibling to someone with parents links them to those parents', () async {
    final me = await add('Aadi', Gender.male, me: true);
    final dad = await add('Ravi', Gender.male);
    final mum = await add('Lakshmi', Gender.female);
    await repo.addParent(childId: me, parentId: dad);
    await repo.addParent(childId: me, parentId: mum);
    final sis = await add('Asha', Gender.female);
    await repo.addSibling(me, sis);
    final g = await repo.loadGraph();
    expect(g.parentsOf(sis).toSet(), {dad, mum});
    expect(g.siblingsOf(me)[sis], SiblingType.full);
  });

  test('delete keeps edges for an exact restore; purge after 30 days removes them', () async {
    final me = await add('Aadi', Gender.male, me: true);
    final dad = await add('Ravi', Gender.male);
    await repo.addParent(childId: me, parentId: dad);
    await repo.delete(dad);
    expect((await repo.loadGraph()).parentsOf(me), isEmpty);
    await repo.restore(dad);
    expect((await repo.loadGraph()).parentsOf(me), [dad]);

    await repo.delete(dad);
    expect(await repo.purgeExpired(), 0);
    expect(await repo.purgeExpired(now: DateTime.now().add(const Duration(days: 31))), 1);
    expect(await repo.person(dad), isNull);
    expect(await db.select(db.parentChildren).get(), isEmpty);
  });

  test('hidden people stay in the graph so relations through them still resolve', () async {
    final me = await add('Aadi', Gender.male, me: true);
    final dad = await add('Ravi', Gender.male);
    final gran = await add('Saraswathi', Gender.female);
    await repo.addParent(childId: me, parentId: dad);
    await repo.addParent(childId: dad, parentId: gran);
    await repo.hide(dad);
    final g = await repo.loadGraph();
    expect(g.visiblePeople.map((p) => p.id), isNot(contains(dad)));
    final r = KinshipEngine(g).relation(me, gran)!;
    expect(const EnglishNamer().name(r), 'grandmother');
  });

  test('tree file round trip replaces the tree and keeps me', () async {
    final dir = await Directory.systemTemp.createTemp('ft');
    final storage = PhotoStorage(dir);
    for (final d in ['photos', 'thumbs', 'avatars']) {
      await Directory('${dir.path}/$d').create();
    }
    final me = await add('Aadi', Gender.male, me: true, born: 1990);
    final dad = await add('Ravi', Gender.male, born: 1962);
    await repo.addParent(childId: me, parentId: dad);
    final wife = await add('Meera', Gender.female);
    await repo.addPartnership(me, wife, start: const FuzzyDate(year: 2018));

    final service = TreeFileService(db, storage);
    final file = await service.export(dir, const TreeFileOptions(fullBackup: true, includePhotos: false));
    final summary = await service.inspect(file);
    expect(summary.people, 3);

    await add('Stranger', Gender.other);
    await service.importReplacing(file);
    final g = await repo.loadGraph();
    expect(g.length, 3);
    expect(await repo.meId(), me);
    expect(g.parentsOf(me), [dad]);
    expect(g.partnerships(me).single.start?.year, 2018);
    expect(g[dad]!.birth?.year, 1962);
    await dir.delete(recursive: true);
  });

  test('sharing with living details hidden drops birth dates of living people', () async {
    final dir = await Directory.systemTemp.createTemp('ft');
    final storage = PhotoStorage(dir);
    await add('Aadi', Gender.male, me: true, born: 1990);
    final service = TreeFileService(db, storage);
    final file = await service.export(dir, const TreeFileOptions(hideLivingDetails: true, includePhotos: false));
    final zip = ZipDecoder().decodeBytes(await file.readAsBytes());
    final tree = utf8.decode(zip.findFile('tree.json')!.content as List<int>);
    expect(tree, contains('Aadi'));
    expect(tree.contains('1990'), isFalse);
    await dir.delete(recursive: true);
  });

  test('friends are linked outside the family and survive a backup file', () async {
    final dir = await Directory.systemTemp.createTemp('ft');
    final storage = PhotoStorage(dir);
    final me = await add('Aadi', Gender.male, me: true);
    final friend = await add('Nikhil', Gender.male);
    await repo.addFriend(me, friend, sinceYear: 2008);
    expect(() => repo.addFriend(friend, me), throwsA(isA<RelationValidationException>()));
    final g = await repo.loadGraph();
    expect(KinshipEngine(g).relationsFrom(me).containsKey(friend), isFalse, reason: 'friends are not relatives');
    expect(TreeLayoutEngine(g).layout(me).node(friend), isNull, reason: 'friends stay out of the tree');

    final service = TreeFileService(db, storage);
    final file = await service.export(dir, const TreeFileOptions(fullBackup: true, includePhotos: false));
    await service.importReplacing(file);
    final friends = await repo.watchFriends().first;
    expect(friends.single.involves(me) && friends.single.involves(friend), isTrue);
    expect(friends.single.sinceYear, 2008);

    await repo.delete(friend);
    await repo.purgeExpired(now: DateTime.now().add(const Duration(days: 31)));
    expect(await repo.watchFriends().first, isEmpty);
    await dir.delete(recursive: true);
  });
}
