import 'package:flutter/material.dart';

/// Quad Battle design tokens. Pulled from the UI mockups:
/// midnight navy base, soft cyan/purple accents, pastel pink highlights.
class AppColors {
  AppColors._();

  // Base
  static const Color midnight = Color(0xFF0A0F2C);
  static const Color navy = Color(0xFF111A4A);
  static const Color charcoal = Color(0xFF1B2040);

  // Accents
  static const Color cyan = Color(0xFF4DD8FF);
  static const Color blue = Color(0xFF2E7BFF);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color pink = Color(0xFFFF7AC8);
  static const Color lavender = Color(0xFFC9B8FF);

  // Status
  static const Color online = Color(0xFF3DDC97);
  static const Color gold = Color(0xFFFFC857);
  static const Color danger = Color(0xFFFF5C7A);

  // Text
  static const Color textPrimary = Color(0xFFF4F6FF);
  static const Color textSecondary = Color(0xFFA9B1D9);

  // Player colors (used for lines and captured boxes)
  static const Color player1 = cyan;
  static const Color player2 = pink;

    // Glass surfaces
  static Color glassFill = Colors.white.withValues(alpha: 0.07);
  static Color glassBorder = Colors.white.withValues(alpha: 0.16);

  // Gradients
  static const LinearGradient background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A1F5C), navy, midnight],
  );

  static const LinearGradient brand = LinearGradient(
    colors: [cyan, purple, pink],
  );

  static const LinearGradient primaryButton = LinearGradient(
    colors: [Color(0xFF3AA8FF), Color(0xFF2E7BFF)],
  );
}