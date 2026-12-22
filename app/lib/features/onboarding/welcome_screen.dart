import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../ui/avatar.dart';
import '../../ui/logo.dart';
import '../../ui/theme.dart';
import '../settings/settings_screen.dart' show pickTreeFile;
import '../../sync/drive_store.dart' show driveConfigured;
import '../settings/backup_screen.dart' show connectDrive;
import '../../app/router.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final path = await pickTreeFile();
    if (path == null || !context.mounted) return;
    try {
      final service = ref.read(treeFileServiceProvider);
      final summary = await service.inspect(File(path));
      if (!context.mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Restore this tree?'),
          content: Text(
            '${summary.people} people and ${summary.photos} photos, saved '
            '${MaterialLocalizations.of(c).formatMediumDate(summary.exportedAt.toLocal())}.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Restore')),
          ],
        ),
      );
      if (ok != true) return;
      // The router leaves this screen, and disposes ref, as soon as the file sets “me”.
      final router = ref.read(routerProvider);
      await service.importReplacing(File(path));
      router.go('/who-am-i');
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    Widget step(int n, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: Palette.greenTint,
            child: Text(
              '$n',
              style: const TextStyle(color: Palette.green, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: t.bodyLarge)),
        ],
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          // Scrolls on short screens; on tall ones the buttons sit at the bottom.
          builder: (context, c) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight - 56),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppLogo(size: 72),
                    const SizedBox(height: 28),
                    const Text(
                      'Welcome',
                      style: TextStyle(color: Palette.green, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text('Start your family tree', style: t.headlineMedium?.copyWith(fontSize: 34)),
                    const SizedBox(height: 12),
                    Text(
                      'Add yourself first, then your parents. The tree grows from you.',
                      style: t.bodyLarge?.copyWith(color: Palette.inkSoft),
                    ),
                    const SizedBox(height: 32),
                    step(1, 'Add yourself, with a photo if you like'),
                    step(2, 'Add your parents, partner and children'),
                    step(3, 'Tag family photos as you go'),
                    const Spacer(),
                    FilledButton(onPressed: () => context.push('/welcome/you'), child: const Text('Start with me')),
                    const SizedBox(height: 12),
                    if (driveConfigured) ...[
                      OutlinedButton(
                        onPressed: () => connectDrive(context, ref, fromWelcome: true),
                        child: const Text('Restore from Google Drive'),
                      ),
                      TextButton(onPressed: () => _restore(context, ref), child: const Text('Restore from a backup file')),
                    ] else
                      OutlinedButton(onPressed: () => _restore(context, ref), child: const Text('Restore from a backup file')),
                    const SizedBox(height: 16),
                    Text(
                      'Everything stays on this device. You can save a backup file at any time.',
                      textAlign: TextAlign.center,
                      style: t.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
