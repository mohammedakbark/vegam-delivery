import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

enum AppIconButtonVariant { outline, filled, onDark }

/// Round icon button (the outlined circles in the reference design).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    super.key,
    this.variant = AppIconButtonVariant.outline,
    this.size = 40,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  /// Also the accessibility label.
  final String tooltip;
  final AppIconButtonVariant variant;
  final double size;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (variant) {
      AppIconButtonVariant.outline => (AppColors.surface, AppColors.textPrimary, AppColors.border),
      AppIconButtonVariant.filled => (AppColors.ink, AppColors.onDark, null),
      AppIconButtonVariant.onDark => (const Color(0x26FFFFFF), AppColors.onDark, null),
    };
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        shape: CircleBorder(side: border == null ? BorderSide.none : BorderSide(color: border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size,
            child: Icon(icon, size: size * 0.48, color: iconColor ?? fg),
          ),
        ),
      ),
    );
  }
}
