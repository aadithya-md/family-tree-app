// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $PeopleTable extends People with TableInfo<$PeopleTable, PersonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeopleTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _givenNameMeta = const VerificationMeta('givenName');
  @override
  late final GeneratedColumn<String> givenName = GeneratedColumn<String>(
    'given_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameInitialsMeta = const VerificationMeta('nameInitials');
  @override
  late final GeneratedColumn<String> nameInitials = GeneratedColumn<String>(
    'name_initials',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _middleNameMeta = const VerificationMeta('middleName');
  @override
  late final GeneratedColumn<String> middleName = GeneratedColumn<String>(
    'middle_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _familyNameMeta = const VerificationMeta('familyName');
  @override
  late final GeneratedColumn<String> familyName = GeneratedColumn<String>(
    'family_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta('nickname');
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _birthYearMeta = const VerificationMeta('birthYear');
  @override
  late final GeneratedColumn<int> birthYear = GeneratedColumn<int>(
    'birth_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthMonthMeta = const VerificationMeta('birthMonth');
  @override
  late final GeneratedColumn<int> birthMonth = GeneratedColumn<int>(
    'birth_month',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthDayMeta = const VerificationMeta('birthDay');
  @override
  late final GeneratedColumn<int> birthDay = GeneratedColumn<int>(
    'birth_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthQualifierMeta = const VerificationMeta('birthQualifier');
  @override
  late final GeneratedColumn<String> birthQualifier = GeneratedColumn<String>(
    'birth_qualifier',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthYear2Meta = const VerificationMeta('birthYear2');
  @override
  late final GeneratedColumn<int> birthYear2 = GeneratedColumn<int>(
    'birth_year2',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthSortMeta = const VerificationMeta('birthSort');
  @override
  late final GeneratedColumn<int> birthSort = GeneratedColumn<int>(
    'birth_sort',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deathYearMeta = const VerificationMeta('deathYear');
  @override
  late final GeneratedColumn<int> deathYear = GeneratedColumn<int>(
    'death_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deathMonthMeta = const VerificationMeta('deathMonth');
  @override
  late final GeneratedColumn<int> deathMonth = GeneratedColumn<int>(
    'death_month',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deathDayMeta = const VerificationMeta('deathDay');
  @override
  late final GeneratedColumn<int> deathDay = GeneratedColumn<int>(
    'death_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deathQualifierMeta = const VerificationMeta('deathQualifier');
  @override
  late final GeneratedColumn<String> deathQualifier = GeneratedColumn<String>(
    'death_qualifier',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deathYear2Meta = const VerificationMeta('deathYear2');
  @override
  late final GeneratedColumn<int> deathYear2 = GeneratedColumn<int>(
    'death_year2',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deathSortMeta = const VerificationMeta('deathSort');
  @override
  late final GeneratedColumn<int> deathSort = GeneratedColumn<int>(
    'death_sort',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthPlaceMeta = const VerificationMeta('birthPlace');
  @override
  late final GeneratedColumn<String> birthPlace = GeneratedColumn<String>(
    'birth_place',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _deathPlaceMeta = const VerificationMeta('deathPlace');
  @override
  late final GeneratedColumn<String> deathPlace = GeneratedColumn<String>(
    'death_place',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _livingMeta = const VerificationMeta('living');
  @override
  late final GeneratedColumn<String> living = GeneratedColumn<String>(
    'living',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _birthOrderMeta = const VerificationMeta('birthOrder');
  @override
  late final GeneratedColumn<int> birthOrder = GeneratedColumn<int>(
    'birth_order',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _profileFaceIdMeta = const VerificationMeta('profileFaceId');
  @override
  late final GeneratedColumn<String> profileFaceId = GeneratedColumn<String>(
    'profile_face_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    updatedBy,
    id,
    givenName,
    nameInitials,
    middleName,
    familyName,
    nickname,
    gender,
    birthYear,
    birthMonth,
    birthDay,
    birthQualifier,
    birthYear2,
    birthSort,
    deathYear,
    deathMonth,
    deathDay,
    deathQualifier,
    deathYear2,
    deathSort,
    birthPlace,
    deathPlace,
    living,
    birthOrder,
    phone,
    notes,
    profileFaceId,
    status,
    deletedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'people';
  @override
  VerificationContext validateIntegrity(Insertable<PersonRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('given_name')) {
      context.handle(_givenNameMeta, givenName.isAcceptableOrUnknown(data['given_name']!, _givenNameMeta));
    } else if (isInserting) {
      context.missing(_givenNameMeta);
    }
    if (data.containsKey('name_initials')) {
      context.handle(_nameInitialsMeta, nameInitials.isAcceptableOrUnknown(data['name_initials']!, _nameInitialsMeta));
    }
    if (data.containsKey('middle_name')) {
      context.handle(_middleNameMeta, middleName.isAcceptableOrUnknown(data['middle_name']!, _middleNameMeta));
    }
    if (data.containsKey('family_name')) {
      context.handle(_familyNameMeta, familyName.isAcceptableOrUnknown(data['family_name']!, _familyNameMeta));
    }
    if (data.containsKey('nickname')) {
      context.handle(_nicknameMeta, nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta));
    }
    if (data.containsKey('gender')) {
      context.handle(_genderMeta, gender.isAcceptableOrUnknown(data['gender']!, _genderMeta));
    }
    if (data.containsKey('birth_year')) {
      context.handle(_birthYearMeta, birthYear.isAcceptableOrUnknown(data['birth_year']!, _birthYearMeta));
    }
    if (data.containsKey('birth_month')) {
      context.handle(_birthMonthMeta, birthMonth.isAcceptableOrUnknown(data['birth_month']!, _birthMonthMeta));
    }
    if (data.containsKey('birth_day')) {
      context.handle(_birthDayMeta, birthDay.isAcceptableOrUnknown(data['birth_day']!, _birthDayMeta));
    }
    if (data.containsKey('birth_qualifier')) {
      context.handle(_birthQualifierMeta, birthQualifier.isAcceptableOrUnknown(data['birth_qualifier']!, _birthQualifierMeta));
    }
    if (data.containsKey('birth_year2')) {
      context.handle(_birthYear2Meta, birthYear2.isAcceptableOrUnknown(data['birth_year2']!, _birthYear2Meta));
    }
    if (data.containsKey('birth_sort')) {
      context.handle(_birthSortMeta, birthSort.isAcceptableOrUnknown(data['birth_sort']!, _birthSortMeta));
    }
    if (data.containsKey('death_year')) {
      context.handle(_deathYearMeta, deathYear.isAcceptableOrUnknown(data['death_year']!, _deathYearMeta));
    }
    if (data.containsKey('death_month')) {
      context.handle(_deathMonthMeta, deathMonth.isAcceptableOrUnknown(data['death_month']!, _deathMonthMeta));
    }
    if (data.containsKey('death_day')) {
      context.handle(_deathDayMeta, deathDay.isAcceptableOrUnknown(data['death_day']!, _deathDayMeta));
    }
    if (data.containsKey('death_qualifier')) {
      context.handle(_deathQualifierMeta, deathQualifier.isAcceptableOrUnknown(data['death_qualifier']!, _deathQualifierMeta));
    }
    if (data.containsKey('death_year2')) {
      context.handle(_deathYear2Meta, deathYear2.isAcceptableOrUnknown(data['death_year2']!, _deathYear2Meta));
    }
    if (data.containsKey('death_sort')) {
      context.handle(_deathSortMeta, deathSort.isAcceptableOrUnknown(data['death_sort']!, _deathSortMeta));
    }
    if (data.containsKey('birth_place')) {
      context.handle(_birthPlaceMeta, birthPlace.isAcceptableOrUnknown(data['birth_place']!, _birthPlaceMeta));
    }
    if (data.containsKey('death_place')) {
      context.handle(_deathPlaceMeta, deathPlace.isAcceptableOrUnknown(data['death_place']!, _deathPlaceMeta));
    }
    if (data.containsKey('living')) {
      context.handle(_livingMeta, living.isAcceptableOrUnknown(data['living']!, _livingMeta));
    }
    if (data.containsKey('birth_order')) {
      context.handle(_birthOrderMeta, birthOrder.isAcceptableOrUnknown(data['birth_order']!, _birthOrderMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(_phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(_notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('profile_face_id')) {
      context.handle(_profileFaceIdMeta, profileFaceId.isAcceptableOrUnknown(data['profile_face_id']!, _profileFaceIdMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonRow(
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      givenName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}given_name'])!,
      nameInitials: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name_initials'])!,
      middleName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}middle_name'])!,
      familyName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}family_name'])!,
      nickname: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}nickname'])!,
      gender: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}gender'])!,
      birthYear: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}birth_year']),
      birthMonth: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}birth_month']),
      birthDay: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}birth_day']),
      birthQualifier: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}birth_qualifier']),
      birthYear2: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}birth_year2']),
      birthSort: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}birth_sort']),
      deathYear: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}death_year']),
      deathMonth: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}death_month']),
      deathDay: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}death_day']),
      deathQualifier: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}death_qualifier']),
      deathYear2: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}death_year2']),
      deathSort: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}death_sort']),
      birthPlace: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}birth_place'])!,
      deathPlace: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}death_place'])!,
      living: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}living'])!,
      birthOrder: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}birth_order']),
      phone: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}phone'])!,
      notes: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      profileFaceId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}profile_face_id']),
      status: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $PeopleTable createAlias(String alias) {
    return $PeopleTable(attachedDatabase, alias);
  }
}

class PersonRow extends DataClass implements Insertable<PersonRow> {
  final String updatedAt;
  final String updatedBy;
  final String id;
  final String givenName;
  final String nameInitials;
  final String middleName;
  final String familyName;
  final String nickname;
  final String gender;
  final int? birthYear;
  final int? birthMonth;
  final int? birthDay;
  final String? birthQualifier;
  final int? birthYear2;
  final int? birthSort;
  final int? deathYear;
  final int? deathMonth;
  final int? deathDay;
  final String? deathQualifier;
  final int? deathYear2;
  final int? deathSort;
  final String birthPlace;
  final String deathPlace;
  final String living;
  final int? birthOrder;
  final String phone;
  final String notes;
  final String? profileFaceId;
  final String status;
  final DateTime? deletedAt;
  final DateTime createdAt;
  const PersonRow({
    required this.updatedAt,
    required this.updatedBy,
    required this.id,
    required this.givenName,
    required this.nameInitials,
    required this.middleName,
    required this.familyName,
    required this.nickname,
    required this.gender,
    this.birthYear,
    this.birthMonth,
    this.birthDay,
    this.birthQualifier,
    this.birthYear2,
    this.birthSort,
    this.deathYear,
    this.deathMonth,
    this.deathDay,
    this.deathQualifier,
    this.deathYear2,
    this.deathSort,
    required this.birthPlace,
    required this.deathPlace,
    required this.living,
    this.birthOrder,
    required this.phone,
    required this.notes,
    this.profileFaceId,
    required this.status,
    this.deletedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<String>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['given_name'] = Variable<String>(givenName);
    map['name_initials'] = Variable<String>(nameInitials);
    map['middle_name'] = Variable<String>(middleName);
    map['family_name'] = Variable<String>(familyName);
    map['nickname'] = Variable<String>(nickname);
    map['gender'] = Variable<String>(gender);
    if (!nullToAbsent || birthYear != null) {
      map['birth_year'] = Variable<int>(birthYear);
    }
    if (!nullToAbsent || birthMonth != null) {
      map['birth_month'] = Variable<int>(birthMonth);
    }
    if (!nullToAbsent || birthDay != null) {
      map['birth_day'] = Variable<int>(birthDay);
    }
    if (!nullToAbsent || birthQualifier != null) {
      map['birth_qualifier'] = Variable<String>(birthQualifier);
    }
    if (!nullToAbsent || birthYear2 != null) {
      map['birth_year2'] = Variable<int>(birthYear2);
    }
    if (!nullToAbsent || birthSort != null) {
      map['birth_sort'] = Variable<int>(birthSort);
    }
    if (!nullToAbsent || deathYear != null) {
      map['death_year'] = Variable<int>(deathYear);
    }
    if (!nullToAbsent || deathMonth != null) {
      map['death_month'] = Variable<int>(deathMonth);
    }
    if (!nullToAbsent || deathDay != null) {
      map['death_day'] = Variable<int>(deathDay);
    }
    if (!nullToAbsent || deathQualifier != null) {
      map['death_qualifier'] = Variable<String>(deathQualifier);
    }
    if (!nullToAbsent || deathYear2 != null) {
      map['death_year2'] = Variable<int>(deathYear2);
    }
    if (!nullToAbsent || deathSort != null) {
      map['death_sort'] = Variable<int>(deathSort);
    }
    map['birth_place'] = Variable<String>(birthPlace);
    map['death_place'] = Variable<String>(deathPlace);
    map['living'] = Variable<String>(living);
    if (!nullToAbsent || birthOrder != null) {
      map['birth_order'] = Variable<int>(birthOrder);
    }
    map['phone'] = Variable<String>(phone);
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || profileFaceId != null) {
      map['profile_face_id'] = Variable<String>(profileFaceId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PeopleCompanion toCompanion(bool nullToAbsent) {
    return PeopleCompanion(
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      id: Value(id),
      givenName: Value(givenName),
      nameInitials: Value(nameInitials),
      middleName: Value(middleName),
      familyName: Value(familyName),
      nickname: Value(nickname),
      gender: Value(gender),
      birthYear: birthYear == null && nullToAbsent ? const Value.absent() : Value(birthYear),
      birthMonth: birthMonth == null && nullToAbsent ? const Value.absent() : Value(birthMonth),
      birthDay: birthDay == null && nullToAbsent ? const Value.absent() : Value(birthDay),
      birthQualifier: birthQualifier == null && nullToAbsent ? const Value.absent() : Value(birthQualifier),
      birthYear2: birthYear2 == null && nullToAbsent ? const Value.absent() : Value(birthYear2),
      birthSort: birthSort == null && nullToAbsent ? const Value.absent() : Value(birthSort),
      deathYear: deathYear == null && nullToAbsent ? const Value.absent() : Value(deathYear),
      deathMonth: deathMonth == null && nullToAbsent ? const Value.absent() : Value(deathMonth),
      deathDay: deathDay == null && nullToAbsent ? const Value.absent() : Value(deathDay),
      deathQualifier: deathQualifier == null && nullToAbsent ? const Value.absent() : Value(deathQualifier),
      deathYear2: deathYear2 == null && nullToAbsent ? const Value.absent() : Value(deathYear2),
      deathSort: deathSort == null && nullToAbsent ? const Value.absent() : Value(deathSort),
      birthPlace: Value(birthPlace),
      deathPlace: Value(deathPlace),
      living: Value(living),
      birthOrder: birthOrder == null && nullToAbsent ? const Value.absent() : Value(birthOrder),
      phone: Value(phone),
      notes: Value(notes),
      profileFaceId: profileFaceId == null && nullToAbsent ? const Value.absent() : Value(profileFaceId),
      status: Value(status),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      createdAt: Value(createdAt),
    );
  }

  factory PersonRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonRow(
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      id: serializer.fromJson<String>(json['id']),
      givenName: serializer.fromJson<String>(json['givenName']),
      nameInitials: serializer.fromJson<String>(json['nameInitials']),
      middleName: serializer.fromJson<String>(json['middleName']),
      familyName: serializer.fromJson<String>(json['familyName']),
      nickname: serializer.fromJson<String>(json['nickname']),
      gender: serializer.fromJson<String>(json['gender']),
      birthYear: serializer.fromJson<int?>(json['birthYear']),
      birthMonth: serializer.fromJson<int?>(json['birthMonth']),
      birthDay: serializer.fromJson<int?>(json['birthDay']),
      birthQualifier: serializer.fromJson<String?>(json['birthQualifier']),
      birthYear2: serializer.fromJson<int?>(json['birthYear2']),
      birthSort: serializer.fromJson<int?>(json['birthSort']),
      deathYear: serializer.fromJson<int?>(json['deathYear']),
      deathMonth: serializer.fromJson<int?>(json['deathMonth']),
      deathDay: serializer.fromJson<int?>(json['deathDay']),
      deathQualifier: serializer.fromJson<String?>(json['deathQualifier']),
      deathYear2: serializer.fromJson<int?>(json['deathYear2']),
      deathSort: serializer.fromJson<int?>(json['deathSort']),
      birthPlace: serializer.fromJson<String>(json['birthPlace']),
      deathPlace: serializer.fromJson<String>(json['deathPlace']),
      living: serializer.fromJson<String>(json['living']),
      birthOrder: serializer.fromJson<int?>(json['birthOrder']),
      phone: serializer.fromJson<String>(json['phone']),
      notes: serializer.fromJson<String>(json['notes']),
      profileFaceId: serializer.fromJson<String?>(json['profileFaceId']),
      status: serializer.fromJson<String>(json['status']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<String>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'givenName': serializer.toJson<String>(givenName),
      'nameInitials': serializer.toJson<String>(nameInitials),
      'middleName': serializer.toJson<String>(middleName),
      'familyName': serializer.toJson<String>(familyName),
      'nickname': serializer.toJson<String>(nickname),
      'gender': serializer.toJson<String>(gender),
      'birthYear': serializer.toJson<int?>(birthYear),
      'birthMonth': serializer.toJson<int?>(birthMonth),
      'birthDay': serializer.toJson<int?>(birthDay),
      'birthQualifier': serializer.toJson<String?>(birthQualifier),
      'birthYear2': serializer.toJson<int?>(birthYear2),
      'birthSort': serializer.toJson<int?>(birthSort),
      'deathYear': serializer.toJson<int?>(deathYear),
      'deathMonth': serializer.toJson<int?>(deathMonth),
      'deathDay': serializer.toJson<int?>(deathDay),
      'deathQualifier': serializer.toJson<String?>(deathQualifier),
      'deathYear2': serializer.toJson<int?>(deathYear2),
      'deathSort': serializer.toJson<int?>(deathSort),
      'birthPlace': serializer.toJson<String>(birthPlace),
      'deathPlace': serializer.toJson<String>(deathPlace),
      'living': serializer.toJson<String>(living),
      'birthOrder': serializer.toJson<int?>(birthOrder),
      'phone': serializer.toJson<String>(phone),
      'notes': serializer.toJson<String>(notes),
      'profileFaceId': serializer.toJson<String?>(profileFaceId),
      'status': serializer.toJson<String>(status),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PersonRow copyWith({
    String? updatedAt,
    String? updatedBy,
    String? id,
    String? givenName,
    String? nameInitials,
    String? middleName,
    String? familyName,
    String? nickname,
    String? gender,
    Value<int?> birthYear = const Value.absent(),
    Value<int?> birthMonth = const Value.absent(),
    Value<int?> birthDay = const Value.absent(),
    Value<String?> birthQualifier = const Value.absent(),
    Value<int?> birthYear2 = const Value.absent(),
    Value<int?> birthSort = const Value.absent(),
    Value<int?> deathYear = const Value.absent(),
    Value<int?> deathMonth = const Value.absent(),
    Value<int?> deathDay = const Value.absent(),
    Value<String?> deathQualifier = const Value.absent(),
    Value<int?> deathYear2 = const Value.absent(),
    Value<int?> deathSort = const Value.absent(),
    String? birthPlace,
    String? deathPlace,
    String? living,
    Value<int?> birthOrder = const Value.absent(),
    String? phone,
    String? notes,
    Value<String?> profileFaceId = const Value.absent(),
    String? status,
    Value<DateTime?> deletedAt = const Value.absent(),
    DateTime? createdAt,
  }) => PersonRow(
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    givenName: givenName ?? this.givenName,
    nameInitials: nameInitials ?? this.nameInitials,
    middleName: middleName ?? this.middleName,
    familyName: familyName ?? this.familyName,
    nickname: nickname ?? this.nickname,
    gender: gender ?? this.gender,
    birthYear: birthYear.present ? birthYear.value : this.birthYear,
    birthMonth: birthMonth.present ? birthMonth.value : this.birthMonth,
    birthDay: birthDay.present ? birthDay.value : this.birthDay,
    birthQualifier: birthQualifier.present ? birthQualifier.value : this.birthQualifier,
    birthYear2: birthYear2.present ? birthYear2.value : this.birthYear2,
    birthSort: birthSort.present ? birthSort.value : this.birthSort,
    deathYear: deathYear.present ? deathYear.value : this.deathYear,
    deathMonth: deathMonth.present ? deathMonth.value : this.deathMonth,
    deathDay: deathDay.present ? deathDay.value : this.deathDay,
    deathQualifier: deathQualifier.present ? deathQualifier.value : this.deathQualifier,
    deathYear2: deathYear2.present ? deathYear2.value : this.deathYear2,
    deathSort: deathSort.present ? deathSort.value : this.deathSort,
    birthPlace: birthPlace ?? this.birthPlace,
    deathPlace: deathPlace ?? this.deathPlace,
    living: living ?? this.living,
    birthOrder: birthOrder.present ? birthOrder.value : this.birthOrder,
    phone: phone ?? this.phone,
    notes: notes ?? this.notes,
    profileFaceId: profileFaceId.present ? profileFaceId.value : this.profileFaceId,
    status: status ?? this.status,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  PersonRow copyWithCompanion(PeopleCompanion data) {
    return PersonRow(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      givenName: data.givenName.present ? data.givenName.value : this.givenName,
      nameInitials: data.nameInitials.present ? data.nameInitials.value : this.nameInitials,
      middleName: data.middleName.present ? data.middleName.value : this.middleName,
      familyName: data.familyName.present ? data.familyName.value : this.familyName,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      gender: data.gender.present ? data.gender.value : this.gender,
      birthYear: data.birthYear.present ? data.birthYear.value : this.birthYear,
      birthMonth: data.birthMonth.present ? data.birthMonth.value : this.birthMonth,
      birthDay: data.birthDay.present ? data.birthDay.value : this.birthDay,
      birthQualifier: data.birthQualifier.present ? data.birthQualifier.value : this.birthQualifier,
      birthYear2: data.birthYear2.present ? data.birthYear2.value : this.birthYear2,
      birthSort: data.birthSort.present ? data.birthSort.value : this.birthSort,
      deathYear: data.deathYear.present ? data.deathYear.value : this.deathYear,
      deathMonth: data.deathMonth.present ? data.deathMonth.value : this.deathMonth,
      deathDay: data.deathDay.present ? data.deathDay.value : this.deathDay,
      deathQualifier: data.deathQualifier.present ? data.deathQualifier.value : this.deathQualifier,
      deathYear2: data.deathYear2.present ? data.deathYear2.value : this.deathYear2,
      deathSort: data.deathSort.present ? data.deathSort.value : this.deathSort,
      birthPlace: data.birthPlace.present ? data.birthPlace.value : this.birthPlace,
      deathPlace: data.deathPlace.present ? data.deathPlace.value : this.deathPlace,
      living: data.living.present ? data.living.value : this.living,
      birthOrder: data.birthOrder.present ? data.birthOrder.value : this.birthOrder,
      phone: data.phone.present ? data.phone.value : this.phone,
      notes: data.notes.present ? data.notes.value : this.notes,
      profileFaceId: data.profileFaceId.present ? data.profileFaceId.value : this.profileFaceId,
      status: data.status.present ? data.status.value : this.status,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonRow(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('givenName: $givenName, ')
          ..write('nameInitials: $nameInitials, ')
          ..write('middleName: $middleName, ')
          ..write('familyName: $familyName, ')
          ..write('nickname: $nickname, ')
          ..write('gender: $gender, ')
          ..write('birthYear: $birthYear, ')
          ..write('birthMonth: $birthMonth, ')
          ..write('birthDay: $birthDay, ')
          ..write('birthQualifier: $birthQualifier, ')
          ..write('birthYear2: $birthYear2, ')
          ..write('birthSort: $birthSort, ')
          ..write('deathYear: $deathYear, ')
          ..write('deathMonth: $deathMonth, ')
          ..write('deathDay: $deathDay, ')
          ..write('deathQualifier: $deathQualifier, ')
          ..write('deathYear2: $deathYear2, ')
          ..write('deathSort: $deathSort, ')
          ..write('birthPlace: $birthPlace, ')
          ..write('deathPlace: $deathPlace, ')
          ..write('living: $living, ')
          ..write('birthOrder: $birthOrder, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('profileFaceId: $profileFaceId, ')
          ..write('status: $status, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    updatedAt,
    updatedBy,
    id,
    givenName,
    nameInitials,
    middleName,
    familyName,
    nickname,
    gender,
    birthYear,
    birthMonth,
    birthDay,
    birthQualifier,
    birthYear2,
    birthSort,
    deathYear,
    deathMonth,
    deathDay,
    deathQualifier,
    deathYear2,
    deathSort,
    birthPlace,
    deathPlace,
    living,
    birthOrder,
    phone,
    notes,
    profileFaceId,
    status,
    deletedAt,
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonRow &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.givenName == this.givenName &&
          other.nameInitials == this.nameInitials &&
          other.middleName == this.middleName &&
          other.familyName == this.familyName &&
          other.nickname == this.nickname &&
          other.gender == this.gender &&
          other.birthYear == this.birthYear &&
          other.birthMonth == this.birthMonth &&
          other.birthDay == this.birthDay &&
          other.birthQualifier == this.birthQualifier &&
          other.birthYear2 == this.birthYear2 &&
          other.birthSort == this.birthSort &&
          other.deathYear == this.deathYear &&
          other.deathMonth == this.deathMonth &&
          other.deathDay == this.deathDay &&
          other.deathQualifier == this.deathQualifier &&
          other.deathYear2 == this.deathYear2 &&
          other.deathSort == this.deathSort &&
          other.birthPlace == this.birthPlace &&
          other.deathPlace == this.deathPlace &&
          other.living == this.living &&
          other.birthOrder == this.birthOrder &&
          other.phone == this.phone &&
          other.notes == this.notes &&
          other.profileFaceId == this.profileFaceId &&
          other.status == this.status &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt);
}

class PeopleCompanion extends UpdateCompanion<PersonRow> {
  final Value<String> updatedAt;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> givenName;
  final Value<String> nameInitials;
  final Value<String> middleName;
  final Value<String> familyName;
  final Value<String> nickname;
  final Value<String> gender;
  final Value<int?> birthYear;
  final Value<int?> birthMonth;
  final Value<int?> birthDay;
  final Value<String?> birthQualifier;
  final Value<int?> birthYear2;
  final Value<int?> birthSort;
  final Value<int?> deathYear;
  final Value<int?> deathMonth;
  final Value<int?> deathDay;
  final Value<String?> deathQualifier;
  final Value<int?> deathYear2;
  final Value<int?> deathSort;
  final Value<String> birthPlace;
  final Value<String> deathPlace;
  final Value<String> living;
  final Value<int?> birthOrder;
  final Value<String> phone;
  final Value<String> notes;
  final Value<String?> profileFaceId;
  final Value<String> status;
  final Value<DateTime?> deletedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PeopleCompanion({
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.givenName = const Value.absent(),
    this.nameInitials = const Value.absent(),
    this.middleName = const Value.absent(),
    this.familyName = const Value.absent(),
    this.nickname = const Value.absent(),
    this.gender = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.birthMonth = const Value.absent(),
    this.birthDay = const Value.absent(),
    this.birthQualifier = const Value.absent(),
    this.birthYear2 = const Value.absent(),
    this.birthSort = const Value.absent(),
    this.deathYear = const Value.absent(),
    this.deathMonth = const Value.absent(),
    this.deathDay = const Value.absent(),
    this.deathQualifier = const Value.absent(),
    this.deathYear2 = const Value.absent(),
    this.deathSort = const Value.absent(),
    this.birthPlace = const Value.absent(),
    this.deathPlace = const Value.absent(),
    this.living = const Value.absent(),
    this.birthOrder = const Value.absent(),
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.profileFaceId = const Value.absent(),
    this.status = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PeopleCompanion.insert({
    required String updatedAt,
    required String updatedBy,
    required String id,
    required String givenName,
    this.nameInitials = const Value.absent(),
    this.middleName = const Value.absent(),
    this.familyName = const Value.absent(),
    this.nickname = const Value.absent(),
    this.gender = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.birthMonth = const Value.absent(),
    this.birthDay = const Value.absent(),
    this.birthQualifier = const Value.absent(),
    this.birthYear2 = const Value.absent(),
    this.birthSort = const Value.absent(),
    this.deathYear = const Value.absent(),
    this.deathMonth = const Value.absent(),
    this.deathDay = const Value.absent(),
    this.deathQualifier = const Value.absent(),
    this.deathYear2 = const Value.absent(),
    this.deathSort = const Value.absent(),
    this.birthPlace = const Value.absent(),
    this.deathPlace = const Value.absent(),
    this.living = const Value.absent(),
    this.birthOrder = const Value.absent(),
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.profileFaceId = const Value.absent(),
    this.status = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       id = Value(id),
       givenName = Value(givenName),
       createdAt = Value(createdAt);
  static Insertable<PersonRow> custom({
    Expression<String>? updatedAt,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? givenName,
    Expression<String>? nameInitials,
    Expression<String>? middleName,
    Expression<String>? familyName,
    Expression<String>? nickname,
    Expression<String>? gender,
    Expression<int>? birthYear,
    Expression<int>? birthMonth,
    Expression<int>? birthDay,
    Expression<String>? birthQualifier,
    Expression<int>? birthYear2,
    Expression<int>? birthSort,
    Expression<int>? deathYear,
    Expression<int>? deathMonth,
    Expression<int>? deathDay,
    Expression<String>? deathQualifier,
    Expression<int>? deathYear2,
    Expression<int>? deathSort,
    Expression<String>? birthPlace,
    Expression<String>? deathPlace,
    Expression<String>? living,
    Expression<int>? birthOrder,
    Expression<String>? phone,
    Expression<String>? notes,
    Expression<String>? profileFaceId,
    Expression<String>? status,
    Expression<DateTime>? deletedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (givenName != null) 'given_name': givenName,
      if (nameInitials != null) 'name_initials': nameInitials,
      if (middleName != null) 'middle_name': middleName,
      if (familyName != null) 'family_name': familyName,
      if (nickname != null) 'nickname': nickname,
      if (gender != null) 'gender': gender,
      if (birthYear != null) 'birth_year': birthYear,
      if (birthMonth != null) 'birth_month': birthMonth,
      if (birthDay != null) 'birth_day': birthDay,
      if (birthQualifier != null) 'birth_qualifier': birthQualifier,
      if (birthYear2 != null) 'birth_year2': birthYear2,
      if (birthSort != null) 'birth_sort': birthSort,
      if (deathYear != null) 'death_year': deathYear,
      if (deathMonth != null) 'death_month': deathMonth,
      if (deathDay != null) 'death_day': deathDay,
      if (deathQualifier != null) 'death_qualifier': deathQualifier,
      if (deathYear2 != null) 'death_year2': deathYear2,
      if (deathSort != null) 'death_sort': deathSort,
      if (birthPlace != null) 'birth_place': birthPlace,
      if (deathPlace != null) 'death_place': deathPlace,
      if (living != null) 'living': living,
      if (birthOrder != null) 'birth_order': birthOrder,
      if (phone != null) 'phone': phone,
      if (notes != null) 'notes': notes,
      if (profileFaceId != null) 'profile_face_id': profileFaceId,
      if (status != null) 'status': status,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PeopleCompanion copyWith({
    Value<String>? updatedAt,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? givenName,
    Value<String>? nameInitials,
    Value<String>? middleName,
    Value<String>? familyName,
    Value<String>? nickname,
    Value<String>? gender,
    Value<int?>? birthYear,
    Value<int?>? birthMonth,
    Value<int?>? birthDay,
    Value<String?>? birthQualifier,
    Value<int?>? birthYear2,
    Value<int?>? birthSort,
    Value<int?>? deathYear,
    Value<int?>? deathMonth,
    Value<int?>? deathDay,
    Value<String?>? deathQualifier,
    Value<int?>? deathYear2,
    Value<int?>? deathSort,
    Value<String>? birthPlace,
    Value<String>? deathPlace,
    Value<String>? living,
    Value<int?>? birthOrder,
    Value<String>? phone,
    Value<String>? notes,
    Value<String?>? profileFaceId,
    Value<String>? status,
    Value<DateTime?>? deletedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PeopleCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      givenName: givenName ?? this.givenName,
      nameInitials: nameInitials ?? this.nameInitials,
      middleName: middleName ?? this.middleName,
      familyName: familyName ?? this.familyName,
      nickname: nickname ?? this.nickname,
      gender: gender ?? this.gender,
      birthYear: birthYear ?? this.birthYear,
      birthMonth: birthMonth ?? this.birthMonth,
      birthDay: birthDay ?? this.birthDay,
      birthQualifier: birthQualifier ?? this.birthQualifier,
      birthYear2: birthYear2 ?? this.birthYear2,
      birthSort: birthSort ?? this.birthSort,
      deathYear: deathYear ?? this.deathYear,
      deathMonth: deathMonth ?? this.deathMonth,
      deathDay: deathDay ?? this.deathDay,
      deathQualifier: deathQualifier ?? this.deathQualifier,
      deathYear2: deathYear2 ?? this.deathYear2,
      deathSort: deathSort ?? this.deathSort,
      birthPlace: birthPlace ?? this.birthPlace,
      deathPlace: deathPlace ?? this.deathPlace,
      living: living ?? this.living,
      birthOrder: birthOrder ?? this.birthOrder,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      profileFaceId: profileFaceId ?? this.profileFaceId,
      status: status ?? this.status,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (givenName.present) {
      map['given_name'] = Variable<String>(givenName.value);
    }
    if (nameInitials.present) {
      map['name_initials'] = Variable<String>(nameInitials.value);
    }
    if (middleName.present) {
      map['middle_name'] = Variable<String>(middleName.value);
    }
    if (familyName.present) {
      map['family_name'] = Variable<String>(familyName.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (birthYear.present) {
      map['birth_year'] = Variable<int>(birthYear.value);
    }
    if (birthMonth.present) {
      map['birth_month'] = Variable<int>(birthMonth.value);
    }
    if (birthDay.present) {
      map['birth_day'] = Variable<int>(birthDay.value);
    }
    if (birthQualifier.present) {
      map['birth_qualifier'] = Variable<String>(birthQualifier.value);
    }
    if (birthYear2.present) {
      map['birth_year2'] = Variable<int>(birthYear2.value);
    }
    if (birthSort.present) {
      map['birth_sort'] = Variable<int>(birthSort.value);
    }
    if (deathYear.present) {
      map['death_year'] = Variable<int>(deathYear.value);
    }
    if (deathMonth.present) {
      map['death_month'] = Variable<int>(deathMonth.value);
    }
    if (deathDay.present) {
      map['death_day'] = Variable<int>(deathDay.value);
    }
    if (deathQualifier.present) {
      map['death_qualifier'] = Variable<String>(deathQualifier.value);
    }
    if (deathYear2.present) {
      map['death_year2'] = Variable<int>(deathYear2.value);
    }
    if (deathSort.present) {
      map['death_sort'] = Variable<int>(deathSort.value);
    }
    if (birthPlace.present) {
      map['birth_place'] = Variable<String>(birthPlace.value);
    }
    if (deathPlace.present) {
      map['death_place'] = Variable<String>(deathPlace.value);
    }
    if (living.present) {
      map['living'] = Variable<String>(living.value);
    }
    if (birthOrder.present) {
      map['birth_order'] = Variable<int>(birthOrder.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (profileFaceId.present) {
      map['profile_face_id'] = Variable<String>(profileFaceId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeopleCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('givenName: $givenName, ')
          ..write('nameInitials: $nameInitials, ')
          ..write('middleName: $middleName, ')
          ..write('familyName: $familyName, ')
          ..write('nickname: $nickname, ')
          ..write('gender: $gender, ')
          ..write('birthYear: $birthYear, ')
          ..write('birthMonth: $birthMonth, ')
          ..write('birthDay: $birthDay, ')
          ..write('birthQualifier: $birthQualifier, ')
          ..write('birthYear2: $birthYear2, ')
          ..write('birthSort: $birthSort, ')
          ..write('deathYear: $deathYear, ')
          ..write('deathMonth: $deathMonth, ')
          ..write('deathDay: $deathDay, ')
          ..write('deathQualifier: $deathQualifier, ')
          ..write('deathYear2: $deathYear2, ')
          ..write('deathSort: $deathSort, ')
          ..write('birthPlace: $birthPlace, ')
          ..write('deathPlace: $deathPlace, ')
          ..write('living: $living, ')
          ..write('birthOrder: $birthOrder, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('profileFaceId: $profileFaceId, ')
          ..write('status: $status, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ParentChildrenTable extends ParentChildren with TableInfo<$ParentChildrenTable, ParentChildRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParentChildrenTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta('parentId');
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES people (id)'),
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta('childId');
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES people (id)'),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('biological'),
  );
  @override
  List<GeneratedColumn> get $columns => [updatedAt, updatedBy, parentId, childId, type];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parent_children';
  @override
  VerificationContext validateIntegrity(Insertable<ParentChildRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(_parentIdMeta, parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta));
    } else if (isInserting) {
      context.missing(_parentIdMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(_childIdMeta, childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta));
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(_typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {parentId, childId};
  @override
  ParentChildRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParentChildRow(
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      parentId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}parent_id'])!,
      childId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}child_id'])!,
      type: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}type'])!,
    );
  }

  @override
  $ParentChildrenTable createAlias(String alias) {
    return $ParentChildrenTable(attachedDatabase, alias);
  }
}

class ParentChildRow extends DataClass implements Insertable<ParentChildRow> {
  final String updatedAt;
  final String updatedBy;
  final String parentId;
  final String childId;
  final String type;
  const ParentChildRow({
    required this.updatedAt,
    required this.updatedBy,
    required this.parentId,
    required this.childId,
    required this.type,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<String>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['parent_id'] = Variable<String>(parentId);
    map['child_id'] = Variable<String>(childId);
    map['type'] = Variable<String>(type);
    return map;
  }

  ParentChildrenCompanion toCompanion(bool nullToAbsent) {
    return ParentChildrenCompanion(
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      parentId: Value(parentId),
      childId: Value(childId),
      type: Value(type),
    );
  }

  factory ParentChildRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParentChildRow(
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      parentId: serializer.fromJson<String>(json['parentId']),
      childId: serializer.fromJson<String>(json['childId']),
      type: serializer.fromJson<String>(json['type']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<String>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'parentId': serializer.toJson<String>(parentId),
      'childId': serializer.toJson<String>(childId),
      'type': serializer.toJson<String>(type),
    };
  }

  ParentChildRow copyWith({String? updatedAt, String? updatedBy, String? parentId, String? childId, String? type}) => ParentChildRow(
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    parentId: parentId ?? this.parentId,
    childId: childId ?? this.childId,
    type: type ?? this.type,
  );
  ParentChildRow copyWithCompanion(ParentChildrenCompanion data) {
    return ParentChildRow(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      childId: data.childId.present ? data.childId.value : this.childId,
      type: data.type.present ? data.type.value : this.type,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParentChildRow(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('parentId: $parentId, ')
          ..write('childId: $childId, ')
          ..write('type: $type')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(updatedAt, updatedBy, parentId, childId, type);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParentChildRow &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.parentId == this.parentId &&
          other.childId == this.childId &&
          other.type == this.type);
}

class ParentChildrenCompanion extends UpdateCompanion<ParentChildRow> {
  final Value<String> updatedAt;
  final Value<String> updatedBy;
  final Value<String> parentId;
  final Value<String> childId;
  final Value<String> type;
  final Value<int> rowid;
  const ParentChildrenCompanion({
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.parentId = const Value.absent(),
    this.childId = const Value.absent(),
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParentChildrenCompanion.insert({
    required String updatedAt,
    required String updatedBy,
    required String parentId,
    required String childId,
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       parentId = Value(parentId),
       childId = Value(childId);
  static Insertable<ParentChildRow> custom({
    Expression<String>? updatedAt,
    Expression<String>? updatedBy,
    Expression<String>? parentId,
    Expression<String>? childId,
    Expression<String>? type,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (parentId != null) 'parent_id': parentId,
      if (childId != null) 'child_id': childId,
      if (type != null) 'type': type,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParentChildrenCompanion copyWith({
    Value<String>? updatedAt,
    Value<String>? updatedBy,
    Value<String>? parentId,
    Value<String>? childId,
    Value<String>? type,
    Value<int>? rowid,
  }) {
    return ParentChildrenCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      parentId: parentId ?? this.parentId,
      childId: childId ?? this.childId,
      type: type ?? this.type,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParentChildrenCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('parentId: $parentId, ')
          ..write('childId: $childId, ')
          ..write('type: $type, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PartnershipsTable extends Partnerships with TableInfo<$PartnershipsTable, PartnershipRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartnershipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personAMeta = const VerificationMeta('personA');
  @override
  late final GeneratedColumn<String> personA = GeneratedColumn<String>(
    'person_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES people (id)'),
  );
  static const VerificationMeta _personBMeta = const VerificationMeta('personB');
  @override
  late final GeneratedColumn<String> personB = GeneratedColumn<String>(
    'person_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES people (id)'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('married'),
  );
  static const VerificationMeta _startYearMeta = const VerificationMeta('startYear');
  @override
  late final GeneratedColumn<int> startYear = GeneratedColumn<int>(
    'start_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startMonthMeta = const VerificationMeta('startMonth');
  @override
  late final GeneratedColumn<int> startMonth = GeneratedColumn<int>(
    'start_month',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDayMeta = const VerificationMeta('startDay');
  @override
  late final GeneratedColumn<int> startDay = GeneratedColumn<int>(
    'start_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endYearMeta = const VerificationMeta('endYear');
  @override
  late final GeneratedColumn<int> endYear = GeneratedColumn<int>(
    'end_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    updatedBy,
    id,
    personA,
    personB,
    status,
    startYear,
    startMonth,
    startDay,
    endYear,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'partnerships';
  @override
  VerificationContext validateIntegrity(Insertable<PartnershipRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_a')) {
      context.handle(_personAMeta, personA.isAcceptableOrUnknown(data['person_a']!, _personAMeta));
    } else if (isInserting) {
      context.missing(_personAMeta);
    }
    if (data.containsKey('person_b')) {
      context.handle(_personBMeta, personB.isAcceptableOrUnknown(data['person_b']!, _personBMeta));
    } else if (isInserting) {
      context.missing(_personBMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('start_year')) {
      context.handle(_startYearMeta, startYear.isAcceptableOrUnknown(data['start_year']!, _startYearMeta));
    }
    if (data.containsKey('start_month')) {
      context.handle(_startMonthMeta, startMonth.isAcceptableOrUnknown(data['start_month']!, _startMonthMeta));
    }
    if (data.containsKey('start_day')) {
      context.handle(_startDayMeta, startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta));
    }
    if (data.containsKey('end_year')) {
      context.handle(_endYearMeta, endYear.isAcceptableOrUnknown(data['end_year']!, _endYearMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PartnershipRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartnershipRow(
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      personA: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}person_a'])!,
      personB: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}person_b'])!,
      status: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      startYear: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}start_year']),
      startMonth: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}start_month']),
      startDay: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}start_day']),
      endYear: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}end_year']),
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $PartnershipsTable createAlias(String alias) {
    return $PartnershipsTable(attachedDatabase, alias);
  }
}

class PartnershipRow extends DataClass implements Insertable<PartnershipRow> {
  final String updatedAt;
  final String updatedBy;
  final String id;
  final String personA;
  final String personB;
  final String status;
  final int? startYear;
  final int? startMonth;
  final int? startDay;
  final int? endYear;
  final int sortOrder;
  const PartnershipRow({
    required this.updatedAt,
    required this.updatedBy,
    required this.id,
    required this.personA,
    required this.personB,
    required this.status,
    this.startYear,
    this.startMonth,
    this.startDay,
    this.endYear,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<String>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['person_a'] = Variable<String>(personA);
    map['person_b'] = Variable<String>(personB);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || startYear != null) {
      map['start_year'] = Variable<int>(startYear);
    }
    if (!nullToAbsent || startMonth != null) {
      map['start_month'] = Variable<int>(startMonth);
    }
    if (!nullToAbsent || startDay != null) {
      map['start_day'] = Variable<int>(startDay);
    }
    if (!nullToAbsent || endYear != null) {
      map['end_year'] = Variable<int>(endYear);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  PartnershipsCompanion toCompanion(bool nullToAbsent) {
    return PartnershipsCompanion(
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      id: Value(id),
      personA: Value(personA),
      personB: Value(personB),
      status: Value(status),
      startYear: startYear == null && nullToAbsent ? const Value.absent() : Value(startYear),
      startMonth: startMonth == null && nullToAbsent ? const Value.absent() : Value(startMonth),
      startDay: startDay == null && nullToAbsent ? const Value.absent() : Value(startDay),
      endYear: endYear == null && nullToAbsent ? const Value.absent() : Value(endYear),
      sortOrder: Value(sortOrder),
    );
  }

  factory PartnershipRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartnershipRow(
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      id: serializer.fromJson<String>(json['id']),
      personA: serializer.fromJson<String>(json['personA']),
      personB: serializer.fromJson<String>(json['personB']),
      status: serializer.fromJson<String>(json['status']),
      startYear: serializer.fromJson<int?>(json['startYear']),
      startMonth: serializer.fromJson<int?>(json['startMonth']),
      startDay: serializer.fromJson<int?>(json['startDay']),
      endYear: serializer.fromJson<int?>(json['endYear']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<String>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'personA': serializer.toJson<String>(personA),
      'personB': serializer.toJson<String>(personB),
      'status': serializer.toJson<String>(status),
      'startYear': serializer.toJson<int?>(startYear),
      'startMonth': serializer.toJson<int?>(startMonth),
      'startDay': serializer.toJson<int?>(startDay),
      'endYear': serializer.toJson<int?>(endYear),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  PartnershipRow copyWith({
    String? updatedAt,
    String? updatedBy,
    String? id,
    String? personA,
    String? personB,
    String? status,
    Value<int?> startYear = const Value.absent(),
    Value<int?> startMonth = const Value.absent(),
    Value<int?> startDay = const Value.absent(),
    Value<int?> endYear = const Value.absent(),
    int? sortOrder,
  }) => PartnershipRow(
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    personA: personA ?? this.personA,
    personB: personB ?? this.personB,
    status: status ?? this.status,
    startYear: startYear.present ? startYear.value : this.startYear,
    startMonth: startMonth.present ? startMonth.value : this.startMonth,
    startDay: startDay.present ? startDay.value : this.startDay,
    endYear: endYear.present ? endYear.value : this.endYear,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  PartnershipRow copyWithCompanion(PartnershipsCompanion data) {
    return PartnershipRow(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      personA: data.personA.present ? data.personA.value : this.personA,
      personB: data.personB.present ? data.personB.value : this.personB,
      status: data.status.present ? data.status.value : this.status,
      startYear: data.startYear.present ? data.startYear.value : this.startYear,
      startMonth: data.startMonth.present ? data.startMonth.value : this.startMonth,
      startDay: data.startDay.present ? data.startDay.value : this.startDay,
      endYear: data.endYear.present ? data.endYear.value : this.endYear,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartnershipRow(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('personA: $personA, ')
          ..write('personB: $personB, ')
          ..write('status: $status, ')
          ..write('startYear: $startYear, ')
          ..write('startMonth: $startMonth, ')
          ..write('startDay: $startDay, ')
          ..write('endYear: $endYear, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(updatedAt, updatedBy, id, personA, personB, status, startYear, startMonth, startDay, endYear, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartnershipRow &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.personA == this.personA &&
          other.personB == this.personB &&
          other.status == this.status &&
          other.startYear == this.startYear &&
          other.startMonth == this.startMonth &&
          other.startDay == this.startDay &&
          other.endYear == this.endYear &&
          other.sortOrder == this.sortOrder);
}

class PartnershipsCompanion extends UpdateCompanion<PartnershipRow> {
  final Value<String> updatedAt;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> personA;
  final Value<String> personB;
  final Value<String> status;
  final Value<int?> startYear;
  final Value<int?> startMonth;
  final Value<int?> startDay;
  final Value<int?> endYear;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const PartnershipsCompanion({
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.personA = const Value.absent(),
    this.personB = const Value.absent(),
    this.status = const Value.absent(),
    this.startYear = const Value.absent(),
    this.startMonth = const Value.absent(),
    this.startDay = const Value.absent(),
    this.endYear = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartnershipsCompanion.insert({
    required String updatedAt,
    required String updatedBy,
    required String id,
    required String personA,
    required String personB,
    this.status = const Value.absent(),
    this.startYear = const Value.absent(),
    this.startMonth = const Value.absent(),
    this.startDay = const Value.absent(),
    this.endYear = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       id = Value(id),
       personA = Value(personA),
       personB = Value(personB);
  static Insertable<PartnershipRow> custom({
    Expression<String>? updatedAt,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? personA,
    Expression<String>? personB,
    Expression<String>? status,
    Expression<int>? startYear,
    Expression<int>? startMonth,
    Expression<int>? startDay,
    Expression<int>? endYear,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (personA != null) 'person_a': personA,
      if (personB != null) 'person_b': personB,
      if (status != null) 'status': status,
      if (startYear != null) 'start_year': startYear,
      if (startMonth != null) 'start_month': startMonth,
      if (startDay != null) 'start_day': startDay,
      if (endYear != null) 'end_year': endYear,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartnershipsCompanion copyWith({
    Value<String>? updatedAt,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? personA,
    Value<String>? personB,
    Value<String>? status,
    Value<int?>? startYear,
    Value<int?>? startMonth,
    Value<int?>? startDay,
    Value<int?>? endYear,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return PartnershipsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      personA: personA ?? this.personA,
      personB: personB ?? this.personB,
      status: status ?? this.status,
      startYear: startYear ?? this.startYear,
      startMonth: startMonth ?? this.startMonth,
      startDay: startDay ?? this.startDay,
      endYear: endYear ?? this.endYear,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (personA.present) {
      map['person_a'] = Variable<String>(personA.value);
    }
    if (personB.present) {
      map['person_b'] = Variable<String>(personB.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (startYear.present) {
      map['start_year'] = Variable<int>(startYear.value);
    }
    if (startMonth.present) {
      map['start_month'] = Variable<int>(startMonth.value);
    }
    if (startDay.present) {
      map['start_day'] = Variable<int>(startDay.value);
    }
    if (endYear.present) {
      map['end_year'] = Variable<int>(endYear.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartnershipsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('personA: $personA, ')
          ..write('personB: $personB, ')
          ..write('status: $status, ')
          ..write('startYear: $startYear, ')
          ..write('startMonth: $startMonth, ')
          ..write('startDay: $startDay, ')
          ..write('endYear: $endYear, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SiblingLinksTable extends SiblingLinks with TableInfo<$SiblingLinksTable, SiblingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SiblingLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personAMeta = const VerificationMeta('personA');
  @override
  late final GeneratedColumn<String> personA = GeneratedColumn<String>(
    'person_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES people (id)'),
  );
  static const VerificationMeta _personBMeta = const VerificationMeta('personB');
  @override
  late final GeneratedColumn<String> personB = GeneratedColumn<String>(
    'person_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES people (id)'),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('full'),
  );
  @override
  List<GeneratedColumn> get $columns => [updatedAt, updatedBy, personA, personB, type];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sibling_links';
  @override
  VerificationContext validateIntegrity(Insertable<SiblingRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('person_a')) {
      context.handle(_personAMeta, personA.isAcceptableOrUnknown(data['person_a']!, _personAMeta));
    } else if (isInserting) {
      context.missing(_personAMeta);
    }
    if (data.containsKey('person_b')) {
      context.handle(_personBMeta, personB.isAcceptableOrUnknown(data['person_b']!, _personBMeta));
    } else if (isInserting) {
      context.missing(_personBMeta);
    }
    if (data.containsKey('type')) {
      context.handle(_typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {personA, personB};
  @override
  SiblingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SiblingRow(
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      personA: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}person_a'])!,
      personB: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}person_b'])!,
      type: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}type'])!,
    );
  }

  @override
  $SiblingLinksTable createAlias(String alias) {
    return $SiblingLinksTable(attachedDatabase, alias);
  }
}

class SiblingRow extends DataClass implements Insertable<SiblingRow> {
  final String updatedAt;
  final String updatedBy;
  final String personA;
  final String personB;
  final String type;
  const SiblingRow({required this.updatedAt, required this.updatedBy, required this.personA, required this.personB, required this.type});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<String>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['person_a'] = Variable<String>(personA);
    map['person_b'] = Variable<String>(personB);
    map['type'] = Variable<String>(type);
    return map;
  }

  SiblingLinksCompanion toCompanion(bool nullToAbsent) {
    return SiblingLinksCompanion(
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      personA: Value(personA),
      personB: Value(personB),
      type: Value(type),
    );
  }

  factory SiblingRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SiblingRow(
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      personA: serializer.fromJson<String>(json['personA']),
      personB: serializer.fromJson<String>(json['personB']),
      type: serializer.fromJson<String>(json['type']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<String>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'personA': serializer.toJson<String>(personA),
      'personB': serializer.toJson<String>(personB),
      'type': serializer.toJson<String>(type),
    };
  }

  SiblingRow copyWith({String? updatedAt, String? updatedBy, String? personA, String? personB, String? type}) => SiblingRow(
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    personA: personA ?? this.personA,
    personB: personB ?? this.personB,
    type: type ?? this.type,
  );
  SiblingRow copyWithCompanion(SiblingLinksCompanion data) {
    return SiblingRow(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      personA: data.personA.present ? data.personA.value : this.personA,
      personB: data.personB.present ? data.personB.value : this.personB,
      type: data.type.present ? data.type.value : this.type,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SiblingRow(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('personA: $personA, ')
          ..write('personB: $personB, ')
          ..write('type: $type')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(updatedAt, updatedBy, personA, personB, type);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SiblingRow &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.personA == this.personA &&
          other.personB == this.personB &&
          other.type == this.type);
}

class SiblingLinksCompanion extends UpdateCompanion<SiblingRow> {
  final Value<String> updatedAt;
  final Value<String> updatedBy;
  final Value<String> personA;
  final Value<String> personB;
  final Value<String> type;
  final Value<int> rowid;
  const SiblingLinksCompanion({
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.personA = const Value.absent(),
    this.personB = const Value.absent(),
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SiblingLinksCompanion.insert({
    required String updatedAt,
    required String updatedBy,
    required String personA,
    required String personB,
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       personA = Value(personA),
       personB = Value(personB);
  static Insertable<SiblingRow> custom({
    Expression<String>? updatedAt,
    Expression<String>? updatedBy,
    Expression<String>? personA,
    Expression<String>? personB,
    Expression<String>? type,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (personA != null) 'person_a': personA,
      if (personB != null) 'person_b': personB,
      if (type != null) 'type': type,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SiblingLinksCompanion copyWith({
    Value<String>? updatedAt,
    Value<String>? updatedBy,
    Value<String>? personA,
    Value<String>? personB,
    Value<String>? type,
    Value<int>? rowid,
  }) {
    return SiblingLinksCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      personA: personA ?? this.personA,
      personB: personB ?? this.personB,
      type: type ?? this.type,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (personA.present) {
      map['person_a'] = Variable<String>(personA.value);
    }
    if (personB.present) {
      map['person_b'] = Variable<String>(personB.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SiblingLinksCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('personA: $personA, ')
          ..write('personB: $personB, ')
          ..write('type: $type, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FriendshipsTable extends Friendships with TableInfo<$FriendshipsTable, FriendshipRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FriendshipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personAMeta = const VerificationMeta('personA');
  @override
  late final GeneratedColumn<String> personA = GeneratedColumn<String>(
    'person_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES people (id)'),
  );
  static const VerificationMeta _personBMeta = const VerificationMeta('personB');
  @override
  late final GeneratedColumn<String> personB = GeneratedColumn<String>(
    'person_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES people (id)'),
  );
  static const VerificationMeta _sinceYearMeta = const VerificationMeta('sinceYear');
  @override
  late final GeneratedColumn<int> sinceYear = GeneratedColumn<int>(
    'since_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [updatedAt, updatedBy, id, personA, personB, sinceYear];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'friendships';
  @override
  VerificationContext validateIntegrity(Insertable<FriendshipRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_a')) {
      context.handle(_personAMeta, personA.isAcceptableOrUnknown(data['person_a']!, _personAMeta));
    } else if (isInserting) {
      context.missing(_personAMeta);
    }
    if (data.containsKey('person_b')) {
      context.handle(_personBMeta, personB.isAcceptableOrUnknown(data['person_b']!, _personBMeta));
    } else if (isInserting) {
      context.missing(_personBMeta);
    }
    if (data.containsKey('since_year')) {
      context.handle(_sinceYearMeta, sinceYear.isAcceptableOrUnknown(data['since_year']!, _sinceYearMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FriendshipRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FriendshipRow(
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      personA: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}person_a'])!,
      personB: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}person_b'])!,
      sinceYear: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}since_year']),
    );
  }

  @override
  $FriendshipsTable createAlias(String alias) {
    return $FriendshipsTable(attachedDatabase, alias);
  }
}

class FriendshipRow extends DataClass implements Insertable<FriendshipRow> {
  final String updatedAt;
  final String updatedBy;
  final String id;
  final String personA;
  final String personB;
  final int? sinceYear;
  const FriendshipRow({
    required this.updatedAt,
    required this.updatedBy,
    required this.id,
    required this.personA,
    required this.personB,
    this.sinceYear,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<String>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['person_a'] = Variable<String>(personA);
    map['person_b'] = Variable<String>(personB);
    if (!nullToAbsent || sinceYear != null) {
      map['since_year'] = Variable<int>(sinceYear);
    }
    return map;
  }

  FriendshipsCompanion toCompanion(bool nullToAbsent) {
    return FriendshipsCompanion(
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      id: Value(id),
      personA: Value(personA),
      personB: Value(personB),
      sinceYear: sinceYear == null && nullToAbsent ? const Value.absent() : Value(sinceYear),
    );
  }

  factory FriendshipRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FriendshipRow(
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      id: serializer.fromJson<String>(json['id']),
      personA: serializer.fromJson<String>(json['personA']),
      personB: serializer.fromJson<String>(json['personB']),
      sinceYear: serializer.fromJson<int?>(json['sinceYear']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<String>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'personA': serializer.toJson<String>(personA),
      'personB': serializer.toJson<String>(personB),
      'sinceYear': serializer.toJson<int?>(sinceYear),
    };
  }

  FriendshipRow copyWith({
    String? updatedAt,
    String? updatedBy,
    String? id,
    String? personA,
    String? personB,
    Value<int?> sinceYear = const Value.absent(),
  }) => FriendshipRow(
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    personA: personA ?? this.personA,
    personB: personB ?? this.personB,
    sinceYear: sinceYear.present ? sinceYear.value : this.sinceYear,
  );
  FriendshipRow copyWithCompanion(FriendshipsCompanion data) {
    return FriendshipRow(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      personA: data.personA.present ? data.personA.value : this.personA,
      personB: data.personB.present ? data.personB.value : this.personB,
      sinceYear: data.sinceYear.present ? data.sinceYear.value : this.sinceYear,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FriendshipRow(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('personA: $personA, ')
          ..write('personB: $personB, ')
          ..write('sinceYear: $sinceYear')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(updatedAt, updatedBy, id, personA, personB, sinceYear);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FriendshipRow &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.personA == this.personA &&
          other.personB == this.personB &&
          other.sinceYear == this.sinceYear);
}

class FriendshipsCompanion extends UpdateCompanion<FriendshipRow> {
  final Value<String> updatedAt;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> personA;
  final Value<String> personB;
  final Value<int?> sinceYear;
  final Value<int> rowid;
  const FriendshipsCompanion({
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.personA = const Value.absent(),
    this.personB = const Value.absent(),
    this.sinceYear = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FriendshipsCompanion.insert({
    required String updatedAt,
    required String updatedBy,
    required String id,
    required String personA,
    required String personB,
    this.sinceYear = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       id = Value(id),
       personA = Value(personA),
       personB = Value(personB);
  static Insertable<FriendshipRow> custom({
    Expression<String>? updatedAt,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? personA,
    Expression<String>? personB,
    Expression<int>? sinceYear,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (personA != null) 'person_a': personA,
      if (personB != null) 'person_b': personB,
      if (sinceYear != null) 'since_year': sinceYear,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FriendshipsCompanion copyWith({
    Value<String>? updatedAt,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? personA,
    Value<String>? personB,
    Value<int?>? sinceYear,
    Value<int>? rowid,
  }) {
    return FriendshipsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      personA: personA ?? this.personA,
      personB: personB ?? this.personB,
      sinceYear: sinceYear ?? this.sinceYear,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (personA.present) {
      map['person_a'] = Variable<String>(personA.value);
    }
    if (personB.present) {
      map['person_b'] = Variable<String>(personB.value);
    }
    if (sinceYear.present) {
      map['since_year'] = Variable<int>(sinceYear.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FriendshipsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('personA: $personA, ')
          ..write('personB: $personB, ')
          ..write('sinceYear: $sinceYear, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhotosTable extends Photos with TableInfo<$PhotosTable, PhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta('fileName');
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta('takenAt');
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta('importedAt');
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _driveFileIdMeta = const VerificationMeta('driveFileId');
  @override
  late final GeneratedColumn<String> driveFileId = GeneratedColumn<String>(
    'drive_file_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _facesScannedMeta = const VerificationMeta('facesScanned');
  @override
  late final GeneratedColumn<bool> facesScanned = GeneratedColumn<bool>(
    'faces_scanned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("faces_scanned" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    updatedBy,
    id,
    sha256,
    fileName,
    takenAt,
    width,
    height,
    importedAt,
    title,
    driveFileId,
    facesScanned,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photos';
  @override
  VerificationContext validateIntegrity(Insertable<PhotoRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(_sha256Meta, sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta));
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('file_name')) {
      context.handle(_fileNameMeta, fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta));
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(_takenAtMeta, takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta));
    }
    if (data.containsKey('width')) {
      context.handle(_widthMeta, width.isAcceptableOrUnknown(data['width']!, _widthMeta));
    }
    if (data.containsKey('height')) {
      context.handle(_heightMeta, height.isAcceptableOrUnknown(data['height']!, _heightMeta));
    }
    if (data.containsKey('imported_at')) {
      context.handle(_importedAtMeta, importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta));
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('drive_file_id')) {
      context.handle(_driveFileIdMeta, driveFileId.isAcceptableOrUnknown(data['drive_file_id']!, _driveFileIdMeta));
    }
    if (data.containsKey('faces_scanned')) {
      context.handle(_facesScannedMeta, facesScanned.isAcceptableOrUnknown(data['faces_scanned']!, _facesScannedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhotoRow(
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      sha256: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}sha256'])!,
      fileName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}file_name'])!,
      takenAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}taken_at']),
      width: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}width']),
      height: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}height']),
      importedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}imported_at'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      driveFileId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}drive_file_id']),
      facesScanned: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}faces_scanned'])!,
    );
  }

  @override
  $PhotosTable createAlias(String alias) {
    return $PhotosTable(attachedDatabase, alias);
  }
}

class PhotoRow extends DataClass implements Insertable<PhotoRow> {
  final String updatedAt;
  final String updatedBy;
  final String id;
  final String sha256;
  final String fileName;
  final DateTime? takenAt;
  final int? width;
  final int? height;
  final DateTime importedAt;
  final String title;
  final String? driveFileId;
  final bool facesScanned;
  const PhotoRow({
    required this.updatedAt,
    required this.updatedBy,
    required this.id,
    required this.sha256,
    required this.fileName,
    this.takenAt,
    this.width,
    this.height,
    required this.importedAt,
    required this.title,
    this.driveFileId,
    required this.facesScanned,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<String>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['sha256'] = Variable<String>(sha256);
    map['file_name'] = Variable<String>(fileName);
    if (!nullToAbsent || takenAt != null) {
      map['taken_at'] = Variable<DateTime>(takenAt);
    }
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    map['imported_at'] = Variable<DateTime>(importedAt);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || driveFileId != null) {
      map['drive_file_id'] = Variable<String>(driveFileId);
    }
    map['faces_scanned'] = Variable<bool>(facesScanned);
    return map;
  }

  PhotosCompanion toCompanion(bool nullToAbsent) {
    return PhotosCompanion(
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      id: Value(id),
      sha256: Value(sha256),
      fileName: Value(fileName),
      takenAt: takenAt == null && nullToAbsent ? const Value.absent() : Value(takenAt),
      width: width == null && nullToAbsent ? const Value.absent() : Value(width),
      height: height == null && nullToAbsent ? const Value.absent() : Value(height),
      importedAt: Value(importedAt),
      title: Value(title),
      driveFileId: driveFileId == null && nullToAbsent ? const Value.absent() : Value(driveFileId),
      facesScanned: Value(facesScanned),
    );
  }

  factory PhotoRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhotoRow(
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      id: serializer.fromJson<String>(json['id']),
      sha256: serializer.fromJson<String>(json['sha256']),
      fileName: serializer.fromJson<String>(json['fileName']),
      takenAt: serializer.fromJson<DateTime?>(json['takenAt']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
      title: serializer.fromJson<String>(json['title']),
      driveFileId: serializer.fromJson<String?>(json['driveFileId']),
      facesScanned: serializer.fromJson<bool>(json['facesScanned']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<String>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'sha256': serializer.toJson<String>(sha256),
      'fileName': serializer.toJson<String>(fileName),
      'takenAt': serializer.toJson<DateTime?>(takenAt),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'importedAt': serializer.toJson<DateTime>(importedAt),
      'title': serializer.toJson<String>(title),
      'driveFileId': serializer.toJson<String?>(driveFileId),
      'facesScanned': serializer.toJson<bool>(facesScanned),
    };
  }

  PhotoRow copyWith({
    String? updatedAt,
    String? updatedBy,
    String? id,
    String? sha256,
    String? fileName,
    Value<DateTime?> takenAt = const Value.absent(),
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
    DateTime? importedAt,
    String? title,
    Value<String?> driveFileId = const Value.absent(),
    bool? facesScanned,
  }) => PhotoRow(
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    sha256: sha256 ?? this.sha256,
    fileName: fileName ?? this.fileName,
    takenAt: takenAt.present ? takenAt.value : this.takenAt,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
    importedAt: importedAt ?? this.importedAt,
    title: title ?? this.title,
    driveFileId: driveFileId.present ? driveFileId.value : this.driveFileId,
    facesScanned: facesScanned ?? this.facesScanned,
  );
  PhotoRow copyWithCompanion(PhotosCompanion data) {
    return PhotoRow(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      importedAt: data.importedAt.present ? data.importedAt.value : this.importedAt,
      title: data.title.present ? data.title.value : this.title,
      driveFileId: data.driveFileId.present ? data.driveFileId.value : this.driveFileId,
      facesScanned: data.facesScanned.present ? data.facesScanned.value : this.facesScanned,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhotoRow(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('sha256: $sha256, ')
          ..write('fileName: $fileName, ')
          ..write('takenAt: $takenAt, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('importedAt: $importedAt, ')
          ..write('title: $title, ')
          ..write('driveFileId: $driveFileId, ')
          ..write('facesScanned: $facesScanned')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(updatedAt, updatedBy, id, sha256, fileName, takenAt, width, height, importedAt, title, driveFileId, facesScanned);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhotoRow &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.sha256 == this.sha256 &&
          other.fileName == this.fileName &&
          other.takenAt == this.takenAt &&
          other.width == this.width &&
          other.height == this.height &&
          other.importedAt == this.importedAt &&
          other.title == this.title &&
          other.driveFileId == this.driveFileId &&
          other.facesScanned == this.facesScanned);
}

class PhotosCompanion extends UpdateCompanion<PhotoRow> {
  final Value<String> updatedAt;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> sha256;
  final Value<String> fileName;
  final Value<DateTime?> takenAt;
  final Value<int?> width;
  final Value<int?> height;
  final Value<DateTime> importedAt;
  final Value<String> title;
  final Value<String?> driveFileId;
  final Value<bool> facesScanned;
  final Value<int> rowid;
  const PhotosCompanion({
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.fileName = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.driveFileId = const Value.absent(),
    this.facesScanned = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhotosCompanion.insert({
    required String updatedAt,
    required String updatedBy,
    required String id,
    required String sha256,
    required String fileName,
    this.takenAt = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    required DateTime importedAt,
    this.title = const Value.absent(),
    this.driveFileId = const Value.absent(),
    this.facesScanned = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       id = Value(id),
       sha256 = Value(sha256),
       fileName = Value(fileName),
       importedAt = Value(importedAt);
  static Insertable<PhotoRow> custom({
    Expression<String>? updatedAt,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? sha256,
    Expression<String>? fileName,
    Expression<DateTime>? takenAt,
    Expression<int>? width,
    Expression<int>? height,
    Expression<DateTime>? importedAt,
    Expression<String>? title,
    Expression<String>? driveFileId,
    Expression<bool>? facesScanned,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (sha256 != null) 'sha256': sha256,
      if (fileName != null) 'file_name': fileName,
      if (takenAt != null) 'taken_at': takenAt,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (importedAt != null) 'imported_at': importedAt,
      if (title != null) 'title': title,
      if (driveFileId != null) 'drive_file_id': driveFileId,
      if (facesScanned != null) 'faces_scanned': facesScanned,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhotosCompanion copyWith({
    Value<String>? updatedAt,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? sha256,
    Value<String>? fileName,
    Value<DateTime?>? takenAt,
    Value<int?>? width,
    Value<int?>? height,
    Value<DateTime>? importedAt,
    Value<String>? title,
    Value<String?>? driveFileId,
    Value<bool>? facesScanned,
    Value<int>? rowid,
  }) {
    return PhotosCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      sha256: sha256 ?? this.sha256,
      fileName: fileName ?? this.fileName,
      takenAt: takenAt ?? this.takenAt,
      width: width ?? this.width,
      height: height ?? this.height,
      importedAt: importedAt ?? this.importedAt,
      title: title ?? this.title,
      driveFileId: driveFileId ?? this.driveFileId,
      facesScanned: facesScanned ?? this.facesScanned,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (driveFileId.present) {
      map['drive_file_id'] = Variable<String>(driveFileId.value);
    }
    if (facesScanned.present) {
      map['faces_scanned'] = Variable<bool>(facesScanned.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhotosCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('sha256: $sha256, ')
          ..write('fileName: $fileName, ')
          ..write('takenAt: $takenAt, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('importedAt: $importedAt, ')
          ..write('title: $title, ')
          ..write('driveFileId: $driveFileId, ')
          ..write('facesScanned: $facesScanned, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlbumsTable extends Albums with TableInfo<$AlbumsTable, AlbumRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlbumsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [updatedAt, updatedBy, id, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'albums';
  @override
  VerificationContext validateIntegrity(Insertable<AlbumRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlbumRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlbumRow(
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $AlbumsTable createAlias(String alias) {
    return $AlbumsTable(attachedDatabase, alias);
  }
}

class AlbumRow extends DataClass implements Insertable<AlbumRow> {
  final String updatedAt;
  final String updatedBy;
  final String id;
  final String name;
  final DateTime createdAt;
  const AlbumRow({required this.updatedAt, required this.updatedBy, required this.id, required this.name, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<String>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AlbumsCompanion toCompanion(bool nullToAbsent) {
    return AlbumsCompanion(
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory AlbumRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlbumRow(
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<String>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AlbumRow copyWith({String? updatedAt, String? updatedBy, String? id, String? name, DateTime? createdAt}) => AlbumRow(
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
  );
  AlbumRow copyWithCompanion(AlbumsCompanion data) {
    return AlbumRow(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlbumRow(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(updatedAt, updatedBy, id, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlbumRow &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class AlbumsCompanion extends UpdateCompanion<AlbumRow> {
  final Value<String> updatedAt;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AlbumsCompanion({
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumsCompanion.insert({
    required String updatedAt,
    required String updatedBy,
    required String id,
    required String name,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<AlbumRow> custom({
    Expression<String>? updatedAt,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumsCompanion copyWith({
    Value<String>? updatedAt,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AlbumsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlbumPhotosTable extends AlbumPhotos with TableInfo<$AlbumPhotosTable, AlbumPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlbumPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _albumIdMeta = const VerificationMeta('albumId');
  @override
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES albums (id)'),
  );
  static const VerificationMeta _photoIdMeta = const VerificationMeta('photoId');
  @override
  late final GeneratedColumn<String> photoId = GeneratedColumn<String>(
    'photo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES photos (id)'),
  );
  @override
  List<GeneratedColumn> get $columns => [updatedAt, updatedBy, albumId, photoId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'album_photos';
  @override
  VerificationContext validateIntegrity(Insertable<AlbumPhotoRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('album_id')) {
      context.handle(_albumIdMeta, albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta));
    } else if (isInserting) {
      context.missing(_albumIdMeta);
    }
    if (data.containsKey('photo_id')) {
      context.handle(_photoIdMeta, photoId.isAcceptableOrUnknown(data['photo_id']!, _photoIdMeta));
    } else if (isInserting) {
      context.missing(_photoIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {albumId, photoId};
  @override
  AlbumPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlbumPhotoRow(
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      albumId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}album_id'])!,
      photoId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}photo_id'])!,
    );
  }

  @override
  $AlbumPhotosTable createAlias(String alias) {
    return $AlbumPhotosTable(attachedDatabase, alias);
  }
}

class AlbumPhotoRow extends DataClass implements Insertable<AlbumPhotoRow> {
  final String updatedAt;
  final String updatedBy;
  final String albumId;
  final String photoId;
  const AlbumPhotoRow({required this.updatedAt, required this.updatedBy, required this.albumId, required this.photoId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<String>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['album_id'] = Variable<String>(albumId);
    map['photo_id'] = Variable<String>(photoId);
    return map;
  }

  AlbumPhotosCompanion toCompanion(bool nullToAbsent) {
    return AlbumPhotosCompanion(updatedAt: Value(updatedAt), updatedBy: Value(updatedBy), albumId: Value(albumId), photoId: Value(photoId));
  }

  factory AlbumPhotoRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlbumPhotoRow(
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      albumId: serializer.fromJson<String>(json['albumId']),
      photoId: serializer.fromJson<String>(json['photoId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<String>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'albumId': serializer.toJson<String>(albumId),
      'photoId': serializer.toJson<String>(photoId),
    };
  }

  AlbumPhotoRow copyWith({String? updatedAt, String? updatedBy, String? albumId, String? photoId}) => AlbumPhotoRow(
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    albumId: albumId ?? this.albumId,
    photoId: photoId ?? this.photoId,
  );
  AlbumPhotoRow copyWithCompanion(AlbumPhotosCompanion data) {
    return AlbumPhotoRow(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlbumPhotoRow(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('albumId: $albumId, ')
          ..write('photoId: $photoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(updatedAt, updatedBy, albumId, photoId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlbumPhotoRow &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.albumId == this.albumId &&
          other.photoId == this.photoId);
}

class AlbumPhotosCompanion extends UpdateCompanion<AlbumPhotoRow> {
  final Value<String> updatedAt;
  final Value<String> updatedBy;
  final Value<String> albumId;
  final Value<String> photoId;
  final Value<int> rowid;
  const AlbumPhotosCompanion({
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.albumId = const Value.absent(),
    this.photoId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumPhotosCompanion.insert({
    required String updatedAt,
    required String updatedBy,
    required String albumId,
    required String photoId,
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       albumId = Value(albumId),
       photoId = Value(photoId);
  static Insertable<AlbumPhotoRow> custom({
    Expression<String>? updatedAt,
    Expression<String>? updatedBy,
    Expression<String>? albumId,
    Expression<String>? photoId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (albumId != null) 'album_id': albumId,
      if (photoId != null) 'photo_id': photoId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumPhotosCompanion copyWith({
    Value<String>? updatedAt,
    Value<String>? updatedBy,
    Value<String>? albumId,
    Value<String>? photoId,
    Value<int>? rowid,
  }) {
    return AlbumPhotosCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      albumId: albumId ?? this.albumId,
      photoId: photoId ?? this.photoId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (photoId.present) {
      map['photo_id'] = Variable<String>(photoId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumPhotosCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('albumId: $albumId, ')
          ..write('photoId: $photoId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FacesTable extends Faces with TableInfo<$FacesTable, FaceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FacesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoIdMeta = const VerificationMeta('photoId');
  @override
  late final GeneratedColumn<String> photoId = GeneratedColumn<String>(
    'photo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES photos (id)'),
  );
  static const VerificationMeta _boxXMeta = const VerificationMeta('boxX');
  @override
  late final GeneratedColumn<double> boxX = GeneratedColumn<double>(
    'box_x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _boxYMeta = const VerificationMeta('boxY');
  @override
  late final GeneratedColumn<double> boxY = GeneratedColumn<double>(
    'box_y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _boxWMeta = const VerificationMeta('boxW');
  @override
  late final GeneratedColumn<double> boxW = GeneratedColumn<double>(
    'box_w',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _boxHMeta = const VerificationMeta('boxH');
  @override
  late final GeneratedColumn<double> boxH = GeneratedColumn<double>(
    'box_h',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta('personId');
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES people (id)'),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('detected'),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('mlkit'),
  );
  @override
  List<GeneratedColumn> get $columns => [updatedAt, updatedBy, id, photoId, boxX, boxY, boxW, boxH, personId, state, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'faces';
  @override
  VerificationContext validateIntegrity(Insertable<FaceRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('photo_id')) {
      context.handle(_photoIdMeta, photoId.isAcceptableOrUnknown(data['photo_id']!, _photoIdMeta));
    } else if (isInserting) {
      context.missing(_photoIdMeta);
    }
    if (data.containsKey('box_x')) {
      context.handle(_boxXMeta, boxX.isAcceptableOrUnknown(data['box_x']!, _boxXMeta));
    } else if (isInserting) {
      context.missing(_boxXMeta);
    }
    if (data.containsKey('box_y')) {
      context.handle(_boxYMeta, boxY.isAcceptableOrUnknown(data['box_y']!, _boxYMeta));
    } else if (isInserting) {
      context.missing(_boxYMeta);
    }
    if (data.containsKey('box_w')) {
      context.handle(_boxWMeta, boxW.isAcceptableOrUnknown(data['box_w']!, _boxWMeta));
    } else if (isInserting) {
      context.missing(_boxWMeta);
    }
    if (data.containsKey('box_h')) {
      context.handle(_boxHMeta, boxH.isAcceptableOrUnknown(data['box_h']!, _boxHMeta));
    } else if (isInserting) {
      context.missing(_boxHMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(_personIdMeta, personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta));
    }
    if (data.containsKey('state')) {
      context.handle(_stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FaceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FaceRow(
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      photoId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}photo_id'])!,
      boxX: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}box_x'])!,
      boxY: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}box_y'])!,
      boxW: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}box_w'])!,
      boxH: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}box_h'])!,
      personId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}person_id']),
      state: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      source: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
    );
  }

  @override
  $FacesTable createAlias(String alias) {
    return $FacesTable(attachedDatabase, alias);
  }
}

class FaceRow extends DataClass implements Insertable<FaceRow> {
  final String updatedAt;
  final String updatedBy;
  final String id;
  final String photoId;
  final double boxX;
  final double boxY;
  final double boxW;
  final double boxH;
  final String? personId;
  final String state;
  final String source;
  const FaceRow({
    required this.updatedAt,
    required this.updatedBy,
    required this.id,
    required this.photoId,
    required this.boxX,
    required this.boxY,
    required this.boxW,
    required this.boxH,
    this.personId,
    required this.state,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<String>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['photo_id'] = Variable<String>(photoId);
    map['box_x'] = Variable<double>(boxX);
    map['box_y'] = Variable<double>(boxY);
    map['box_w'] = Variable<double>(boxW);
    map['box_h'] = Variable<double>(boxH);
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    map['state'] = Variable<String>(state);
    map['source'] = Variable<String>(source);
    return map;
  }

  FacesCompanion toCompanion(bool nullToAbsent) {
    return FacesCompanion(
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      id: Value(id),
      photoId: Value(photoId),
      boxX: Value(boxX),
      boxY: Value(boxY),
      boxW: Value(boxW),
      boxH: Value(boxH),
      personId: personId == null && nullToAbsent ? const Value.absent() : Value(personId),
      state: Value(state),
      source: Value(source),
    );
  }

  factory FaceRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FaceRow(
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      id: serializer.fromJson<String>(json['id']),
      photoId: serializer.fromJson<String>(json['photoId']),
      boxX: serializer.fromJson<double>(json['boxX']),
      boxY: serializer.fromJson<double>(json['boxY']),
      boxW: serializer.fromJson<double>(json['boxW']),
      boxH: serializer.fromJson<double>(json['boxH']),
      personId: serializer.fromJson<String?>(json['personId']),
      state: serializer.fromJson<String>(json['state']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<String>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'photoId': serializer.toJson<String>(photoId),
      'boxX': serializer.toJson<double>(boxX),
      'boxY': serializer.toJson<double>(boxY),
      'boxW': serializer.toJson<double>(boxW),
      'boxH': serializer.toJson<double>(boxH),
      'personId': serializer.toJson<String?>(personId),
      'state': serializer.toJson<String>(state),
      'source': serializer.toJson<String>(source),
    };
  }

  FaceRow copyWith({
    String? updatedAt,
    String? updatedBy,
    String? id,
    String? photoId,
    double? boxX,
    double? boxY,
    double? boxW,
    double? boxH,
    Value<String?> personId = const Value.absent(),
    String? state,
    String? source,
  }) => FaceRow(
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    photoId: photoId ?? this.photoId,
    boxX: boxX ?? this.boxX,
    boxY: boxY ?? this.boxY,
    boxW: boxW ?? this.boxW,
    boxH: boxH ?? this.boxH,
    personId: personId.present ? personId.value : this.personId,
    state: state ?? this.state,
    source: source ?? this.source,
  );
  FaceRow copyWithCompanion(FacesCompanion data) {
    return FaceRow(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
      boxX: data.boxX.present ? data.boxX.value : this.boxX,
      boxY: data.boxY.present ? data.boxY.value : this.boxY,
      boxW: data.boxW.present ? data.boxW.value : this.boxW,
      boxH: data.boxH.present ? data.boxH.value : this.boxH,
      personId: data.personId.present ? data.personId.value : this.personId,
      state: data.state.present ? data.state.value : this.state,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FaceRow(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('photoId: $photoId, ')
          ..write('boxX: $boxX, ')
          ..write('boxY: $boxY, ')
          ..write('boxW: $boxW, ')
          ..write('boxH: $boxH, ')
          ..write('personId: $personId, ')
          ..write('state: $state, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(updatedAt, updatedBy, id, photoId, boxX, boxY, boxW, boxH, personId, state, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FaceRow &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.photoId == this.photoId &&
          other.boxX == this.boxX &&
          other.boxY == this.boxY &&
          other.boxW == this.boxW &&
          other.boxH == this.boxH &&
          other.personId == this.personId &&
          other.state == this.state &&
          other.source == this.source);
}

class FacesCompanion extends UpdateCompanion<FaceRow> {
  final Value<String> updatedAt;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> photoId;
  final Value<double> boxX;
  final Value<double> boxY;
  final Value<double> boxW;
  final Value<double> boxH;
  final Value<String?> personId;
  final Value<String> state;
  final Value<String> source;
  final Value<int> rowid;
  const FacesCompanion({
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.photoId = const Value.absent(),
    this.boxX = const Value.absent(),
    this.boxY = const Value.absent(),
    this.boxW = const Value.absent(),
    this.boxH = const Value.absent(),
    this.personId = const Value.absent(),
    this.state = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FacesCompanion.insert({
    required String updatedAt,
    required String updatedBy,
    required String id,
    required String photoId,
    required double boxX,
    required double boxY,
    required double boxW,
    required double boxH,
    this.personId = const Value.absent(),
    this.state = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       id = Value(id),
       photoId = Value(photoId),
       boxX = Value(boxX),
       boxY = Value(boxY),
       boxW = Value(boxW),
       boxH = Value(boxH);
  static Insertable<FaceRow> custom({
    Expression<String>? updatedAt,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? photoId,
    Expression<double>? boxX,
    Expression<double>? boxY,
    Expression<double>? boxW,
    Expression<double>? boxH,
    Expression<String>? personId,
    Expression<String>? state,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (photoId != null) 'photo_id': photoId,
      if (boxX != null) 'box_x': boxX,
      if (boxY != null) 'box_y': boxY,
      if (boxW != null) 'box_w': boxW,
      if (boxH != null) 'box_h': boxH,
      if (personId != null) 'person_id': personId,
      if (state != null) 'state': state,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FacesCompanion copyWith({
    Value<String>? updatedAt,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? photoId,
    Value<double>? boxX,
    Value<double>? boxY,
    Value<double>? boxW,
    Value<double>? boxH,
    Value<String?>? personId,
    Value<String>? state,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return FacesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      photoId: photoId ?? this.photoId,
      boxX: boxX ?? this.boxX,
      boxY: boxY ?? this.boxY,
      boxW: boxW ?? this.boxW,
      boxH: boxH ?? this.boxH,
      personId: personId ?? this.personId,
      state: state ?? this.state,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (photoId.present) {
      map['photo_id'] = Variable<String>(photoId.value);
    }
    if (boxX.present) {
      map['box_x'] = Variable<double>(boxX.value);
    }
    if (boxY.present) {
      map['box_y'] = Variable<double>(boxY.value);
    }
    if (boxW.present) {
      map['box_w'] = Variable<double>(boxW.value);
    }
    if (boxH.present) {
      map['box_h'] = Variable<double>(boxH.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FacesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('photoId: $photoId, ')
          ..write('boxX: $boxX, ')
          ..write('boxY: $boxY, ')
          ..write('boxW: $boxW, ')
          ..write('boxH: $boxH, ')
          ..write('personId: $personId, ')
          ..write('state: $state, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RelationOverridesTable extends RelationOverrides with TableInfo<$RelationOverridesTable, RelationOverrideRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelationOverridesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta('personId');
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES people (id)'),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta('language');
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [updatedAt, updatedBy, personId, language, label];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relation_overrides';
  @override
  VerificationContext validateIntegrity(Insertable<RelationOverrideRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(_personIdMeta, personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta));
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('language')) {
      context.handle(_languageMeta, language.isAcceptableOrUnknown(data['language']!, _languageMeta));
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('label')) {
      context.handle(_labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {personId, language};
  @override
  RelationOverrideRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RelationOverrideRow(
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      personId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}person_id'])!,
      language: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}language'])!,
      label: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}label'])!,
    );
  }

  @override
  $RelationOverridesTable createAlias(String alias) {
    return $RelationOverridesTable(attachedDatabase, alias);
  }
}

class RelationOverrideRow extends DataClass implements Insertable<RelationOverrideRow> {
  final String updatedAt;
  final String updatedBy;
  final String personId;
  final String language;
  final String label;
  const RelationOverrideRow({
    required this.updatedAt,
    required this.updatedBy,
    required this.personId,
    required this.language,
    required this.label,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<String>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['person_id'] = Variable<String>(personId);
    map['language'] = Variable<String>(language);
    map['label'] = Variable<String>(label);
    return map;
  }

  RelationOverridesCompanion toCompanion(bool nullToAbsent) {
    return RelationOverridesCompanion(
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      personId: Value(personId),
      language: Value(language),
      label: Value(label),
    );
  }

  factory RelationOverrideRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RelationOverrideRow(
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      personId: serializer.fromJson<String>(json['personId']),
      language: serializer.fromJson<String>(json['language']),
      label: serializer.fromJson<String>(json['label']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<String>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'personId': serializer.toJson<String>(personId),
      'language': serializer.toJson<String>(language),
      'label': serializer.toJson<String>(label),
    };
  }

  RelationOverrideRow copyWith({String? updatedAt, String? updatedBy, String? personId, String? language, String? label}) =>
      RelationOverrideRow(
        updatedAt: updatedAt ?? this.updatedAt,
        updatedBy: updatedBy ?? this.updatedBy,
        personId: personId ?? this.personId,
        language: language ?? this.language,
        label: label ?? this.label,
      );
  RelationOverrideRow copyWithCompanion(RelationOverridesCompanion data) {
    return RelationOverrideRow(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      personId: data.personId.present ? data.personId.value : this.personId,
      language: data.language.present ? data.language.value : this.language,
      label: data.label.present ? data.label.value : this.label,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RelationOverrideRow(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('personId: $personId, ')
          ..write('language: $language, ')
          ..write('label: $label')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(updatedAt, updatedBy, personId, language, label);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RelationOverrideRow &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.personId == this.personId &&
          other.language == this.language &&
          other.label == this.label);
}

class RelationOverridesCompanion extends UpdateCompanion<RelationOverrideRow> {
  final Value<String> updatedAt;
  final Value<String> updatedBy;
  final Value<String> personId;
  final Value<String> language;
  final Value<String> label;
  final Value<int> rowid;
  const RelationOverridesCompanion({
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.personId = const Value.absent(),
    this.language = const Value.absent(),
    this.label = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RelationOverridesCompanion.insert({
    required String updatedAt,
    required String updatedBy,
    required String personId,
    required String language,
    required String label,
    this.rowid = const Value.absent(),
  }) : updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       personId = Value(personId),
       language = Value(language),
       label = Value(label);
  static Insertable<RelationOverrideRow> custom({
    Expression<String>? updatedAt,
    Expression<String>? updatedBy,
    Expression<String>? personId,
    Expression<String>? language,
    Expression<String>? label,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (personId != null) 'person_id': personId,
      if (language != null) 'language': language,
      if (label != null) 'label': label,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RelationOverridesCompanion copyWith({
    Value<String>? updatedAt,
    Value<String>? updatedBy,
    Value<String>? personId,
    Value<String>? language,
    Value<String>? label,
    Value<int>? rowid,
  }) {
    return RelationOverridesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      personId: personId ?? this.personId,
      language: language ?? this.language,
      label: label ?? this.label,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelationOverridesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('personId: $personId, ')
          ..write('language: $language, ')
          ..write('label: $label, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppMetaTable extends AppMeta with TableInfo<$AppMetaTable, MetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(Insertable<MetaRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  MetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaRow(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class MetaRow extends DataClass implements Insertable<MetaRow> {
  final String key;
  final String value;
  const MetaRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(key: Value(key), value: Value(value));
  }

  factory MetaRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaRow(key: serializer.fromJson<String>(json['key']), value: serializer.fromJson<String>(json['value']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key), 'value': serializer.toJson<String>(value)};
  }

  MetaRow copyWith({String? key, String? value}) => MetaRow(key: key ?? this.key, value: value ?? this.value);
  MetaRow copyWithCompanion(AppMetaCompanion data) {
    return MetaRow(key: data.key.present ? data.key.value : this.key, value: data.value.present ? data.value.value : this.value);
  }

  @override
  String toString() {
    return (StringBuffer('MetaRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) => identical(this, other) || (other is MetaRow && other.key == this.key && other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<MetaRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({this.key = const Value.absent(), this.value = const Value.absent(), this.rowid = const Value.absent()});
  AppMetaCompanion.insert({required String key, required String value, this.rowid = const Value.absent()})
    : key = Value(key),
      value = Value(value);
  static Insertable<MetaRow> custom({Expression<String>? key, Expression<String>? value, Expression<int>? rowid}) {
    return RawValuesInsertable({if (key != null) 'key': key, if (value != null) 'value': value, if (rowid != null) 'rowid': rowid});
  }

  AppMetaCompanion copyWith({Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return AppMetaCompanion(key: key ?? this.key, value: value ?? this.value, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChangeLogTable extends ChangeLog with TableInfo<$ChangeLogTable, ChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChangeLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowKeyMeta = const VerificationMeta('rowKey');
  @override
  late final GeneratedColumn<String> rowKey = GeneratedColumn<String>(
    'row_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldsMeta = const VerificationMeta('fields');
  @override
  late final GeneratedColumn<String> fields = GeneratedColumn<String>(
    'fields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pushedMeta = const VerificationMeta('pushed');
  @override
  late final GeneratedColumn<bool> pushed = GeneratedColumn<bool>(
    'pushed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("pushed" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [seq, entity, rowKey, op, fields, hlc, deviceId, pushed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'change_log';
  @override
  VerificationContext validateIntegrity(Insertable<ChangeRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(_seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    }
    if (data.containsKey('entity')) {
      context.handle(_entityMeta, entity.isAcceptableOrUnknown(data['entity']!, _entityMeta));
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('row_key')) {
      context.handle(_rowKeyMeta, rowKey.isAcceptableOrUnknown(data['row_key']!, _rowKeyMeta));
    } else if (isInserting) {
      context.missing(_rowKeyMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('fields')) {
      context.handle(_fieldsMeta, fields.isAcceptableOrUnknown(data['fields']!, _fieldsMeta));
    } else if (isInserting) {
      context.missing(_fieldsMeta);
    }
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta, deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('pushed')) {
      context.handle(_pushedMeta, pushed.isAcceptableOrUnknown(data['pushed']!, _pushedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  ChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChangeRow(
      seq: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      entity: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}entity'])!,
      rowKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}row_key'])!,
      op: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}op'])!,
      fields: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}fields'])!,
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deviceId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      pushed: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}pushed'])!,
    );
  }

  @override
  $ChangeLogTable createAlias(String alias) {
    return $ChangeLogTable(attachedDatabase, alias);
  }
}

class ChangeRow extends DataClass implements Insertable<ChangeRow> {
  final int seq;
  final String entity;
  final String rowKey;
  final String op;
  final String fields;
  final String hlc;
  final String deviceId;
  final bool pushed;
  const ChangeRow({
    required this.seq,
    required this.entity,
    required this.rowKey,
    required this.op,
    required this.fields,
    required this.hlc,
    required this.deviceId,
    required this.pushed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['entity'] = Variable<String>(entity);
    map['row_key'] = Variable<String>(rowKey);
    map['op'] = Variable<String>(op);
    map['fields'] = Variable<String>(fields);
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    map['pushed'] = Variable<bool>(pushed);
    return map;
  }

  ChangeLogCompanion toCompanion(bool nullToAbsent) {
    return ChangeLogCompanion(
      seq: Value(seq),
      entity: Value(entity),
      rowKey: Value(rowKey),
      op: Value(op),
      fields: Value(fields),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
      pushed: Value(pushed),
    );
  }

  factory ChangeRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChangeRow(
      seq: serializer.fromJson<int>(json['seq']),
      entity: serializer.fromJson<String>(json['entity']),
      rowKey: serializer.fromJson<String>(json['rowKey']),
      op: serializer.fromJson<String>(json['op']),
      fields: serializer.fromJson<String>(json['fields']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      pushed: serializer.fromJson<bool>(json['pushed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'entity': serializer.toJson<String>(entity),
      'rowKey': serializer.toJson<String>(rowKey),
      'op': serializer.toJson<String>(op),
      'fields': serializer.toJson<String>(fields),
      'hlc': serializer.toJson<String>(hlc),
      'deviceId': serializer.toJson<String>(deviceId),
      'pushed': serializer.toJson<bool>(pushed),
    };
  }

  ChangeRow copyWith({int? seq, String? entity, String? rowKey, String? op, String? fields, String? hlc, String? deviceId, bool? pushed}) =>
      ChangeRow(
        seq: seq ?? this.seq,
        entity: entity ?? this.entity,
        rowKey: rowKey ?? this.rowKey,
        op: op ?? this.op,
        fields: fields ?? this.fields,
        hlc: hlc ?? this.hlc,
        deviceId: deviceId ?? this.deviceId,
        pushed: pushed ?? this.pushed,
      );
  ChangeRow copyWithCompanion(ChangeLogCompanion data) {
    return ChangeRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      entity: data.entity.present ? data.entity.value : this.entity,
      rowKey: data.rowKey.present ? data.rowKey.value : this.rowKey,
      op: data.op.present ? data.op.value : this.op,
      fields: data.fields.present ? data.fields.value : this.fields,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      pushed: data.pushed.present ? data.pushed.value : this.pushed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChangeRow(')
          ..write('seq: $seq, ')
          ..write('entity: $entity, ')
          ..write('rowKey: $rowKey, ')
          ..write('op: $op, ')
          ..write('fields: $fields, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('pushed: $pushed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, entity, rowKey, op, fields, hlc, deviceId, pushed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChangeRow &&
          other.seq == this.seq &&
          other.entity == this.entity &&
          other.rowKey == this.rowKey &&
          other.op == this.op &&
          other.fields == this.fields &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId &&
          other.pushed == this.pushed);
}

class ChangeLogCompanion extends UpdateCompanion<ChangeRow> {
  final Value<int> seq;
  final Value<String> entity;
  final Value<String> rowKey;
  final Value<String> op;
  final Value<String> fields;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<bool> pushed;
  const ChangeLogCompanion({
    this.seq = const Value.absent(),
    this.entity = const Value.absent(),
    this.rowKey = const Value.absent(),
    this.op = const Value.absent(),
    this.fields = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.pushed = const Value.absent(),
  });
  ChangeLogCompanion.insert({
    this.seq = const Value.absent(),
    required String entity,
    required String rowKey,
    required String op,
    required String fields,
    required String hlc,
    required String deviceId,
    this.pushed = const Value.absent(),
  }) : entity = Value(entity),
       rowKey = Value(rowKey),
       op = Value(op),
       fields = Value(fields),
       hlc = Value(hlc),
       deviceId = Value(deviceId);
  static Insertable<ChangeRow> custom({
    Expression<int>? seq,
    Expression<String>? entity,
    Expression<String>? rowKey,
    Expression<String>? op,
    Expression<String>? fields,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<bool>? pushed,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (entity != null) 'entity': entity,
      if (rowKey != null) 'row_key': rowKey,
      if (op != null) 'op': op,
      if (fields != null) 'fields': fields,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (pushed != null) 'pushed': pushed,
    });
  }

  ChangeLogCompanion copyWith({
    Value<int>? seq,
    Value<String>? entity,
    Value<String>? rowKey,
    Value<String>? op,
    Value<String>? fields,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<bool>? pushed,
  }) {
    return ChangeLogCompanion(
      seq: seq ?? this.seq,
      entity: entity ?? this.entity,
      rowKey: rowKey ?? this.rowKey,
      op: op ?? this.op,
      fields: fields ?? this.fields,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      pushed: pushed ?? this.pushed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (rowKey.present) {
      map['row_key'] = Variable<String>(rowKey.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (fields.present) {
      map['fields'] = Variable<String>(fields.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (pushed.present) {
      map['pushed'] = Variable<bool>(pushed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChangeLogCompanion(')
          ..write('seq: $seq, ')
          ..write('entity: $entity, ')
          ..write('rowKey: $rowKey, ')
          ..write('op: $op, ')
          ..write('fields: $fields, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('pushed: $pushed')
          ..write(')'))
        .toString();
  }
}

class $FieldClocksTable extends FieldClocks with TableInfo<$FieldClocksTable, FieldClockRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FieldClocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowKeyMeta = const VerificationMeta('rowKey');
  @override
  late final GeneratedColumn<String> rowKey = GeneratedColumn<String>(
    'row_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldMeta = const VerificationMeta('field');
  @override
  late final GeneratedColumn<String> field = GeneratedColumn<String>(
    'field',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [entity, rowKey, field, hlc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'field_clocks';
  @override
  VerificationContext validateIntegrity(Insertable<FieldClockRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity')) {
      context.handle(_entityMeta, entity.isAcceptableOrUnknown(data['entity']!, _entityMeta));
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('row_key')) {
      context.handle(_rowKeyMeta, rowKey.isAcceptableOrUnknown(data['row_key']!, _rowKeyMeta));
    } else if (isInserting) {
      context.missing(_rowKeyMeta);
    }
    if (data.containsKey('field')) {
      context.handle(_fieldMeta, field.isAcceptableOrUnknown(data['field']!, _fieldMeta));
    } else if (isInserting) {
      context.missing(_fieldMeta);
    }
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entity, rowKey, field};
  @override
  FieldClockRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FieldClockRow(
      entity: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}entity'])!,
      rowKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}row_key'])!,
      field: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}field'])!,
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
    );
  }

  @override
  $FieldClocksTable createAlias(String alias) {
    return $FieldClocksTable(attachedDatabase, alias);
  }
}

class FieldClockRow extends DataClass implements Insertable<FieldClockRow> {
  final String entity;
  final String rowKey;
  final String field;
  final String hlc;
  const FieldClockRow({required this.entity, required this.rowKey, required this.field, required this.hlc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity'] = Variable<String>(entity);
    map['row_key'] = Variable<String>(rowKey);
    map['field'] = Variable<String>(field);
    map['hlc'] = Variable<String>(hlc);
    return map;
  }

  FieldClocksCompanion toCompanion(bool nullToAbsent) {
    return FieldClocksCompanion(entity: Value(entity), rowKey: Value(rowKey), field: Value(field), hlc: Value(hlc));
  }

  factory FieldClockRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FieldClockRow(
      entity: serializer.fromJson<String>(json['entity']),
      rowKey: serializer.fromJson<String>(json['rowKey']),
      field: serializer.fromJson<String>(json['field']),
      hlc: serializer.fromJson<String>(json['hlc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entity': serializer.toJson<String>(entity),
      'rowKey': serializer.toJson<String>(rowKey),
      'field': serializer.toJson<String>(field),
      'hlc': serializer.toJson<String>(hlc),
    };
  }

  FieldClockRow copyWith({String? entity, String? rowKey, String? field, String? hlc}) =>
      FieldClockRow(entity: entity ?? this.entity, rowKey: rowKey ?? this.rowKey, field: field ?? this.field, hlc: hlc ?? this.hlc);
  FieldClockRow copyWithCompanion(FieldClocksCompanion data) {
    return FieldClockRow(
      entity: data.entity.present ? data.entity.value : this.entity,
      rowKey: data.rowKey.present ? data.rowKey.value : this.rowKey,
      field: data.field.present ? data.field.value : this.field,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FieldClockRow(')
          ..write('entity: $entity, ')
          ..write('rowKey: $rowKey, ')
          ..write('field: $field, ')
          ..write('hlc: $hlc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entity, rowKey, field, hlc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FieldClockRow &&
          other.entity == this.entity &&
          other.rowKey == this.rowKey &&
          other.field == this.field &&
          other.hlc == this.hlc);
}

class FieldClocksCompanion extends UpdateCompanion<FieldClockRow> {
  final Value<String> entity;
  final Value<String> rowKey;
  final Value<String> field;
  final Value<String> hlc;
  final Value<int> rowid;
  const FieldClocksCompanion({
    this.entity = const Value.absent(),
    this.rowKey = const Value.absent(),
    this.field = const Value.absent(),
    this.hlc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FieldClocksCompanion.insert({
    required String entity,
    required String rowKey,
    required String field,
    required String hlc,
    this.rowid = const Value.absent(),
  }) : entity = Value(entity),
       rowKey = Value(rowKey),
       field = Value(field),
       hlc = Value(hlc);
  static Insertable<FieldClockRow> custom({
    Expression<String>? entity,
    Expression<String>? rowKey,
    Expression<String>? field,
    Expression<String>? hlc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entity != null) 'entity': entity,
      if (rowKey != null) 'row_key': rowKey,
      if (field != null) 'field': field,
      if (hlc != null) 'hlc': hlc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FieldClocksCompanion copyWith({
    Value<String>? entity,
    Value<String>? rowKey,
    Value<String>? field,
    Value<String>? hlc,
    Value<int>? rowid,
  }) {
    return FieldClocksCompanion(
      entity: entity ?? this.entity,
      rowKey: rowKey ?? this.rowKey,
      field: field ?? this.field,
      hlc: hlc ?? this.hlc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (rowKey.present) {
      map['row_key'] = Variable<String>(rowKey.value);
    }
    if (field.present) {
      map['field'] = Variable<String>(field.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FieldClocksCompanion(')
          ..write('entity: $entity, ')
          ..write('rowKey: $rowKey, ')
          ..write('field: $field, ')
          ..write('hlc: $hlc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TombstonesTable extends Tombstones with TableInfo<$TombstonesTable, TombstoneRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TombstonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowKeyMeta = const VerificationMeta('rowKey');
  @override
  late final GeneratedColumn<String> rowKey = GeneratedColumn<String>(
    'row_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [entity, rowKey, hlc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tombstones';
  @override
  VerificationContext validateIntegrity(Insertable<TombstoneRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity')) {
      context.handle(_entityMeta, entity.isAcceptableOrUnknown(data['entity']!, _entityMeta));
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('row_key')) {
      context.handle(_rowKeyMeta, rowKey.isAcceptableOrUnknown(data['row_key']!, _rowKeyMeta));
    } else if (isInserting) {
      context.missing(_rowKeyMeta);
    }
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entity, rowKey};
  @override
  TombstoneRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TombstoneRow(
      entity: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}entity'])!,
      rowKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}row_key'])!,
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
    );
  }

  @override
  $TombstonesTable createAlias(String alias) {
    return $TombstonesTable(attachedDatabase, alias);
  }
}

class TombstoneRow extends DataClass implements Insertable<TombstoneRow> {
  final String entity;
  final String rowKey;
  final String hlc;
  const TombstoneRow({required this.entity, required this.rowKey, required this.hlc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity'] = Variable<String>(entity);
    map['row_key'] = Variable<String>(rowKey);
    map['hlc'] = Variable<String>(hlc);
    return map;
  }

  TombstonesCompanion toCompanion(bool nullToAbsent) {
    return TombstonesCompanion(entity: Value(entity), rowKey: Value(rowKey), hlc: Value(hlc));
  }

  factory TombstoneRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TombstoneRow(
      entity: serializer.fromJson<String>(json['entity']),
      rowKey: serializer.fromJson<String>(json['rowKey']),
      hlc: serializer.fromJson<String>(json['hlc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entity': serializer.toJson<String>(entity),
      'rowKey': serializer.toJson<String>(rowKey),
      'hlc': serializer.toJson<String>(hlc),
    };
  }

  TombstoneRow copyWith({String? entity, String? rowKey, String? hlc}) =>
      TombstoneRow(entity: entity ?? this.entity, rowKey: rowKey ?? this.rowKey, hlc: hlc ?? this.hlc);
  TombstoneRow copyWithCompanion(TombstonesCompanion data) {
    return TombstoneRow(
      entity: data.entity.present ? data.entity.value : this.entity,
      rowKey: data.rowKey.present ? data.rowKey.value : this.rowKey,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TombstoneRow(')
          ..write('entity: $entity, ')
          ..write('rowKey: $rowKey, ')
          ..write('hlc: $hlc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entity, rowKey, hlc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TombstoneRow && other.entity == this.entity && other.rowKey == this.rowKey && other.hlc == this.hlc);
}

class TombstonesCompanion extends UpdateCompanion<TombstoneRow> {
  final Value<String> entity;
  final Value<String> rowKey;
  final Value<String> hlc;
  final Value<int> rowid;
  const TombstonesCompanion({
    this.entity = const Value.absent(),
    this.rowKey = const Value.absent(),
    this.hlc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TombstonesCompanion.insert({required String entity, required String rowKey, required String hlc, this.rowid = const Value.absent()})
    : entity = Value(entity),
      rowKey = Value(rowKey),
      hlc = Value(hlc);
  static Insertable<TombstoneRow> custom({
    Expression<String>? entity,
    Expression<String>? rowKey,
    Expression<String>? hlc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entity != null) 'entity': entity,
      if (rowKey != null) 'row_key': rowKey,
      if (hlc != null) 'hlc': hlc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TombstonesCompanion copyWith({Value<String>? entity, Value<String>? rowKey, Value<String>? hlc, Value<int>? rowid}) {
    return TombstonesCompanion(
      entity: entity ?? this.entity,
      rowKey: rowKey ?? this.rowKey,
      hlc: hlc ?? this.hlc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (rowKey.present) {
      map['row_key'] = Variable<String>(rowKey.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TombstonesCompanion(')
          ..write('entity: $entity, ')
          ..write('rowKey: $rowKey, ')
          ..write('hlc: $hlc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppliedFilesTable extends AppliedFiles with TableInfo<$AppliedFilesTable, AppliedFileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppliedFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'applied_files';
  @override
  VerificationContext validateIntegrity(Insertable<AppliedFileRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  AppliedFileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppliedFileRow(name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!);
  }

  @override
  $AppliedFilesTable createAlias(String alias) {
    return $AppliedFilesTable(attachedDatabase, alias);
  }
}

class AppliedFileRow extends DataClass implements Insertable<AppliedFileRow> {
  final String name;
  const AppliedFileRow({required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    return map;
  }

  AppliedFilesCompanion toCompanion(bool nullToAbsent) {
    return AppliedFilesCompanion(name: Value(name));
  }

  factory AppliedFileRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppliedFileRow(name: serializer.fromJson<String>(json['name']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'name': serializer.toJson<String>(name)};
  }

  AppliedFileRow copyWith({String? name}) => AppliedFileRow(name: name ?? this.name);
  AppliedFileRow copyWithCompanion(AppliedFilesCompanion data) {
    return AppliedFileRow(name: data.name.present ? data.name.value : this.name);
  }

  @override
  String toString() {
    return (StringBuffer('AppliedFileRow(')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => name.hashCode;
  @override
  bool operator ==(Object other) => identical(this, other) || (other is AppliedFileRow && other.name == this.name);
}

class AppliedFilesCompanion extends UpdateCompanion<AppliedFileRow> {
  final Value<String> name;
  final Value<int> rowid;
  const AppliedFilesCompanion({this.name = const Value.absent(), this.rowid = const Value.absent()});
  AppliedFilesCompanion.insert({required String name, this.rowid = const Value.absent()}) : name = Value(name);
  static Insertable<AppliedFileRow> custom({Expression<String>? name, Expression<int>? rowid}) {
    return RawValuesInsertable({if (name != null) 'name': name, if (rowid != null) 'rowid': rowid});
  }

  AppliedFilesCompanion copyWith({Value<String>? name, Value<int>? rowid}) {
    return AppliedFilesCompanion(name: name ?? this.name, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppliedFilesCompanion(')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $PeopleTable people = $PeopleTable(this);
  late final $ParentChildrenTable parentChildren = $ParentChildrenTable(this);
  late final $PartnershipsTable partnerships = $PartnershipsTable(this);
  late final $SiblingLinksTable siblingLinks = $SiblingLinksTable(this);
  late final $FriendshipsTable friendships = $FriendshipsTable(this);
  late final $PhotosTable photos = $PhotosTable(this);
  late final $AlbumsTable albums = $AlbumsTable(this);
  late final $AlbumPhotosTable albumPhotos = $AlbumPhotosTable(this);
  late final $FacesTable faces = $FacesTable(this);
  late final $RelationOverridesTable relationOverrides = $RelationOverridesTable(this);
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  late final $ChangeLogTable changeLog = $ChangeLogTable(this);
  late final $FieldClocksTable fieldClocks = $FieldClocksTable(this);
  late final $TombstonesTable tombstones = $TombstonesTable(this);
  late final $AppliedFilesTable appliedFiles = $AppliedFilesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    people,
    parentChildren,
    partnerships,
    siblingLinks,
    friendships,
    photos,
    albums,
    albumPhotos,
    faces,
    relationOverrides,
    appMeta,
    changeLog,
    fieldClocks,
    tombstones,
    appliedFiles,
  ];
}
