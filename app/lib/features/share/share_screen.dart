import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../data/tree_file.dart';
import '../../export/exporters.dart';
import '../../ui/avatar.dart';
import '../../ui/theme.dart';

enum ShareFormat { picture, pdf, treeFile, gedcom }

class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen({super.key});

  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  ShareFormat _format = ShareFormat.picture;
  bool _hideLiving = true;
  bool _photos = false;
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    final box = context.findRenderObject() as RenderBox?;
    try {
      final kin = ref.read(kinshipProvider).value!;
      final exporter = TreeExporter(kin);
      final (File file, String mime) = switch (_format) {
        ShareFormat.picture => (await exporter.picture(avatars: await _avatars(kin)), 'image/png'),
        ShareFormat.pdf => (await exporter.pdfChart(), 'application/pdf'),
        ShareFormat.gedcom => (await exporter.gedcom(hideLivingDetails: _hideLiving), 'text/vnd.familysearch.gedcom'),
        ShareFormat.treeFile => (
          await ref
              .read(treeFileServiceProvider)
              .export(await getTemporaryDirectory(), TreeFileOptions(includePhotos: _photos, hideLivingDetails: _hideLiving)),
          'application/zip',
        ),
      };
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: mime)],
          subject: 'Our family tree',
          sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<Map<String, ui.Image>> _avatars(Kinship kin) async {
    final storage = ref.read(photoStorageProvider);
    final out = <String, ui.Image>{};
    for (final p in kin.graph.visiblePeople) {
      final f = p.profileFaceId;
      if (f == null) continue;
      final file = File(storage.avatarPath(f));
      if (!await file.exists()) continue;
      final codec = await ui.instantiateImageCodec(await file.readAsBytes());
      out[f] = (await codec.getNextFrame()).image;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget option(ShareFormat f, IconData icon, String title, String sub) {
      final selected = _format == f;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
          color: selected ? Palette.greenTint : null,
          child: ListTile(
            leading: Icon(icon, color: selected ? Palette.green : null),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(sub),
            trailing: selected ? const Icon(Icons.check_circle, color: Palette.green) : null,
            onTap: () => setState(() => _format = f),
          ),
        ),
      );
    }

    final hasDetails = _format == ShareFormat.treeFile || _format == ShareFormat.gedcom;
    return Scaffold(
      appBar: AppBar(title: const Text('Share the tree')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text('Your tree stays on this device. Sharing sends a copy.', style: t.bodyMedium?.copyWith(color: Palette.inkSoft)),
          const SizedBox(height: 16),
          option(ShareFormat.picture, Icons.image_outlined, 'Picture of the tree', 'A PNG image of the whole tree, for chats'),
          option(ShareFormat.pdf, Icons.picture_as_pdf_outlined, 'PDF chart', 'One large page to print or keep'),
          option(
            ShareFormat.treeFile,
            Icons.account_tree_outlined,
            'Copy of the tree file',
            'Opens in this app on their device. Their copy doesn’t sync with yours.',
          ),
          option(ShareFormat.gedcom, Icons.description_outlined, 'GEDCOM file', 'Opens in other family tree apps, such as Gramps'),
          const SizedBox(height: 8),
          if (hasDetails)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hide details of living people'),
              subtitle: const Text('Leaves out birth dates, places, phone numbers and notes'),
              value: _hideLiving,
              onChanged: (v) => setState(() => _hideLiving = v),
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Pictures and PDFs show names, relations and the years of people who have died. Hidden people are left out.',
                style: TextStyle(fontSize: 13, color: Palette.inkSoft),
              ),
            ),
          if (_format == ShareFormat.treeFile)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Include photos'),
              subtitle: const Text('Makes the file much larger'),
              value: _photos,
              onChanged: (v) => setState(() => _photos = v),
            ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _busy ? null : _share, child: Text(_busy ? 'Preparing…' : 'Share')),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: () => context.pop(), child: const Text('Cancel')),
        ],
      ),
    );
  }
}
