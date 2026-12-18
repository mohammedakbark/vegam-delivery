import 'package:flutter/widgets.dart';

/// Width breakpoints used across both apps.
abstract final class Breakpoints {
  /// Phones.
  static const double compact = 600;

  /// Below this the admin sidebar collapses into a drawer.
  static const double medium = 900;

  /// Wide desktop layouts (multi-column dashboards).
  static const double expanded = 1200;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isCompact => screenWidth < Breakpoints.compact;
  bool get isMediumOrWider => screenWidth >= Breakpoints.medium;
  bool get isExpanded => screenWidth >= Breakpoints.expanded;
}

/// Picks a column count for grids based on the available width.
int responsiveColumns(double width, {int max = 4, double minTileWidth = 220}) =>
    (width / minTileWidth).floor().clamp(1, max);
