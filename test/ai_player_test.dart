import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quad_battle/features/game/ai/ai_player.dart';
import 'package:quad_battle/features/game/engine/game_state.dart';

GameState apply(GameState s, List<Line> lines) {
  for (final l in lines) {
    s = s.play(l).state;
  }
  return s;
}

void main() {
  group('valid moves', () {
    for (final d in AiDifficulty.values) {
      test('${d.name} returns a legal move on a fresh board', () {
        final s = GameState.initial(rows: 4, cols: 4);
        final ai = AiPlayer(d, random: Random(1));
        expect(s.isValidMove(ai.chooseMove(s)), isTrue);
      });

      test('${d.name} throws when the game is over', () {
        var s = GameState.initial(rows: 1, cols: 1);
        for (final l in s.availableLines) {
          s = s.play(l).state;
        }
        final ai = AiPlayer(d, random: Random(1));
        expect(() => ai.chooseMove(s), throwsStateError);
      });
    }
  });

  group('taking free boxes', () {
    // Box (0,0) has 3 sides drawn; h(1,0) completes it.
    GameState threeSided() => apply(GameState.initial(rows: 2, cols: 2), [
          const Line.horizontal(0, 0),
          const Line.vertical(0, 0),
          const Line.vertical(0, 1),
        ]);

    for (final d in [AiDifficulty.medium, AiDifficulty.hard]) {
      test('${d.name} completes the box', () {
        final s = threeSided();
        for (var seed = 0; seed < 10; seed++) {
          final move = AiPlayer(d, random: Random(seed)).chooseMove(s);
          expect(move, const Line.horizontal(1, 0));
        }
      });
    }
  });

  group('avoiding gifts', () {
    // Box (0,0) has 2 sides. Drawing h(1,0) or v(0,1) would give it away.
    GameState twoSided() => apply(GameState.initial(rows: 4, cols: 4), [
          const Line.horizontal(0, 0),
          const Line.vertical(0, 0),
        ]);

    for (final d in [AiDifficulty.medium, AiDifficulty.hard]) {
      test('${d.name} avoids giving a box when safe moves exist', () {
        final s = twoSided();
        for (var seed = 0; seed < 30; seed++) {
          final move = AiPlayer(d, random: Random(seed)).chooseMove(s);
          expect(move, isNot(const Line.horizontal(1, 0)));
          expect(move, isNot(const Line.vertical(0, 1)));
        }
      });
    }
  });

  group('full games', () {
    for (final d in AiDifficulty.values) {
      test('${d.name} vs ${d.name} finishes a 3x3 game', () {
        var s = GameState.initial(rows: 3, cols: 3);
        final ai = AiPlayer(d, random: Random(7));
        var moves = 0;
        while (!s.isGameOver) {
          final move = ai.chooseMove(s);
          expect(s.isValidMove(move), isTrue);
          s = s.play(move).state;
          moves++;
        }
        expect(moves, s.totalLines);
        expect(s.scores.reduce((a, b) => a + b), 9);
      });
    }

    test('hard finishes a 2x2 game fully solved from the start', () {
      var s = GameState.initial(rows: 2, cols: 2);
      final ai = AiPlayer(AiDifficulty.hard, random: Random(3));
      while (!s.isGameOver) {
        s = s.play(ai.chooseMove(s)).state;
      }
      expect(s.capturedBoxes, 4);
    });
  });
}