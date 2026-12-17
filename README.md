# Family tree

A local-first family tree app in Flutter. v1 runs on Android 13+ (minSdk 33) and targets Android 16 (API 36); the same codebase carries
iOS, iPadOS and macOS 27 runners for v3.

## Layout

| Path | What |
|---|---|
| `packages/family_core` | Pure Dart: model, validation, kinship naming (English rules, Malayalam table), hourglass tree layout, HLC clock and UUIDv7. No Flutter import, so tests run with `dart test`. |
| `app/lib/data` | drift database, `FamilyRepository` and `PhotoRepository` (the only write paths; every write also goes to `change_log`), `.familytree` export and import. |
| `app/lib/platform` | Face detection behind a `FaceDetector` interface (ML Kit on Android and iOS), photo file storage. |
| `app/lib/features` | Screens, one folder per area of the design canvas. |
| `app/drift_schemas` | Schema dumps per version, for migration tests. |

## Commands

Flutter is pinned to 3.47.7 through fvm. The Android build uses Android Studio's bundled JDK.

```bash
export PATH=~/fvm/versions/3.47.7/bin:$PATH
export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr"
```

```bash
flutter pub get
```

```bash
(cd packages/family_core && dart test)
```

```bash
(cd app && flutter test)
```

```bash
(cd app && dart run build_runner build)
```

```bash
(cd app && flutter run)
```

After any schema change, bump `schemaVersion` and run `dart run drift_dev make-migrations` in `app/`.

## What v1 includes

- Onboarding with “me” at the centre, optional photo used as the profile face.
- People with direct links only: parent–child (birth, adopted, step, foster, guardian), partnerships with status and start year, sibling links that dissolve into shared parents.
- Validation: no loops, at most two birth parents, no partnership with a direct ancestor, no parent born after a child.
- Derived relations in English and Malayalam (script with Latin underneath), elder/younger from dates or a manual sibling order, per-person “what you call them” override, descriptive fallback.
- The auto-laid-out tree: couples as units, father’s side left, siblings in birth order, collapse with a “+n” badge, side filter, centre on me or on anyone, deceased shown by years in a softer style, one `CustomPainter` with viewport culling.
- Friends: people linked outside the family. They never appear in the tree or change relation names, but show on profiles and in People, and can be tagged in photos.
- Hide, delete with 30-day restore, purge on launch.
- Photos: system picker import, hash-named storage with dedupe, thumbnails, EXIF dates, albums, on-device face detection, tag-a-face with same-day, same-album and co-tag suggestions, profile photos from face crops.
- Backup file: Settings › Save a backup file writes a `.familytree` zip (everyone, with photos) and opens the share sheet; restore replaces the tree after a 7-day safety snapshot. Share the tree sends a copy with living people’s details hidden by default.

## v2 so far

- Export: tree picture (PNG), PDF chart and GEDCOM 7 or 5.5.1 from the Share screen, with living people's details hidden by default.
- Sync and backup through a hidden Google Drive folder (`drive.appdata`): each device pushes its change log as gzip files, pulls the others' and merges field by field with hybrid logical clocks. Deletes are tombstones, broken rules go to a Needs review list, and snapshots in the same folder are the backup (last 5 kept). A new phone restores the latest snapshot, then replays newer changes. Sync runs on open, on resume and two minutes after edits. Backups are not encrypted yet.
- Drive needs a Google Cloud project: build with `--dart-define=GOOGLE_SERVER_CLIENT_ID=<web client id>`, with an Android OAuth client for `com.aadithya.familytree` and the signing key's SHA-1 in the same project. Without it the Backup screen says Drive is off and offers backup files.

Still to do in v2: background sync when the app is closed (WorkManager), app lock and delete all data.

## Licence

MIT. See [LICENSE](LICENSE).
