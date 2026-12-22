import 'dart:io';

import 'package:family_core/testing.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../data/tree_file.dart';
import '../../ui/avatar.dart';
import '../../ui/theme.dart';
import '../../sync/sync_controller.dart';
import 'backup_screen.dart' show formatWhen;

final lastBackupProvider = Provider<DateTime?>((ref) {
  final s = ref.watch(preferencesProvider).getString('last_backup_file_at');
  ref.watch(_backupTick);
  return s == null ? null : DateTime.tryParse(s);
});
final _backupTick = NotifierProvider<_Tick, int>(_Tick.new);

class _Tick extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

/// Saves a full backup file (everyone, with photos) and opens the share sheet to put it in Files or Drive.
Future<void> saveBackupFile(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final box = context.findRenderObject() as RenderBox?;
  try {
    final dir = await getTemporaryDirectory();
    final file = await ref.read(treeFileServiceProvider).export(dir, const TreeFileOptions(fullBackup: true));
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/zip')],
        subject: 'Family tree backup',
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
    if (result.status == ShareResultStatus.success) {
      await ref.read(preferencesProvider).setString('last_backup_file_at', DateTime.now().toIso8601String());
      ref.read(_backupTick.notifier).bump();
    }
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Couldn’t save the backup: $e')));
  }
}

/// Picks a .familytree file; copies it to a temporary file when the picker gives no local path.
Future<String?> pickTreeFile() async {
  final picked = await FilePicker.pickFile(type: FileType.any);
  if (picked == null) return null;
  if (picked.path != null) return picked.path;
  final tmp = File('${(await getTemporaryDirectory()).path}/picked.${TreeFileService.extension}');
  await tmp.writeAsBytes(await picked.readAsBytes(), flush: true);
  return tmp.path;
}

Future<void> restoreBackupFile(BuildContext context, WidgetRef ref) async {
  final path = await pickTreeFile();
  if (path == null || !context.mounted) return;
  final service = ref.read(treeFileServiceProvider);
  try {
    final summary = await service.inspect(File(path));
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Replace and restore?'),
        content: Text(
          'This replaces the tree on this device with ${summary.people} people and ${summary.photos} photos '
          'saved ${MaterialLocalizations.of(c).formatMediumDate(summary.exportedAt.toLocal())}. '
          'A safety copy of your current tree is kept on this device for 7 days.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Replace and restore')),
        ],
      ),
    );
    if (ok != true) return;
    await service.importReplacing(File(path));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tree restored')));
      context.go('/who-am-i');
    }
  } catch (e) {
    if (context.mounted) showError(context, e);
  }
}

String syncSubtitle(BuildContext context, SyncState s) => switch (s.phase) {
  SyncPhase.unavailable => 'Not switched on in this build yet',
  SyncPhase.notConnected || SyncPhase.connecting => 'Not set up',
  SyncPhase.syncing => 'Backing up…',
  SyncPhase.failed => s.error ?? 'Backup didn’t finish',
  SyncPhase.idle => s.lastSync == null ? 'Connected' : 'Backed up ${formatWhen(context, s.lastSync!)}',
};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final lastBackup = ref.watch(lastBackupProvider);
    final t = Theme.of(context).textTheme;
    final ml = settings.language == RelationLanguage.malayalam;
    final example = ml ? (settings.malayalamScript ? 'അച്ഛമ്മ · Achamma' : 'Achamma') : 'Grandmother';

    Widget group(List<Widget> children) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Card(child: Column(children: children)),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text('Settings', style: t.headlineMedium),
            ),
            const SectionTitle('Your data'),
            group([
              ListTile(
                leading: const Icon(Icons.save_alt),
                title: const Text('Save a backup file'),
                subtitle: Text(
                  lastBackup == null
                      ? 'Not backed up yet. Save it to Files or Google Drive.'
                      : 'Last saved ${MaterialLocalizations.of(context).formatMediumDate(lastBackup)}',
                ),
                onTap: () => saveBackupFile(context, ref),
              ),
              const Divider(indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.restore),
                title: const Text('Restore from a backup file'),
                subtitle: const Text('Replaces the tree on this device'),
                onTap: () => restoreBackupFile(context, ref),
              ),
              const Divider(indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.ios_share),
                title: const Text('Share the tree'),
                subtitle: const Text('Send a copy to a relative'),
                onTap: () => context.push('/share'),
              ),
              const Divider(indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.cloud_sync_outlined),
                title: const Text('Backup & sync with Google Drive'),
                subtitle: Text(syncSubtitle(context, ref.watch(syncProvider))),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/backup'),
              ),
            ]),
            const SectionTitle('Display'),
            group([
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Relation names', style: TextStyle(fontWeight: FontWeight.w600)),
                    const Text('How relatives are labelled in the tree', style: TextStyle(fontSize: 13, color: Palette.inkSoft)),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<RelationLanguage>(
                        segments: const [
                          ButtonSegment(value: RelationLanguage.english, label: Text('English')),
                          ButtonSegment(value: RelationLanguage.malayalam, label: Text('Malayalam')),
                        ],
                        selected: {settings.language},
                        onSelectionChanged: (s) => ref.read(settingsProvider.notifier).setLanguage(s.first),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Father’s mother: $example', style: const TextStyle(fontSize: 13, color: Palette.inkSoft)),
                  ],
                ),
              ),
              if (ml)
                SwitchListTile(
                  title: const Text('Malayalam script'),
                  subtitle: const Text('Show അച്ഛൻ with Achan underneath. Off shows the Latin spelling only.'),
                  value: settings.malayalamScript,
                  onChanged: (v) => ref.read(settingsProvider.notifier).setMalayalamScript(v),
                ),
              const SizedBox(height: 6),
            ]),
            const SectionTitle('People'),
            group([
              ListTile(
                leading: const Icon(Icons.visibility_off_outlined),
                title: const Text('Hidden and recently deleted'),
                subtitle: const Text('Restore within 30 days'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/archived'),
              ),
            ]),
            const SectionTitle('Privacy'),
            group(const [
              ListTile(
                enabled: false,
                leading: Icon(Icons.lock_outline),
                title: Text('App lock'),
                subtitle: Text('Coming in the next update'),
              ),
              Divider(indent: 16, endIndent: 16),
              ListTile(
                enabled: false,
                leading: Icon(Icons.contacts_outlined),
                title: Text('Contacts sync'),
                subtitle: Text('Coming later'),
              ),
            ]),
            if (kDebugMode) ...[
              const SectionTitle('Developer'),
              group([
                for (final (label, size) in [
                  ('Replace with the design family (12)', 0),
                  ('Replace with a 500-person family', 500),
                  ('Replace with a 2,000-person family', 2000),
                ])
                  ListTile(
                    leading: const Icon(Icons.science_outlined),
                    title: Text(label),
                    onTap: () async {
                      final (f, me) = size == 0 ? (designFamily(), 'aadi') : randomFamily(size, seed: size);
                      await ref.read(familyRepositoryProvider).replaceWithSample(f.people, f.parentChild, f.partnerships, meFixtureId: me);
                      if (context.mounted) context.go('/tree');
                    },
                  ),
              ]),
            ],
            const Padding(
              padding: EdgeInsets.fromLTRB(28, 20, 28, 0),
              child: Text(
                'Your family tree is stored only on this device. Nothing leaves it unless you save a backup file or share the tree.',
                style: TextStyle(fontSize: 13, color: Palette.inkSoft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
