import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/game_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.background),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShaderMask(
                      shaderCallback: (r) => AppColors.brand.createShader(r),
                      child: const Text(
                        'QUAD BATTLE',
                        style: TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Think • Connect • Win',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.xl),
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
                    const SizedBox(height: AppSpacing.sm + 4),
                    GameButton(
                      label: 'Settings',
                      icon: Icons.settings_rounded,
                      onPressed: () => context.push(AppRoutes.settings),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}