import 'package:flutter/material.dart';

/// Colour tokens: the ONLY place hex values appear (ADR-0008).
/// Palette: deep forest green, sage canvas, white cards, ink CTAs.
abstract final class AppColors {
  // Brand greens
  static const Color greenDeep = Color(0xFF1E4632);
  static const Color greenMid = Color(0xFF3F7A57);
  static const Color primary = Color(0xFF2F6B4A);
  static const Color primarySoft = Color(0xFFDCEBE1);
  static const Color primaryTint = Color(0xFFEEF5F0);

  // Surfaces
  static const Color canvas = Color(0xFFE7ECE9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF3F5F4);
  static const Color border = Color(0xFFE2E7E4);
  static const Color borderStrong = Color(0xFFCBD3CE);

  // Ink & text
  static const Color ink = Color(0xFF121614);
  static const Color textPrimary = Color(0xFF1B1F1D);
  static const Color textSecondary = Color(0xFF69736D);
  static const Color textTertiary = Color(0xFF9AA39E);
  static const Color onDark = Color(0xFFFFFFFF);
  static const Color onDarkMuted = Color(0xB3FFFFFF);

  // Semantic (foreground on background)
  static const Color success = Color(0xFF2F7A4F);
  static const Color successBg = Color(0xFFE1F0E6);
  static const Color warning = Color(0xFFB7791F);
  static const Color warningBg = Color(0xFFFBF1DC);
  static const Color danger = Color(0xFFE0483E);
  static const Color dangerBg = Color(0xFFFDE8E6);
  static const Color info = Color(0xFF3B6FB6);
  static const Color infoBg = Color(0xFFE5EEFA);
  static const Color neutral = Color(0xFF69736D);
  static const Color neutralBg = Color(0xFFEDF0EE);

  /// Header / sidebar gradient.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [greenDeep, greenMid],
  );
}
