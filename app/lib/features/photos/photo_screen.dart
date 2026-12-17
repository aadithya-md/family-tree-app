import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../ui/avatar.dart';
import '../../ui/theme.dart';
import 'gallery_screen.dart';
import 'person_picker.dart';

final photoProvider = StreamProvider.family((ref, String id) => ref.watch(photoRepositoryProvider).watchPhoto(id));
final facesProvider = StreamProvider.family((ref, String id) => ref.watch(photoRepositoryProvider).watchFaces(id));

class PhotoScreen extends ConsumerStatefulWidget {
  const PhotoScreen({super.key, required this.photoId, this.tagFor});
  final String photoId;

  /// Offered first when tagging, after adding a photo from someone's profile.
  final String? tagFor;

  @override
  ConsumerState<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends ConsumerState<PhotoScreen> {
  bool _showTags = true;
  bool _zoomed = false;
  int _pointersOnPhoto = 0;
  final _zoom = TransformationController();

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  Future<void> _tag(FaceRow face, Set<String> inPhoto) async {
    final repo = ref.read(photoRepositoryProvider);
    final suggestions = [?widget.tagFor, ...await repo.suggestionsFor(face.id)];
    if (!mounted) return;
    final picked = await showModalBottomSheet<String>(
      useSafeArea: true,
      context: context,
      isScrollControlled: true,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (c, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(20),
          children: [
            Text('Who is this?', style: Theme.of(c).textTheme.titleLarge),
            const SizedBox(height: 12),
            PersonPicker(suggestions: suggestions, exclude: inPhoto, suggestionTitle: 'Suggested', onPick: (id) => Navigator.pop(c, id)),
            if (face.personId != null) ...[
              const SizedBox(height: 8),
              TextButton(onPressed: () => Navigator.pop(c, ''), child: const Text('Remove this tag')),
            ],
          ],
        ),
      ),
    );
    if (picked == null) return;
    if (picked.isEmpty) {
      await repo.untagFace(face.id);
    } else {
      await repo.tagFace(face.id, picked);
    }
  }

  Future<void> _tagSomeone(Set<String> inPhoto) async {
    final picked = await showModalBottomSheet<String>(
      useSafeArea: true,
      context: context,
      isScrollControlled: true,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (c, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(20),
          children: [
            Text('Tag someone', style: Theme.of(c).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('For a face the phone didn’t find.', style: TextStyle(color: Palette.inkSoft)),
            const SizedBox(height: 12),
            PersonPicker(
              suggestions: [?widget.tagFor],
              exclude: inPhoto,
              suggestionTitle: 'Suggested',
              onPick: (id) => Navigator.pop(c, id),
            ),
          ],
        ),
      ),
    );
    if (picked != null) await ref.read(photoRepositoryProvider).addManualTag(widget.photoId, picked);
  }

  Future<void> _addToAlbum() async {
    final albums = ref.read(albumsProvider).value ?? const [];
    final repo = ref.read(photoRepositoryProvider);
    final picked = await showModalBottomSheet<String>(
      useSafeArea: true,
      context: context,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text('Add to album', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            for (final a in albums) ListTile(title: Text(a.album.name), onTap: () => Navigator.pop(c, a.album.id)),
            ListTile(leading: const Icon(Icons.add), title: const Text('New album'), onTap: () => Navigator.pop(c, '')),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    var albumId = picked;
    if (albumId.isEmpty) {
      final name = await askName(context, title: 'New album', action: 'Create');
      if (name == null || name.isEmpty) return;
      albumId = await repo.createAlbum(name);
    }
    await repo.addToAlbum(albumId, [widget.photoId]);
  }

  @override
  Widget build(BuildContext context) {
    final photo = ref.watch(photoProvider(widget.photoId)).value;
    final faces = ref.watch(facesProvider(widget.photoId)).value ?? const [];
    final kin = ref.watch(kinshipProvider).value;
    final storage = ref.watch(photoStorageProvider);
    if (photo == null || kin == null) return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    final aspect = (photo.width ?? 4) / (photo.height ?? 3);
    final tagged = faces.where((f) => f.personId != null && kin.graph[f.personId!] != null).toList();
    final inPhoto = tagged.map((f) => f.personId!).toSet();
    final date = photo.takenAt == null ? '' : MaterialLocalizations.of(context).formatMediumDate(photo.takenAt!);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: _showTags ? 'Hide tags' : 'Show tags',
            onPressed: () => setState(() => _showTags = !_showTags),
            icon: Icon(_showTags ? Icons.label_off_outlined : Icons.label_outline),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              final repo = ref.read(photoRepositoryProvider);
              if (v == 'title') {
                final name = await askName(context, title: 'Photo title', initial: photo.title);
                if (name != null) await repo.setTitle(photo.id, name);
              } else if (v == 'album') {
                await _addToAlbum();
              } else if (v == 'delete') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Delete this photo?'),
                    content: const Text(
                      'It is removed from this phone’s family tree, with its face tags. The copy in your phone’s gallery stays.',
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
                    ],
                  ),
                );
                if (ok == true) {
                  await repo.deletePhoto(photo.id);
                  if (context.mounted) context.pop();
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'title', child: Text('Edit title')),
              PopupMenuItem(value: 'album', child: Text('Add to album')),
              PopupMenuItem(value: 'delete', child: Text('Delete photo')),
            ],
          ),
        ],
      ),
      body: ListView(
        // A second finger on the photo is a pinch, so the list must not take the gesture as a scroll.
        physics: _pointersOnPhoto >= 2 || _zoomed ? const NeverScrollableScrollPhysics() : null,
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(photo.title.isEmpty ? 'Family photo' : photo.title, style: t.headlineSmall),
                Text('$date · ${tagged.length} ${tagged.length == 1 ? 'person' : 'people'} tagged', style: t.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AspectRatio(
            aspectRatio: aspect,
            child: LayoutBuilder(
              builder: (context, c) {
                // Boxes and labels live inside the zoomed child, so they stay on the faces.
                return Listener(
                  onPointerDown: (_) => setState(() => _pointersOnPhoto++),
                  onPointerUp: (_) => setState(() => _pointersOnPhoto = (_pointersOnPhoto - 1).clamp(0, 10)),
                  onPointerCancel: (_) => setState(() => _pointersOnPhoto = (_pointersOnPhoto - 1).clamp(0, 10)),
                  child: InteractiveViewer(
                    transformationController: _zoom,
                    minScale: 1,
                    maxScale: 6,
                    panEnabled: _zoomed,
                    clipBehavior: Clip.hardEdge,
                    onInteractionEnd: (_) => setState(() => _zoomed = _zoom.value.getMaxScaleOnAxis() > 1.01),
                    child: SizedBox(
                      width: c.maxWidth,
                      height: c.maxHeight,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: Image.file(File(storage.originalPath(photo.fileName)), fit: BoxFit.cover, cacheWidth: 2400),
                          ),
                          if (_showTags)
                            for (final f in faces.where((f) => f.source != 'manual'))
                              Positioned(
                                left: f.boxX * c.maxWidth,
                                top: f.boxY * c.maxHeight,
                                child: _FaceBox(
                                  width: f.boxW * c.maxWidth,
                                  height: f.boxH * c.maxHeight,
                                  label: f.personId == null ? 'Who is this?' : (kin.graph[f.personId!]?.displayName ?? '?'),
                                  untagged: f.personId == null,
                                  onTap: () => _tag(f, inPhoto),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SectionTitle(
            'In this photo',
            trailing: TextButton(onPressed: () => _tagSomeone(inPhoto), child: const Text('+ Tag someone')),
          ),
          if (tagged.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                faces.isEmpty ? 'No faces found. Tag people by hand.' : 'Tap a face or a ? badge to say who it is.',
                style: const TextStyle(color: Palette.inkSoft),
              ),
            ),
          for (final f in tagged)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: PersonAvatar(person: kin.graph[f.personId!]!, side: kin.side(f.personId!), isMe: f.personId == kin.viewerId),
              title: Text(kin.graph[f.personId!]!.fullName),
              subtitle: Text(kin.label(f.personId!)?.text ?? ''),
              trailing: PopupMenuButton<String>(
                onSelected: (v) async {
                  final repo = ref.read(photoRepositoryProvider);
                  if (v == 'profile') await repo.setProfileFace(f.personId!, f.id);
                  if (v == 'untag') await repo.untagFace(f.id);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'profile', child: Text('Use as profile photo')),
                  PopupMenuItem(value: 'untag', child: Text('Remove tag')),
                ],
              ),
              onTap: () => context.push('/person/${f.personId}'),
            ),
        ],
      ),
    );
  }
}

class _FaceBox extends StatelessWidget {
  const _FaceBox({required this.width, required this.height, required this.label, required this.untagged, required this.onTap});
  final double width;
  final double height;
  final String label;
  final bool untagged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: untagged ? 'Untagged face. Who is this?' : label,
    // The label sits under the box inside this widget's bounds, so taps on it land too.
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: untagged ? Palette.motherDot : Colors.white, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onTap,
          // Untagged faces get a small “?” badge so crowded group photos stay readable.
          child: untagged
              ? Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: Palette.motherDot, shape: BoxShape.circle),
                  child: const Text(
                    '?',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Palette.ink),
                  ),
                )
              : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: Palette.ink.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    label,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
        ),
      ],
    ),
  );
}
