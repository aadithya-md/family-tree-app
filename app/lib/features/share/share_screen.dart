import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../data/tree_file.dart';
import '../../ui/avatar.dart';
import '../../ui/theme.dart';

/// v1 shares the tree file; the picture and PDF chart arrive with v2's exports.
class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen({super.key});

  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  bool _hideLiving = true;
  bool _photos = false;
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    final box = context.findRenderObject() as RenderBox?;
    try {
      final dir = await getTemporaryDirectory();
      final file = await ref
          .read(treeFileServiceProvider)
          .export(dir, TreeFileOptions(includePhotos: _photos, hideLivingDetails: _hideLiving));
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/zip')],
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

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget option(IconData icon, String title, String sub, {bool enabled = false, bool selected = false}) => Card(
      color: selected ? Palette.greenTint : null,
      child: ListTile(
        enabled: enabled,
        leading: Icon(icon, color: selected ? Palette.green : null),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(sub),
        trailing: selected ? const Icon(Icons.check_circle, color: Palette.green) : null,
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Share the tree')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text('Your tree stays on this phone. Sharing sends a copy.', style: t.bodyMedium?.copyWith(color: Palette.inkSoft)),
          const SizedBox(height: 16),
          option(
            Icons.account_tree_outlined,
            'Copy of the tree file',
            'Opens in this app on their phone. Their copy doesn’t sync with yours.',
            enabled: true,
            selected: true,
          ),
          const SizedBox(height: 8),
          option(Icons.image_outlined, 'Picture of the tree', 'Coming in the next update'),
          const SizedBox(height: 8),
          option(Icons.picture_as_pdf_outlined, 'PDF chart', 'Coming in the next update'),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Hide details of living people'),
            subtitle: const Text('Leaves out birth dates, phone numbers and notes'),
            value: _hideLiving,
            onChanged: (v) => setState(() => _hideLiving = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Include photos'),
            subtitle: const Text('Makes the file much larger'),
            value: _photos,
            onChanged: (v) => setState(() => _photos = v),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _busy ? null : _share, child: Text(_busy ? 'Preparing…' : 'Share the tree file')),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: () => context.pop(), child: const Text('Cancel')),
        ],
      ),
    );
  }
}
