import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

enum StatusTone { success, warning, danger, neutral, info }

/// Small pill with a dot: "Active", "Pending", "Out of stock", ...
class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.label, required this.tone, super.key, this.solid = false});

  final String label;
  final StatusTone tone;

  /// Filled (white text) variant, like the reference "Active" chip.
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (tone) {
      StatusTone.success => (AppColors.success, AppColors.successBg),
      StatusTone.warning => (AppColors.warning, AppColors.warningBg),
      StatusTone.danger => (AppColors.danger, AppColors.dangerBg),
      StatusTone.neutral => (AppColors.neutral, AppColors.neutralBg),
      StatusTone.info => (AppColors.info, AppColors.infoBg),
    };
    final textColor = solid ? AppColors.onDark : fg;
    return Semantics(
      label: 'Status: $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: solid ? fg : bg, borderRadius: AppRadii.pillAll),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: textColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.caption.copyWith(color: textColor, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
