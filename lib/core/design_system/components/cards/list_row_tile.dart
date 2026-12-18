import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Pill row with icon circle, title, optional subtitle and trailing chevron
/// (the settings-list style of the reference design).
class ListRowTile extends StatelessWidget {
  const ListRowTile({
    required this.title,
    super.key,
    this.icon,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final String title;
  final IconData? icon;
  final String? subtitle;

  /// Defaults to a chevron when [onTap] is set.
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final fg = destructive ? AppColors.danger : AppColors.textPrimary;
    return Material(
      color: AppColors.surface,
      shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(
            children: [
              if (icon != null) ...[
                CircleAvatar(
                  radius: 18,
                  backgroundColor: destructive ? AppColors.dangerBg : AppColors.primaryTint,
                  child: Icon(icon, size: 18, color: destructive ? AppColors.danger : AppColors.primary),
                ),
                Gaps.h12,
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: AppTypography.bodyStrong.copyWith(color: fg)),
                    if (subtitle != null) Text(subtitle!, style: AppTypography.caption),
                  ],
                ),
              ),
              trailing ??
                  (onTap != null
                      ? const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary)
                      : const SizedBox.shrink()),
              Gaps.h4,
            ],
          ),
        ),
      ),
    );
  }
}
