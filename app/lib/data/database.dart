import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// “K Thomas” → (“K”, “Thomas”); “K. P. Ravi” → (“K. P.”, “Ravi”). Null when there are no
/// leading single-letter initials or nothing follows them.
(String, String)? splitLeadingInitials(String name) {
  final m = RegExp(r'^((?:[A-Za-z]\.?\s+)+)(\S.*)$').firstMatch(name.trim());
  if (m == null) return null;
  return (m.group(1)!.trim(), m.group(2)!.trim());
}

/// Columns every syncable row carries: a hybrid logical clock value and the writing device.
mixin SyncColumns on Table {
  TextColumn get updatedAt => text()();
  TextColumn get updatedBy => text()();
}

@DataClassName('PersonRow')
class People extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get givenName => text()();
  TextColumn get nameInitials => text().withDefault(const Constant(''))();
  TextColumn get middleName => text().withDefault(const Constant(''))();
  TextColumn get familyName => text().withDefault(const Constant(''))();
  TextColumn get nickname => text().withDefault(const Constant(''))();
  TextColumn get gender => text().withDefault(const Constant('unknown'))();
  IntColumn get birthYear => integer().nullable()();
  IntColumn get birthMonth => integer().nullable()();
  IntColumn get birthDay => integer().nullable()();
  TextColumn get birthQualifier => text().nullable()();
  IntColumn get birthYear2 => integer().nullable()();
  IntColumn get birthSort => integer().nullable()();
  IntColumn get deathYear => integer().nullable()();
  IntColumn get deathMonth => integer().nullable()();
  IntColumn get deathDay => integer().nullable()();
  TextColumn get deathQualifier => text().nullable()();
  IntColumn get deathYear2 => integer().nullable()();
  IntColumn get deathSort => integer().nullable()();
  TextColumn get birthPlace => text().withDefault(const Constant(''))();
  TextColumn get deathPlace => text().withDefault(const Constant(''))();
  TextColumn get living => text().withDefault(const Constant('unknown'))();
  IntColumn get birthOrder => integer().nullable()();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get profileFaceId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ParentChildRow')
class ParentChildren extends Table with SyncColumns {
  TextColumn get parentId => text().references(People, #id)();
  TextColumn get childId => text().references(People, #id)();
  TextColumn get type => text().withDefault(const Constant('biological'))();

  @override
  Set<Column> get primaryKey => {parentId, childId};
}

@DataClassName('PartnershipRow')
class Partnerships extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get personA => text().references(People, #id)();
  TextColumn get personB => text().references(People, #id)();
  TextColumn get status => text().withDefault(const Constant('married'))();
  IntColumn get startYear => integer().nullable()();
  IntColumn get startMonth => integer().nullable()();
  IntColumn get startDay => integer().nullable()();
  IntColumn get endYear => integer().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SiblingRow')
class SiblingLinks extends Table with SyncColumns {
  TextColumn get personA => text().references(People, #id)();
  TextColumn get personB => text().references(People, #id)();
  TextColumn get type => text().withDefault(const Constant('full'))();

  @override
  Set<Column> get primaryKey => {personA, personB};
}

@DataClassName('PhotoRow')
class Photos extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get sha256 => text().unique()();
  TextColumn get fileName => text()();
  DateTimeColumn get takenAt => dateTime().nullable()();
  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();
  DateTimeColumn get importedAt => dateTime()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get driveFileId => text().nullable()();
  BoolColumn get facesScanned => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AlbumRow')
class Albums extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AlbumPhotoRow')
class AlbumPhotos extends Table with SyncColumns {
  TextColumn get albumId => text().references(Albums, #id)();
  TextColumn get photoId => text().references(Photos, #id)();

  @override
  Set<Column> get primaryKey => {albumId, photoId};
}

@DataClassName('FaceRow')
class Faces extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get photoId => text().references(Photos, #id)();
  RealColumn get boxX => real()();
  RealColumn get boxY => real()();
  RealColumn get boxW => real()();
  RealColumn get boxH => real()();
  TextColumn get personId => text().nullable().references(People, #id)();
  TextColumn get state => text().withDefault(const Constant('detected'))();
  TextColumn get source => text().withDefault(const Constant('mlkit'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Friends: people linked outside the family, never part of the tree or of derived relations.
@DataClassName('FriendshipRow')
class Friendships extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get personA => text().references(People, #id)();
  TextColumn get personB => text().references(People, #id)();
  IntColumn get sinceYear => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Per-person label overrides, such as “we call her Kunjamma”.
@DataClassName('RelationOverrideRow')
class RelationOverrides extends Table with SyncColumns {
  TextColumn get personId => text().references(People, #id)();
  TextColumn get language => text()();
  TextColumn get label => text()();

  @override
  Set<Column> get primaryKey => {personId, language};
}

/// Sync bookkeeping: the newest clock seen per field, so the newest write wins field by field.
@DataClassName('FieldClockRow')
class FieldClocks extends Table {
  TextColumn get entity => text()();
  TextColumn get rowKey => text()();
  TextColumn get field => text()();
  TextColumn get hlc => text()();

  @override
  Set<Column> get primaryKey => {entity, rowKey, field};
}

/// A delete wins over edits made before it; an edit made after it brings the row back.
@DataClassName('TombstoneRow')
class Tombstones extends Table {
  TextColumn get entity => text()();
  TextColumn get rowKey => text()();
  TextColumn get hlc => text()();

  @override
  Set<Column> get primaryKey => {entity, rowKey};
}

/// Change files from other devices already merged here.
@DataClassName('AppliedFileRow')
class AppliedFiles extends Table {
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {name};
}

@DataClassName('MetaRow')
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Local edits not yet pushed to Drive. Every write appends here, so v2 sync needs no migration.
@DataClassName('ChangeRow')
class ChangeLog extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get entity => text()();
  TextColumn get rowKey => text()();
  TextColumn get op => text()();
  TextColumn get fields => text()();
  TextColumn get hlc => text()();
  TextColumn get deviceId => text()();
  BoolColumn get pushed => boolean().withDefault(const Constant(false))();
}

@DriftDatabase(
  tables: [
    People,
    ParentChildren,
    Partnerships,
    SiblingLinks,
    Friendships,
    Photos,
    Albums,
    AlbumPhotos,
    Faces,
    RelationOverrides,
    AppMeta,
    ChangeLog,
    FieldClocks,
    Tombstones,
    AppliedFiles,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  static const fileName = 'family_tree';

  /// The daily background backup runs in its own engine; both share one connection, so neither
  /// waits on a locked file and the open app sees what the backup changed.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: fileName, native: const DriftNativeOptions(shareAcrossIsolates: true)));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement('CREATE INDEX idx_pc_child ON parent_children(child_id)');
      await customStatement('CREATE INDEX idx_faces_photo ON faces(photo_id)');
      await customStatement('CREATE INDEX idx_faces_person ON faces(person_id)');
      await customStatement('CREATE INDEX idx_changes_pushed ON change_log(pushed)');
    },
    onUpgrade: (m, from, to) async {
      // One step per version, so an upgrade to any version lands on exactly that schema.
      for (var v = from + 1; v <= to; v++) {
        switch (v) {
          case 2:
            await m.addColumn(people, people.middleName);
            // v1 left an empty box behind when a manual tag was removed.
            await customStatement("DELETE FROM faces WHERE source = 'manual' AND person_id IS NULL");
          case 3:
            await m.createTable(friendships);
          case 4:
            await m.createTable(fieldClocks);
            await m.createTable(tombstones);
            await m.createTable(appliedFiles);
          case 5:
            await m.addColumn(people, people.nameInitials);
            // Names typed as “K Thomas” before this field existed: move the leading initials out.
            final rows = await customSelect('SELECT id, given_name FROM people').get();
            for (final r in rows) {
              final split = splitLeadingInitials(r.read<String>('given_name'));
              if (split == null) continue;
              await customStatement('UPDATE people SET name_initials = ?, given_name = ? WHERE id = ?', [
                split.$1,
                split.$2,
                r.read<String>('id'),
              ]);
            }
        }
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
