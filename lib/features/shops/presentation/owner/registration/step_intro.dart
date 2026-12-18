import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';

/// Icon + heading + one-line explanation at the top of each wizard step.
class StepIntro extends StatelessWidget {
  const StepIntro({required this.icon, required this.title, required this.message, super.key});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.primarySoft,
          child: Icon(icon, size: 22, color: AppColors.primary),
        ),
        Gaps.h12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.headline),
              Gaps.v4,
              Text(message, style: AppTypography.label),
            ],
          ),
        ),
      ],
    );
  }
}
