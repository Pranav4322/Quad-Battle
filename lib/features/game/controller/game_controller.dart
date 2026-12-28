import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_player.dart';
import '../engine/game_state.dart';
import 'game_config.dart';
import 'game_session.dart';
import '../../../services/haptics_service.dart';

/// Set this before opening the game screen.
final gameConfigProvider = StateProvider<GameConfig>((ref) {
  return const GameConfig();
});

/// How long the AI "thinks" before moving. Overridden in tests.
final aiMoveDelayProvider = Provider<Duration>((ref) {
  return const Duration(milliseconds: 650);
});

final gameControllerProvider =
    NotifierProvider.autoDispose<GameController, GameSession>(
  GameController.new,
);

class GameController extends AutoDisposeNotifier<GameSession> {
  late AiPlayer _ai;

  /// Bumped whenever a scheduled AI move must be cancelled.
  int _generation = 0;
  bool _disposed = false;

  @override
  GameSession build() {
    _disposed = false;
    final config = ref.read(gameConfigProvider);
    _ai = AiPlayer(config.difficulty);
    ref.onDispose(() {
      _disposed = true;
      _generation++;
    });

    // Lets the AI open if it ever moves first.
    Future.microtask(_maybeScheduleAi);
    return GameSession.fresh(config);
  }

  /// A human tries to draw [line]. Returns false if the move was ignored.
  bool playLine(Line line) {
    final s = state;
    if (!s.isHumanTurn) return false;
    if (!s.game.isValidMove(line)) return false;
    _apply(line);
    _maybeScheduleAi();
    return true;
  }

  /// Takes back the last human move (and the AI's reply, if any).
  void undo() {
    final s = state;
    if (!s.canUndo) return;

    final history = List<GameState>.of(s.history);
    var restored = history.removeLast();
    while (!s.config.isHuman(restored.currentPlayer) && history.isNotEmpty) {
      restored = history.removeLast();
    }

    _generation++;
        final owners = Map<Line, int>.of(s.lineOwners)
      ..removeWhere((line, _) => !restored.isDrawn(line));

    state = GameSession(
      config: s.config,
      game: restored,
      history: history,
      lineOwners: owners,
    );
  }

  /// Starts a new game with the same settings.
  void restart() {
    _generation++;
    state = GameSession.fresh(state.config);
    _maybeScheduleAi();
  }

  // ---------------------------------------------------------------- private

  void _apply(Line line) {
    final s = state;
    final result = s.game.play(line);
       state = GameSession(
            // Haptic feedback only for human moves, not the AI's.
    if (s.config.isHuman(s.game.currentPlayer)) {
      final haptics = ref.read(hapticsProvider);
      if (result.state.isGameOver) {
        haptics.victory();
      } else if (result.captured.isNotEmpty) {
        haptics.boxCaptured();
      } else {
        haptics.lineDrawn();
      }
    }
      config: s.config,
      game: result.state,
      history: [...s.history, s.game],
      lastLine: line,
      lastCaptured: result.captured,
      lineOwners: {...s.lineOwners, line: s.game.currentPlayer},
    );
  }

  void _maybeScheduleAi() {
    if (_disposed) return;
    final s = state;
    final aiToMove = s.config.mode == GameMode.vsAi &&
        !s.game.isGameOver &&
        !s.config.isHuman(s.game.currentPlayer);
    if (!aiToMove) return;

    final generation = ++_generation;
    final delay = ref.read(aiMoveDelayProvider);
    state = s.withAiThinking(true);

    Future.delayed(delay, () {
      if (_disposed || generation != _generation) return;
      final current = state;
      if (current.game.isGameOver ||
          current.config.isHuman(current.game.currentPlayer)) {
        return;
      }
      _apply(_ai.chooseMove(current.game));
      _maybeScheduleAi(); // the AI keeps the turn after a capture
    });
  }
}