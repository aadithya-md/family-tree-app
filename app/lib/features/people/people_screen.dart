import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../ui/avatar.dart';
import '../../ui/theme.dart';
import '../tree/tree_controller.dart';

String generationTitle(int g) => switch (g) {
  < -3 => 'Older ancestors',
  -3 => 'Great-grandparents’ generation',
  -2 => 'Grandparents’ generation',
  -1 => 'Parents’ generation',
  0 => 'Your generation',
  1 => 'Children’s generation',
  2 => 'Grandchildren’s generation',
  _ => 'Younger generations',
};

/// The screen-reader-friendly route to everyone, grouped by generation.
class PeopleScreen extends ConsumerStatefulWidget {
  const PeopleScreen({super.key});

  @override
  ConsumerState<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends ConsumerState<PeopleScreen> {
  String _q = '';
  SideFilter _side = SideFilter.everyone;

  @override
  Widget build(BuildContext context) {
    final kin = ref.watch(kinshipProvider).value;
    if (kin == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final q = _q.trim().toLowerCase();
    final people = kin.graph.visiblePeople.where((p) {
      if (q.isNotEmpty &&
          !p.fullName.toLowerCase().contains(q) &&
          !p.nickname.toLowerCase().contains(q) &&
          !(kin.label(p.id)?.text.toLowerCase().contains(q) ?? false)) {
        return false;
      }
      final side = kin.side(p.id);
      if (_side == SideFilter.father && side == FamilySide.mother) return false;
      if (_side == SideFilter.mother && side == FamilySide.father) return false;
      return true;
    }).toList();
    final groups = <int, List<Person>>{};
    final unlinked = <Person>[];
    for (final p in people) {
      final r = kin.relations[p.id];
      if (r == null) {
        unlinked.add(p);
      } else {
        groups.putIfAbsent(r.generation.clamp(-4, 3), () => []).add(p);
      }
    }
    for (final l in groups.values) {
      l.sort((a, b) => (a.birth?.sortKey ?? 99999999).compareTo(b.birth?.sortKey ?? 99999999));
    }
    final keys = groups.keys.toList()..sort();

    Widget tile(Person p) {
      final label = kin.label(p.id);
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        leading: PersonAvatar(person: p, side: kin.side(p.id), isMe: p.id == kin.viewerId),
        title: Text(p.id == kin.viewerId ? '${p.listName} (you)' : p.listName),
        subtitle: Text([if (label != null && p.id != kin.viewerId) label.text, if (p.lifeSpan != null) p.lifeSpan!].join(' · ')),
        onTap: () => context.push('/person/${p.id}'),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('People', style: Theme.of(context).textTheme.headlineMedium),
                    Text('${kin.graph.visiblePeople.length} in the tree', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search people'),
                      onChanged: (v) => setState(() => _q = v),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final (f, label) in [
                          (SideFilter.everyone, 'All'),
                          (SideFilter.father, 'Father’s side'),
                          (SideFilter.mother, 'Mother’s side'),
                        ])
                          ChoiceChip(label: Text(label), selected: _side == f, onSelected: (_) => setState(() => _side = f)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            for (final g in keys) ...[
              SliverToBoxAdapter(child: SectionTitle(generationTitle(g))),
              SliverList.list(children: [for (final p in groups[g]!) tile(p)]),
            ],
            if (unlinked.any((p) => kin.friendsOf(p.id).isNotEmpty)) ...[
              const SliverToBoxAdapter(child: SectionTitle('Friends')),
              SliverList.list(children: [for (final p in unlinked.where((p) => kin.friendsOf(p.id).isNotEmpty)) tile(p)]),
            ],
            if (unlinked.any((p) => kin.friendsOf(p.id).isEmpty)) ...[
              const SliverToBoxAdapter(child: SectionTitle('Not linked yet')),
              SliverList.list(children: [for (final p in unlinked.where((p) => kin.friendsOf(p.id).isEmpty)) tile(p)]),
            ],
            if (people.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(
                    child: Text('No one matches.', style: TextStyle(color: Palette.inkSoft)),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

/// Recently deleted and hidden people, with restore.
class ArchivedPeopleScreen extends ConsumerWidget {
  const ArchivedPeopleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deleted = ref.watch(deletedPeopleProvider).value ?? const [];
    final graph = ref.watch(graphProvider).value;
    final hidden = graph?.people.where((p) => p.status == PersonStatus.hidden).toList() ?? const <Person>[];
    final repo = ref.read(familyRepositoryProvider);
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Hidden and deleted')),
      body: ListView(
        children: [
          const SectionTitle('Recently deleted'),
          if (deleted.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('Nothing deleted.', style: TextStyle(color: Palette.inkSoft)),
            ),
          for (final p in deleted)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: PersonAvatar(person: p),
              title: Text(p.listName),
              subtitle: Text('Deleted for good in ${(30 - now.difference(p.deletedAt ?? now).inDays).clamp(0, 30)} days'),
              trailing: TextButton(onPressed: () => repo.restore(p.id), child: const Text('Restore')),
            ),
          const SectionTitle('Hidden'),
          if (hidden.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('No one hidden.', style: TextStyle(color: Palette.inkSoft)),
            ),
          for (final p in hidden)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: PersonAvatar(person: p),
              title: Text(p.listName),
              trailing: TextButton(onPressed: () => repo.restore(p.id), child: const Text('Show again')),
            ),
        ],
      ),
    );
  }
}
