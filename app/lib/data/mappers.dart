import 'package:drift/drift.dart';
import 'package:family_core/family_core.dart';

import 'database.dart';

FuzzyDate? _date(int? y, int? m, int? d, String? q, int? y2) {
  if (y == null) return null;
  return FuzzyDate(
    year: y,
    month: m,
    day: d,
    qualifier: q == null ? DateQualifier.exact : DateQualifier.values.byName(q),
    year2: y2,
  );
}

extension PersonRowX on PersonRow {
  Person toPerson() => Person(
        id: id,
        givenName: givenName,
        familyName: familyName,
        nickname: nickname,
        gender: Gender.values.byName(gender),
        birth: _date(birthYear, birthMonth, birthDay, birthQualifier, birthYear2),
        death: _date(deathYear, deathMonth, deathDay, deathQualifier, deathYear2),
        birthPlace: birthPlace,
        deathPlace: deathPlace,
        living: Living.values.byName(living),
        birthOrder: birthOrder,
        phone: phone,
        notes: notes,
        profileFaceId: profileFaceId,
        status: PersonStatus.values.byName(status),
        deletedAt: deletedAt,
      );
}

PeopleCompanion personCompanion(Person p, {required String hlc, required String device, DateTime? createdAt}) =>
    PeopleCompanion(
      id: Value(p.id),
      givenName: Value(p.givenName),
      familyName: Value(p.familyName),
      nickname: Value(p.nickname),
      gender: Value(p.gender.name),
      birthYear: Value(p.birth?.year),
      birthMonth: Value(p.birth?.month),
      birthDay: Value(p.birth?.day),
      birthQualifier: Value(p.birth?.qualifier.name),
      birthYear2: Value(p.birth?.year2),
      birthSort: Value(p.birth?.sortKey),
      deathYear: Value(p.death?.year),
      deathMonth: Value(p.death?.month),
      deathDay: Value(p.death?.day),
      deathQualifier: Value(p.death?.qualifier.name),
      deathYear2: Value(p.death?.year2),
      deathSort: Value(p.death?.sortKey),
      birthPlace: Value(p.birthPlace),
      deathPlace: Value(p.deathPlace),
      living: Value(p.living.name),
      birthOrder: Value(p.birthOrder),
      phone: Value(p.phone),
      notes: Value(p.notes),
      profileFaceId: Value(p.profileFaceId),
      status: Value(p.status.name),
      deletedAt: Value(p.deletedAt),
      createdAt: createdAt == null ? const Value.absent() : Value(createdAt),
      updatedAt: Value(hlc),
      updatedBy: Value(device),
    );

Map<String, Object?> personFields(Person p) => {
      'given_name': p.givenName,
      'family_name': p.familyName,
      'nickname': p.nickname,
      'gender': p.gender.name,
      'birth': p.birth?.toJson(),
      'death': p.death?.toJson(),
      'birth_place': p.birthPlace,
      'death_place': p.deathPlace,
      'living': p.living.name,
      'birth_order': p.birthOrder,
      'phone': p.phone,
      'notes': p.notes,
      'profile_face_id': p.profileFaceId,
      'status': p.status.name,
      'deleted_at': p.deletedAt?.toIso8601String(),
    };

extension ParentChildRowX on ParentChildRow {
  ParentChild toEdge() => ParentChild(parentId: parentId, childId: childId, type: ParentType.values.byName(type));
}

extension PartnershipRowX on PartnershipRow {
  Partnership toPartnership() => Partnership(
        id: id,
        personA: personA,
        personB: personB,
        status: PartnershipStatus.values.byName(status),
        start: startYear == null ? null : FuzzyDate(year: startYear!, month: startMonth, day: startDay),
        end: endYear == null ? null : FuzzyDate(year: endYear!),
        sortOrder: sortOrder,
      );
}

extension SiblingRowX on SiblingRow {
  SiblingLink toLink() => SiblingLink(personA: personA, personB: personB, type: SiblingType.values.byName(type));
}
