import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/providers.dart';
import 'app/router.dart';
import 'data/change_recorder.dart';
import 'data/database.dart';
import 'data/family_repository.dart';
import 'platform/photo_storage.dart';
import 'ui/theme.dart';
import 'sync/background_sync.dart';
import 'sync/sync_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackgroundBackup.initialize();
  for (final font in ['Inter', 'BricolageGrotesque']) {
    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString('assets/fonts/$font-OFL.txt'));
    });
  }
  final db = AppDatabase.open();
  final changes = await ChangeRecorder.open(db);
  final storage = await PhotoStorage.open();
  final prefs = await SharedPreferences.getInstance();

  // The plan's daily background purge arrives with v2's scheduler; until then, purge on launch.
  FamilyRepository(db, changes).purgeExpired();

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        changeRecorderProvider.overrideWithValue(changes),
        photoStorageProvider.overrideWithValue(storage),
        preferencesProvider.overrideWithValue(prefs),
      ],
      child: const FamilyTreeApp(),
    ),
  );
}

class FamilyTreeApp extends ConsumerWidget {
  const FamilyTreeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Starts background sync as soon as the app opens.
    ref.watch(syncProvider);
    ref.watch(faceCleanupProvider);
    return MaterialApp.router(
      title: 'Family Tree',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
