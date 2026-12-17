import 'package:flutter/material.dart';

import 'theme.dart';

/// The app logo from the design canvas: a trunk (you) whose branches end in family members.
/// Drawn in a 100 × 100 box; the same shapes are in the Android adaptive icon XML.
class LogoPainter extends CustomPainter {
  const LogoPainter({this.background = Palette.green, this.radius = 0.22, this.monochrome, this.stroke = 6});

  final Color? background;

  /// Corner radius as a fraction of the side; 0 for a full square.
  final double radius;

  /// Paints every shape in this colour, for one-colour use.
  final Color? monochrome;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 100;
    canvas.save();
    canvas.scale(s);
    if (background != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 100, 100), Radius.circular(100 * radius)),
        Paint()..color = background!,
      );
    }
    final branch = Path()
      ..moveTo(50, 84)
      ..lineTo(50, 40)
      ..moveTo(50, 66)
      ..cubicTo(50, 56, 38, 54, 31, 47)
      ..moveTo(50, 66)
      ..cubicTo(50, 56, 62, 54, 69, 47);
    canvas.drawPath(
      branch,
      Paint()
        ..color = monochrome ?? Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(29, 40), 10, Paint()..color = monochrome ?? Palette.motherFill);
    canvas.drawCircle(const Offset(71, 40), 10, Paint()..color = monochrome ?? Palette.fatherFill);
    canvas.drawCircle(const Offset(50, 28), 12.5, Paint()..color = monochrome ?? Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(LogoPainter oldDelegate) => oldDelegate.background != background || oldDelegate.monochrome != monochrome;
}

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Family Tree logo',
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: [BoxShadow(color: Palette.ink.withValues(alpha: 0.18), blurRadius: size * 0.15, offset: Offset(0, size * 0.07))],
      ),
      child: CustomPaint(painter: const LogoPainter()),
    ),
  );
}
