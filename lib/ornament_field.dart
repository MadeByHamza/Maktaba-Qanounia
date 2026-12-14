/// The khatam lattice that fills the welcome ground.
///
/// One period is 90 pt square and the segments below are that period, traced
/// from the artwork he sent: two interlaced squares, the inner diamond and the
/// diagonals that carry the pattern into the next cell. They are line segments
/// rather than a picture, so the lattice stays sharp at any density and the
/// screen is laid out instead of painted.
library;

import 'package:material_ui/material_ui.dart';

/// The lattice period, in logical points.
const double kOrnamentCell = 90;

/// `[x1, y1, x2, y2]` per segment, in the period's own coordinates.
const List<double> kOrnamentSegments = <double>[
  0, 46.5, 27, 46.5, 62.67, 46.5, 69, 46.5,
  82, 46.5, 85.33, 46.5, 0.67, 46.5, 5.67, 46.5,
  -5.33, 46.5, 10.33, 46.5, 12.67, 46.5, 27, 46.5,
  62.67, 46.5, 89.67, 46.5, 0, 83.17, 27, 83.17,
  62.67, 83.17, 117, 83.17, 64.33, 83.17, 115.33, 83.17,
  62.67, 83.17, 117, 83.17, 62.67, 83.17, 89.67, 83.17,
  0, 46.5, 27, 46.5, 62.67, 46.5, 117, 46.5,
  62.67, 46.5, 117, 46.5, 62.67, 46.5, 117, 46.5,
  62.67, 46.5, 89.67, 46.5, 0, 83.17, 27, 83.17,
  62.67, 83.17, 117, 83.17, 62.67, 83.17, 117, 83.17,
  62.67, 83.17, 117, 83.17, 62.67, 83.17, 89.67, 83.17,
  26.5, 0, 26.5, 7.33, 26.5, 8.67, 26.5, 47,
  26.5, -7.33, 26.5, 47, 26.5, 82.67, 26.5, 89.67,
  63.17, 32, 63.17, 45, 63.17, -7.33, 63.17, 47,
  63.17, 82.67, 63.17, 89.67, 26.5, -7.33, 26.5, 47,
  26.5, 82.67, 26.5, 89.67, 63.17, -7.33, 63.17, 47,
  63.17, 82.67, 63.17, 89.67, 26.5, -7.33, 26.5, 47,
  26.5, 82.67, 26.5, 89.67, 63.17, -5.67, 63.17, 47,
  63.17, 82.67, 63.17, 89.67, 26.5, 32, 26.5, 47,
  26.5, -7.33, 26.5, 47, 26.5, 82.67, 26.5, 89.67,
  63.17, 0, 63.17, 3.67, 63.17, 8, 63.17, 47,
  63.17, -7.33, 63.17, 47, 63.17, 82.67, 63.17, 89.67,
  52, 19.67, 89.67, 57.33, 72.33, 19.33, 89.67, 36.67,
  84.33, 52, 90, 57.67, 51.67, 19.33, 89.67, 57.33,
  -0.33, -18, 38, 20.33, -0.67, 2.5, 17, 20.17,
  72.67, 19.5, 90.33, 37.17, 51.67, 19.33, 90.33, 58,
  0.67, 73, 25.33, 97.67, 27.67, 10, 38, 20.33,
  -0.67, 71.67, 17.33, 89.67, -0.33, 2.67, 17, 20,
  72.67, 19.67, 90.33, 37.33, 79.33, 47, 87.33, 55,
  51.67, 19.33, 90.33, 58, 18, 0.33, 25, 7.33,
  31.67, 14, 37.67, 20, -0.67, -18.33, 38, 20.33,
  -0.67, 71.67, 17.33, 89.67, 0, 3.17, 17, 20.17,
  -0.67, 2.5, 17, 20.17, 72.67, 19.67, 90.33, 37.33,
  51.67, 19.33, 90.33, 58, 0, -17.67, 38, 20.33,
  -0.67, 71.67, 17.33, 89.67, 0, 3, 17.33, 20.33,
  0, 57.33, 37.67, 19.67, 0, 36.83, 17.33, 19.5,
  0, 57.33, 38, 19.33, 51.67, 20.33, 90, -18,
  72.33, 20.33, 90, 2.67, -0.67, 37.17, 17, 19.5,
  -0.67, 58, 38, 19.33, 72.33, 89.67, 90.33, 71.67,
  51.67, 20.33, 63.67, 8.33, 64.33, 97.67, 88.67, 73.33,
  72.67, 20, 90, 2.67, -0.67, 37.33, 17, 19.67,
  -0.67, 58, 38, 19.33, -0.33, 57.67, 10, 47.33,
  12.33, 45, 18, 39.33, 18.67, 38.67, 22, 35.33,
  72.33, 89.67, 90.33, 71.67, 51.67, 20.33, 90, -18,
  52, 20, 61, 11, 72.67, 20.17, 90.33, 2.5,
  72.67, 20.17, 89.67, 3.17, -0.67, 37.17, 17.33, 19.17,
  -0.67, 58, 38, 19.33, 72.33, 89.67, 90.33, 71.67,
  51.67, 20.33, 89.67, -17.67, 72.33, 20.33, 89.67, 3,
];

/// Paints the lattice across the whole surface, one clipped period at a time so
/// no stroke is drawn twice and the low opacity stays even.
class OrnamentField extends CustomPainter {
  const OrnamentField({
    required this.color,
    this.cell = kOrnamentCell,
    this.stroke = 0.8,
  });

  final Color color;
  final double cell;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final Path tile = Path();
    for (int i = 0; i + 3 < kOrnamentSegments.length; i += 4) {
      tile.moveTo(kOrnamentSegments[i], kOrnamentSegments[i + 1]);
      tile.lineTo(kOrnamentSegments[i + 2], kOrnamentSegments[i + 3]);
    }
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color
      ..isAntiAlias = true;
    final int cols = (size.width / cell).ceil() + 1;
    final int rows = (size.height / cell).ceil() + 1;
    for (int row = -1; row <= rows; row++) {
      for (int col = -1; col <= cols; col++) {
        canvas.save();
        canvas.clipRect(Rect.fromLTWH(col * cell, row * cell, cell, cell));
        canvas.translate(col * cell, row * cell);
        canvas.drawPath(tile, paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(OrnamentField old) =>
      old.color != color || old.cell != cell || old.stroke != stroke;
}
