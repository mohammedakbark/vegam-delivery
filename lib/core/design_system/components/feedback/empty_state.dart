import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Friendly placeholder for empty lists / screens.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    super.key,
    this.message,
    this.action,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xxxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: compact ? 26 : 36,
                backgroundColor: AppColors.primarySoft,
                child: Icon(icon, size: compact ? 26 : 34, color: AppColors.primary),
              ),
              Gaps.v16,
              Text(title, style: AppTypography.headline, textAlign: TextAlign.center),
              if (message != null) ...[
                Gaps.v8,
                Text(message!, style: AppTypography.label, textAlign: TextAlign.center),
              ],
              if (action != null) ...[Gaps.v20, action!],
            ],
          ),
        ),
      ),
    );
  }
}
