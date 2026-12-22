import 'dart:io';
import 'dart:ui' show DartPluginRegistrant;

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../data/change_recorder.dart';
import '../data/database.dart';
import '../platform/photo_storage.dart';
import 'drive_store.dart';
import 'remote_store.dart';
import 'sync_engine.dart';

/// A daily backup to Drive while the app is closed, on Wi-Fi. Android only for now.
class BackgroundBackup {
  static const _task = 'drive-backup';
  static const connectedKey = 'drive_connected';
  static const emailKey = 'drive_email';

  static bool get supported => Platform.isAndroid;

  static Future<void> initialize() async {
    if (supported) await Workmanager().initialize(backgroundBackupDispatcher);
  }

  /// Test builds (--dart-define=BACKUP_TEST=true) also run one backup a few seconds after launch.
  static const _testRun = bool.fromEnvironment('BACKUP_TEST');

  static Future<void> schedule() async {
    if (!supported) return;
    if (_testRun) await Workmanager().registerOneOffTask('$_task-test', _task, initialDelay: const Duration(seconds: 10));
    await Workmanager().registerPeriodicTask(
      _task,
      _task,
      frequency: const Duration(days: 1),
      constraints: Constraints(networkType: NetworkType.unmetered, requiresBatteryNotLow: true),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(minutes: 30),
    );
  }

  static Future<void> cancel() async {
    if (supported) await Workmanager().cancelByUniqueName(_task);
  }
}

@pragma('vm:entry-point')
void backgroundBackupDispatcher() {
  Workmanager().executeTask((_, _) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    return runBackgroundBackup();
  });
}

/// True when the run is over, even if there was nothing to do; false asks WorkManager to retry later.
Future<bool> runBackgroundBackup() async {
  // Shows in the device log (logcat), where a background run is the only trace.
  void note(String m) => debugPrint('background-backup: $m');
  final prefs = await SharedPreferences.getInstance();
  final email = prefs.getString(BackgroundBackup.emailKey);
  if (!(prefs.getBool(BackgroundBackup.connectedKey) ?? false) || email == null) {
    note('skipped: Drive not connected');
    return true;
  }
  final db = AppDatabase.open();
  try {
    final auth = _AccountAccess(email);
    final engine = SyncEngine(
      db: db,
      changes: await ChangeRecorder.open(db),
      remote: DriveRemoteStore(auth.api),
      storage: await PhotoStorage.open(),
    );
    final report = await engine.syncIfFree();
    note(report == null ? 'skipped: the app was syncing' : 'done: ${report.pushed} sent, ${report.pulled} received');
    return true;
  } on RemoteStoreException catch (e) {
    note('failed: ${e.kind.name}');
    // Signed out or Drive full: the app says so when it next opens, so retrying won't help.
    return e.kind != RemoteError.network;
  } on Object catch (e) {
    note('failed, will retry: ${e.runtimeType}');
    return false;
  } finally {
    await db.close();
  }
}

/// Drive access for a known account without any screen: Google hands out a token for scopes the
/// person already allowed, and asks nothing.
class _AccountAccess {
  _AccountAccess(this.email);
  final String email;
  String? _token;
  bool _initialized = false;

  Future<drive.DriveApi?> api({bool renew = false}) async {
    final platform = GoogleSignInPlatform.instance;
    if (!_initialized) {
      await platform.init(const InitParameters(serverClientId: googleServerClientId));
      _initialized = true;
    }
    if (renew && _token != null) {
      await platform.clearAuthorizationToken(ClearAuthorizationTokenParams(accessToken: _token!));
    }
    final tokens = await platform.clientAuthorizationTokensForScopes(
      ClientAuthorizationTokensForScopesParameters(
        request: AuthorizationRequestDetails(scopes: DriveAuth.scopes, userId: null, email: email, promptIfUnauthorized: false),
      ),
    );
    if (tokens == null) return null;
    _token = tokens.accessToken;
    final auth = GoogleSignInClientAuthorization(accessToken: tokens.accessToken);
    return drive.DriveApi(auth.authClient(scopes: DriveAuth.scopes));
  }
}
