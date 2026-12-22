/// A line between two adjacent dots.
///
/// Dots sit on a grid of (rows + 1) x (cols + 1) points.
/// - Horizontal line (row, col): from dot (row, col) to dot (row, col + 1)
///   row: 0..rows, col: 0..cols-1
/// - Vertical line (row, col): from dot (row, col) to dot (row + 1, col)
///   row: 0..rows-1, col: 0..cols
enum LineOrientation { horizontal, vertical }

class Line {
  const Line(this.orientation, this.row, this.col);

  const Line.horizontal(int row, int col)
      : this(LineOrientation.horizontal, row, col);

  const Line.vertical(int row, int col)
      : this(LineOrientation.vertical, row, col);

  final LineOrientation orientation;
  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is Line &&
      other.orientation == orientation &&
      other.row == row &&
      other.col == col;

  @override
  int get hashCode => Object.hash(orientation, row, col);

  @override
  String toString() => 'Line(${orientation.name}, $row, $col)';
}

/// Position of a box (square) on the board.
class BoxPos {
  const BoxPos(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is BoxPos && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'BoxPos($row, $col)';
}