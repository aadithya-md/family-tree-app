import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../app/providers.dart';
import '../features/tree/tree_painter.dart';
import '../ui/theme.dart';

/// Every export starts from the whole tree around me: active people only, hidden and deleted left out.
class TreeExporter {
  TreeExporter(this.kinship, {this.config = const LayoutConfig()});

  final Kinship kinship;
  final LayoutConfig config;

  String get _stamp => DateTime.now().toIso8601String().substring(0, 10);

  TreeLayout _layout() => TreeLayoutEngine(kinship.graph, config: config).layout(kinship.viewerId!);

  Future<File> gedcom({bool hideLivingDetails = true, GedcomVersion version = GedcomVersion.v7}) async {
    final text = GedcomWriter(kinship.graph, hideLivingDetails: hideLivingDetails, version: version).write();
    final out = File(p.join((await getTemporaryDirectory()).path, 'family-tree-$_stamp.ged'));
    await out.writeAsString(text, flush: true);
    return out;
  }

  /// The tree painter drawn offscreen and rasterized, capped near 8,000 px on the long side.
  Future<File> picture({Map<String, ui.Image> avatars = const {}}) async {
    final layout = _layout();
    final b = layout.bounds(config);
    const margin = 48.0;
    final size = Size(b.right - b.left + margin * 2, b.bottom - b.top + margin * 2);
    final scale = math.min(2.0, 8000 / math.max(size.width, size.height));
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.scale(scale);
    canvas.drawRect(Offset.zero & size, Paint()..color = Palette.ground);
    final origin = Offset(-b.left + margin, -b.top + margin);
    TreePainter(
      layout: layout,
      kinship: kinship,
      config: config,
      origin: origin,
      viewport: Offset.zero & size,
      scale: 1,
      avatars: avatars,
      meId: kinship.viewerId,
      sideOf: kinship.side,
      repaint: ValueNotifier(0),
    ).paint(canvas, size);
    final image = await recorder.endRecording().toImage((size.width * scale).ceil(), (size.height * scale).ceil());
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final out = File(p.join((await getTemporaryDirectory()).path, 'family-tree-$_stamp.png'));
    await out.writeAsBytes(png!.buffer.asUint8List(), flush: true);
    return out;
  }

  /// A vector chart on one large page, drawn from the same layout as the tree view.
  Future<File> pdfChart() async {
    final layout = _layout();
    final b = layout.bounds(config);
    const margin = 36.0;
    final w = b.right - b.left + margin * 2;
    final h = b.bottom - b.top + margin * 2 + 40;
    final ox = -b.left + margin, oy = -b.top + margin + 40;
    final r = config.avatarSize / 2;
    PdfColor c(Color color) => PdfColor.fromInt(color.toARGB32());

    final doc = pw.Document(title: 'Family tree', creator: 'Family Tree');
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(w, h),
        build: (context) => pw.Stack(
          children: [
            pw.Positioned(
              left: margin,
              top: 12,
              child: pw.Text(
                'Our family',
                style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: c(Palette.ink)),
              ),
            ),
            pw.Positioned.fill(
              child: pw.CustomPaint(
                size: PdfPoint(w, h),
                painter: (g, size) {
                  // PDF coordinates grow upwards, so flip each y.
                  double fy(double y) => size.y - (y + oy);
                  g.setStrokeColor(c(Palette.line));
                  g.setLineWidth(1.5);
                  for (final e in layout.edges) {
                    final pts = e.points;
                    g.moveTo(pts.first.$1 + ox, fy(pts.first.$2));
                    if (e.kind == EdgeKind.extra) {
                      final a = pts.first, z = pts.last;
                      g.curveTo(a.$1 + ox, fy(a.$2 + 40), z.$1 + ox, fy(z.$2 - 40), z.$1 + ox, fy(z.$2));
                    } else {
                      for (final pt in pts.skip(1)) {
                        g.lineTo(pt.$1 + ox, fy(pt.$2));
                      }
                    }
                    g.strokePath();
                  }
                  for (final n in layout.nodes) {
                    final person = kinship.graph[n.personId]!;
                    final isMe = n.personId == kinship.viewerId;
                    final fill = isMe
                        ? Palette.green
                        : person.isDeceased
                        ? Palette.deceasedFill
                        : switch (kinship.side(n.personId)) {
                            FamilySide.father => Palette.fatherFill,
                            FamilySide.mother => Palette.motherFill,
                            FamilySide.own => Palette.ownFill,
                            FamilySide.none => Palette.deceasedFill,
                          };
                    g.setFillColor(c(fill));
                    g.drawEllipse(n.x + ox, fy(n.y), r, r);
                    g.fillPath();
                  }
                },
              ),
            ),
            for (final n in layout.nodes) ..._nodeText(n, ox, oy, r),
          ],
        ),
      ),
    );
    final out = File(p.join((await getTemporaryDirectory()).path, 'family-tree-$_stamp.pdf'));
    await out.writeAsBytes(await doc.save(), flush: true);
    return out;
  }

  List<pw.Widget> _nodeText(LayoutNode n, double ox, double oy, double r) {
    final person = kinship.graph[n.personId]!;
    final isMe = n.personId == kinship.viewerId;
    final sub =
        (isMe ? 'You' : (person.isDeceased ? (person.lifeSpan ?? kinship.englishLabel(n.personId)) : kinship.englishLabel(n.personId)))
            .replaceAll('–', '-');
    final w = config.nodeWidth + 20;
    PdfColor c(Color color) => PdfColor.fromInt(color.toARGB32());
    return [
      pw.Positioned(
        left: n.x + ox - r,
        top: n.y + oy - 7,
        child: pw.SizedBox(
          width: r * 2,
          child: pw.Text(
            person.initials,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: c(isMe ? Colors.white : Palette.ink)),
          ),
        ),
      ),
      pw.Positioned(
        left: n.x + ox - w / 2,
        top: n.y + oy + r + 3,
        child: pw.SizedBox(
          width: w,
          child: pw.Column(
            children: [
              pw.Text(
                person.displayName,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: c(Palette.ink)),
              ),
              pw.Text(
                sub,
                textAlign: pw.TextAlign.center,
                maxLines: 2,
                style: pw.TextStyle(fontSize: 8.5, color: c(isMe ? Palette.green : Palette.inkSoft)),
              ),
            ],
          ),
        ),
      ),
    ];
  }
}
