import 'fuzzy_date.dart';

enum Gender { male, female, other, unknown }

enum Living { yes, no, unknown }

enum PersonStatus { active, hidden, deleted }

enum ParentType { biological, adopted, step, foster, guardian }

enum PartnershipStatus { married, separated, divorced, widowed }

enum SiblingType { full, half, step }

class Person {
  const Person({
    required this.id,
    required this.givenName,
    this.nameInitials = '',
    this.middleName = '',
    this.familyName = '',
    this.nickname = '',
    this.gender = Gender.unknown,
    this.birth,
    this.death,
    this.birthPlace = '',
    this.deathPlace = '',
    this.living = Living.unknown,
    this.birthOrder,
    this.phone = '',
    this.notes = '',
    this.profileFaceId,
    this.status = PersonStatus.active,
    this.deletedAt,
  });

  final String id;
  final String givenName;

  /// Initials written before the given name, as in Kerala names such as “K Thomas”.
  final String nameInitials;
  final String middleName;
  final String familyName;
  final String nickname;
  final Gender gender;
  final FuzzyDate? birth;
  final FuzzyDate? death;
  final String birthPlace;
  final String deathPlace;
  final Living living;
  final int? birthOrder;
  final String phone;
  final String notes;
  final String? profileFaceId;
  final PersonStatus status;
  final DateTime? deletedAt;

  String get fullName => [nameInitials, givenName, middleName, familyName].where((s) => s.isNotEmpty).join(' ');

  /// For lists: the name the tree shows is there too when it differs, so search results are recognisable.
  String get listName => nickname.isEmpty || fullName.toLowerCase().contains(nickname.toLowerCase()) ? fullName : '$nickname · $fullName';

  String get displayName => nickname.isNotEmpty ? nickname : givenName;

  String get initials {
    // Skips punctuation, so a family name typed as “(Paul)” doesn't show a bracket.
    final letters = [givenName, familyName].map((s) => RegExp(r'\p{L}', unicode: true).stringMatch(s)).nonNulls;
    return letters.isEmpty ? '?' : letters.join().toUpperCase();
  }

  bool get isDeceased => living == Living.no || death != null;

  /// Treats unknown as living when in doubt: no death date and born within 100 years, or no birth date.
  bool isProbablyLiving(DateTime now) {
    if (living == Living.yes) return true;
    if (living == Living.no || death != null) return false;
    if (birth == null) return true;
    return now.year - birth!.year < 100;
  }

  String? get lifeSpan {
    if (!isDeceased) return null;
    final b = birth?.year;
    final d = death?.year;
    if (b == null && d == null) return null;
    return '${b ?? '?'}–${d ?? '?'}';
  }

  Person copyWith({
    String? givenName,
    String? nameInitials,
    String? middleName,
    String? familyName,
    String? nickname,
    Gender? gender,
    FuzzyDate? Function()? birth,
    FuzzyDate? Function()? death,
    String? birthPlace,
    String? deathPlace,
    Living? living,
    int? Function()? birthOrder,
    String? phone,
    String? notes,
    String? Function()? profileFaceId,
    PersonStatus? status,
    DateTime? Function()? deletedAt,
  }) => Person(
    id: id,
    givenName: givenName ?? this.givenName,
    nameInitials: nameInitials ?? this.nameInitials,
    middleName: middleName ?? this.middleName,
    familyName: familyName ?? this.familyName,
    nickname: nickname ?? this.nickname,
    gender: gender ?? this.gender,
    birth: birth != null ? birth() : this.birth,
    death: death != null ? death() : this.death,
    birthPlace: birthPlace ?? this.birthPlace,
    deathPlace: deathPlace ?? this.deathPlace,
    living: living ?? this.living,
    birthOrder: birthOrder != null ? birthOrder() : this.birthOrder,
    phone: phone ?? this.phone,
    notes: notes ?? this.notes,
    profileFaceId: profileFaceId != null ? profileFaceId() : this.profileFaceId,
    status: status ?? this.status,
    deletedAt: deletedAt != null ? deletedAt() : this.deletedAt,
  );
}

class ParentChild {
  const ParentChild({required this.parentId, required this.childId, this.type = ParentType.biological});

  final String parentId;
  final String childId;
  final ParentType type;
}

class Partnership {
  const Partnership({
    required this.id,
    required this.personA,
    required this.personB,
    this.status = PartnershipStatus.married,
    this.start,
    this.end,
    this.sortOrder = 0,
  });

  final String id;
  final String personA;
  final String personB;
  final PartnershipStatus status;
  final FuzzyDate? start;
  final FuzzyDate? end;
  final int sortOrder;

  bool get isCurrent => status == PartnershipStatus.married;

  String other(String personId) => personId == personA ? personB : personA;

  bool involves(String personId) => personA == personId || personB == personId;
}

/// Only used when the shared parents are not in the tree.
class SiblingLink {
  const SiblingLink({required this.personA, required this.personB, this.type = SiblingType.full});

  final String personA;
  final String personB;
  final SiblingType type;

  String other(String personId) => personId == personA ? personB : personA;
}
