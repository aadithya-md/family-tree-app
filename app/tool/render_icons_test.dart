// Renders the launcher icons from LogoPainter. Run from app/:
//   flutter test tool/render_icons_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:family_tree/ui/logo.dart';
import 'package:family_tree/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _render(String path, int px, LogoPainter painter, {double inset = 0}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final side = px - inset * 2;
  canvas.translate(inset, inset);
  painter.paint(canvas, Size(side, side));
  final image = await recorder.endRecording().toImage(px, px);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes!.buffer.asUint8List());
}

Future<int> _width(File f) async {
  final codec = await ui.instantiateImageCodec(f.readAsBytesSync());
  return (await codec.getNextFrame()).image.width;
}

void main() {
  test('render launcher icons', () async {
    const android = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
    for (final e in android.entries) {
      await _render('android/app/src/main/res/mipmap-${e.key}/ic_launcher.png', e.value, const LogoPainter());
    }
    await _render('../docs/store/play-icon-512.png', 512, const LogoPainter(radius: 0));

    // iOS masks the icon itself, so it gets a full square with no transparency.
    final iosDir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
    for (final f in iosDir.listSync().whereType<File>().where((f) => f.path.endsWith('.png'))) {
      final px = await _width(f);
      await _render(f.path, px, const LogoPainter(radius: 0));
    }

    // macOS icons keep the rounded square with a margin, like other Mac apps.
    final macDir = Directory('macos/Runner/Assets.xcassets/AppIcon.appiconset');
    for (final f in macDir.listSync().whereType<File>().where((f) => f.path.endsWith('.png'))) {
      final px = await _width(f);
      await _render(f.path, px, const LogoPainter(), inset: px * 0.1);
    }
    expect(Palette.green, isNotNull);
  });
}
