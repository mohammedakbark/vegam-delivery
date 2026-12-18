import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Soft-green bar chart (reference "Activity" style). The highest bar is
/// highlighted. Bars animate when values change (realtime).
class ZoneBarChart extends StatelessWidget {
  const ZoneBarChart({required this.values, super.key, this.height = 160, this.labelBuilder});

  /// Ordered label → value pairs.
  final List<MapEntry<String, int>> values;
  final double height;

  /// Tooltip text for a bar.
  final String Function(String label, int value)? labelBuilder;

  @override
  Widget build(BuildContext context) {
    final max = values.fold<int>(0, (m, e) => e.value > m ? e.value : m);
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final entry in values)
            Expanded(
              child: Tooltip(
                message: labelBuilder?.call(entry.key, entry.value) ?? '${entry.key}: ${entry.value}',
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('${entry.value}', style: AppTypography.caption.copyWith(color: AppColors.textPrimary)),
                      Gaps.v4,
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        height: max == 0 ? 6 : 6 + (height - 52) * (entry.value / max),
                        decoration: BoxDecoration(
                          color: entry.value == max && max > 0 ? AppColors.primary : AppColors.primarySoft,
                          borderRadius: AppRadii.smAll,
                        ),
                      ),
                      Gaps.v8,
                      Text(entry.key, style: AppTypography.caption),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
