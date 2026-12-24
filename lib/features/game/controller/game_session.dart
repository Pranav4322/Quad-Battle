import '../engine/game_state.dart';
import 'game_config.dart';

/// Everything the game screen needs to draw one game.
class GameSession {
  const GameSession({
    required this.config,
    required this.game,
    this.history = const [],
    this.aiThinking = false,
    this.lastLine,
    this.lastCaptured = const [],
    this.lineOwners = const {},
  });

  factory GameSession.fresh(GameConfig config) {
    return GameSession(
      config: config,
      game: GameState.initial(rows: config.boardSize, cols: config.boardSize),
    );
  }

  final GameConfig config;
  final GameState game;

  /// States before each move, oldest first. Used for undo.
  final List<GameState> history;

  /// True while the AI is waiting to play its move.
  final bool aiThinking;

  /// The most recent line drawn (for animation), if any.
  final Line? lastLine;

  /// Boxes captured by the most recent move.
  final List<BoxPos> lastCaptured;

  /// Which player drew each line (used to color the lines).
  final Map<Line, int> lineOwners;

  bool get canUndo => history.isNotEmpty && !aiThinking;

  bool get isHumanTurn =>
      !game.isGameOver && !aiThinking && config.isHuman(game.currentPlayer);

  GameSession withAiThinking(bool value) => GameSession(
        config: config,
        game: game,
        history: history,
        aiThinking: value,
        lastLine: lastLine,
        lastCaptured: lastCaptured,
        lineOwners: lineOwners,
      );
}