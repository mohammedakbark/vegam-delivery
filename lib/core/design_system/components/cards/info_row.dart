import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Icon circle + label + value (detail screens).
class InfoRow extends StatelessWidget {
  const InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    super.key,
    this.trailing,
    this.valueMaxLines = 3,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;
  final int valueMaxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryTint,
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          Gaps.h12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.caption),
                Gaps.v4,
                // minLines: 1, or SelectableText reserves the height of maxLines.
                SelectableText(value, style: AppTypography.bodyStrong, minLines: 1, maxLines: valueMaxLines),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
