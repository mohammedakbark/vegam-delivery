import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({required this.title, super.key, this.subtitle, this.trailing, this.large = false});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: large ? AppTypography.display : AppTypography.headline),
              if (subtitle != null) ...[Gaps.v4, Text(subtitle!, style: AppTypography.label)],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
