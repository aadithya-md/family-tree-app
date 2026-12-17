import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../ui/avatar.dart';
import '../../ui/fields.dart';
import '../../ui/theme.dart';

/// Suggestions first, then search, then “someone new”. Returns the chosen person id.
class PersonPicker extends ConsumerStatefulWidget {
  const PersonPicker({
    super.key,
    required this.suggestions,
    required this.onPick,
    this.exclude = const {},
    this.suggestionTitle = 'Also in other photos from this day',
  });

  final List<String> suggestions;
  final Set<String> exclude;
  final String suggestionTitle;
  final ValueChanged<String> onPick;

  @override
  ConsumerState<PersonPicker> createState() => _PersonPickerState();
}

class _PersonPickerState extends ConsumerState<PersonPicker> {
  String _q = '';

  Future<void> _someoneNew() async {
    final first = TextEditingController();
    final last = TextEditingController();
    var gender = Gender.unknown;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setLocal) => AlertDialog(
          title: const Text('Someone new to the tree'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: first,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'First name'),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: last,
                decoration: const InputDecoration(labelText: 'Last name'),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 10),
              GenderPicker(value: gender, onChanged: (g) => setLocal(() => gender = g)),
              const SizedBox(height: 8),
              const Text('You can link them to the family later.', style: TextStyle(fontSize: 13, color: Palette.inkSoft)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Add')),
          ],
        ),
      ),
    );
    if (ok != true || first.text.trim().isEmpty) return;
    final id = await ref
        .read(familyRepositoryProvider)
        .createPerson(Person(id: '', givenName: first.text, familyName: last.text, gender: gender));
    widget.onPick(id);
  }

  @override
  Widget build(BuildContext context) {
    final kin = ref.watch(kinshipProvider).value;
    if (kin == null) return const SizedBox.shrink();
    final q = _q.trim().toLowerCase();
    final suggestions = widget.suggestions.where((id) => kin.graph[id] != null && !widget.exclude.contains(id)).take(5).toList();
    final results = q.isEmpty
        ? <Person>[]
        : kin.graph.visiblePeople
              .where(
                (p) => !widget.exclude.contains(p.id) && (p.fullName.toLowerCase().contains(q) || p.nickname.toLowerCase().contains(q)),
              )
              .take(20)
              .toList();

    Widget tile(Person p) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: PersonAvatar(person: p, side: kin.side(p.id), isMe: p.id == kin.viewerId),
      title: Text(p.id == kin.viewerId ? '${p.displayName} (you)' : p.fullName),
      subtitle: Text(kin.label(p.id)?.text ?? 'Not linked yet'),
      onTap: () => widget.onPick(p.id),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search people'),
          onChanged: (v) => setState(() => _q = v),
        ),
        const SizedBox(height: 8),
        if (q.isEmpty && suggestions.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(widget.suggestionTitle, style: const TextStyle(fontSize: 13, color: Palette.inkSoft)),
          ),
          for (final id in suggestions) tile(kin.graph[id]!),
        ],
        for (final p in results) tile(p),
        if (q.isNotEmpty && results.isEmpty) const Padding(padding: EdgeInsets.all(12), child: Text('No one by that name.')),
        const SizedBox(height: 4),
        OutlinedButton.icon(onPressed: _someoneNew, icon: const Icon(Icons.add), label: const Text('Someone new to the tree')),
      ],
    );
  }
}
