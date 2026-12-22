import 'dart:math';

import '../engine/game_state.dart';

enum AiDifficulty { easy, medium, hard }

/// Chooses moves for a computer-controlled player.
///
/// Stateless apart from its random source, so one instance can be reused
/// for a whole game. Pass a seeded [Random] in tests for repeatable results.
class AiPlayer {
  AiPlayer(this.difficulty, {Random? random}) : _random = random ?? Random();

  final AiDifficulty difficulty;
  final Random _random;

  /// Hard mode solves the game exactly once this few lines remain.
  static const int _solveThreshold = 12;

  /// Returns the line the AI wants to play for [state]'s current player.
  Line chooseMove(GameState state) {
    if (state.isGameOver) {
      throw StateError('Cannot choose a move: the game is over');
    }
    switch (difficulty) {
      case AiDifficulty.easy:
        return _easy(state);
      case AiDifficulty.medium:
        return _medium(state);
      case AiDifficulty.hard:
        return _hard(state);
    }
  }

  // ------------------------------------------------------------- difficulty

  Line _easy(GameState state) {
    final lines = state.availableLines;
    final captures = lines.where((l) => _completes(state, l) > 0).toList();
    if (captures.isNotEmpty && _random.nextDouble() < 0.6) {
      return _pick(captures);
    }
    return _pick(lines);
  }

  Line _medium(GameState state) {
    final lines = state.availableLines;

    final capture = _bestCapture(state, lines);
    if (capture != null) return capture;

    final safe = lines.where((l) => !_givesBox(state, l)).toList();
    if (safe.isNotEmpty) return _pick(safe);

    // Forced to sacrifice: give away as little as possible.
    return _pickMin(lines, (l) => _threeSidedAfter(state, l));
  }

  Line _hard(GameState state) {
    final lines = state.availableLines;

    if (state.playerCount == 2 && lines.length <= _solveThreshold) {
      return _solve(state, lines);
    }

    final capture = _bestCapture(state, lines);
    if (capture != null) return capture;

    final safe = lines.where((l) => !_givesBox(state, l)).toList();
    if (safe.isNotEmpty) return _pick(safe);

    // Forced to sacrifice: simulate the opponent's reply and give away
    // the smallest chain.
    return _pickMin(lines, (l) => _opponentHaul(state, l));
  }

  // ------------------------------------------------------- exact endgame

  /// Exhaustive search for the last few lines (two players only).
  ///
  /// value(state) = best (my boxes - opponent boxes) from here on, for the
  /// player to move. A capture keeps the turn, so its value is added; a
  /// normal move passes the turn, so the opponent's value is subtracted.
  Line _solve(GameState root, List<Line> lines) {
    final memo = <int, int>{};

    int value(GameState s, int mask) {
      if (s.isGameOver) return 0;
      final cached = memo[mask];
      if (cached != null) return cached;

      var best = -1000000;
      for (var i = 0; i < lines.length; i++) {
        final bit = 1 << i;
        if ((mask & bit) != 0) continue;
        final v = moveValue(s, lines[i], mask | bit);
        if (v > best) best = v;
      }
      memo[mask] = best;
      return best;
    }

    int moveValue(GameState s, Line line, int nextMask) {
      final r = s.play(line);
      final k = r.captured.length;
      final next = value(r.state, nextMask);
      return k > 0 ? k + next : -next;
    }

    var best = -1000000;
    final pool = <Line>[];
    for (var i = 0; i < lines.length; i++) {
      final v = moveValue(root, lines[i], 1 << i);
      if (v > best) {
        best = v;
        pool
          ..clear()
          ..add(lines[i]);
      } else if (v == best) {
        pool.add(lines[i]);
      }
    }
    return _pick(pool);
  }

  // --------------------------------------------------------------- helpers

  /// Boxes the opponent could grab in a row after we play the sacrifice
  /// [line] (opponent assumed to take everything it can).
  int _opponentHaul(GameState state, Line line) {
    var s = state.play(line).state;
    final opponent = s.currentPlayer;
    var haul = 0;

    while (!s.isGameOver && s.currentPlayer == opponent) {
      Line? capture;
      for (final l in s.availableLines) {
        if (_completes(s, l) > 0) {
          capture = l;
          break;
        }
      }
      if (capture == null) break;
      final r = s.play(capture);
      haul += r.captured.length;
      s = r.state;
    }
    return haul;
  }

  /// Line completing the most boxes (ties broken randomly), or null.
  Line? _bestCapture(GameState s, List<Line> lines) {
    var best = 0;
    final pool = <Line>[];
    for (final l in lines) {
      final n = _completes(s, l);
      if (n == 0) continue;
      if (n > best) {
        best = n;
        pool
          ..clear()
          ..add(l);
      } else if (n == best) {
        pool.add(l);
      }
    }
    return pool.isEmpty ? null : _pick(pool);
  }

  List<BoxPos> _adjacent(GameState s, Line line) {
    final candidates = line.orientation == LineOrientation.horizontal
        ? [BoxPos(line.row - 1, line.col), BoxPos(line.row, line.col)]
        : [BoxPos(line.row, line.col - 1), BoxPos(line.row, line.col)];
    return [
      for (final b in candidates)
        if (b.row >= 0 && b.row < s.rows && b.col >= 0 && b.col < s.cols) b,
    ];
  }

  /// How many boxes this line would complete right now.
  int _completes(GameState s, Line line) =>
      _adjacent(s, line).where((b) => s.sidesDrawn(b.row, b.col) == 3).length;

  /// How many boxes would be left with 3 sides after this line.
  int _threeSidedAfter(GameState s, Line line) =>
      _adjacent(s, line).where((b) => s.sidesDrawn(b.row, b.col) == 2).length;

  bool _givesBox(GameState s, Line line) => _threeSidedAfter(s, line) > 0;

  Line _pick(List<Line> lines) => lines[_random.nextInt(lines.length)];

  Line _pickMin(List<Line> lines, int Function(Line) score) {
    var best = 1 << 30;
    final pool = <Line>[];
    for (final l in lines) {
      final v = score(l);
      if (v < best) {
        best = v;
        pool
          ..clear()
          ..add(l);
      } else if (v == best) {
        pool.add(l);
      }
    }
    return _pick(pool);
  }
}