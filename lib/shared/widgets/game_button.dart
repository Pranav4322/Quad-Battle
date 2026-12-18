import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

enum GameButtonStyle { primary, secondary }

/// Pill button from the mockups. Primary = glowing blue gradient,
/// secondary = soft glass.
class GameButton extends StatefulWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = GameButtonStyle.secondary,
    this.showChevron = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final GameButtonStyle style;
  final bool showChevron;
  final bool expand;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isPrimary = widget.style == GameButtonStyle.primary;
    final radius = BorderRadius.circular(AppRadius.button);

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 100),
      child: Container(
        width: widget.expand ? double.infinity : null,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: isPrimary ? AppColors.primaryButton : null,
          color: isPrimary ? null : AppColors.glassFill,
          border: Border.all(
            color: isPrimary
                ? AppColors.cyan.withValues(alpha: 0.8)
                : AppColors.glassBorder,
            width: isPrimary ? 1.4 : 1,
          ),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: AppColors.cyan.withValues(alpha: 0.3),
                    blurRadius: 16,
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onPressed,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 14,
              ),
              child: Row(
                mainAxisSize:
                    widget.expand ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 24, color: AppColors.textPrimary),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    flex: widget.expand ? 1 : 0,
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: isPrimary ? 18 : 16,
                        fontWeight:
                            isPrimary ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (widget.showChevron)
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}