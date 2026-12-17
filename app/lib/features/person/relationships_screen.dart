import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../ui/avatar.dart';
import '../../ui/theme.dart';
import 'person_screen.dart';

/// Direct links only. Every other relationship is worked out from these.
class RelationshipsScreen extends ConsumerWidget {
  const RelationshipsScreen({super.key, required this.personId});
  final String personId;

  Future<void> _confirmRemove(BuildContext context, String text, Future<void> Function() action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Remove link?'),
        content: Text(text),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Palette.danger, minimumSize: const Size(80, 40)),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await action();
      } catch (e) {
        if (context.mounted) showError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kin = ref.watch(kinshipProvider).value;
    final person = kin?.graph[personId];
    if (kin == null || person == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final g = kin.graph;
    final repo = ref.read(familyRepositoryProvider);
    final labels = {for (final (id, rel) in directLinks(g, personId)) id: rel};

    Widget personTile(String id, {Widget? trailing, String? extra}) {
      final p = g[id]!;
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        leading: PersonAvatar(person: p, side: kin.side(id), isMe: id == kin.viewerId),
        title: Text(id == kin.viewerId ? '${p.displayName} (you)' : p.fullName),
        subtitle: Text([labels[id] ?? '', ?extra].where((s) => s.isNotEmpty).join(' · ')),
        trailing: trailing,
        onTap: () => context.push('/person/$id'),
      );
    }

    final siblings = g.siblingsOf(personId).keys.map((id) => g[id]!).toList()..add(person);
    siblings.sort((a, b) {
      final o = isOlder(a, b);
      if (o == true) return -1;
      if (isOlder(b, a) == true) return 1;
      return (a.birthOrder ?? 999).compareTo(b.birthOrder ?? 999);
    });

    return Scaffold(
      appBar: AppBar(title: Text('${person.displayName}’s relationships')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text('Direct links only. Others are worked out from these.', style: TextStyle(color: Palette.inkSoft)),
          ),
          if (g.parentEdges(personId).isNotEmpty) const SectionTitle('Parents'),
          for (final e in g.parentEdges(personId))
            personTile(
              e.parentId,
              trailing: PopupMenuButton<String>(
                tooltip: 'Change or remove',
                onSelected: (v) {
                  if (v == 'remove') {
                    _confirmRemove(
                      context,
                      '${g[e.parentId]!.displayName} will no longer show as ${person.displayName}’s parent.',
                      () => repo.removeParent(e.parentId, personId),
                    );
                  } else {
                    repo.setParentType(e.parentId, personId, ParentType.values.byName(v));
                  }
                },
                itemBuilder: (_) => [
                  for (final t in ParentType.values)
                    CheckedPopupMenuItem(value: t.name, checked: e.type == t, child: Text(_parentTypeLabel(t))),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'remove',
                    child: Text('Remove link', style: TextStyle(color: Palette.danger)),
                  ),
                ],
              ),
            ),
          if (g.partnerships(personId).isNotEmpty) const SectionTitle('Partners'),
          for (final p in g.partnerships(personId))
            personTile(
              p.other(personId),
              extra: p.start == null ? null : 'since ${p.start!.year}',
              trailing: PopupMenuButton<String>(
                tooltip: 'Change or remove',
                onSelected: (v) {
                  if (v == 'remove') {
                    _confirmRemove(context, 'This removes the partnership, not the person.', () => repo.removePartnership(p.id));
                  } else {
                    repo.setPartnershipStatus(p.id, PartnershipStatus.values.byName(v));
                  }
                },
                itemBuilder: (_) => [
                  for (final s in PartnershipStatus.values)
                    CheckedPopupMenuItem(value: s.name, checked: p.status == s, child: Text(_statusLabel(s))),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'remove',
                    child: Text('Remove link', style: TextStyle(color: Palette.danger)),
                  ),
                ],
              ),
            ),
          if (siblings.length > 1) ...[
            const SectionTitle('Siblings, eldest first'),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Drag to set who is older when birth dates can’t tell. Malayalam names depend on it.',
                style: TextStyle(fontSize: 13, color: Palette.inkSoft),
              ),
            ),
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorderItem: (oldIndex, newIndex) {
                final list = [...siblings];
                final moved = list.removeAt(oldIndex);
                list.insert(newIndex, moved);
                repo.setBirthOrder(list.map((p) => p.id).toList());
              },
              children: [
                for (var i = 0; i < siblings.length; i++)
                  ListTile(
                    key: ValueKey(siblings[i].id),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    leading: PersonAvatar(person: siblings[i], side: kin.side(siblings[i].id), isMe: siblings[i].id == kin.viewerId),
                    title: Text(siblings[i].id == personId ? '${siblings[i].displayName} (this person)' : siblings[i].fullName),
                    subtitle: Text(siblings[i].birth?.format() ?? 'No birth date'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (g.siblingLinks(personId).any((l) => l.other(personId) == siblings[i].id))
                          IconButton(
                            tooltip: 'Remove link',
                            icon: const Icon(Icons.link_off),
                            onPressed: () => _confirmRemove(
                              context,
                              'They will no longer show as siblings.',
                              () => repo.removeSibling(personId, siblings[i].id),
                            ),
                          ),
                        ReorderableDragStartListener(index: i, child: const Icon(Icons.drag_handle)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          if (kin.friends.any((f) => f.involves(personId))) const SectionTitle('Friends'),
          for (final f in kin.friends.where((f) => f.involves(personId) && g[f.other(personId)] != null))
            personTile(
              f.other(personId),
              extra: f.sinceYear == null ? 'Friend' : 'Friend since ${f.sinceYear}',
              trailing: IconButton(
                tooltip: 'Remove friend',
                icon: const Icon(Icons.link_off),
                onPressed: () => _confirmRemove(context, 'They will no longer show as friends.', () => repo.removeFriend(f.id)),
              ),
            ),
          if (g.childEdges(personId).isNotEmpty) const SectionTitle('Children'),
          for (final e in g.childEdges(personId))
            personTile(
              e.childId,
              trailing: IconButton(
                tooltip: 'Remove link',
                icon: const Icon(Icons.link_off),
                onPressed: () => _confirmRemove(
                  context,
                  '${g[e.childId]!.displayName} will no longer show as ${person.displayName}’s child.',
                  () => repo.removeParent(personId, e.childId),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: OutlinedButton.icon(
              onPressed: () => context.push('/relate?anchor=$personId'),
              icon: const Icon(Icons.add),
              label: const Text('Add a relationship'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: TextButton(onPressed: () => context.push('/person/$personId/edit'), child: const Text('Edit details')),
          ),
        ],
      ),
    );
  }
}

String _parentTypeLabel(ParentType t) => switch (t) {
  ParentType.biological => 'Birth parent',
  ParentType.adopted => 'Adoptive parent',
  ParentType.step => 'Step-parent',
  ParentType.foster => 'Foster parent',
  ParentType.guardian => 'Guardian',
};

String _statusLabel(PartnershipStatus s) => switch (s) {
  PartnershipStatus.married => 'Married',
  PartnershipStatus.separated => 'Separated',
  PartnershipStatus.divorced => 'Divorced',
  PartnershipStatus.widowed => 'Widowed',
};
