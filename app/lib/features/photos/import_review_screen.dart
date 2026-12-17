import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';

import '../../ui/theme.dart';

/// Opens the system cropper (uCrop on Android). Returns the cropped file's path, or null if cancelled.
Future<String?> cropPhoto(String path, {bool square = false, String title = 'Crop photo'}) async {
  final cropped = await ImageCropper().cropImage(
    sourcePath: path,
    compressQuality: 95,
    aspectRatio: square ? const CropAspectRatio(ratioX: 1, ratioY: 1) : null,
    uiSettings: [
      AndroidUiSettings(
        toolbarTitle: title,
        toolbarColor: Palette.ground,
        statusBarLight: true,
        navBarLight: true,
        toolbarWidgetColor: Palette.ink,
        backgroundColor: Colors.black,
        activeControlsWidgetColor: Palette.green,
        cropFrameColor: Colors.white,
        lockAspectRatio: square,
        initAspectRatio: square ? CropAspectRatioPreset.square : CropAspectRatioPreset.original,
        aspectRatioPresets: square
            ? const [CropAspectRatioPreset.square]
            : const [
                CropAspectRatioPreset.original,
                CropAspectRatioPreset.square,
                CropAspectRatioPreset.ratio4x3,
                CropAspectRatioPreset.ratio16x9,
              ],
      ),
      IOSUiSettings(title: title, aspectRatioLockEnabled: square, resetAspectRatioEnabled: !square),
    ],
  );
  return cropped?.path;
}

/// Shown after picking photos: crop, rotate or drop each one before it is copied into the app.
/// Returns the paths to import, or null if cancelled.
class ImportReviewScreen extends StatefulWidget {
  const ImportReviewScreen({super.key, required this.paths});
  final List<String> paths;

  static Future<List<String>?> open(BuildContext context, List<String> paths) =>
      Navigator.of(context, rootNavigator: true).push<List<String>>(MaterialPageRoute(builder: (_) => ImportReviewScreen(paths: paths)));

  @override
  State<ImportReviewScreen> createState() => _ImportReviewScreenState();
}

class _ImportReviewScreenState extends State<ImportReviewScreen> {
  late final List<String> _paths = [...widget.paths];
  final _cropped = <int>{};

  Future<void> _crop(int i) async {
    final out = await cropPhoto(_paths[i]);
    if (out == null || !mounted) return;
    setState(() {
      _paths[i] = out;
      _cropped.add(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    final n = _paths.length;
    return ColoredBox(
      color: Palette.ground,
      child: SafeArea(
        top: false,
        child: Scaffold(
          appBar: AppBar(title: Text(n == 1 ? 'Review photo' : 'Review $n photos')),
          body: n == 1
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(File(_paths.first), fit: BoxFit.contain, key: ValueKey(_paths.first)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(onPressed: () => _crop(0), icon: const Icon(Icons.crop), label: const Text('Crop or rotate')),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8),
                  itemCount: n,
                  itemBuilder: (context, i) => Stack(
                    fit: StackFit.expand,
                    children: [
                      InkWell(
                        onTap: () => _crop(i),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(File(_paths[i]), fit: BoxFit.cover, cacheWidth: 300, key: ValueKey(_paths[i])),
                        ),
                      ),
                      Positioned(
                        left: 4,
                        bottom: 4,
                        child: _Chip(
                          icon: _cropped.contains(i) ? Icons.check : Icons.crop,
                          label: _cropped.contains(i) ? 'Cropped' : 'Crop',
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: IconButton(
                          tooltip: 'Leave out',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black54,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(32, 32),
                          ),
                          iconSize: 18,
                          onPressed: () => setState(() {
                            _paths.removeAt(i);
                            _cropped.clear();
                          }),
                          icon: const Icon(Icons.close),
                        ),
                      ),
                    ],
                  ),
                ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: FilledButton(
              onPressed: n == 0 ? null : () => Navigator.pop(context, _paths),
              child: Text(n == 1 ? 'Import photo' : 'Import $n photos'),
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(10)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white)),
      ],
    ),
  );
}
