import 'package:flutter/widgets.dart';

/// 4-pt spacing scale.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;

  /// Standard page padding.
  static const EdgeInsets page = EdgeInsets.all(xl);
}

/// Pre-built gaps for Column/Row children.
abstract final class Gaps {
  static const SizedBox v4 = SizedBox(height: AppSpacing.xs);
  static const SizedBox v8 = SizedBox(height: AppSpacing.sm);
  static const SizedBox v12 = SizedBox(height: AppSpacing.md);
  static const SizedBox v16 = SizedBox(height: AppSpacing.lg);
  static const SizedBox v20 = SizedBox(height: AppSpacing.xl);
  static const SizedBox v24 = SizedBox(height: AppSpacing.xxl);
  static const SizedBox v32 = SizedBox(height: AppSpacing.xxxl);
  static const SizedBox h4 = SizedBox(width: AppSpacing.xs);
  static const SizedBox h8 = SizedBox(width: AppSpacing.sm);
  static const SizedBox h12 = SizedBox(width: AppSpacing.md);
  static const SizedBox h16 = SizedBox(width: AppSpacing.lg);
  static const SizedBox h24 = SizedBox(width: AppSpacing.xxl);
}
