import 'dart:io';

import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../data/photo_repository.dart';
import '../../ui/avatar.dart';
import '../../ui/fields.dart';
import '../../ui/theme.dart';

final taggedFacesProvider = StreamProvider.family((ref, String id) => ref.watch(photoRepositoryProvider).watchTaggedFacesOf(id));

class EditPersonScreen extends ConsumerStatefulWidget {
  const EditPersonScreen({super.key, required this.personId});
  final String personId;

  @override
  ConsumerState<EditPersonScreen> createState() => _EditPersonScreenState();
}

class _EditPersonScreenState extends ConsumerState<EditPersonScreen> {
  Person? _p;
  final _first = TextEditingController();
  final _initials = TextEditingController();
  final _middle = TextEditingController();
  final _last = TextEditingController();
  final _nick = TextEditingController();
  final _birthPlace = TextEditingController();
  final _deathPlace = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();
  final _override = TextEditingController();
  String? _originalOverride;

  @override
  void dispose() {
    for (final c in [_initials, _first, _middle, _last, _nick, _birthPlace, _deathPlace, _phone, _notes, _override]) {
      c.dispose();
    }
    super.dispose();
  }

  void _init(Person p, String? override) {
    _p = p;
    _first.text = p.givenName;
    _initials.text = p.nameInitials;
    _middle.text = p.middleName;
    _last.text = p.familyName;
    _nick.text = p.nickname;
    _birthPlace.text = p.birthPlace;
    _deathPlace.text = p.deathPlace;
    _phone.text = p.phone;
    _notes.text = p.notes;
    _override.text = override ?? '';
    _originalOverride = override;
  }

  Future<void> _save() async {
    final p = _p!;
    if (_first.text.trim().isEmpty) return;
    final updated = p.copyWith(
      givenName: _first.text.trim(),
      nameInitials: _initials.text.trim(),
      middleName: _middle.text.trim(),
      familyName: _last.text.trim(),
      nickname: _nick.text.trim(),
      birthPlace: _birthPlace.text.trim(),
      deathPlace: _deathPlace.text.trim(),
      phone: _phone.text.trim(),
      notes: _notes.text.trim(),
    );
    final repo = ref.read(familyRepositoryProvider);
    await repo.updatePerson(updated);
    final lang = ref.read(settingsProvider).language == RelationLanguage.malayalam ? 'ml' : 'en';
    if (_override.text.trim() != (_originalOverride ?? '')) {
      await repo.setOverride(p.id, lang, _override.text);
    }
    if (mounted) context.pop();
  }

  Future<void> _pickFace(List<FaceBox> faces) async {
    final storage = ref.read(photoStorageProvider);
    final picked = await showModalBottomSheet<String>(
      useSafeArea: true,
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pick a face from a tagged photo', style: Theme.of(c).textTheme.titleMedium),
              const SizedBox(height: 12),
              if (faces.isEmpty) const Text('Tag this person in a photo first.'),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final f in faces)
                    InkWell(
                      onTap: () => Navigator.pop(c, f.row.id),
                      child: FaceCrop(
                        file: File(storage.thumbPath(f.photo.sha256)),
                        box: f.box,
                        size: 72,
                        aspect: (f.photo.width ?? 1) / (f.photo.height ?? 1),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) await ref.read(photoRepositoryProvider).setProfileFace(widget.personId, picked);
  }

  @override
  Widget build(BuildContext context) {
    final kin = ref.watch(kinshipProvider).value;
    final current = kin?.graph[widget.personId];
    if (kin == null || current == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_p == null) _init(current, kin.overrides[widget.personId]);
    final p = _p!.copyWith(profileFaceId: () => current.profileFaceId);
    final faces = ref.watch(taggedFacesProvider(widget.personId)).value ?? const [];
    final isMl = kin.settings.language == RelationLanguage.malayalam;
    final links =
        kin.graph.parentEdges(p.id).length +
        kin.graph.childEdges(p.id).length +
        kin.graph.partnerships(p.id).length +
        kin.graph.siblingsOf(p.id).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit details'),
        actions: [TextButton(onPressed: _first.text.trim().isEmpty ? null : _save, child: const Text('Save'))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Row(
            children: [
              PersonAvatar(person: p, size: 72, side: kin.side(p.id), isMe: p.id == kin.viewerId),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickFace(faces),
                  child: Text(faces.isEmpty ? 'Tag them in a photo first' : 'Pick a face from a tagged photo'),
                ),
              ),
            ],
          ),
          const SectionHeader('Name'),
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
          TextField(
            controller: _nick,
            decoration: const InputDecoration(labelText: 'Nickname in the family'),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          GenderPicker(
            value: p.gender,
            onChanged: (g) => setState(() => _p = _p!.copyWith(gender: g)),
          ),
          const SectionHeader('Life'),
          FuzzyDateField(
            label: 'Date of birth',
            value: p.birth,
            onChanged: (d) => setState(() => _p = _p!.copyWith(birth: () => d)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _birthPlace,
            decoration: const InputDecoration(labelText: 'Birthplace'),
            textCapitalization: TextCapitalization.words,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Living'),
            subtitle: const Text('Turn off to add date of death'),
            value: !p.isDeceased,
            onChanged: (v) => setState(() => _p = _p!.copyWith(living: v ? Living.yes : Living.no, death: v ? () => null : null)),
          ),
          if (p.isDeceased) ...[
            FuzzyDateField(
              label: 'Date of death',
              value: p.death,
              onChanged: (d) => setState(() => _p = _p!.copyWith(death: () => d)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _deathPlace,
              decoration: const InputDecoration(labelText: 'Place'),
              textCapitalization: TextCapitalization.words,
            ),
          ],
          const SectionHeader('Contact and notes'),
          TextField(
            controller: _phone,
            decoration: const InputDecoration(labelText: 'Phone'),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            decoration: const InputDecoration(labelText: 'Story or notes'),
            maxLines: 4,
            minLines: 2,
          ),
          if (p.id != kin.viewerId) ...[
            const SectionHeader('What you call them'),
            TextField(
              controller: _override,
              decoration: InputDecoration(
                labelText: isMl ? 'Family name for them, such as Kunjamma' : 'Family name for them',
                helperText: 'Leave empty to use “${kin.label(p.id)?.text ?? ''}”',
              ),
            ),
          ],
          const SectionHeader('Relationships'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Edit or remove relationships ($links)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/person/${p.id}/relationships'),
          ),
          if (p.id != kin.viewerId) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Palette.danger,
                side: const BorderSide(color: Palette.danger),
              ),
              onPressed: () => context.push('/person/${p.id}/delete'),
              child: Text('Delete ${p.displayName} from the tree'),
            ),
          ],
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 10),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// Shows the face box of a thumbnail, scaled to fill a circle.
class FaceCrop extends StatelessWidget {
  const FaceCrop({super.key, required this.file, required this.box, required this.size, this.aspect = 1});
  final File file;
  final Rect box;
  final double size;

  /// Image width over height.
  final double aspect;

  @override
  Widget build(BuildContext context) {
    final a = aspect <= 0 ? 1.0 : aspect;
    final faceSide = (box.width > box.height / a ? box.width : box.height / a) * 1.5;
    final dw = size / faceSide.clamp(0.02, 10.0);
    final dh = dw / a;
    final cx = box.left + box.width / 2;
    final cy = box.top + box.height / 2;
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: OverflowBox(
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          alignment: Alignment.topLeft,
          child: Transform.translate(
            offset: Offset(size / 2 - cx * dw, size / 2 - cy * dh),
            child: Image.file(file, width: dw, height: dh, fit: BoxFit.fill),
          ),
        ),
      ),
    );
  }
}
