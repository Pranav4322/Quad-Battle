import 'line.dart';

export 'line.dart';

/// Result of playing one line.
class MoveResult {
  const MoveResult(this.state, this.captured);

  /// The new game state after the move.
  final GameState state;

  /// Boxes completed by this move (0, 1 or 2).
  final List<BoxPos> captured;

  bool get capturedAny => captured.isNotEmpty;
}

/// Immutable Dots and Boxes game state. Playing a line returns a new state,
/// which makes undo trivial: just keep a stack of previous states.
class GameState {
  const GameState._({
    required this.rows,
    required this.cols,
    required this.playerCount,
    required this.currentPlayer,
    required List<List<bool>> horizontal,
    required List<List<bool>> vertical,
    required List<List<int>> owners,
    required List<int> scores,
  })  : _h = horizontal,
        _v = vertical,
        _owners = owners,
        _scores = scores;

  /// Creates an empty board of [rows] x [cols] boxes.
  factory GameState.initial({
    required int rows,
    required int cols,
    int playerCount = 2,
  }) {
    if (rows < 1 || cols < 1) {
      throw ArgumentError('Board must be at least 1x1 boxes');
    }
    if (playerCount < 2) {
      throw ArgumentError('At least 2 players are required');
    }
    return GameState._(
      rows: rows,
      cols: cols,
      playerCount: playerCount,
      currentPlayer: 0,
      horizontal: List.generate(rows + 1, (_) => List.filled(cols, false)),
      vertical: List.generate(rows, (_) => List.filled(cols + 1, false)),
      owners: List.generate(rows, (_) => List.filled(cols, -1)),
      scores: List.filled(playerCount, 0),
    );
  }

  /// Number of boxes per column / row (a "6x6" board = 6 rows, 6 cols).
  final int rows;
  final int cols;
  final int playerCount;
  final int currentPlayer;

  final List<List<bool>> _h; // (rows + 1) x cols
  final List<List<bool>> _v; // rows x (cols + 1)
  final List<List<int>> _owners; // rows x cols, -1 = unowned
  final List<int> _scores;

  // ---------------------------------------------------------------- queries

  List<int> get scores => List.unmodifiable(_scores);

  int get totalBoxes => rows * cols;

  int get totalLines => (rows + 1) * cols + rows * (cols + 1);

  int get capturedBoxes => _scores.fold(0, (a, b) => a + b);

  bool get isGameOver => capturedBoxes == totalBoxes;

  /// Index of the winning player, or null if the game isn't over or it's a tie.
  int? get winner {
    final w = winners;
    return w.length == 1 ? w.first : null;
  }

  /// All players sharing the top score (empty until the game is over).
  List<int> get winners {
    if (!isGameOver) return const [];
    final best = _scores.reduce((a, b) => a > b ? a : b);
    return [
      for (var i = 0; i < playerCount; i++)
        if (_scores[i] == best) i,
    ];
  }

  bool isInBounds(Line line) {
    switch (line.orientation) {
      case LineOrientation.horizontal:
        return line.row >= 0 &&
            line.row <= rows &&
            line.col >= 0 &&
            line.col < cols;
      case LineOrientation.vertical:
        return line.row >= 0 &&
            line.row < rows &&
            line.col >= 0 &&
            line.col <= cols;
    }
  }

  /// True if the line is on the board and already drawn.
  bool isDrawn(Line line) {
    if (!isInBounds(line)) return false;
    return line.orientation == LineOrientation.horizontal
        ? _h[line.row][line.col]
        : _v[line.row][line.col];
  }

  bool isValidMove(Line line) =>
      !isGameOver && isInBounds(line) && !isDrawn(line);

  /// Owner of the box at ([row], [col]), or null if not captured yet.
  int? ownerOf(int row, int col) {
    final o = _owners[row][col];
    return o < 0 ? null : o;
  }

  /// How many of the box's four sides are drawn (0-4).
  int sidesDrawn(int row, int col) => _sides(_h, _v, row, col);

  /// Every line that can still be played.
  List<Line> get availableLines {
    if (isGameOver) return const [];
    final result = <Line>[];
    for (var r = 0; r <= rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (!_h[r][c]) result.add(Line.horizontal(r, c));
      }
    }
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c <= cols; c++) {
        if (!_v[r][c]) result.add(Line.vertical(r, c));
      }
    }
    return result;
  }

  // ------------------------------------------------------------------ moves

  /// Plays [line] for the current player and returns the new state.
  ///
  /// Completing one or two boxes gives the same player another turn.
  /// Throws [StateError] if the game is over, [ArgumentError] if the move
  /// is out of bounds or the line is already drawn.
  MoveResult play(Line line) {
    if (isGameOver) throw StateError('The game is already over');
    if (!isInBounds(line)) throw ArgumentError('Line out of bounds: $line');
    if (isDrawn(line)) throw ArgumentError('Line already drawn: $line');

    final h = _copy(_h);
    final v = _copy(_v);
    final owners = _copy(_owners);
    final scores = List<int>.of(_scores);

    if (line.orientation == LineOrientation.horizontal) {
      h[line.row][line.col] = true;
    } else {
      v[line.row][line.col] = true;
    }

    // The (up to two) boxes touching this line.
    final candidates = line.orientation == LineOrientation.horizontal
        ? [BoxPos(line.row - 1, line.col), BoxPos(line.row, line.col)]
        : [BoxPos(line.row, line.col - 1), BoxPos(line.row, line.col)];

    final captured = <BoxPos>[];
    for (final b in candidates) {
      if (b.row < 0 || b.row >= rows || b.col < 0 || b.col >= cols) continue;
      if (owners[b.row][b.col] == -1 && _sides(h, v, b.row, b.col) == 4) {
        owners[b.row][b.col] = currentPlayer;
        scores[currentPlayer]++;
        captured.add(b);
      }
    }

    // Capturing keeps the turn; otherwise pass to the next player.
    final next =
        captured.isEmpty ? (currentPlayer + 1) % playerCount : currentPlayer;

    return MoveResult(
      GameState._(
        rows: rows,
        cols: cols,
        playerCount: playerCount,
        currentPlayer: next,
        horizontal: h,
        vertical: v,
        owners: owners,
        scores: scores,
      ),
      captured,
    );
  }

  // ---------------------------------------------------------------- helpers

  static int _sides(
    List<List<bool>> h,
    List<List<bool>> v,
    int r,
    int c,
  ) {
    var n = 0;
    if (h[r][c]) n++; // top
    if (h[r + 1][c]) n++; // bottom
    if (v[r][c]) n++; // left
    if (v[r][c + 1]) n++; // right
    return n;
  }

  static List<List<T>> _copy<T>(List<List<T>> src) =>
      [for (final row in src) List<T>.of(row)];
}