import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../ui/avatar.dart';
import '../../ui/theme.dart';
import 'import_review_screen.dart';

final photosProvider = StreamProvider((ref) => ref.watch(photoRepositoryProvider).watchPhotos());
final albumsProvider = StreamProvider((ref) => ref.watch(photoRepositoryProvider).watchAlbums());
final untaggedProvider = StreamProvider((ref) => ref.watch(photoRepositoryProvider).watchUntagged());
final albumPhotosProvider = StreamProvider.family((ref, String id) => ref.watch(photoRepositoryProvider).watchAlbumPhotos(id));

/// Imports with the system photo picker, so no broad photo-library permission is needed.
Future<List<String>> importPhotos(BuildContext context, WidgetRef ref, {String? albumId}) async {
  final picked = await ImagePicker().pickMultiImage();
  if (picked.isEmpty || !context.mounted) return const [];
  final files = await ImportReviewScreen.open(context, picked.map((f) => f.path).toList());
  if (files == null || files.isEmpty || !context.mounted) return const [];
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(SnackBar(content: Text('Importing ${files.length} photos…'), duration: const Duration(seconds: 30)));
  try {
    final ids = await ref.read(photoRepositoryProvider).importFiles(files, albumId: albumId);
    messenger.hideCurrentSnackBar();
    final skipped = files.length - ids.length;
    messenger.showSnackBar(
      SnackBar(
        content: Text('Imported ${ids.length} ${ids.length == 1 ? 'photo' : 'photos'}${skipped > 0 ? ' · $skipped already here' : ''}'),
      ),
    );
    return ids;
  } catch (e) {
    messenger.hideCurrentSnackBar();
    if (context.mounted) showError(context, e);
    return const [];
  }
}

Future<String?> askName(BuildContext context, {required String title, String initial = '', String action = 'Save'}) {
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(controller: c, autofocus: true, textCapitalization: TextCapitalization.sentences),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: Text(action)),
      ],
    ),
  );
}

class PhotoGrid extends ConsumerWidget {
  const PhotoGrid({super.key, required this.photos});
  final List<PhotoRow> photos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storage = ref.watch(photoStorageProvider);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 4, crossAxisSpacing: 4),
        itemCount: photos.length,
        itemBuilder: (context, i) => Semantics(
          button: true,
          label: photos[i].title.isEmpty ? 'Photo' : photos[i].title,
          child: InkWell(
            onTap: () => context.push('/photo/${photos[i].id}'),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(storage.thumbPath(photos[i].sha256)),
                fit: BoxFit.cover,
                cacheWidth: 300,
                errorBuilder: (_, _, _) => Container(color: Palette.divider),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(photosProvider).value ?? const [];
    final albums = ref.watch(albumsProvider).value ?? const [];
    final untagged = ref.watch(untaggedProvider).value ?? const [];
    final storage = ref.watch(photoStorageProvider);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Photos', style: t.headlineMedium),
                          Text('${photos.length} photos · ${albums.length} albums', style: t.bodySmall),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                      onPressed: () => importPhotos(context, ref),
                      icon: const Icon(Icons.add_photo_alternate_outlined, size: 20),
                      label: const Text('Import'),
                    ),
                  ],
                ),
              ),
            ),
            if (untagged.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Card(
                    color: Palette.greenTint,
                    child: ListTile(
                      leading: const Icon(Icons.face_retouching_natural, color: Palette.green),
                      title: Text(
                        '${untagged.length} ${untagged.length == 1 ? 'face needs' : 'faces need'} a name',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('Tag them to link photos to people'),
                      trailing: FilledButton(
                        style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                        onPressed: () => context.push('/tag'),
                        child: const Text('Review'),
                      ),
                    ),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: SectionTitle(
                'Albums',
                trailing: TextButton.icon(
                  onPressed: () async {
                    final name = await askName(context, title: 'New album', action: 'Create');
                    if (name != null && name.isNotEmpty) await ref.read(photoRepositoryProvider).createAlbum(name);
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('New album'),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: albums.isEmpty ? 48 : 170,
                child: albums.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text('Group photos into albums such as Weddings or Old prints.', style: TextStyle(color: Palette.inkSoft)),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        itemCount: albums.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, i) {
                          final a = albums[i];
                          return InkWell(
                            onTap: () => context.push('/album/${a.album.id}'),
                            child: SizedBox(
                              width: 140,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: a.cover == null
                                        ? Container(
                                            width: 140,
                                            height: 120,
                                            color: Palette.divider,
                                            child: const Icon(Icons.photo_album_outlined, color: Palette.inkSoft),
                                          )
                                        : Image.file(
                                            File(storage.thumbPath(a.cover!.sha256)),
                                            width: 140,
                                            height: 120,
                                            fit: BoxFit.cover,
                                            cacheWidth: 420,
                                          ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${a.album.name} · ${a.count}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SectionTitle(
                'All photos',
                trailing: Text('Newest first  ', style: TextStyle(fontSize: 13, color: Palette.inkSoft)),
              ),
            ),
            if (photos.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Text(
                    'Import family photos. Faces are found on this device, and you choose who each one is.',
                    style: TextStyle(color: Palette.inkSoft),
                  ),
                ),
              ),
            PhotoGrid(photos: photos),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class AlbumScreen extends ConsumerWidget {
  const AlbumScreen({super.key, required this.albumId});
  final String albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(albumsProvider).value ?? const [];
    final album = albums.where((a) => a.album.id == albumId).firstOrNull;
    final photos = ref.watch(albumPhotosProvider(albumId)).value ?? const [];
    final repo = ref.read(photoRepositoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(album?.album.name ?? 'Album'),
        actions: [
          IconButton(
            tooltip: 'Add photos',
            onPressed: () => importPhotos(context, ref, albumId: albumId),
            icon: const Icon(Icons.add_photo_alternate_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'rename') {
                final name = await askName(context, title: 'Rename album', initial: album?.album.name ?? '');
                if (name != null && name.isNotEmpty) await repo.renameAlbum(albumId, name);
              } else if (v == 'delete') {
                await repo.deleteAlbum(albumId);
                if (context.mounted) context.pop();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'rename', child: Text('Rename')),
              PopupMenuItem(value: 'delete', child: Text('Delete album (photos stay)')),
            ],
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          if (photos.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No photos yet. Add some, or add photos to this album from a photo’s menu.'),
              ),
            ),
          PhotoGrid(photos: photos),
        ],
      ),
    );
  }
}
