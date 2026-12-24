import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/game_button.dart';
import '../../shared/widgets/glass_card.dart';
import 'controller/game_config.dart';
import 'controller/game_controller.dart';
import 'controller/game_session.dart';
import 'widgets/board_painter.dart';
import 'widgets/game_board.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final game = session.game;
    final config = session.config;

    // Show the result a moment after the last box animates in.
    ref.listen<bool>(
      gameControllerProvider.select((s) => s.game.isGameOver),
      (previous, isOver) {
        if (isOver && previous != true) {
          Future.delayed(const Duration(milliseconds: 600), () {
            if (!context.mounted) return;
            if (!ref.read(gameControllerProvider).game.isGameOver) return;
            _showGameOver(context, ref);
          });
        }
      },
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showPause(context, ref);
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.background),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _PlayerCard(
                          player: 0,
                          name: config.nameOf(0),
                          boxes: game.scores[0],
                          active: !game.isGameOver && game.currentPlayer == 0,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _PlayerCard(
                          player: 1,
                          name: config.nameOf(1),
                          boxes: game.scores[1],
                          active: !game.isGameOver && game.currentPlayer == 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm + 4),
                  _TurnPill(
                    text: _turnText(session),
                    color: playerColor(game.currentPlayer),
                  ),
                  Expanded(
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: GameBoard(
                        session: session,
                        onLine: controller.playLine,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Opacity(
                          opacity: session.canUndo ? 1 : 0.4,
                          child: GameButton(
                            key: const Key('undo_button'),
                            label: 'Undo',
                            icon: Icons.undo_rounded,
                            onPressed: session.canUndo ? controller.undo : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm + 4),
                      Expanded(
                        child: GameButton(
                          key: const Key('pause_button'),
                          label: 'Pause',
                          icon: Icons.pause_rounded,
                          onPressed: () => _showPause(context, ref),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _turnText(GameSession s) {
    final config = s.config;
    final game = s.game;
    if (game.isGameOver) return 'Game over';
    if (s.aiThinking) return '${config.nameOf(game.currentPlayer)} is thinking…';
    if (config.mode == GameMode.vsAi && game.currentPlayer == 0) {
      return 'Your turn';
    }
    return "${config.nameOf(game.currentPlayer)}'s turn";
  }

  static Future<void> _showPause(BuildContext context, WidgetRef ref) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => _MenuDialog(
        title: 'Paused',
        actions: [
          GameButton(
            label: 'Resume',
            icon: Icons.play_arrow_rounded,
            style: GameButtonStyle.primary,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          GameButton(
            label: 'Restart',
            icon: Icons.refresh_rounded,
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ref.read(gameControllerProvider.notifier).restart();
            },
          ),
          GameButton(
            label: 'Quit to Home',
            icon: Icons.home_rounded,
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go(AppRoutes.home);
            },
          ),
        ],
      ),
    );
  }

  static Future<void> _showGameOver(BuildContext context, WidgetRef ref) {
    final session = ref.read(gameControllerProvider);
    final game = session.game;
    final config = session.config;

    final String title;
    final winner = game.winner;
    if (winner == null) {
      title = "It's a tie!";
    } else if (config.mode == GameMode.vsAi) {
      title = winner == 0 ? 'You win!' : '${config.nameOf(winner)} wins!';
    } else {
      title = '${config.nameOf(winner)} wins!';
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _MenuDialog(
        title: title,
        body: Column(
          children: [
            for (var i = 0; i < game.playerCount; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      config.nameOf(i),
                      style: TextStyle(color: playerColor(i)),
                    ),
                    Text(
                      '${game.scores[i]} boxes',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
          ],
        ),
        actions: [
          GameButton(
            label: 'Play Again',
            icon: Icons.refresh_rounded,
            style: GameButtonStyle.primary,
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ref.read(gameControllerProvider.notifier).restart();
            },
          ),
          GameButton(
            label: 'Home',
            icon: Icons.home_rounded,
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go(AppRoutes.home);
            },
          ),
        ],
      ),
    );
  }
}

class _PlayerCard extends StatelessWidget {
  const _PlayerCard({
    required this.player,
    required this.name,
    required this.boxes,
    required this.active,
  });

  final int player;
  final String name;
  final int boxes;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = playerColor(player);
    return GlassCard(
      highlight: active,
      radius: AppRadius.button,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 4,
        vertical: AppSpacing.sm + 2,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.2),
              border: Border.all(color: color, width: 2),
            ),
            child: Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$boxes Boxes',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TurnPill extends StatelessWidget {
  const _TurnPill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 30,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _MenuDialog extends StatelessWidget {
  const _MenuDialog({required this.title, required this.actions, this.body});

  final String title;
  final Widget? body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.navy,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: AppColors.glassBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            if (body != null) ...[
              const SizedBox(height: AppSpacing.md),
              body!,
            ],
            const SizedBox(height: AppSpacing.lg),
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm + 4),
              actions[i],
            ],
          ],
        ),
      ),
    );
  }
}