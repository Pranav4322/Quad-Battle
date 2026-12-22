import '../ai/ai_player.dart';

enum GameMode { local, vsAi }

/// Settings chosen on the Play screen before a game starts.
class GameConfig {
  const GameConfig({
    this.mode = GameMode.local,
    this.boardSize = 6,
    this.difficulty = AiDifficulty.medium,
    this.playerNames = const ['Player 1', 'Player 2'],
  });

  /// Allowed boards: N means N x N boxes.
  static const List<int> boardSizes = [4, 5, 6, 8, 10];

  final GameMode mode;
  final int boardSize;
  final AiDifficulty difficulty;
  final List<String> playerNames;

  /// Against the AI, player 0 is the human and player 1 is the computer.
  bool isHuman(int player) => mode == GameMode.local || player == 0;

  String nameOf(int player) => playerNames[player];

  GameConfig copyWith({
    GameMode? mode,
    int? boardSize,
    AiDifficulty? difficulty,
    List<String>? playerNames,
  }) {
    return GameConfig(
      mode: mode ?? this.mode,
      boardSize: boardSize ?? this.boardSize,
      difficulty: difficulty ?? this.difficulty,
      playerNames: playerNames ?? this.playerNames,
    );
  }
}