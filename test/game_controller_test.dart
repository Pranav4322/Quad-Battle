import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quad_battle/features/game/ai/ai_player.dart';
import 'package:quad_battle/features/game/controller/game_config.dart';
import 'package:quad_battle/features/game/controller/game_controller.dart';
import 'package:quad_battle/features/game/engine/game_state.dart';

ProviderContainer makeContainer(
  GameConfig config, {
  Duration aiDelay = Duration.zero,
}) {
  final container = ProviderContainer(
    overrides: [aiMoveDelayProvider.overrideWithValue(aiDelay)],
  );
  addTearDown(container.dispose);
  container.read(gameConfigProvider.notifier).state = config;
  // Keep the auto-dispose provider alive for the whole test.
  container.listen(gameControllerProvider, (_, __) {});
  return container;
}

Future<void> settle([int ms = 30]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  group('local mode', () {
    test('a move is applied and the turn passes', () {
      final c = makeContainer(const GameConfig(boardSize: 4));
      final ok = c
          .read(gameControllerProvider.notifier)
          .playLine(const Line.horizontal(0, 0));
      final s = c.read(gameControllerProvider);

      expect(ok, isTrue);
      expect(s.game.currentPlayer, 1);
      expect(s.history.length, 1);
      expect(s.lastLine, const Line.horizontal(0, 0));
    });

    test('capturing keeps the turn and records the box', () {
      final c = makeContainer(const GameConfig(boardSize: 4));
      final n = c.read(gameControllerProvider.notifier);
      n.playLine(const Line.horizontal(0, 0)); // P0
      n.playLine(const Line.vertical(0, 0)); // P1
      n.playLine(const Line.vertical(0, 1)); // P0
      n.playLine(const Line.horizontal(1, 0)); // P1 captures box (0,0)

      final s = c.read(gameControllerProvider);
      expect(s.lastCaptured, [const BoxPos(0, 0)]);
      expect(s.game.scores, [0, 1]);
      expect(s.game.currentPlayer, 1);
    });

    test('illegal and repeated moves are ignored', () {
      final c = makeContainer(const GameConfig(boardSize: 4));
      final n = c.read(gameControllerProvider.notifier);
      expect(n.playLine(const Line.horizontal(0, 0)), isTrue);
      expect(n.playLine(const Line.horizontal(0, 0)), isFalse);
      expect(n.playLine(const Line.horizontal(9, 9)), isFalse);
      expect(c.read(gameControllerProvider).history.length, 1);
    });

    test('undo restores the previous state', () {
      final c = makeContainer(const GameConfig(boardSize: 4));
      final n = c.read(gameControllerProvider.notifier);
      n.playLine(const Line.horizontal(0, 0));
      n.undo();

      final s = c.read(gameControllerProvider);
      expect(s.history, isEmpty);
      expect(s.game.currentPlayer, 0);
      expect(s.game.isDrawn(const Line.horizontal(0, 0)), isFalse);
      expect(s.canUndo, isFalse);
    });

    test('restart clears the board', () {
      final c = makeContainer(const GameConfig(boardSize: 4));
      final n = c.read(gameControllerProvider.notifier);
      n.playLine(const Line.horizontal(0, 0));
      n.restart();

      final s = c.read(gameControllerProvider);
      expect(s.game.availableLines.length, s.game.totalLines);
      expect(s.history, isEmpty);
    });
  });

  group('versus AI', () {
    const aiConfig = GameConfig(
      mode: GameMode.vsAi,
      boardSize: 4,
      difficulty: AiDifficulty.easy,
      playerNames: ['You', 'Computer'],
    );

    test('AI replies and hands the turn back', () async {
      final c = makeContainer(aiConfig);
      c
          .read(gameControllerProvider.notifier)
          .playLine(const Line.horizontal(0, 0));
      await settle();

      final s = c.read(gameControllerProvider);
      expect(s.history.length, 2); // human move + AI move
      expect(s.aiThinking, isFalse);
      expect(s.game.currentPlayer, 0);
      expect(s.isHumanTurn, isTrue);
    });

    test('human cannot move while the AI is thinking', () async {
      final c = makeContainer(
        aiConfig,
        aiDelay: const Duration(milliseconds: 60),
      );
      final n = c.read(gameControllerProvider.notifier);
      n.playLine(const Line.horizontal(0, 0));

      expect(c.read(gameControllerProvider).aiThinking, isTrue);
      expect(n.playLine(const Line.horizontal(0, 1)), isFalse);
      expect(c.read(gameControllerProvider).canUndo, isFalse);

      await settle(150);
      expect(c.read(gameControllerProvider).aiThinking, isFalse);
    });

    test('undo removes both the human move and the AI reply', () async {
      final c = makeContainer(aiConfig);
      final n = c.read(gameControllerProvider.notifier);
      n.playLine(const Line.horizontal(0, 0));
      await settle();
      n.undo();

      final s = c.read(gameControllerProvider);
      expect(s.history, isEmpty);
      expect(s.game.availableLines.length, s.game.totalLines);
      expect(s.game.currentPlayer, 0);
    });

    test('a full game against the AI reaches game over', () async {
      final c = makeContainer(aiConfig);
      final n = c.read(gameControllerProvider.notifier);

      var guard = 0;
      while (!c.read(gameControllerProvider).game.isGameOver && guard < 200) {
        final s = c.read(gameControllerProvider);
        if (s.isHumanTurn) {
          n.playLine(s.game.availableLines.first);
        } else {
          await settle(5);
        }
        guard++;
      }

      final end = c.read(gameControllerProvider).game;
      expect(end.isGameOver, isTrue);
      expect(end.scores.reduce((a, b) => a + b), 16);
   
     group('line owners', () {
    test('lines remember who drew them and undo removes them', () {
      final c = makeContainer(const GameConfig(boardSize: 4));
      final n = c.read(gameControllerProvider.notifier);
      n.playLine(const Line.horizontal(0, 0)); // P0
      n.playLine(const Line.vertical(0, 0)); // P1

      var s = c.read(gameControllerProvider);
      expect(s.lineOwners[const Line.horizontal(0, 0)], 0);
      expect(s.lineOwners[const Line.vertical(0, 0)], 1);

      n.undo();
      s = c.read(gameControllerProvider);
      expect(s.lineOwners.containsKey(const Line.vertical(0, 0)), isFalse);
      expect(s.lineOwners[const Line.horizontal(0, 0)], 0);
    });
  });
   });
  });
}