import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:family_core/family_core.dart';
import 'package:family_tree/data/change_recorder.dart';
import 'package:family_tree/data/database.dart';
import 'package:family_tree/data/family_repository.dart';
import 'package:family_tree/platform/photo_storage.dart';
import 'package:family_tree/sync/remote_store.dart';
import 'package:family_tree/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

class Device {
  Device._(this.db, this.repo, this.sync);
  final AppDatabase db;
  final FamilyRepository repo;
  final SyncEngine sync;

  static Future<Device> open(RemoteStore remote) async {
    final db = AppDatabase(NativeDatabase.memory());
    final changes = await ChangeRecorder.open(db);
    final dir = await Directory.systemTemp.createTemp('dev');
    for (final d in ['photos', 'thumbs', 'avatars']) {
      await Directory('${dir.path}/$d').create();
    }
    final sync = SyncEngine(db: db, changes: changes, remote: remote, storage: PhotoStorage(dir));
    return Device._(db, FamilyRepository(db, changes), sync);
  }

  Future<String> add(String name, Gender g, {bool me = false}) => repo.createPerson(
    Person(id: '', givenName: name, gender: g),
    asMe: me,
  );
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late MemoryRemoteStore remote;
  setUp(() => remote = MemoryRemoteStore());

  test('a second device receives the tree, and edits flow both ways', () async {
    final phone = await Device.open(remote);
    final tablet = await Device.open(remote);
    final me = await phone.add('Aadi', Gender.male, me: true);
    final dad = await phone.add('Ravi', Gender.male);
    await phone.repo.addParent(childId: me, parentId: dad);
    final r1 = await phone.sync.sync();
    expect(r1.pushed, greaterThan(0));
    expect(remote.files.keys, contains(SyncEngine.manifestName));

    await tablet.sync.sync();
    var g = await tablet.repo.loadGraph();
    expect(g[me]!.givenName, 'Aadi');
    expect(g.parentsOf(me), [dad]);

    final mum = await tablet.add('Lakshmi', Gender.female);
    await tablet.repo.addParent(childId: me, parentId: mum);
    await tablet.sync.sync();
    await phone.sync.sync();
    g = await phone.repo.loadGraph();
    expect(g.parentsOf(me).toSet(), {dad, mum});
  });

  test('concurrent edits to different fields both survive; the same field takes the newest', () async {
    final a = await Device.open(remote);
    final b = await Device.open(remote);
    final id = await a.add('Ravi', Gender.male);
    await a.sync.sync();
    await b.sync.sync();

    final pa = (await a.repo.person(id))!;
    await a.repo.updatePerson(pa.copyWith(phone: '111', nickname: 'Raviettan'));
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final pb = (await b.repo.person(id))!;
    await b.repo.updatePerson(pb.copyWith(notes: 'Retired teacher', nickname: 'Ravi chettan'));

    await a.sync.sync();
    await b.sync.sync();
    await a.sync.sync();
    final fa = (await a.repo.person(id))!, fb = (await b.repo.person(id))!;
    expect(fa.notes, 'Retired teacher');
    expect(fb.notes, 'Retired teacher');
    expect(fa.nickname, 'Ravi chettan', reason: 'b wrote later');
    expect(fb.nickname, fa.nickname);
  });

  test('a delete wins over earlier edits, and conflicting birth parents go to Needs review', () async {
    final a = await Device.open(remote);
    final b = await Device.open(remote);
    final child = await a.add('Diya', Gender.female);
    final dad = await a.add('Aadi', Gender.male);
    await a.repo.addParent(childId: child, parentId: dad);
    await a.sync.sync();
    await b.sync.sync();

    await a.add('Mum one', Gender.female).then((m) => a.repo.addParent(childId: child, parentId: m));
    await b.add('Mum two', Gender.female).then((m) => b.repo.addParent(childId: child, parentId: m));
    await a.sync.sync();
    final rb = await b.sync.sync();
    expect(rb.review, isNotEmpty);
    expect(rb.review.first, contains('birth parents'));

    await b.repo.removeParent(dad, child);
    await b.sync.sync();
    await a.sync.sync();
    expect((await a.repo.loadGraph()).parentsOf(child), isNot(contains(dad)));
  });

  test('a new phone restores from the snapshot and replays newer changes', () async {
    final old = await Device.open(remote);
    final me = await old.add('Aadi', Gender.male, me: true);
    final friend = await old.add('Nikhil', Gender.male);
    await old.repo.addFriend(me, friend);
    await old.sync.sync(forceSnapshot: true);
    final later = await old.add('Diya', Gender.female);
    await old.repo.addParent(childId: later, parentId: me);
    await old.sync.sync();

    final fresh = await Device.open(remote);
    final manifest = await fresh.sync.readManifest();
    expect(manifest!.people, 2);
    await fresh.sync.restore();
    final g = await fresh.repo.loadGraph();
    expect(g.length, 3);
    expect(await fresh.repo.meId(), me);
    expect(g.childrenOf(me), [later]);
    expect(await fresh.repo.watchFriends().first, hasLength(1));
  });

  test('the app and the background backup never sync at the same time', () async {
    final phone = await Device.open(remote);
    await phone.add('Aadi', Gender.male, me: true);
    final background = SyncEngine(db: phone.db, changes: await ChangeRecorder.open(phone.db), remote: remote, storage: phone.sync.storage);
    final results = await Future.wait([phone.sync.syncIfFree(), background.syncIfFree()]);
    expect(results.whereType<SyncReport>(), hasLength(1));
    expect(await phone.sync.syncIfFree(), isNotNull, reason: 'the lock is released afterwards');
  });

  test('a clock moved by the background backup reaches the app before its next edit', () async {
    final phone = await Device.open(remote);
    final app = await ChangeRecorder.open(phone.db);
    final background = await ChangeRecorder.open(phone.db);
    // Another device whose clock runs an hour ahead.
    final ahead = Hlc(DateTime.now().millisecondsSinceEpoch + 3600 * 1000, 0, 'other').toString();
    await background.observe(ahead);
    await app.catchUp();
    expect(Hlc.parse(app.tick()).compareTo(Hlc.parse(ahead)), greaterThan(0));
  });
}
