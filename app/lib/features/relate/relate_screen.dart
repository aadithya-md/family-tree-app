import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../data/family_repository.dart';
import '../../ui/avatar.dart';
import '../../ui/fields.dart';
import '../../ui/theme.dart';

enum RelateKind { parent, child, spouse, sibling, friend }

class RelateScreen extends ConsumerStatefulWidget {
  const RelateScreen({super.key, required this.anchorId, this.preset, this.existingId, this.becomeMe = false});

  final String anchorId;

  /// father, mother, parent, child, spouse or sibling.
  final String? preset;

  /// Link someone already in the tree, for example a person added from a photo tag.
  final String? existingId;

  /// The new person is the one using this phone, joining a tree someone shared.
  final bool becomeMe;

  @override
  ConsumerState<RelateScreen> createState() => _RelateScreenState();
}

class _RelateScreenState extends ConsumerState<RelateScreen> {
  RelateKind _kind = RelateKind.parent;
  bool _existing = false;
  String? _existingId;
  String _search = '';
  final _first = TextEditingController();
  final _initials = TextEditingController();
  final _middle = TextEditingController();
  final _last = TextEditingController();
  Gender _gender = Gender.unknown;
  FuzzyDate? _birth;
  String _subtype = 'biological';
  String? _otherParent;
  bool _otherParentInit = false;
  bool _marryOtherParent = true;
  int? _marriedSince;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    switch (widget.preset) {
      case 'father':
        _kind = RelateKind.parent;
        _gender = Gender.male;
      case 'mother':
        _kind = RelateKind.parent;
        _gender = Gender.female;
      case 'child':
        _kind = RelateKind.child;
      case 'spouse':
        _kind = RelateKind.spouse;
        _subtype = 'married';
      case 'friend':
        _kind = RelateKind.friend;
        _subtype = 'friend';
      case 'sibling':
        _kind = RelateKind.sibling;
        _subtype = 'full';
    }
    if (widget.existingId != null) {
      _existing = true;
      _existingId = widget.existingId;
    }
  }

  @override
  void dispose() {
    _first.dispose();
    _initials.dispose();
    _middle.dispose();
    _last.dispose();
    super.dispose();
  }

  void _setKind(RelateKind k) => setState(() {
    _kind = k;
    _error = null;
    _subtype = switch (k) {
      RelateKind.parent || RelateKind.child => 'biological',
      RelateKind.spouse => 'married',
      RelateKind.sibling => 'full',
      RelateKind.friend => 'friend',
    };
  });

  List<(String, String, String)> get _subtypes => switch (_kind) {
    RelateKind.parent => const [
      ('biological', 'Birth parent', ''),
      ('step', 'Step-parent', 'Married to a parent'),
      ('adopted', 'Adoptive parent', ''),
      ('guardian', 'Guardian', ''),
    ],
    RelateKind.child => const [
      ('biological', 'Birth child', ''),
      ('adopted', 'Adopted child', ''),
      ('step', 'Stepchild', 'A partner’s child'),
    ],
    RelateKind.spouse => const [
      ('married', 'Married', ''),
      ('divorced', 'Former spouse', 'Divorced or separated'),
      ('widowed', 'Widowed', ''),
    ],
    RelateKind.sibling => const [
      ('full', 'Same parents', ''),
      ('half', 'Half-sibling', 'One parent shared'),
      ('step', 'Step-sibling', 'Through a parent’s marriage'),
    ],
    RelateKind.friend => const [],
  };

  String _question(Person anchor) => switch (_kind) {
    RelateKind.friend => '',
    RelateKind.parent => 'How is this person ${anchor.displayName}’s parent?',
    RelateKind.child => 'How is this person ${anchor.displayName}’s child?',
    RelateKind.spouse => 'Are they still together?',
    RelateKind.sibling => 'Do they share both parents?',
  };

  String _preview(FamilyGraph g, Person anchor) {
    final name = _existing
        ? (g[_existingId ?? '']?.displayName ?? 'They')
        : (_first.text.trim().isEmpty ? 'This person' : _first.text.trim());
    String gw(String m, String f, String o) => _effectiveGender(g) == Gender.male ? m : (_effectiveGender(g) == Gender.female ? f : o);
    final rel = switch (_kind) {
      RelateKind.parent => gw('father', 'mother', 'parent'),
      RelateKind.child => gw('son', 'daughter', 'child'),
      RelateKind.spouse => gw('husband', 'wife', 'partner'),
      RelateKind.sibling => gw('brother', 'sister', 'sibling'),
      RelateKind.friend => 'friend',
    };
    final prefix = switch (_subtype) {
      'step' => 'step',
      'adopted' => _kind == RelateKind.child ? 'adopted ' : 'adoptive ',
      'half' => 'half-',
      'divorced' => 'former ',
      'guardian' => '',
      _ => '',
    };
    final word = _subtype == 'guardian' ? 'guardian' : '$prefix$rel';
    var s = '$name will be added as ${anchor.displayName}’s $word.';
    if (_kind == RelateKind.child && _otherParent != null) {
      s += ' ${g[_otherParent!]?.displayName} will be the other parent.';
    }
    return s;
  }

  Gender _effectiveGender(FamilyGraph g) => _existing ? (g[_existingId ?? '']?.gender ?? Gender.unknown) : _gender;

  Future<void> _save(FamilyGraph g) async {
    final repo = ref.read(familyRepositoryProvider);
    setState(() {
      _saving = true;
      _error = null;
    });
    String? createdId;
    try {
      String targetId;
      if (_existing) {
        if (_existingId == null) throw RelationValidationException(const ValidationError('Choose someone from the list.'));
        targetId = _existingId!;
      } else {
        createdId = await repo.createPerson(
          Person(
            id: '',
            givenName: _first.text,
            nameInitials: _initials.text,
            middleName: _middle.text,
            familyName: _last.text,
            gender: _gender,
            birth: _birth,
          ),
        );
        targetId = createdId;
      }
      final anchor = widget.anchorId;
      switch (_kind) {
        case RelateKind.parent:
          final otherParents = g.parentsOf(anchor).toList();
          await repo.addParent(childId: anchor, parentId: targetId, type: ParentType.values.byName(_subtype));
          if (_subtype == 'biological' && _marryOtherParent && otherParents.length == 1 && g.partnerships(otherParents.first).isEmpty) {
            await repo.addPartnership(otherParents.first, targetId);
          }
        case RelateKind.child:
          final type = ParentType.values.byName(_subtype);
          await repo.addParent(childId: targetId, parentId: anchor, type: type);
          if (_otherParent != null) {
            await repo.addParent(childId: targetId, parentId: _otherParent!, type: type == ParentType.step ? ParentType.biological : type);
          }
        case RelateKind.spouse:
          await repo.addPartnership(
            anchor,
            targetId,
            status: PartnershipStatus.values.byName(_subtype),
            start: _marriedSince == null ? null : FuzzyDate(year: _marriedSince!),
          );
        case RelateKind.sibling:
          await repo.addSibling(anchor, targetId, type: SiblingType.values.byName(_subtype));
        case RelateKind.friend:
          await repo.addFriend(anchor, targetId, sinceYear: _marriedSince);
      }
      if (widget.becomeMe && createdId != null) {
        await repo.setMe(createdId);
        if (mounted) context.go('/tree');
        return;
      }
      if (mounted) context.pop();
    } on RelationValidationException catch (e) {
      if (createdId != null) await repo.purge(createdId);
      setState(() => _error = e.error.message);
    } catch (e) {
      if (createdId != null) await repo.purge(createdId);
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kin = ref.watch(kinshipProvider).value;
    final anchor = kin?.graph[widget.anchorId];
    if (kin == null || anchor == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final g = kin.graph;
    final partners = g.partnerships(anchor.id).map((p) => g[p.other(anchor.id)]!).toList();
    if (!_otherParentInit) {
      _otherParentInit = true;
      final current = g.partnerships(anchor.id).where((p) => p.isCurrent).toList();
      if (current.length == 1) _otherParent = current.first.other(anchor.id);
    }
    final otherParentsOfAnchor = g.parentsOf(anchor.id).toList();
    final t = Theme.of(context).textTheme;
    final canSave = _existing ? _existingId != null : _first.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Add a relative or friend')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const Text('Related to', style: TextStyle(fontSize: 13, color: Palette.inkSoft)),
          const SizedBox(height: 6),
          Card(
            child: ListTile(
              leading: PersonAvatar(person: anchor, side: kin.side(anchor.id), isMe: anchor.id == kin.viewerId),
              title: Text(
                anchor.id == kin.viewerId ? '${anchor.displayName} (you)' : anchor.fullName,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<RelateKind>(
              segments: const [
                ButtonSegment(value: RelateKind.parent, label: Text('Parent')),
                ButtonSegment(value: RelateKind.child, label: Text('Child')),
                ButtonSegment(value: RelateKind.spouse, label: Text('Spouse')),
                ButtonSegment(value: RelateKind.sibling, label: Text('Sibling')),
                ButtonSegment(value: RelateKind.friend, label: Text('Friend')),
              ],
              selected: {_kind},
              showSelectedIcon: false,
              onSelectionChanged: (s) => _setKind(s.first),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('New person')),
                ButtonSegment(value: true, label: Text('Already in the tree')),
              ],
              selected: {_existing},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _existing = s.first),
            ),
          ),
          const SizedBox(height: 16),
          if (!_existing) ...[
            TextField(
              controller: _initials,
              decoration: const InputDecoration(labelText: 'Initials (optional)', helperText: 'Written before the name, such as M or K P'),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _first,
              decoration: const InputDecoration(labelText: 'First name'),
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _middle,
              decoration: const InputDecoration(labelText: 'Middle name (optional)'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _last,
              decoration: const InputDecoration(labelText: 'Last name (optional)'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            GenderPicker(value: _gender, onChanged: (v) => setState(() => _gender = v)),
            const SizedBox(height: 12),
            FuzzyDateField(label: 'Date of birth (optional)', value: _birth, onChanged: (d) => setState(() => _birth = d)),
          ] else
            _ExistingPicker(
              graph: g,
              kinship: kin,
              exclude: anchor.id,
              selected: _existingId,
              search: _search,
              onSearch: (s) => setState(() => _search = s),
              onPick: (id) => setState(() => _existingId = id),
            ),
          const SizedBox(height: 20),
          if (_subtypes.isNotEmpty) Text(_question(anchor), style: t.titleMedium),
          const SizedBox(height: 8),
          RadioGroup<String>(
            groupValue: _subtype,
            onChanged: (v) => setState(() => _subtype = v!),
            child: Column(
              children: [
                for (final (value, label, sub) in _subtypes)
                  RadioListTile<String>(
                    value: value,
                    title: Text(label),
                    subtitle: sub.isEmpty ? null : Text(sub),
                    contentPadding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
          if (_kind == RelateKind.child && partners.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Other parent', style: t.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in partners)
                  ChoiceChip(
                    avatar: CircleAvatar(
                      backgroundColor: Palette.greenTint,
                      child: Text(p.initials, style: const TextStyle(fontSize: 10)),
                    ),
                    label: Text(p.displayName),
                    selected: _otherParent == p.id,
                    onSelected: (_) => setState(() => _otherParent = p.id),
                  ),
                ChoiceChip(
                  label: const Text('Someone else'),
                  selected: _otherParent == null,
                  onSelected: (_) => setState(() => _otherParent = null),
                ),
              ],
            ),
          ],
          if (_kind == RelateKind.parent &&
              _subtype == 'biological' &&
              otherParentsOfAnchor.length == 1 &&
              g.partnerships(otherParentsOfAnchor.first).isEmpty)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _marryOtherParent,
              onChanged: (v) => setState(() => _marryOtherParent = v ?? false),
              title: Text('Married to ${g[otherParentsOfAnchor.first]!.displayName}'),
            ),
          if (_kind == RelateKind.spouse || _kind == RelateKind.friend) ...[
            const SizedBox(height: 8),
            TextField(
              key: ValueKey(_kind),
              decoration: InputDecoration(
                labelText: _kind == RelateKind.friend ? 'Friends since (optional year)' : 'Married since (optional year)',
              ),
              keyboardType: TextInputType.number,
              onChanged: (v) => _marriedSince = int.tryParse(v),
            ),
          ],
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Palette.greenTint, borderRadius: BorderRadius.circular(12)),
            child: Text(_preview(g, anchor), style: const TextStyle(color: Palette.greenDark)),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Palette.dangerTint, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Palette.danger),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(_error!, style: const TextStyle(color: Palette.danger)),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: canSave && !_saving ? () => _save(g) : null,
            child: Text(_kind == RelateKind.friend ? 'Save friend' : 'Save to tree'),
          ),
        ],
      ),
    );
  }
}

class _ExistingPicker extends StatelessWidget {
  const _ExistingPicker({
    required this.graph,
    required this.kinship,
    required this.exclude,
    required this.selected,
    required this.search,
    required this.onSearch,
    required this.onPick,
  });

  final FamilyGraph graph;
  final Kinship kinship;
  final String exclude;
  final String? selected;
  final String search;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onPick;

  bool _unlinked(String id) =>
      graph.parentEdges(id).isEmpty && graph.childEdges(id).isEmpty && graph.partnerships(id).isEmpty && graph.siblingLinks(id).isEmpty;

  @override
  Widget build(BuildContext context) {
    final q = search.trim().toLowerCase();
    final people =
        graph.visiblePeople
            .where((p) => p.id != exclude)
            .where((p) => q.isEmpty || p.fullName.toLowerCase().contains(q) || p.nickname.toLowerCase().contains(q))
            .toList()
          ..sort((a, b) {
            final ua = _unlinked(a.id) ? 0 : 1, ub = _unlinked(b.id) ? 0 : 1;
            return ua != ub ? ua.compareTo(ub) : a.fullName.compareTo(b.fullName);
          });
    return Column(
      children: [
        TextField(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Find someone already in the tree'),
          onChanged: onSearch,
        ),
        const SizedBox(height: 8),
        for (final p in people.take(30))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: PersonAvatar(person: p, side: kinship.side(p.id), isMe: p.id == kinship.viewerId),
            title: Text(p.id == kinship.viewerId ? '${p.displayName} (you)' : p.fullName),
            subtitle: Text(_unlinked(p.id) ? 'Added from a photo tag · not linked yet' : (kinship.label(p.id)?.text ?? '')),
            trailing: selected == p.id ? const Icon(Icons.check_circle, color: Palette.green) : null,
            onTap: () => onPick(p.id),
          ),
      ],
    );
  }
}
