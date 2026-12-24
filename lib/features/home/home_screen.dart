import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/game_button.dart';
import '../../shared/widgets/glass_card.dart';
import 'widgets/daily_reward_card.dart';
import 'widgets/home_background.dart';
import 'widgets/profile_chip.dart';
import 'widgets/quad_logo.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const double _menuWidth = 340;

  void _showDailyRewardNotice(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Daily rewards are coming in a later update.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const HomeBackground(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildTop(context),
                          const SizedBox(height: AppSpacing.lg),
                          _buildBottom(context),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTop(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: ProfileChip(
                  name: 'Player', // TODO: real profile data in Phase 2
                  level: 1,
                  xpProgress: 0,
                  onTap: () => context.push(AppRoutes.profile),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _RoundIconButton(
              icon: Icons.emoji_events_rounded,
              tooltip: 'Leaderboard',
              color: AppColors.gold,
              onTap: () => context.push(AppRoutes.leaderboard),
            ),
            const SizedBox(width: AppSpacing.sm),
            _RoundIconButton(
              icon: Icons.settings_rounded,
              tooltip: 'Settings',
              onTap: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        const QuadLogo(),
        const SizedBox(height: AppSpacing.sm + 4),
        const Text(
          'Think • Connect • Win',
          style: TextStyle(
            fontSize: 15,
            letterSpacing: 1,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildBottom(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _menuWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GameButton(
            label: 'Play',
            icon: Icons.play_arrow_rounded,
            style: GameButtonStyle.primary,
            showChevron: true,
            onPressed: () => context.push(AppRoutes.play),
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          GameButton(
            label: 'Multiplayer',
            icon: Icons.groups_rounded,
            showChevron: true,
            onPressed: () => context.push(AppRoutes.multiplayer),
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          GameButton(
            label: 'Online',
            icon: Icons.public_rounded,
            onPressed: () => context.push(AppRoutes.online),
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          GameButton(
            label: 'Create Room',
            icon: Icons.add_rounded,
            onPressed: () => context.push(AppRoutes.createRoom),
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          GameButton(
            label: 'Themes',
            icon: Icons.palette_rounded,
            onPressed: () => context.push(AppRoutes.themes),
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          GameButton(
            label: 'Profile',
            icon: Icons.person_rounded,
            onPressed: () => context.push(AppRoutes.profile),
          ),
          const SizedBox(height: AppSpacing.md),
          DailyRewardCard(onTap: () => _showDailyRewardNotice(context)),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = AppColors.textPrimary,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GlassCard(
        radius: 30,
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}