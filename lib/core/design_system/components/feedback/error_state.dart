import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/components/buttons/app_button.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Error placeholder with an optional retry.
class ErrorState extends StatelessWidget {
  const ErrorState({required this.message, super.key, this.onRetry, this.compact = false});

  final String message;
  final VoidCallback? onRetry;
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
                radius: compact ? 24 : 32,
                backgroundColor: AppColors.dangerBg,
                child: Icon(Icons.wifi_tethering_error_rounded, color: AppColors.danger, size: compact ? 24 : 30),
              ),
              Gaps.v16,
              const Text("Couldn't load this", style: AppTypography.headline, textAlign: TextAlign.center),
              Gaps.v8,
              Text(message, style: AppTypography.label, textAlign: TextAlign.center),
              if (onRetry != null) ...[
                Gaps.v20,
                AppButton(
                  label: 'Try again',
                  icon: Icons.refresh_rounded,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
