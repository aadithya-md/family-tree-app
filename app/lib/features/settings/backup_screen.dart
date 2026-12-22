import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../sync/remote_store.dart';
import '../../sync/sync_controller.dart';
import '../../sync/sync_engine.dart';
import '../../ui/avatar.dart';
import '../../ui/theme.dart';
import 'settings_screen.dart' show restoreBackupFile, saveBackupFile;

String formatWhen(BuildContext context, DateTime t) {
  final now = DateTime.now();
  final time = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(t));
  if (now.difference(t).inMinutes < 1) return 'just now';
  if (now.year == t.year && now.month == t.month && now.day == t.day) return 'today, $time';
  return '${MaterialLocalizations.of(context).formatMediumDate(t)}, $time';
}

/// Connects Google Drive. If Drive already holds a tree, asks whether to restore it or merge.
Future<void> connectDrive(BuildContext context, WidgetRef ref, {bool fromWelcome = false}) async {
  final sync = ref.read(syncProvider.notifier);
  RemoteManifest? found;
  try {
    found = await sync.connect();
  } on Object catch (e) {
    if (context.mounted) showError(context, 'Couldn’t connect Google Drive: $e');
    return;
  }
  if (!context.mounted || ref.read(syncProvider).phase == SyncPhase.failed) return;
  if (found == null) {
    if (fromWelcome) {
      showError(context, 'No family tree backup was found in this Google account.');
      await sync.disconnect();
      return;
    }
    await sync.startSyncing();
    return;
  }
  final date = MaterialLocalizations.of(context).formatMediumDate(found.writtenAt.toLocal());
  final choice = fromWelcome
      ? 'restore'
      : await showDialog<String>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('A backup is already in Drive'),
            content: Text(
              '${found!.people} people and ${found.photos} photos, saved $date.\n\n'
              'Restore it to replace the tree on this device, or merge if this device has edits to keep. '
              'Merging two separately started trees can create duplicates.',
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(c, 'merge'), child: const Text('Merge')),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                onPressed: () => Navigator.pop(c, 'restore'),
                child: const Text('Restore'),
              ),
            ],
          ),
        );
  try {
    if (choice == 'restore') {
      await sync.restoreFromDrive();
      if (context.mounted) context.go('/tree');
    } else if (choice == 'merge') {
      await sync.startSyncing();
    } else {
      await sync.disconnect();
    }
  } on Object catch (e) {
    if (context.mounted) showError(context, e);
  }
}

class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(syncProvider);
    final sync = ref.read(syncProvider.notifier);
    final t = Theme.of(context).textTheme;
    final busy = s.phase == SyncPhase.syncing || s.phase == SyncPhase.connecting;

    Widget card({required Color color, required String title, required String text, List<Widget> actions = const [], Widget? extra}) =>
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: t.titleLarge),
              const SizedBox(height: 6),
              Text(text, style: const TextStyle(color: Palette.inkMid, height: 1.4)),
              ?extra,
              if (actions.isNotEmpty) ...[const SizedBox(height: 16), ...actions],
            ],
          ),
        );

    Widget stat(String n, String label) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(n, style: t.titleLarge),
          Text(label, style: const TextStyle(fontSize: 13, color: Palette.inkSoft)),
        ],
      ),
    );

    final Widget status = switch (s.phase) {
      SyncPhase.unavailable => card(
        color: Palette.surface,
        title: 'Google Drive isn’t switched on yet',
        text:
            'This build doesn’t have a Google Cloud client ID, so Drive backup is off. '
            'Until then, save a backup file below.',
      ),
      SyncPhase.notConnected || SyncPhase.connecting => card(
        color: Palette.greenTint,
        title: 'Back up to Google Drive',
        text:
            'Your tree and photos go to a hidden folder in your own Drive that only this app can see. '
            'All your devices signed in to the same account stay in step.',
        actions: [
          FilledButton(
            onPressed: busy ? null : () => connectDrive(context, ref),
            child: Text(s.phase == SyncPhase.connecting ? 'Connecting…' : 'Connect Google Drive'),
          ),
        ],
      ),
      SyncPhase.failed => card(
        color: Palette.dangerTint,
        title: s.errorKind == RemoteError.quotaFull ? 'Google Drive is full' : 'Backup didn’t finish',
        text: s.error ?? 'Something went wrong.',
        actions: [
          FilledButton(
            onPressed: () => s.errorKind == RemoteError.signedOut ? connectDrive(context, ref) : sync.syncNow(),
            child: Text(s.errorKind == RemoteError.signedOut ? 'Reconnect' : 'Try again'),
          ),
        ],
      ),
      SyncPhase.idle || SyncPhase.syncing => card(
        color: Palette.greenTint,
        title: s.phase == SyncPhase.syncing ? 'Backing up…' : 'Backed up',
        text: s.lastSync == null ? 'Not backed up yet.' : 'Last synced ${formatWhen(context, s.lastSync!)}. Only what changed is uploaded.',
        extra: s.manifest == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Row(children: [stat('${s.manifest!.people}', 'people'), stat('${s.manifest!.photos}', 'photos')]),
              ),
        actions: [FilledButton(onPressed: busy ? null : () => sync.syncNow(forceSnapshot: true), child: const Text('Back up now'))],
      ),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Backup & sync')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          status,
          if (s.review.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              color: Palette.motherFill.withValues(alpha: 0.5),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Needs review', style: t.titleMedium),
                    const SizedBox(height: 4),
                    const Text('Edits from different devices clash here. Fix them on the person’s relationships screen.'),
                    const SizedBox(height: 8),
                    for (final r in s.review) Padding(padding: const EdgeInsets.only(top: 4), child: Text('· $r')),
                  ],
                ),
              ),
            ),
          ],
          if (s.email != null) ...[
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.account_circle_outlined),
                title: const Text('Google Drive'),
                subtitle: Text(s.email!),
                trailing: TextButton(onPressed: sync.disconnect, child: const Text('Disconnect')),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 12, 4, 0),
              child: Text(
                'Syncs when the app opens, when you come back to it, and a couple of minutes after you make changes.',
                style: TextStyle(fontSize: 13, color: Palette.inkSoft),
              ),
            ),
          ],
          const SectionTitle('Backup file'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.save_alt),
                  title: const Text('Save a backup file'),
                  subtitle: const Text('Everyone, with photos, to Files or anywhere'),
                  onTap: () => saveBackupFile(context, ref),
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.restore),
                  title: const Text('Restore from a backup file'),
                  subtitle: const Text('Replaces the tree on this device'),
                  onTap: () => restoreBackupFile(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
