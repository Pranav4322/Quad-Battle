import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../features/settings/controller/settings_controller.dart';

class GlassCard extends ConsumerWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.radius = AppRadius.card,
    this.blur,
    this.highlight = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Blur strength. When null, the graphics quality setting decides
  /// (Low = no blur, which is much cheaper on budget phones).
  final double? blur;

  /// Cyan glowing border, used for the selected/primary item.
  final bool highlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sigma =
        blur ?? ref.watch(settingsProvider.select((s) => s.blurSigma));

    final borderColor =
        highlight ? AppColors.cyan.withValues(alpha: 0.8) : AppColors.glassBorder;

    final surface = Material(
      color: AppColors.glassFill,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: borderColor, width: highlight ? 1.4 : 1),
            boxShadow: highlight
                ? [
                    BoxShadow(
                      color: AppColors.cyan.withValues(alpha: 0.25),
                      blurRadius: 14,
                    ),
                  ]
                : null,
          ),
          child: child,
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: sigma > 0
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: surface,
            )
          : surface,
    );
  }
}