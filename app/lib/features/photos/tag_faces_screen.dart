import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../data/photo_repository.dart';
import '../../ui/theme.dart';
import '../person/edit_screen.dart' show FaceCrop;
import 'gallery_screen.dart';
import 'person_picker.dart';

final _suggestionsProvider = FutureProvider.family((ref, String faceId) => ref.watch(photoRepositoryProvider).suggestionsFor(faceId));

/// Steps through untagged faces one at a time.
class TagFacesScreen extends ConsumerStatefulWidget {
  const TagFacesScreen({super.key});

  @override
  ConsumerState<TagFacesScreen> createState() => _TagFacesScreenState();
}

class _TagFacesScreenState extends ConsumerState<TagFacesScreen> {
  int _done = 0;
  int? _total;

  @override
  Widget build(BuildContext context) {
    final queue = ref.watch(untaggedProvider).value;
    final storage = ref.watch(photoStorageProvider);
    if (queue == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    _total ??= queue.length;
    if (queue.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_outline, size: 56, color: Palette.green),
                const SizedBox(height: 12),
                Text('All faces have a name', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 20),
                FilledButton(onPressed: () => context.pop(), child: const Text('Done')),
              ],
            ),
          ),
        ),
      );
    }
    final FaceBox face = queue.first;
    final suggestions = ref.watch(_suggestionsProvider(face.row.id)).value ?? const [];
    final repo = ref.read(photoRepositoryProvider);
    final total = _total! < _done + queue.length ? _done + queue.length : _total!;

    return Scaffold(
      appBar: AppBar(title: const Text('Who is this?')),
      body: ListView(
        key: ValueKey(face.row.id),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text('Face ${_done + 1} of $total', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          Row(
            children: [
              FaceCrop(
                file: File(storage.thumbPath(face.photo.sha256)),
                box: face.box,
                size: 120,
                aspect: (face.photo.width ?? 1) / (face.photo.height ?? 1),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InkWell(
                  onTap: () => context.push('/photo/${face.photo.id}'),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(File(storage.thumbPath(face.photo.sha256)), height: 120, fit: BoxFit.cover, cacheWidth: 400),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          PersonPicker(
            suggestions: suggestions,
            onPick: (id) async {
              await repo.tagFace(face.row.id, id);
              setState(() => _done++);
            },
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () async {
              await repo.skipFace(face.row.id);
              setState(() => _done++);
            },
            child: const Text('Skip, not family'),
          ),
        ],
      ),
    );
  }
}
