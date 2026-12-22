import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../app/providers.dart';
import '../../ui/avatar.dart';
import '../../ui/theme.dart';

/// Grid index over node rectangles, for hit-testing taps in constant time.
class NodeIndex {
  NodeIndex(List<LayoutNode> nodes, this.config, this.origin) {
    for (final n in nodes) {
      final r = rectOf(n);
      for (var cx = (r.left / _cell).floor(); cx <= (r.right / _cell).floor(); cx++) {
        for (var cy = (r.top / _cell).floor(); cy <= (r.bottom / _cell).floor(); cy++) {
          _grid.putIfAbsent((cx, cy), () => []).add(n);
        }
      }
    }
  }

  static const _cell = 120.0;
  final LayoutConfig config;
  final Offset origin;
  final _grid = <(int, int), List<LayoutNode>>{};

  Rect rectOf(LayoutNode n) =>
      Rect.fromLTWH(origin.dx + n.x - config.nodeWidth / 2, origin.dy + n.y - config.avatarSize / 2, config.nodeWidth, config.nodeHeight);

  LayoutNode? hit(Offset p) {
    final cell = _grid[((p.dx / _cell).floor(), (p.dy / _cell).floor())];
    if (cell == null) return null;
    for (final n in cell) {
      if (rectOf(n).inflate(4).contains(p)) return n;
    }
    return null;
  }
}

/// The dotted tab above a partner whose own family is left out of this tree; tapping it centres
/// the tree on them. It leans away from the person they are with.
class OtherFamilyTab {
  const OtherFamilyTab(this.node, this.rect, this.anchor);
  final LayoutNode node;
  final Rect rect;
  final Offset anchor;

  static List<OtherFamilyTab> all(TreeLayout layout, FamilyGraph graph, LayoutConfig c, Offset origin) {
    final xs = {for (final n in layout.nodes) n.personId: n.x};
    return [
      for (final n in layout.nodes)
        if (n.otherFamily > 0) _tab(n, graph.partnersOf(n.personId).where(xs.containsKey).map((p) => xs[p]!), c, origin),
    ];
  }

  static OtherFamilyTab _tab(LayoutNode n, Iterable<double> partnerXs, LayoutConfig c, Offset origin) {
    final mean = partnerXs.isEmpty ? n.x - 1 : partnerXs.reduce((a, b) => a + b) / partnerXs.length;
    final out = n.x >= mean ? 1.0 : -1.0;
    final r = c.avatarSize / 2;
    final centre = origin + Offset(n.x, n.y);
    final anchor = centre + Offset(out * r * 0.7, -r * 0.7);
    final tab = Rect.fromCenter(center: centre + Offset(out * (r + 14), -r - 12), width: 40, height: 22);
    return OtherFamilyTab(n, tab, anchor);
  }
}

/// Draws the whole tree in one painter, culled to the viewport, so hundreds of people stay smooth.
class TreePainter extends CustomPainter {
  TreePainter({
    required this.layout,
    required this.kinship,
    required this.config,
    required this.origin,
    required this.viewport,
    required this.scale,
    required this.avatars,
    required this.meId,
    required this.sideOf,
    required this.repaint,
  }) : super(repaint: repaint);

  final TreeLayout layout;
  final Kinship kinship;
  final LayoutConfig config;
  final Offset origin;

  /// Visible part of the canvas in canvas coordinates.
  final Rect viewport;
  final double scale;
  final Map<String, ui.Image> avatars;
  final String? meId;
  final FamilySide Function(String personId) sideOf;
  final Listenable repaint;

  static final _textCache = <String, TextPainter>{};

  TextPainter _text(String s, TextStyle style, double maxWidth, {int maxLines = 1}) {
    final key = '$s|${style.fontSize}|${style.fontWeight}|${style.color?.toARGB32()}|$maxWidth|$maxLines';
    return _textCache.putIfAbsent(key, () {
      if (_textCache.length > 4000) _textCache.clear();
      return TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        maxLines: maxLines,
        ellipsis: '…',
      )..layout(maxWidth: maxWidth);
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Palette.line
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final cull = viewport.inflate(200);

    for (final e in layout.edges) {
      final pts = e.points.map((p) => origin + Offset(p.$1, p.$2)).toList();
      final bounds = pts.skip(1).fold(Rect.fromPoints(pts.first, pts.first), (r, p) => r.expandToInclude(Rect.fromPoints(p, p)));
      if (!bounds.inflate(2).overlaps(cull)) continue;
      final path = Path();
      if (e.kind == EdgeKind.extra) {
        final a = pts.first, b = pts.last;
        final lift = math.max(40.0, (b.dx - a.dx).abs() * 0.25);
        final sameRow = (a.dy - b.dy).abs() < 1;
        path
          ..moveTo(a.dx, a.dy)
          ..cubicTo(a.dx, sameRow ? a.dy - lift : a.dy + lift, b.dx, b.dy - lift, b.dx, b.dy);
      } else {
        path.moveTo(pts.first.dx, pts.first.dy);
        for (final p in pts.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(e.dashed || e.kind == EdgeKind.extra ? _dash(path) : path, linePaint);
    }

    final dotted = Paint()
      ..color = Palette.inkSoft
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (final t in OtherFamilyTab.all(layout, kinship.graph, config, origin)) {
      if (!t.rect.inflate(40).overlaps(cull)) continue;
      final near = Offset(t.rect.center.dx, t.rect.bottom);
      canvas.drawPath(
        _dash(
          Path()
            ..moveTo(t.anchor.dx, t.anchor.dy)
            ..lineTo(near.dx, near.dy),
          on: 3,
          gap: 3,
        ),
        dotted,
      );
      final pill = RRect.fromRectAndRadius(t.rect, const Radius.circular(11));
      canvas.drawRRect(pill, Paint()..color = Palette.ground);
      canvas.drawPath(_dash(Path()..addRRect(pill), on: 3, gap: 3), dotted);
      final label = _text(
        '+${t.node.otherFamily}',
        const TextStyle(fontFamily: 'Inter', fontSize: 11.5, fontWeight: FontWeight.w600, color: Palette.inkMid),
        40,
      );
      label.paint(canvas, t.rect.center - Offset(label.width / 2, label.height / 2));
    }

    final detailed = scale >= 0.45;
    for (final n in layout.nodes) {
      final c = origin + Offset(n.x, n.y);
      final rect = Rect.fromCenter(center: c, width: config.nodeWidth, height: config.nodeHeight * 2);
      if (!rect.overlaps(cull)) continue;
      _drawNode(canvas, n, c, detailed);
    }
  }

  void _drawNode(Canvas canvas, LayoutNode n, Offset c, bool detailed) {
    final person = kinship.graph[n.personId];
    if (person == null) return;
    final isMe = n.personId == meId;
    final colors = avatarColors(sideOf(n.personId), deceased: person.isDeceased, isMe: isMe);
    final r = config.avatarSize / 2;
    final ringWidth = isMe ? 3.0 : 2.0;

    canvas.drawCircle(c, r, Paint()..color = colors.fill);
    final img = person.profileFaceId == null ? null : avatars[person.profileFaceId];
    if (img != null) {
      canvas.save();
      canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r)));
      paintImage(
        canvas: canvas,
        rect: Rect.fromCircle(center: c, radius: r),
        image: img,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      );
      canvas.restore();
    } else {
      final t = _text(
        person.initials,
        TextStyle(fontFamily: 'Inter', fontSize: 17, fontWeight: FontWeight.w600, color: colors.text),
        config.avatarSize,
      );
      t.paint(canvas, c - Offset(t.width / 2, t.height / 2));
    }
    canvas.drawCircle(
      c,
      r - ringWidth / 2,
      Paint()
        ..color = colors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringWidth,
    );

    if (n.hiddenCount > 0) {
      final badge = _text(
        '+${n.hiddenCount}',
        const TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
        60,
      );
      final br = RRect.fromRectAndRadius(
        Rect.fromLTWH(c.dx + r - 14, c.dy + r - 16, badge.width + 14, badge.height + 4),
        const Radius.circular(10),
      );
      canvas.drawRRect(br.inflate(2), Paint()..color = Palette.ground);
      canvas.drawRRect(br, Paint()..color = Palette.inkMid);
      badge.paint(canvas, Offset(br.left + 7, br.top + 2));
    }

    if (!detailed) return;
    final name = _text(
      person.displayName,
      const TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600, color: Palette.ink),
      config.nodeWidth + 8,
    );
    name.paint(canvas, Offset(c.dx - name.width / 2, c.dy + r + 3));
    final sub = isMe
        ? 'You'
        : person.isDeceased
        ? (person.lifeSpan ?? kinship.shortLabel(n.personId))
        : kinship.shortLabel(n.personId);
    final subStyle = isMe
        ? const TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: Palette.green)
        : const TextStyle(fontFamily: 'Inter', fontSize: 12, height: 1.15, color: Palette.inkSoft);
    // Relation names such as “Brother’s wife’s father” get a second line rather than an ellipsis.
    final st = _text(sub, subStyle, config.nodeWidth + 2, maxLines: 2);
    st.paint(canvas, Offset(c.dx - st.width / 2, c.dy + r + 3 + name.height + 1));
  }

  Path _dash(Path source, {double on = 6, double gap = 4}) {
    final out = Path();
    for (final m in source.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        out.addPath(m.extractPath(d, math.min(d + on, m.length)), Offset.zero);
        d += on + gap;
      }
    }
    return out;
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
    final out = <CustomPainterSemantics>[];
    for (final t in OtherFamilyTab.all(layout, kinship.graph, config, origin)) {
      if (!viewport.inflate(40).overlaps(t.rect)) continue;
      final name = kinship.graph[t.node.personId]?.displayName ?? '';
      out.add(
        CustomPainterSemantics(
          rect: t.rect,
          properties: SemanticsProperties(
            label: 'Show $name’s family, ${t.node.otherFamily} more people',
            button: true,
            textDirection: TextDirection.ltr,
          ),
        ),
      );
    }
    for (final n in layout.nodes) {
      final c = origin + Offset(n.x, n.y);
      if (!viewport.inflate(40).contains(c)) continue;
      final p = kinship.graph[n.personId];
      if (p == null) continue;
      final label = n.personId == meId ? 'You' : kinship.englishLabel(n.personId);
      out.add(
        CustomPainterSemantics(
          rect: Rect.fromLTWH(c.dx - config.nodeWidth / 2, c.dy - config.avatarSize / 2, config.nodeWidth, config.nodeHeight),
          properties: SemanticsProperties(label: '${p.fullName}, $label', button: true, textDirection: TextDirection.ltr),
        ),
      );
    }
    return out;
  };

  @override
  bool shouldRepaint(TreePainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.kinship != kinship ||
      oldDelegate.viewport != viewport ||
      oldDelegate.scale != scale ||
      oldDelegate.avatars != avatars;

  @override
  bool shouldRebuildSemantics(TreePainter oldDelegate) => oldDelegate.layout != layout || oldDelegate.viewport != viewport;
}
