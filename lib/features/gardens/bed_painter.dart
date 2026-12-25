import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:gardenplan_core/gardenplan_core.dart';

/// Side of one cell on screen, in logical pixels.
const cellExtent = 68.0;

/// Draws the grid, the crop in each cell and a mark between neighbors:
/// a circle with "+" for good pairs, a square with "×" for bad ones.
class BedPainter extends CustomPainter {
  BedPainter({
    required this.bed,
    required this.pairs,
    required this.labels,
    required this.scheme,
    this.highlight,
    this.repeats = const {},
  });

  final GardenBed bed;
  final List<NeighborPair> pairs;

  /// Crop id to the name shown in a cell.
  final Map<String, String> labels;
  final ColorScheme scheme;
  final CellPos? highlight;

  /// Cells that get the same plant family again too soon; their corner is
  /// folded down.
  final Set<CellPos> repeats;

  BedPainter withoutHighlight() => BedPainter(
    bed: bed,
    pairs: pairs,
    labels: labels,
    scheme: scheme,
    repeats: repeats,
  );

  static Size sizeOf(GardenBed bed) =>
      Size(bed.columns * cellExtent, bed.rows * cellExtent);

  Rect _rect(CellPos p) => Rect.fromLTWH(
    p.column * cellExtent,
    p.row * cellExtent,
    cellExtent,
    cellExtent,
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = scheme.surface);
    final filled = Paint()..color = scheme.surfaceContainerHighest;
    final line = Paint()
      ..color = scheme.outlineVariant
      ..style = PaintingStyle.stroke;
    // Cells repeat a few names and marks, so each is laid out once per paint.
    final texts = <(String, Color, double, double), TextPainter>{};
    for (var row = 0; row < bed.rows; row++) {
      for (var column = 0; column < bed.columns; column++) {
        final pos = (column: column, row: row);
        final rect = _rect(pos);
        final crop = bed.cells[pos];
        if (crop != null) {
          canvas.drawRect(rect, filled);
          _text(
            canvas,
            texts,
            labels[crop] ?? crop,
            rect.center,
            scheme.onSurface,
            12,
            cellExtent - 8,
          );
        }
        canvas.drawRect(rect, line);
      }
    }
    final fold = Paint()..color = scheme.error;
    for (final pos in repeats) {
      final corner = _rect(pos).topRight;
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx, corner.dy)
          ..lineTo(corner.dx - 16, corner.dy)
          ..lineTo(corner.dx, corner.dy + 16)
          ..close(),
        fold,
      );
    }
    final mark = highlight;
    if (mark != null && bed.contains(mark)) {
      canvas.drawRect(
        _rect(mark).deflate(2),
        Paint()
          ..color = scheme.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    for (final pair in pairs) {
      final at = Offset.lerp(
        _rect(pair.first).center,
        _rect(pair.second).center,
        0.5,
      )!;
      final good = pair.relation == Compatibility.good;
      final paint = Paint()..color = good ? scheme.primary : scheme.error;
      if (good) {
        canvas.drawCircle(at, 8, paint);
      } else {
        canvas.drawRect(Rect.fromCircle(center: at, radius: 8), paint);
      }
      _text(
        canvas,
        texts,
        good ? '+' : '×',
        at,
        good ? scheme.onPrimary : scheme.onError,
        13,
        16,
      );
    }
    for (final painter in texts.values) {
      painter.dispose();
    }
  }

  void _text(
    Canvas canvas,
    Map<(String, Color, double, double), TextPainter> texts,
    String text,
    Offset center,
    Color color,
    double size,
    double width,
  ) {
    final painter = texts[(text, color, size, width)] ??= TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontFamily: 'Roboto',
          fontSize: size,
          height: 1.15,
          fontWeight: FontWeight.w600,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 3,
      ellipsis: '…',
    )..layout(maxWidth: width);
    painter.paint(canvas, center - Offset(painter.width, painter.height) / 2);
  }

  @override
  bool shouldRepaint(BedPainter old) =>
      old.bed != bed ||
      old.highlight != highlight ||
      old.scheme != scheme ||
      !setEquals(old.repeats, repeats) ||
      !mapEquals(old.labels, labels) ||
      !listEquals(_marks(old.pairs), _marks(pairs));

  static List<Object> _marks(List<NeighborPair> pairs) => [
    for (final p in pairs) (p.first, p.second, p.relation),
  ];
}

/// The bed with its name on top, as PNG bytes.
Future<List<int>> renderBedPng({
  required String title,
  required BedPainter painter,
}) async {
  const margin = 24.0;
  const header = 44.0;
  const scale = 2.0;
  final grid = BedPainter.sizeOf(painter.bed);
  final width = (grid.width < 320 ? 320.0 : grid.width) + margin * 2;
  final height = grid.height + header + margin * 2;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width, height),
    Paint()..color = painter.scheme.surface,
  );
  final heading = TextPainter(
    text: TextSpan(
      text: title,
      style: TextStyle(
        color: painter.scheme.onSurface,
        fontFamily: 'Roboto',
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: width - margin * 2);
  heading.paint(canvas, const Offset(margin, margin));
  heading.dispose();
  canvas.translate(margin, margin + header);
  painter.paint(canvas, grid);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (width * scale).round(),
    (height * scale).round(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  return bytes!.buffer.asUint8List();
}
