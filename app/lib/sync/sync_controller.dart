import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../app/providers.dart';
import 'background_sync.dart';
import 'drive_store.dart';
import 'remote_store.dart';
import 'sync_engine.dart';

enum SyncPhase { unavailable, notConnected, connecting, idle, syncing, failed }

class SyncState {
  const SyncState({required this.phase, this.email, this.lastSync, this.error, this.errorKind, this.review = const [], this.manifest});

  final SyncPhase phase;
  final String? email;
  final DateTime? lastSync;
  final String? error;
  final RemoteError? errorKind;
  final List<String> review;
  final RemoteManifest? manifest;

  /// The tree banner shows when the last good sync is more than a week old.
  bool get stale => lastSync == null || DateTime.now().difference(lastSync!) > const Duration(days: 7);

  SyncState copyWith({
    SyncPhase? phase,
    String? Function()? email,
    DateTime? Function()? lastSync,
    String? Function()? error,
    RemoteError? Function()? errorKind,
    List<String>? review,
    RemoteManifest? Function()? manifest,
  }) => SyncState(
    phase: phase ?? this.phase,
    email: email != null ? email() : this.email,
    lastSync: lastSync != null ? lastSync() : this.lastSync,
    error: error != null ? error() : this.error,
    errorKind: errorKind != null ? errorKind() : this.errorKind,
    review: review ?? this.review,
    manifest: manifest != null ? manifest() : this.manifest,
  );
}

/// Runs sync on app open, when the app comes back to the foreground, a couple of minutes after
/// edits, and on demand. Sync never blocks an edit; it catches up in the background.
class SyncController extends Notifier<SyncState> {
  final _auth = DriveAuth();
  GoogleSignInAccount? _account;
  SyncEngine? _engine;
  Timer? _debounce;
  AppLifecycleListener? _lifecycle;
  StreamSubscription<void>? _edits;
  bool _running = false;

  static const _connectedKey = BackgroundBackup.connectedKey;
  static const editDelay = Duration(minutes: 2);

  @override
  SyncState build() {
    ref.onDispose(() {
      _debounce?.cancel();
      _lifecycle?.dispose();
      _edits?.cancel();
    });
    if (!driveConfigured) return const SyncState(phase: SyncPhase.unavailable);
    final prefs = ref.read(preferencesProvider);
    Future.microtask(_loadMeta);
    if (prefs.getBool(_connectedKey) ?? false) Future.microtask(_resume);
    return const SyncState(phase: SyncPhase.notConnected);
  }

  Future<void> _loadMeta() async {
    final db = ref.read(databaseProvider);
    final rows = await (db.select(db.appMeta)..where((t) => t.key.isIn(['last_sync_at', 'needs_review']))).get();
    final meta = {for (final r in rows) r.key: r.value};
    state = state.copyWith(
      lastSync: () => meta['last_sync_at'] == null ? null : DateTime.tryParse(meta['last_sync_at']!)?.toLocal(),
      review: meta['needs_review'] == null ? const [] : (jsonDecode(meta['needs_review']!) as List).cast<String>(),
    );
  }

  Future<void> _resume() async {
    try {
      _account = await _auth.silent();
      if (_account == null) {
        state = state.copyWith(
          phase: SyncPhase.failed,
          errorKind: () => RemoteError.signedOut,
          error: () => 'Reconnect Google Drive to keep backing up.',
        );
        return;
      }
      if (!await _attach(prompt: false)) return;
      await BackgroundBackup.schedule();
      _watch();
      await syncNow();
    } on Object catch (e) {
      state = state.copyWith(phase: SyncPhase.failed, error: () => '$e');
    }
  }

  Future<bool> _attach({required bool prompt}) async {
    final account = _account!;
    final api = await _auth.api(account, prompt: prompt);
    if (api == null) {
      state = state.copyWith(
        phase: SyncPhase.failed,
        errorKind: () => RemoteError.signedOut,
        error: () => 'Allow Google Drive access to back up.',
      );
      return false;
    }
    _engine = SyncEngine(
      db: ref.read(databaseProvider),
      changes: ref.read(changeRecorderProvider),
      remote: DriveRemoteStore(({bool renew = false}) => renew ? _auth.api(account, renew: true) : Future.value(api)),
      storage: ref.read(photoStorageProvider),
    );
    await ref.read(preferencesProvider).setString(BackgroundBackup.emailKey, account.email);
    state = state.copyWith(phase: SyncPhase.idle, email: () => _account!.email, error: () => null, errorKind: () => null);
    return true;
  }

  void _watch() {
    _lifecycle ??= AppLifecycleListener(
      onResume: () => unawaited(syncNow()),
      onPause: () {
        if (_debounce?.isActive ?? false) {
          _debounce!.cancel();
          unawaited(syncNow());
        }
      },
    );
    final db = ref.read(databaseProvider);
    _edits ??= db.tableUpdates(TableUpdateQuery.onTable(db.changeLog)).listen((_) {
      _debounce?.cancel();
      _debounce = Timer(editDelay, () => unawaited(syncNow()));
    });
  }

  /// Signs in and links this phone. Returns the Drive backup found, if any, so the caller can offer
  /// to restore it before the first sync merges two different trees.
  Future<RemoteManifest?> connect() async {
    state = state.copyWith(phase: SyncPhase.connecting, error: () => null);
    try {
      _account = await _auth.signIn();
      if (!await _attach(prompt: true)) return null;
      final manifest = await _engine!.readManifest();
      state = state.copyWith(manifest: () => manifest);
      return manifest;
    } on Object catch (e) {
      state = state.copyWith(phase: SyncPhase.notConnected, error: () => '$e');
      rethrow;
    }
  }

  /// After [connect]: upload this phone's tree and start syncing.
  Future<void> startSyncing() async {
    await ref.read(preferencesProvider).setBool(_connectedKey, true);
    await BackgroundBackup.schedule();
    _watch();
    await syncNow(forceSnapshot: true);
  }

  /// After [connect]: replace this phone's tree with the Drive copy, then keep syncing.
  Future<void> restoreFromDrive() async {
    await ref.read(treeFileServiceProvider).safetySnapshot().catchError((_) => throw StateError('Couldn’t save a safety copy.'));
    state = state.copyWith(phase: SyncPhase.syncing);
    try {
      final report = await _engine!.restore();
      await ref.read(preferencesProvider).setBool(_connectedKey, true);
      await BackgroundBackup.schedule();
      _watch();
      state = state.copyWith(phase: SyncPhase.idle, lastSync: () => DateTime.now(), review: report.review);
    } on Object catch (e) {
      _fail(e);
      rethrow;
    }
  }

  Future<void> syncNow({bool forceSnapshot = false}) async {
    if (_engine == null || _running) return;
    _running = true;
    _debounce?.cancel();
    state = state.copyWith(phase: SyncPhase.syncing);
    try {
      final report = await _engine!.syncIfFree(forceSnapshot: forceSnapshot);
      if (report == null) {
        // The background backup is running; show what it last finished.
        await _loadMeta();
        state = state.copyWith(phase: SyncPhase.idle);
        return;
      }
      final manifest = await _engine!.readManifest();
      state = state.copyWith(
        phase: SyncPhase.idle,
        lastSync: () => DateTime.now(),
        review: report.review,
        manifest: () => manifest,
        error: () => null,
        errorKind: () => null,
      );
    } on Object catch (e) {
      _fail(e);
    } finally {
      _running = false;
    }
  }

  void _fail(Object e) {
    state = state.copyWith(
      phase: SyncPhase.failed,
      error: () => e is RemoteStoreException ? e.message : '$e',
      errorKind: () => e is RemoteStoreException ? e.kind : RemoteError.other,
    );
  }

  Future<void> disconnect() async {
    await ref.read(preferencesProvider).setBool(_connectedKey, false);
    await ref.read(preferencesProvider).remove(BackgroundBackup.emailKey);
    await BackgroundBackup.cancel();
    _engine = null;
    _account = null;
    _debounce?.cancel();
    await _auth.signOut();
    state = state.copyWith(phase: SyncPhase.notConnected, email: () => null, manifest: () => null);
  }
}

final syncProvider = NotifierProvider<SyncController, SyncState>(SyncController.new);
