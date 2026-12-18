import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';

/// A titled white card grouping related form fields.
class FormSectionCard extends StatelessWidget {
  const FormSectionCard({required this.title, required this.child, super.key, this.subtitle, this.icon});

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primaryTint,
                  child: Icon(icon, size: 18, color: AppColors.primary),
                ),
                Gaps.h12,
              ],
              Expanded(
                child: SectionHeader(title: title, subtitle: subtitle),
              ),
            ],
          ),
          Gaps.v20,
          child,
        ],
      ),
    );
  }
}
