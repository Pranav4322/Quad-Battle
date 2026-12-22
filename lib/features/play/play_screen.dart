import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/game_button.dart';
import '../../shared/widgets/glass_card.dart';
import '../game/ai/ai_player.dart';
import '../game/controller/game_config.dart';
import '../game/controller/game_controller.dart';
import 'widgets/mode_card.dart';

class PlayScreen extends ConsumerStatefulWidget {
  const PlayScreen({super.key});

  @override
  ConsumerState<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends ConsumerState<PlayScreen> {
  GameMode _mode = GameMode.local;
  int _sizeIndex = GameConfig.boardSizes.indexOf(6);
  AiDifficulty _difficulty = AiDifficulty.medium;

  int get _size => GameConfig.boardSizes[_sizeIndex];

  void _changeSize(int delta) {
    final n = GameConfig.boardSizes.length;
    setState(() => _sizeIndex = (_sizeIndex + delta + n) % n);
  }

  void _start() {
    ref.read(gameConfigProvider.notifier).state = GameConfig(
      mode: _mode,
      boardSize: _size,
      difficulty: _difficulty,
      playerNames: _mode == GameMode.vsAi
          ? const ['You', 'Computer']
          : const ['Player 1', 'Player 2'],
    );
    context.push(AppRoutes.game);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.background),
        child: SafeArea(
          child: Column(
            children: [
              _Header(
                title: 'Play',
                onBack: () =>
                    context.canPop() ? context.pop() : context.go('/'),
                onHome: () => context.go(AppRoutes.home),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: ModeCard(
                                  icon: Icons.people_alt_rounded,
                                  title: 'Local Multiplayer',
                                  subtitle: 'Play on same device',
                                  selected: _mode == GameMode.local,
                                  onTap: () =>
                                      setState(() => _mode = GameMode.local),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm + 4),
                              Expanded(
                                child: ModeCard(
                                  icon: Icons.smart_toy_rounded,
                                  iconColor: AppColors.lavender,
                                  title: 'Play with AI',
                                  subtitle: 'Challenge the bot',
                                  selected: _mode == GameMode.vsAi,
                                  onTap: () =>
                                      setState(() => _mode = GameMode.vsAi),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm + 4),
                          Row(
                            children: [
                              Expanded(
                                child: ModeCard(
                                  icon: Icons.public_rounded,
                                  title: 'Online Multiplayer',
                                  subtitle: 'Play with players worldwide',
                                  badge: 'Soon',
                                  onTap: () => context.push(AppRoutes.online),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm + 4),
                              Expanded(
                                child: ModeCard(
                                  icon: Icons.meeting_room_rounded,
                                  iconColor: AppColors.pink,
                                  title: 'Create Room',
                                  subtitle: 'Invite your friends',
                                  badge: 'Soon',
                                  onTap: () =>
                                      context.push(AppRoutes.createRoom),
                                ),
                              ),
                            ],
                          ),
                          if (_mode == GameMode.vsAi) ...[
                            const SizedBox(height: AppSpacing.lg),
                            const _SectionLabel('Difficulty'),
                            const SizedBox(height: AppSpacing.sm),
                            _DifficultyPicker(
                              value: _difficulty,
                              onChanged: (d) =>
                                  setState(() => _difficulty = d),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          const _SectionLabel('Select Board Size'),
                          const SizedBox(height: AppSpacing.sm),
                          _SizeSelector(
                            size: _size,
                            onPrevious: () => _changeSize(-1),
                            onNext: () => _changeSize(1),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          GameButton(
                            label: 'Start Game',
                            icon: Icons.play_arrow_rounded,
                            style: GameButtonStyle.primary,
                            onPressed: _start,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.onBack,
    required this.onHome,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: onBack,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            tooltip: 'Home',
            icon: const Icon(Icons.home_rounded),
            onPressed: onHome,
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _SizeSelector extends StatelessWidget {
  const _SizeSelector({
    required this.size,
    required this.onPrevious,
    required this.onNext,
  });

  final int size;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: AppRadius.button,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: [
          IconButton(
            key: const Key('size_previous'),
            tooltip: 'Smaller board',
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: onPrevious,
          ),
          Expanded(
            child: Text(
              '$size × $size',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            key: const Key('size_next'),
            tooltip: 'Larger board',
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _DifficultyPicker extends StatelessWidget {
  const _DifficultyPicker({required this.value, required this.onChanged});

  final AiDifficulty value;
  final ValueChanged<AiDifficulty> onChanged;

  static const _labels = {
    AiDifficulty.easy: 'Easy',
    AiDifficulty.medium: 'Medium',
    AiDifficulty.hard: 'Hard',
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final d in AiDifficulty.values) ...[
          Expanded(
            child: GlassCard(
              radius: AppRadius.chip,
              highlight: d == value,
              onTap: () => onChanged(d),
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  _labels[d]!,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
          if (d != AiDifficulty.values.last)
            const SizedBox(width: AppSpacing.sm),
        ],
      ],
    );
  }
}