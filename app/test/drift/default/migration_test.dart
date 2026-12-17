// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:family_tree/data/database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  // The following template shows how to write tests ensuring your migrations
  // preserve existing data.
  // Testing this can be useful for migrations that change existing columns
  // (e.g. by alterating their type or constraints). Migrations that only add
  // tables or columns typically don't need these advanced tests. For more
  // information, see https://drift.simonbinder.eu/migrations/tests/#verifying-data-integrity
  // TODO: This generated template shows how these tests could be written. Adopt
  // it to your own needs when testing migrations with data integrity.
  test('migration from v1 to v2 does not corrupt data', () async {
    // Add data to insert into the old database, and the expected rows after the
    // migration.
    // TODO: Fill these lists
    final oldPeopleData = <v1.PeopleData>[];
    final expectedNewPeopleData = <v2.PeopleData>[];

    final oldParentChildrenData = <v1.ParentChildrenData>[];
    final expectedNewParentChildrenData = <v2.ParentChildrenData>[];

    final oldPartnershipsData = <v1.PartnershipsData>[];
    final expectedNewPartnershipsData = <v2.PartnershipsData>[];

    final oldSiblingLinksData = <v1.SiblingLinksData>[];
    final expectedNewSiblingLinksData = <v2.SiblingLinksData>[];

    final oldPhotosData = <v1.PhotosData>[];
    final expectedNewPhotosData = <v2.PhotosData>[];

    final oldAlbumsData = <v1.AlbumsData>[];
    final expectedNewAlbumsData = <v2.AlbumsData>[];

    final oldAlbumPhotosData = <v1.AlbumPhotosData>[];
    final expectedNewAlbumPhotosData = <v2.AlbumPhotosData>[];

    final oldFacesData = <v1.FacesData>[];
    final expectedNewFacesData = <v2.FacesData>[];

    final oldRelationOverridesData = <v1.RelationOverridesData>[];
    final expectedNewRelationOverridesData = <v2.RelationOverridesData>[];

    final oldAppMetaData = <v1.AppMetaData>[];
    final expectedNewAppMetaData = <v2.AppMetaData>[];

    final oldChangeLogData = <v1.ChangeLogData>[];
    final expectedNewChangeLogData = <v2.ChangeLogData>[];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.people, oldPeopleData);
        batch.insertAll(oldDb.parentChildren, oldParentChildrenData);
        batch.insertAll(oldDb.partnerships, oldPartnershipsData);
        batch.insertAll(oldDb.siblingLinks, oldSiblingLinksData);
        batch.insertAll(oldDb.photos, oldPhotosData);
        batch.insertAll(oldDb.albums, oldAlbumsData);
        batch.insertAll(oldDb.albumPhotos, oldAlbumPhotosData);
        batch.insertAll(oldDb.faces, oldFacesData);
        batch.insertAll(oldDb.relationOverrides, oldRelationOverridesData);
        batch.insertAll(oldDb.appMeta, oldAppMetaData);
        batch.insertAll(oldDb.changeLog, oldChangeLogData);
      },
      validateItems: (newDb) async {
        expect(expectedNewPeopleData, await newDb.select(newDb.people).get());
        expect(
          expectedNewParentChildrenData,
          await newDb.select(newDb.parentChildren).get(),
        );
        expect(
          expectedNewPartnershipsData,
          await newDb.select(newDb.partnerships).get(),
        );
        expect(
          expectedNewSiblingLinksData,
          await newDb.select(newDb.siblingLinks).get(),
        );
        expect(expectedNewPhotosData, await newDb.select(newDb.photos).get());
        expect(expectedNewAlbumsData, await newDb.select(newDb.albums).get());
        expect(
          expectedNewAlbumPhotosData,
          await newDb.select(newDb.albumPhotos).get(),
        );
        expect(expectedNewFacesData, await newDb.select(newDb.faces).get());
        expect(
          expectedNewRelationOverridesData,
          await newDb.select(newDb.relationOverrides).get(),
        );
        expect(expectedNewAppMetaData, await newDb.select(newDb.appMeta).get());
        expect(
          expectedNewChangeLogData,
          await newDb.select(newDb.changeLog).get(),
        );
      },
    );
  });
}
