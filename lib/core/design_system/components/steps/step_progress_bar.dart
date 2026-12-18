import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Thin segmented progress bar for multi-step flows.
class StepProgressBar extends StatelessWidget {
  const StepProgressBar({required this.stepCount, required this.currentStep, super.key});

  final int stepCount;

  /// Zero-based.
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step ${currentStep + 1} of $stepCount',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < stepCount; i++) ...[
            if (i > 0) Gaps.h8,
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 4,
                decoration: BoxDecoration(
                  color: i <= currentStep ? AppColors.primary : AppColors.border,
                  borderRadius: AppRadii.pillAll,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
