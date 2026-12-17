import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../ui/theme.dart';
import 'person_screen.dart';

class DeletePersonScreen extends ConsumerStatefulWidget {
  const DeletePersonScreen({super.key, required this.personId});
  final String personId;

  @override
  ConsumerState<DeletePersonScreen> createState() => _DeletePersonScreenState();
}

class _DeletePersonScreenState extends ConsumerState<DeletePersonScreen> {
  bool _hide = false;

  @override
  Widget build(BuildContext context) {
    final kin = ref.watch(kinshipProvider).value;
    final p = kin?.graph[widget.personId];
    if (kin == null || p == null) return const Scaffold(body: SizedBox.shrink());
    final g = kin.graph;
    final links = directLinks(g, p.id).length;
    final orphaned = g.childrenOf(p.id).map((c) => g[c]!.displayName).toList();
    final photos = ref.watch(personPhotosProvider(p.id)).value?.length ?? 0;
    final pronoun = switch (p.gender) {
      Gender.male => 'him',
      Gender.female => 'her',
      _ => 'them',
    };
    final parentWord = switch (p.gender) {
      Gender.male => 'father',
      Gender.female => 'mother',
      _ => 'parent',
    };
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Delete a person')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text('Remove ${p.displayName} from the tree?', style: t.headlineSmall),
          const SizedBox(height: 16),
          RadioGroup<bool>(
            groupValue: _hide,
            onChanged: (v) => setState(() => _hide = v!),
            child: Column(
              children: [
                RadioListTile<bool>(
                  value: false,
                  contentPadding: EdgeInsets.zero,
                  title: Text('Delete ${p.displayName}'),
                  subtitle: const Text('Removed from the tree. You can restore within 30 days.'),
                ),
                RadioListTile<bool>(
                  value: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text('Hide $pronoun instead'),
                  subtitle: const Text('Left out of the tree, lists and exports, but relationships through them still work.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('What happens', style: t.titleMedium),
          const SizedBox(height: 8),
          if (!_hide) ...[
            Text('· $links relationships are removed.${orphaned.isEmpty ? '' : ' ${orphaned.join(' and ')} will show no $parentWord.'}'),
            const SizedBox(height: 4),
            Text('· The $photos photos stay. ${p.displayName}’s face tags come off.'),
            const SizedBox(height: 4),
            Text('· You can restore $pronoun from Recently deleted for 30 days.'),
          ] else ...[
            Text('· ${p.displayName} disappears from the tree and the People list.'),
            const SizedBox(height: 4),
            const Text('· Relations through them, such as their children, are still named correctly.'),
            const SizedBox(height: 4),
            const Text('· Show them again from Settings › Hidden people.'),
          ],
          const SizedBox(height: 28),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _hide ? Palette.green : Palette.danger),
            onPressed: () async {
              final repo = ref.read(familyRepositoryProvider);
              if (_hide) {
                await repo.hide(p.id);
              } else {
                await repo.delete(p.id);
              }
              if (context.mounted) context.go('/tree');
            },
            child: Text(_hide ? 'Hide ${p.displayName}' : 'Delete ${p.displayName}'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: () => context.pop(), child: const Text('Cancel')),
        ],
      ),
    );
  }
}
