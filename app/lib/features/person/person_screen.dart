import 'dart:io';

import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../ui/avatar.dart';
import '../../ui/theme.dart';
import '../photos/gallery_screen.dart' show importPhotos;
import '../tree/tree_controller.dart';

final personPhotosProvider = StreamProvider.family((ref, String id) => ref.watch(photoRepositoryProvider).watchPhotosOf(id));

/// Direct links of one person, with how each is related to them (not to me).
List<(String, String)> directLinks(FamilyGraph g, String id) {
  String word(Gender gd, String m, String f, String o) => gd == Gender.male ? m : (gd == Gender.female ? f : o);
  final out = <(String, String)>[];
  for (final e in g.parentEdges(id)) {
    final p = g[e.parentId]!;
    final base = word(p.gender, 'Father', 'Mother', 'Parent');
    out.add((
      p.id,
      switch (e.type) {
        ParentType.biological => base,
        ParentType.adopted => 'Adoptive ${base.toLowerCase()}',
        ParentType.step => 'Step${base.toLowerCase()}',
        ParentType.foster => 'Foster ${base.toLowerCase()}',
        ParentType.guardian => 'Guardian',
      },
    ));
  }
  for (final p in g.partnerships(id)) {
    final o = g[p.other(id)]!;
    final base = word(o.gender, 'Husband', 'Wife', 'Partner');
    out.add((
      o.id,
      switch (p.status) {
        PartnershipStatus.married => base,
        PartnershipStatus.widowed => base,
        _ => 'Former ${base.toLowerCase()}',
      },
    ));
  }
  final me = g[id]!;
  for (final e in g.siblingsOf(id).entries) {
    final s = g[e.key]!;
    final older = isOlder(s, me);
    final base = word(s.gender, 'Brother', 'Sister', 'Sibling');
    final age = older == null ? '' : (older ? 'Elder ' : 'Younger ');
    final kind = switch (e.value) {
      SiblingType.full => '',
      SiblingType.half => 'Half-',
      SiblingType.step => 'Step',
    };
    final w = age.isEmpty ? '$kind$base' : '$age${kind.isEmpty ? base.toLowerCase() : kind.toLowerCase() + base.toLowerCase()}';
    out.add((s.id, w));
  }
  for (final e in g.childEdges(id)) {
    final c = g[e.childId]!;
    final base = word(c.gender, 'Son', 'Daughter', 'Child');
    out.add((
      c.id,
      switch (e.type) {
        ParentType.adopted => 'Adopted ${base.toLowerCase()}',
        ParentType.step => 'Step${base.toLowerCase()}',
        ParentType.foster => 'Foster ${base.toLowerCase()}',
        ParentType.guardian => 'Ward',
        _ => base,
      },
    ));
  }
  return out;
}

class PersonScreen extends ConsumerWidget {
  const PersonScreen({super.key, required this.personId});
  final String personId;

  Future<void> _addPhoto(BuildContext context, WidgetRef ref) async {
    final ids = await importPhotos(context, ref);
    if (!context.mounted) return;
    if (ids.isNotEmpty) context.push('/photo/${ids.first}?tagFor=$personId');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kin = ref.watch(kinshipProvider).value;
    final person = kin?.graph[personId];
    if (kin == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (person == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('This person is no longer in the tree.')),
      );
    }
    final isMe = personId == kin.viewerId;
    final label = kin.label(personId);
    final t = Theme.of(context).textTheme;
    final facts = <String>[
      if (!isMe && label != null) (kin.settings.language == RelationLanguage.english ? 'Your ${label.text.toLowerCase()}' : label.text),
      if (person.birth != null) 'Born ${person.birth!.format()}',
      if (person.death != null) 'Died ${person.death!.format()}',
      if (person.birthPlace.isNotEmpty) person.birthPlace,
    ];
    final links = directLinks(kin.graph, personId);
    final photos = ref.watch(personPhotosProvider(personId)).value ?? const [];
    final storage = ref.watch(photoStorageProvider);

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (!isMe)
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v != 'me') return;
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text('Use the tree as ${person.displayName}?'),
                    content: const Text(
                      'Relation names are worked out from the person using this phone. Change it if this tree came from a relative.',
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(c, true), child: Text('I’m ${person.displayName}')),
                    ],
                  ),
                );
                if (ok != true) return;
                await ref.read(familyRepositoryProvider).setMe(personId);
                ref.read(treeViewProvider.notifier).focusOn(null);
                if (context.mounted) context.go('/tree');
              },
              itemBuilder: (_) => const [PopupMenuItem(value: 'me', child: Text('This is me'))],
            ),
          IconButton(
            tooltip: 'Edit details',
            onPressed: () => context.push('/person/$personId/edit'),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Center(
            child: PersonAvatar(person: person, size: 112, side: kin.side(personId), isMe: isMe),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(person.fullName, style: t.headlineSmall, textAlign: TextAlign.center),
          ),
          if (person.nickname.isNotEmpty)
            Center(
              child: Text('“${person.nickname}”', style: t.bodyMedium?.copyWith(color: Palette.inkSoft)),
            ),
          const SizedBox(height: 4),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                facts.join(' · '),
                style: t.bodyMedium?.copyWith(color: Palette.inkSoft),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          if (label?.sub != null && !isMe) Center(child: Text(label!.sub!, style: t.bodySmall)),
          if (label?.needsAgeHint == true)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Card(
                color: Palette.motherFill.withValues(alpha: 0.5),
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Set who is older'),
                  subtitle: const Text('The Malayalam name depends on it. Add birth dates or order the siblings.'),
                  onTap: () => context.push('/person/$personId/relationships'),
                ),
              ),
            ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => context.push('/relate?anchor=$personId'),
                    icon: const Icon(Icons.person_add_alt_1, size: 20),
                    label: const Text('Add relative'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _addPhoto(context, ref),
                    icon: const Icon(Icons.add_photo_alternate_outlined, size: 20),
                    label: const Text('Add photo'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextButton.icon(
              onPressed: () {
                ref.read(treeViewProvider.notifier).focusOn(isMe ? null : personId);
                context.go('/tree');
              },
              icon: const Icon(Icons.center_focus_strong_outlined),
              label: const Text('Centre the tree on this person'),
            ),
          ),
          SectionTitle(
            'Relationships',
            trailing: TextButton(
              onPressed: () => context.push('/person/$personId/relationships'),
              child: Text(links.isEmpty ? 'Add' : 'See all ${links.length}'),
            ),
          ),
          if (links.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('No direct links yet.', style: TextStyle(color: Palette.inkSoft)),
            ),
          for (final (id, rel) in links.take(6))
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: PersonAvatar(person: kin.graph[id]!, side: kin.side(id), isMe: id == kin.viewerId),
              title: Text(id == kin.viewerId ? '${kin.graph[id]!.displayName} (you)' : kin.graph[id]!.fullName),
              subtitle: Text(rel),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/person/$id'),
            ),
          SectionTitle(
            'Friends',
            trailing: TextButton(onPressed: () => context.push('/relate?anchor=$personId&kind=friend'), child: const Text('Add friend')),
          ),
          if (kin.friendsOf(personId).isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('Friends aren’t part of the tree, but you can tag them in photos.', style: TextStyle(color: Palette.inkSoft)),
            ),
          for (final id in kin.friendsOf(personId).where((id) => kin.graph[id] != null))
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: PersonAvatar(person: kin.graph[id]!, side: kin.side(id), isMe: id == kin.viewerId),
              title: Text(id == kin.viewerId ? '${kin.graph[id]!.displayName} (you)' : kin.graph[id]!.fullName),
              subtitle: const Text('Friend'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/person/$id'),
            ),
          SectionTitle('Photos with ${person.displayName}', trailing: Text('${photos.length} photos  ', style: t.bodySmall)),
          if (photos.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('Tag faces in photos to see them here.', style: TextStyle(color: Palette.inkSoft)),
            ),
          if (photos.isNotEmpty)
            SizedBox(
              height: 110,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) => InkWell(
                  onTap: () => context.push('/photo/${photos[i].id}'),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(storage.thumbPath(photos[i].sha256)),
                      width: 110,
                      height: 110,
                      fit: BoxFit.cover,
                      cacheWidth: 330,
                    ),
                  ),
                ),
              ),
            ),
          if (person.notes.isNotEmpty) ...[
            const SectionTitle('Notes'),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(person.notes)),
          ],
        ],
      ),
    );
  }
}
