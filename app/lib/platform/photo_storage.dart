import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Originals live under `photos/`, named by SHA-256; thumbnails under `thumbs/`; face-crop avatars under `avatars/`.
class PhotoStorage {
  PhotoStorage(this.root);

  final Directory root;

  static Future<PhotoStorage> open() async {
    final docs = await getApplicationDocumentsDirectory();
    final s = PhotoStorage(docs);
    for (final d in ['photos', 'thumbs', 'avatars']) {
      await Directory(p.join(docs.path, d)).create(recursive: true);
    }
    return s;
  }

  String originalPath(String fileName) => p.join(root.path, 'photos', fileName);
  String thumbPath(String sha) => p.join(root.path, 'thumbs', '$sha.jpg');
  String avatarPath(String faceId) => p.join(root.path, 'avatars', '$faceId.png');

  Future<void> writeOriginal(String fileName, Uint8List bytes) async {
    final f = File(originalPath(fileName));
    if (!await f.exists()) await f.writeAsBytes(bytes, flush: true);
  }

  Future<void> writeThumbnail(String sha, Uint8List original) async {
    final out = await FlutterImageCompress.compressWithList(original, minWidth: 512, minHeight: 512, quality: 82);
    await File(thumbPath(sha)).writeAsBytes(out, flush: true);
  }

  /// Crops a face box (normalized) out of the thumbnail into a square avatar.
  Future<void> writeAvatar(String faceId, String sha, ui.Rect box, {int size = 192}) async {
    final bytes = await File(thumbPath(sha)).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final image = (await codec.getNextFrame()).image;
    final w = image.width.toDouble(), h = image.height.toDouble();
    final cx = (box.left + box.width / 2) * w;
    final cy = (box.top + box.height / 2) * h;
    final side = (box.width * w > box.height * h ? box.width * w : box.height * h) * 1.5;
    final src = ui.Rect.fromCenter(center: ui.Offset(cx, cy), width: side, height: side);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawImageRect(
      image,
      src,
      ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );
    final out = await recorder.endRecording().toImage(size, size);
    final png = await out.toByteData(format: ui.ImageByteFormat.png);
    await File(avatarPath(faceId)).writeAsBytes(png!.buffer.asUint8List(), flush: true);
  }

  Future<void> deleteFiles(String fileName, String sha) async {
    for (final path in [originalPath(fileName), thumbPath(sha)]) {
      final f = File(path);
      if (await f.exists()) await f.delete();
    }
  }

  Future<void> deleteAll() async {
    for (final d in ['photos', 'thumbs', 'avatars']) {
      final dir = Directory(p.join(root.path, d));
      if (await dir.exists()) await dir.delete(recursive: true);
      await dir.create(recursive: true);
    }
  }
}
