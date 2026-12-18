import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

enum AppButtonVariant {
  /// Black pill: the main call to action.
  primary,

  /// White pill with border.
  secondary,

  /// Soft green pill.
  tonal,

  /// Red pill for destructive actions.
  danger,

  /// Text-only.
  ghost,
}

enum AppButtonSize { small, medium, large }

/// The one button of the design system (pill-shaped, with loading state).
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;

  /// Shows a spinner and blocks taps (prevents double submits).
  final bool isLoading;

  /// Fill the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, borderColor) = switch (variant) {
      AppButtonVariant.primary => (AppColors.ink, AppColors.onDark, null),
      AppButtonVariant.secondary => (AppColors.surface, AppColors.textPrimary, AppColors.borderStrong),
      AppButtonVariant.tonal => (AppColors.primarySoft, AppColors.greenDeep, null),
      AppButtonVariant.danger => (AppColors.danger, AppColors.onDark, null),
      AppButtonVariant.ghost => (Colors.transparent, AppColors.primary, null),
    };
    final (height, hPadding, fontSize, iconSize) = switch (size) {
      AppButtonSize.small => (36.0, AppSpacing.md, 13.0, 16.0),
      AppButtonSize.medium => (46.0, AppSpacing.xl, 15.0, 18.0),
      AppButtonSize.large => (54.0, AppSpacing.xxl, 16.0, 20.0),
    };
    final enabled = onPressed != null && !isLoading;

    final content = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: isLoading
          ? SizedBox.square(
              key: const ValueKey('loading'),
              dimension: iconSize,
              child: CircularProgressIndicator(strokeWidth: 2, color: fg),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: iconSize, color: fg), Gaps.h8],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.button.copyWith(color: fg, fontSize: fontSize),
                  ),
                ),
              ],
            ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: (onPressed == null && !isLoading) ? 0.45 : 1,
        child: SizedBox(
          height: height,
          width: expand ? double.infinity : null,
          child: Material(
            color: bg,
            shape: StadiumBorder(
              side: borderColor == null ? BorderSide.none : BorderSide(color: borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled ? onPressed : null,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hPadding),
                child: Center(widthFactor: 1, child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
