import 'package:drift/drift.dart';
import 'package:family_core/family_core.dart';

import 'change_recorder.dart';
import 'database.dart';
import 'mappers.dart';

class FriendLink {
  const FriendLink({required this.id, required this.personA, required this.personB, this.sinceYear});
  final String id;
  final String personA;
  final String personB;
  final int? sinceYear;

  String other(String personId) => personId == personA ? personB : personA;
  bool involves(String personId) => personA == personId || personB == personId;
}

class RelationValidationException implements Exception {
  RelationValidationException(this.error);
  final ValidationError error;

  @override
  String toString() => error.message;
}

/// The only place features read and write people and relationships. Owns transactions,
/// validation and the change log.
class FamilyRepository {
  FamilyRepository(this.db, this.changes);

  final AppDatabase db;
  final ChangeRecorder changes;

  static const restoreWindow = Duration(days: 30);

  // ---- Reads ---------------------------------------------------------------------------------

  Future<FamilyGraph> loadGraph() async {
    final people = await db.select(db.people).get();
    final pc = await db.select(db.parentChildren).get();
    final ps = await db.select(db.partnerships).get();
    final sl = await db.select(db.siblingLinks).get();
    return FamilyGraph(
      people: people.map((r) => r.toPerson()),
      parentChild: pc.map((r) => r.toEdge()),
      partnerships: ps.map((r) => r.toPartnership()),
      siblings: sl.map((r) => r.toLink()),
    );
  }

  Stream<FamilyGraph> watchGraph() async* {
    yield await loadGraph();
    await for (final _ in db.tableUpdates(TableUpdateQuery.onAllTables([db.people, db.parentChildren, db.partnerships, db.siblingLinks]))) {
      yield await loadGraph();
    }
  }

  Stream<List<Person>> watchDeleted() =>
      (db.select(db.people)
            ..where((t) => t.status.equals(PersonStatus.deleted.name))
            ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
          .watch()
          .map((rows) => rows.map((r) => r.toPerson()).toList());

  Stream<String?> watchMeId() =>
      (db.select(db.appMeta)..where((t) => t.key.equals('me_person_id'))).watchSingleOrNull().map((r) => r?.value);

  Future<String?> meId() async => (await (db.select(db.appMeta)..where((t) => t.key.equals('me_person_id'))).getSingleOrNull())?.value;

  Stream<Map<String, String>> watchOverrides(String language) => (db.select(
    db.relationOverrides,
  )..where((t) => t.language.equals(language))).watch().map((rows) => {for (final r in rows) r.personId: r.label});

  // ---- People --------------------------------------------------------------------------------

  Future<String> createPerson(Person draft, {bool asMe = false}) async {
    final id = draft.id.isEmpty ? uuidV7() : draft.id;
    final person = Person(
      id: id,
      givenName: draft.givenName.trim(),
      nameInitials: draft.nameInitials.trim(),
      middleName: draft.middleName.trim(),
      familyName: draft.familyName.trim(),
      nickname: draft.nickname.trim(),
      gender: draft.gender,
      birth: draft.birth,
      death: draft.death,
      birthPlace: draft.birthPlace,
      deathPlace: draft.deathPlace,
      living: draft.living,
      birthOrder: draft.birthOrder,
      phone: draft.phone,
      notes: draft.notes,
    );
    await db.transaction(() async {
      final hlc = changes.tick();
      await db.into(db.people).insert(personCompanion(person, hlc: hlc, device: changes.deviceId, createdAt: DateTime.now()));
      await changes.record('person', id, 'upsert', personFields(person), hlc);
      if (asMe) {
        await db.into(db.appMeta).insertOnConflictUpdate(AppMetaCompanion.insert(key: 'me_person_id', value: id));
      }
    });
    return id;
  }

  Future<void> setMe(String id) => db.into(db.appMeta).insertOnConflictUpdate(AppMetaCompanion.insert(key: 'me_person_id', value: id));

  Future<void> updatePerson(Person p) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      await (db.update(db.people)..where((t) => t.id.equals(p.id))).write(personCompanion(p, hlc: hlc, device: changes.deviceId));
      await changes.record('person', p.id, 'upsert', personFields(p), hlc);
    });
  }

  Future<Person?> person(String id) async => (await (db.select(db.people)..where((t) => t.id.equals(id))).getSingleOrNull())?.toPerson();

  Future<void> setStatus(String id, PersonStatus status) async {
    final p = await person(id);
    if (p == null) return;
    await updatePerson(p.copyWith(status: status, deletedAt: () => status == PersonStatus.deleted ? DateTime.now() : null));
  }

  Future<void> hide(String id) => setStatus(id, PersonStatus.hidden);
  Future<void> delete(String id) => setStatus(id, PersonStatus.deleted);
  Future<void> restore(String id) => setStatus(id, PersonStatus.active);

  /// Removes people deleted more than 30 days ago, with their edges and face tags.
  Future<int> purgeExpired({DateTime? now}) async {
    final cutoff = (now ?? DateTime.now()).subtract(restoreWindow);
    final expired = await (db.select(
      db.people,
    )..where((t) => t.status.equals(PersonStatus.deleted.name) & t.deletedAt.isSmallerThanValue(cutoff))).get();
    for (final p in expired) {
      await purge(p.id);
    }
    return expired.length;
  }

  Future<void> purge(String id) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      await (db.delete(db.parentChildren)..where((t) => t.parentId.equals(id) | t.childId.equals(id))).go();
      await (db.delete(db.partnerships)..where((t) => t.personA.equals(id) | t.personB.equals(id))).go();
      await (db.delete(db.siblingLinks)..where((t) => t.personA.equals(id) | t.personB.equals(id))).go();
      await (db.delete(db.friendships)..where((t) => t.personA.equals(id) | t.personB.equals(id))).go();
      await (db.delete(db.relationOverrides)..where((t) => t.personId.equals(id))).go();
      await (db.update(db.faces)..where((t) => t.personId.equals(id))).write(
        FacesCompanion(
          personId: const Value(null),
          state: const Value('detected'),
          updatedAt: Value(hlc),
          updatedBy: Value(changes.deviceId),
        ),
      );
      await (db.delete(db.people)..where((t) => t.id.equals(id))).go();
      await changes.record('person', id, 'delete', const {}, hlc);
    });
  }

  // ---- Relationships -------------------------------------------------------------------------

  Future<void> addParent({required String childId, required String parentId, ParentType type = ParentType.biological}) async {
    final graph = await loadGraph();
    final err = GraphValidator(graph).checkParentChild(parentId, childId, type);
    if (err != null) throw RelationValidationException(err);
    await db.transaction(() async {
      await _insertParent(parentId, childId, type);
      // A sibling link stands in for shared parents; once a real parent arrives, it dissolves.
      for (final link in graph.siblingLinks(childId)) {
        final sib = link.other(childId);
        if (link.type != SiblingType.step &&
            GraphValidator(graph).checkParentChild(parentId, sib, type) == null &&
            !graph.parentsOf(sib).contains(parentId)) {
          await _insertParent(parentId, sib, type);
        }
        await _deleteSibling(link.personA, link.personB);
      }
    });
  }

  Future<void> _insertParent(String parentId, String childId, ParentType type) async {
    final hlc = changes.tick();
    await db
        .into(db.parentChildren)
        .insertOnConflictUpdate(
          ParentChildrenCompanion.insert(
            parentId: parentId,
            childId: childId,
            type: Value(type.name),
            updatedAt: hlc,
            updatedBy: changes.deviceId,
          ),
        );
    await changes.record('parent_child', '$parentId|$childId', 'upsert', {'type': type.name}, hlc);
  }

  Future<void> setParentType(String parentId, String childId, ParentType type) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      await (db.update(db.parentChildren)..where((t) => t.parentId.equals(parentId) & t.childId.equals(childId))).write(
        ParentChildrenCompanion(type: Value(type.name), updatedAt: Value(hlc), updatedBy: Value(changes.deviceId)),
      );
      await changes.record('parent_child', '$parentId|$childId', 'upsert', {'type': type.name}, hlc);
    });
  }

  Future<void> removeParent(String parentId, String childId) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      await (db.delete(db.parentChildren)..where((t) => t.parentId.equals(parentId) & t.childId.equals(childId))).go();
      await changes.record('parent_child', '$parentId|$childId', 'delete', const {}, hlc);
    });
  }

  Future<String> addPartnership(String a, String b, {PartnershipStatus status = PartnershipStatus.married, FuzzyDate? start}) async {
    final graph = await loadGraph();
    final err = GraphValidator(graph).checkPartnership(a, b);
    if (err != null) throw RelationValidationException(err);
    final id = uuidV7();
    final order = graph.partnerships(a).length;
    await db.transaction(() async {
      final hlc = changes.tick();
      await db
          .into(db.partnerships)
          .insert(
            PartnershipsCompanion.insert(
              id: id,
              personA: a,
              personB: b,
              status: Value(status.name),
              startYear: Value(start?.year),
              startMonth: Value(start?.month),
              startDay: Value(start?.day),
              sortOrder: Value(order),
              updatedAt: hlc,
              updatedBy: changes.deviceId,
            ),
          );
      await changes.record('partnership', id, 'upsert', {
        'person_a': a,
        'person_b': b,
        'status': status.name,
        'start': start?.toJson(),
        'sort_order': order,
      }, hlc);
    });
    return id;
  }

  Future<void> setPartnershipStatus(String id, PartnershipStatus status) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      await (db.update(db.partnerships)..where((t) => t.id.equals(id))).write(
        PartnershipsCompanion(status: Value(status.name), updatedAt: Value(hlc), updatedBy: Value(changes.deviceId)),
      );
      await changes.record('partnership', id, 'upsert', {'status': status.name}, hlc);
    });
  }

  Future<void> removePartnership(String id) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      await (db.delete(db.partnerships)..where((t) => t.id.equals(id))).go();
      await changes.record('partnership', id, 'delete', const {}, hlc);
    });
  }

  /// Links siblings through their parents when one of them has parents in the tree; otherwise
  /// stores a sibling link until real parents are added.
  Future<void> addSibling(String a, String b, {SiblingType type = SiblingType.full}) async {
    final graph = await loadGraph();
    final err = GraphValidator(graph).checkSibling(a, b);
    if (err != null) throw RelationValidationException(err);
    final aParents = graph.parentEdges(a).where((e) => e.type == ParentType.biological).toList();
    final bParents = graph.parentEdges(b).where((e) => e.type == ParentType.biological).toList();
    await db.transaction(() async {
      if (type == SiblingType.full && aParents.isNotEmpty && bParents.isEmpty) {
        for (final e in aParents) {
          await _insertParent(e.parentId, b, ParentType.biological);
        }
      } else if (type == SiblingType.full && bParents.isNotEmpty && aParents.isEmpty) {
        for (final e in bParents) {
          await _insertParent(e.parentId, a, ParentType.biological);
        }
      } else if (type == SiblingType.half && aParents.isNotEmpty && bParents.isEmpty) {
        await _insertParent(aParents.first.parentId, b, ParentType.biological);
      } else {
        final hlc = changes.tick();
        await db
            .into(db.siblingLinks)
            .insertOnConflictUpdate(
              SiblingLinksCompanion.insert(personA: a, personB: b, type: Value(type.name), updatedAt: hlc, updatedBy: changes.deviceId),
            );
        await changes.record('sibling', '$a|$b', 'upsert', {'type': type.name}, hlc);
      }
    });
  }

  Future<void> removeSibling(String a, String b) => db.transaction(() => _deleteSibling(a, b));

  Future<void> _deleteSibling(String a, String b) async {
    final hlc = changes.tick();
    await (db.delete(
      db.siblingLinks,
    )..where((t) => (t.personA.equals(a) & t.personB.equals(b)) | (t.personA.equals(b) & t.personB.equals(a)))).go();
    await changes.record('sibling', '$a|$b', 'delete', const {}, hlc);
  }

  // ---- Friends -------------------------------------------------------------------------------

  Stream<List<FriendLink>> watchFriends() => db
      .select(db.friendships)
      .watch()
      .map((rows) => [for (final r in rows) FriendLink(id: r.id, personA: r.personA, personB: r.personB, sinceYear: r.sinceYear)]);

  Future<String> addFriend(String a, String b, {int? sinceYear}) async {
    if (a == b) throw RelationValidationException(const ValidationError('A person can’t be their own friend.'));
    final existing = await (db.select(
      db.friendships,
    )..where((t) => (t.personA.equals(a) & t.personB.equals(b)) | (t.personA.equals(b) & t.personB.equals(a)))).get();
    if (existing.isNotEmpty) throw RelationValidationException(const ValidationError('They are already friends.'));
    final id = uuidV7();
    await db.transaction(() async {
      final hlc = changes.tick();
      await db
          .into(db.friendships)
          .insert(
            FriendshipsCompanion.insert(
              id: id,
              personA: a,
              personB: b,
              sinceYear: Value(sinceYear),
              updatedAt: hlc,
              updatedBy: changes.deviceId,
            ),
          );
      await changes.record('friendship', id, 'upsert', {'person_a': a, 'person_b': b, 'since_year': sinceYear}, hlc);
    });
    return id;
  }

  Future<void> removeFriend(String id) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      await (db.delete(db.friendships)..where((t) => t.id.equals(id))).go();
      await changes.record('friendship', id, 'delete', const {}, hlc);
    });
  }

  /// Saves a manual elder-to-younger order for siblings whose dates cannot decide it.
  Future<void> setBirthOrder(List<String> idsEldestFirst) async {
    for (var i = 0; i < idsEldestFirst.length; i++) {
      final p = await person(idsEldestFirst[i]);
      if (p != null && p.birthOrder != i + 1) await updatePerson(p.copyWith(birthOrder: () => i + 1));
    }
  }

  Future<void> setOverride(String personId, String language, String? label) async {
    await db.transaction(() async {
      final hlc = changes.tick();
      if (label == null || label.trim().isEmpty) {
        await (db.delete(db.relationOverrides)..where((t) => t.personId.equals(personId) & t.language.equals(language))).go();
        await changes.record('relation_override', '$personId|$language', 'delete', const {}, hlc);
      } else {
        await db
            .into(db.relationOverrides)
            .insertOnConflictUpdate(
              RelationOverridesCompanion.insert(
                personId: personId,
                language: language,
                label: label.trim(),
                updatedAt: hlc,
                updatedBy: changes.deviceId,
              ),
            );
        await changes.record('relation_override', '$personId|$language', 'upsert', {'label': label.trim()}, hlc);
      }
    });
  }

  /// Debug builds only: replaces the tree with a fixture family, for dogfooding and performance checks.
  Future<void> replaceWithSample(
    Iterable<Person> people,
    Iterable<ParentChild> parentChild,
    Iterable<Partnership> partnerships, {
    required String meFixtureId,
  }) async {
    final ids = {for (final p in people) p.id: uuidV7()};
    await db.transaction(() async {
      for (final t in <TableInfo>[
        db.faces,
        db.relationOverrides,
        db.friendships,
        db.siblingLinks,
        db.partnerships,
        db.parentChildren,
        db.people,
      ]) {
        await db.delete(t).go();
      }
      final hlc = changes.tick();
      final now = DateTime.now();
      await db.batch((b) {
        for (final p in people) {
          final person = Person(
            id: ids[p.id]!,
            givenName: p.givenName,
            familyName: p.familyName,
            gender: p.gender,
            birth: p.birth,
            death: p.death,
            living: p.living,
            birthOrder: p.birthOrder,
          );
          b.insert(db.people, personCompanion(person, hlc: hlc, device: changes.deviceId, createdAt: now));
        }
        for (final e in parentChild) {
          b.insert(
            db.parentChildren,
            ParentChildrenCompanion.insert(
              parentId: ids[e.parentId]!,
              childId: ids[e.childId]!,
              type: Value(e.type.name),
              updatedAt: hlc,
              updatedBy: changes.deviceId,
            ),
          );
        }
        for (final p in partnerships) {
          b.insert(
            db.partnerships,
            PartnershipsCompanion.insert(
              id: uuidV7(),
              personA: ids[p.personA]!,
              personB: ids[p.personB]!,
              status: Value(p.status.name),
              sortOrder: Value(p.sortOrder),
              updatedAt: hlc,
              updatedBy: changes.deviceId,
            ),
          );
        }
      });
      await db.into(db.appMeta).insertOnConflictUpdate(AppMetaCompanion.insert(key: 'me_person_id', value: ids[meFixtureId]!));
    });
  }
}
