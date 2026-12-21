import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../ui/avatar.dart';
import '../../ui/theme.dart';
import '../tree/tree_controller.dart';

/// After opening a tree someone shared, the new owner says which person they are, and every
/// relation name is worked out again from them.
class WhoAmIScreen extends ConsumerStatefulWidget {
  const WhoAmIScreen({super.key});

  @override
  ConsumerState<WhoAmIScreen> createState() => _WhoAmIScreenState();
}

class _WhoAmIScreenState extends ConsumerState<WhoAmIScreen> {
  String _q = '';
  String? _picked;

  Future<void> _confirm() async {
    final id = _picked ?? ref.read(kinshipProvider).value?.viewerId;
    if (id == null) return;
    await ref.read(familyRepositoryProvider).setMe(id);
    ref.read(treeViewProvider.notifier).focusOn(null);
    if (mounted) context.go('/tree');
  }

  @override
  Widget build(BuildContext context) {
    final kin = ref.watch(kinshipProvider).value;
    if (kin == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final q = _q.trim().toLowerCase();
    final current = kin.viewerId;
    final people =
        kin.graph.visiblePeople
            .where((p) => q.isEmpty || p.fullName.toLowerCase().contains(q) || p.nickname.toLowerCase().contains(q))
            .toList()
          ..sort((a, b) => a.fullName.compareTo(b.fullName));
    final picked = _picked ?? current;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Who are you?')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Find yourself in this tree', style: t.headlineSmall),
                const SizedBox(height: 6),
                const Text(
                  'Everyone’s relation names are worked out from you. If someone shared this tree, pick yourself, not them.',
                  style: TextStyle(color: Palette.inkSoft),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search people'),
                  onChanged: (v) => setState(() => _q = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final p in people)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    leading: PersonAvatar(person: p, side: FamilySide.none, isMe: p.id == picked),
                    title: Text(p.listName),
                    subtitle: Text(p.id == current ? 'Set as you in this file' : (p.birth?.format() ?? '')),
                    trailing: p.id == picked ? const Icon(Icons.check_circle, color: Palette.green) : null,
                    onTap: () => setState(() => _picked = p.id),
                  ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  leading: const CircleAvatar(
                    backgroundColor: Palette.greenTint,
                    child: Icon(Icons.person_add_alt_1, color: Palette.green),
                  ),
                  title: const Text('I’m not in this tree yet'),
                  subtitle: const Text('Add yourself, then link to a relative who is'),
                  onTap: () => context.push('/relate?anchor=${picked ?? ''}&kind=child&becomeMe=1'),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton(
                onPressed: picked == null ? null : _confirm,
                child: Text(picked == null ? 'Pick yourself' : 'I’m ${kin.graph[picked]?.displayName ?? ''}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
