import 'dart:io';

import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/providers.dart';
import '../../ui/avatar.dart';
import '../../ui/fields.dart';
import '../../ui/theme.dart';
import '../photos/import_review_screen.dart' show cropPhoto;

class AboutYouScreen extends ConsumerStatefulWidget {
  const AboutYouScreen({super.key});

  @override
  ConsumerState<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends ConsumerState<AboutYouScreen> {
  final _first = TextEditingController();
  final _initials = TextEditingController();
  final _middle = TextEditingController();
  final _last = TextEditingController();
  Gender _gender = Gender.unknown;
  FuzzyDate? _birth;
  String? _photoPath;
  bool _saving = false;

  @override
  void dispose() {
    _first.dispose();
    _initials.dispose();
    _middle.dispose();
    _last.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (x == null) return;
    final cropped = await cropPhoto(x.path, title: 'Crop your photo');
    if (mounted) setState(() => _photoPath = cropped ?? x.path);
  }

  Future<void> _continue() async {
    if (_first.text.trim().isEmpty) return;
    setState(() => _saving = true);
    // Setting “me” moves the router off this screen, so read everything first and set it last.
    final repo = ref.read(familyRepositoryProvider);
    final photos = ref.read(photoRepositoryProvider);
    try {
      final id = await repo.createPerson(
        Person(
          id: '',
          givenName: _first.text,
          nameInitials: _initials.text,
          middleName: _middle.text,
          familyName: _last.text,
          gender: _gender,
          birth: _birth,
          living: Living.yes,
        ),
      );
      if (_photoPath != null) {
        final ids = await photos.importFiles([_photoPath!]);
        if (ids.isNotEmpty) {
          final faceId = await photos.largestFace(ids.first) ?? await photos.addManualTag(ids.first, id);
          await photos.tagFace(faceId, id);
          await photos.setProfileFace(id, faceId);
        }
      }
      await repo.setMe(id);
      if (mounted) context.go('/tree');
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('About you')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text('Let’s start with you', style: t.headlineSmall),
          const SizedBox(height: 6),
          Text('You’ll be the centre of the tree. Only your name is needed now.', style: t.bodyMedium?.copyWith(color: Palette.inkSoft)),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: Palette.greenTint,
                backgroundImage: _photoPath == null ? null : FileImage(File(_photoPath!)),
                child: _photoPath == null ? const Icon(Icons.add_a_photo_outlined, color: Palette.green) : null,
              ),
              title: const Text('Your photo', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Add a photo so relatives recognise you. You can do this later.'),
              onTap: _pickPhoto,
            ),
          ),
          const SizedBox(height: 20),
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
            decoration: const InputDecoration(
              labelText: 'Last name (optional)',
              helperText: 'Family or house name, if it comes after the name',
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 16),
          const Text('Gender', style: TextStyle(fontSize: 13, color: Palette.inkSoft)),
          const SizedBox(height: 6),
          GenderPicker(value: _gender, onChanged: (g) => setState(() => _gender = g)),
          const SizedBox(height: 16),
          FuzzyDateField(
            label: 'Date of birth (optional)',
            value: _birth,
            onChanged: (d) => setState(() => _birth = d),
            showCertainty: false,
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _first.text.trim().isEmpty || _saving ? null : _continue,
            child: _saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Continue'),
          ),
        ],
      ),
    );
  }
}
