import 'package:flutter_test/flutter_test.dart';
import 'package:quad_battle/features/game/engine/game_state.dart';

void main() {
  group('initial state', () {
    test('has the right number of lines and boxes', () {
      final s = GameState.initial(rows: 4, cols: 4);
      expect(s.totalBoxes, 16);
      expect(s.totalLines, 40); // 2 * 4 * 5
      expect(s.availableLines.length, 40);
      expect(s.currentPlayer, 0);
      expect(s.scores, [0, 0]);
      expect(s.isGameOver, isFalse);
    });

    test('6x6 board has 84 lines', () {
      expect(GameState.initial(rows: 6, cols: 6).totalLines, 84);
    });

    test('rejects invalid sizes', () {
      expect(() => GameState.initial(rows: 0, cols: 4), throwsArgumentError);
    });
  });

  group('turns', () {
    test('turn passes when no box is captured', () {
      final s = GameState.initial(rows: 2, cols: 2);
      final r = s.play(const Line.horizontal(0, 0));
      expect(r.capturedAny, isFalse);
      expect(r.state.currentPlayer, 1);
    });

    test('playing does not change the previous state', () {
      final s = GameState.initial(rows: 2, cols: 2);
      s.play(const Line.horizontal(0, 0));
      expect(s.isDrawn(const Line.horizontal(0, 0)), isFalse);
      expect(s.currentPlayer, 0);
    });
  });

  group('capturing', () {
    // 1 row x 2 cols of boxes:
    //  box0 sides: h(0,0) h(1,0) v(0,0) v(0,1)
    //  box1 sides: h(0,1) h(1,1) v(0,1) v(0,2)
    test('completing a box scores and keeps the turn', () {
      var s = GameState.initial(rows: 1, cols: 2);
      s = s.play(const Line.horizontal(0, 0)).state; // P0
      s = s.play(const Line.horizontal(1, 0)).state; // P1
      s = s.play(const Line.vertical(0, 0)).state; // P0
      final r = s.play(const Line.vertical(0, 1)); // P1 completes box0

      expect(r.captured, [const BoxPos(0, 0)]);
      expect(r.state.scores, [0, 1]);
      expect(r.state.ownerOf(0, 0), 1);
      expect(r.state.currentPlayer, 1); // extra turn
      expect(r.state.isGameOver, isFalse);
    });

    test('one line can capture two boxes at once', () {
      var s = GameState.initial(rows: 1, cols: 2);
      s = s.play(const Line.horizontal(0, 0)).state; // P0
      s = s.play(const Line.horizontal(1, 0)).state; // P1
      s = s.play(const Line.vertical(0, 0)).state; // P0
      s = s.play(const Line.horizontal(0, 1)).state; // P1
      s = s.play(const Line.horizontal(1, 1)).state; // P0
      s = s.play(const Line.vertical(0, 2)).state; // P1
      expect(s.currentPlayer, 0);

      final r = s.play(const Line.vertical(0, 1)); // P0 takes both
      expect(r.captured.length, 2);
      expect(r.state.scores, [2, 0]);
      expect(r.state.isGameOver, isTrue);
      expect(r.state.winner, 0);
    });
  });

  group('invalid moves', () {
    test('drawing the same line twice throws', () {
      final s = GameState.initial(rows: 2, cols: 2)
          .play(const Line.horizontal(0, 0))
          .state;
      expect(() => s.play(const Line.horizontal(0, 0)), throwsArgumentError);
    });

    test('out of bounds lines throw', () {
      final s = GameState.initial(rows: 2, cols: 2);
      expect(() => s.play(const Line.horizontal(3, 0)), throwsArgumentError);
      expect(() => s.play(const Line.horizontal(0, 2)), throwsArgumentError);
      expect(() => s.play(const Line.vertical(2, 0)), throwsArgumentError);
      expect(() => s.play(const Line.vertical(0, 3)), throwsArgumentError);
      expect(() => s.play(const Line.vertical(-1, 0)), throwsArgumentError);
    });

    test('playing after game over throws', () {
      var s = GameState.initial(rows: 1, cols: 1);
      for (final l in s.availableLines) {
        s = s.play(l).state;
      }
      expect(s.isGameOver, isTrue);
      expect(() => s.play(const Line.horizontal(0, 0)), throwsStateError);
    });
  });

  group('full games', () {
    for (final size in [1, 3, 4, 5, 6, 8, 10]) {
      test('${size}x$size plays to completion', () {
        var s = GameState.initial(rows: size, cols: size);
        var moves = 0;
        while (!s.isGameOver) {
          s = s.play(s.availableLines.first).state;
          moves++;
        }
        expect(moves, s.totalLines);
        expect(s.capturedBoxes, s.totalBoxes);
        expect(s.scores.reduce((a, b) => a + b), size * size);
        expect(s.availableLines, isEmpty);
      });
    }

    test('tie has no single winner', () {
      // 1x2 board: split the two boxes between players.
      var s = GameState.initial(rows: 1, cols: 2);
      s = s.play(const Line.horizontal(0, 0)).state; // P0
      s = s.play(const Line.horizontal(1, 0)).state; // P1
      s = s.play(const Line.vertical(0, 0)).state; // P0
      s = s.play(const Line.vertical(0, 1)).state; // P1 captures box0, again
      s = s.play(const Line.horizontal(0, 1)).state; // P1
      s = s.play(const Line.horizontal(1, 1)).state; // P0
      final r = s.play(const Line.vertical(0, 2)); // P0 captures box1
      expect(r.state.scores, [1, 1]);
      expect(r.state.isGameOver, isTrue);
      expect(r.state.winner, isNull);
      expect(r.state.winners, [0, 1]);
    });
  });
}