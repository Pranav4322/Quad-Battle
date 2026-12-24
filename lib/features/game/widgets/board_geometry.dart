import 'dart:math' as math;
import 'dart:ui';

import '../engine/game_state.dart';

/// Layout math for a board drawn in a [size] area.
///
/// "rows x cols" counts boxes, so there are (rows + 1) x (cols + 1) dots.
class BoardGeometry {
  const BoardGeometry({
    required this.size,
    required this.rows,
    required this.cols,
  });

  /// Space kept free around the dots so they never touch the edge.
  static const double padding = 18;

  final Size size;
  final int rows;
  final int cols;

  /// Side length of one box.
  double get cell => math.min(
        (size.width - 2 * padding) / cols,
        (size.height - 2 * padding) / rows,
      );

  /// Top-left corner of the dot grid (the board is centered).
  Offset get origin => Offset(
        (size.width - cell * cols) / 2,
        (size.height - cell * rows) / 2,
      );

  Offset dot(int row, int col) => origin + Offset(col * cell, row * cell);

  Offset boxCenter(int row, int col) =>
      origin + Offset((col + 0.5) * cell, (row + 0.5) * cell);

  Offset start(Line line) => dot(line.row, line.col);

  Offset end(Line line) => line.orientation == LineOrientation.horizontal
      ? dot(line.row, line.col + 1)
      : dot(line.row + 1, line.col);

  Offset midpoint(Line line) => (start(line) + end(line)) / 2;

  /// The undrawn line closest to [point], or null if none is close enough.
  ///
  /// "Close enough" is 45% of a box, so touches near the middle of a box,
  /// which are ambiguous, select nothing.
  Line? hitTest(Offset point, GameState game) {
    Line? best;
    var bestDistance = cell * 0.45;
    for (final line in game.availableLines) {
      final d = _distanceToSegment(point, start(line), end(line));
      if (d < bestDistance) {
        bestDistance = d;
        best = line;
      }
    }
    return best;
  }

  static double _distanceToSegment(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final lengthSquared = ab.dx * ab.dx + ab.dy * ab.dy;
    if (lengthSquared == 0) return (p - a).distance;
    final t = (((p.dx - a.dx) * ab.dx + (p.dy - a.dy) * ab.dy) / lengthSquared)
        .clamp(0.0, 1.0)
        .toDouble();
    return (p - (a + ab * t)).distance;
  }
}