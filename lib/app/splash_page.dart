import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';

/// Branded start-up / gate screen. Shows an error with retry + sign-out when
/// the initial load failed (e.g. offline at launch).
class SplashPage extends StatelessWidget {
  const SplashPage({super.key, this.errorMessage, this.onRetry, this.onSignOut});

  final String? errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: Center(
          child: Padding(
            padding: AppSpacing.page,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandLogo(size: 64),
                Gaps.v24,
                if (errorMessage == null)
                  const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.onDark),
                  )
                else ...[
                  Text(
                    errorMessage!,
                    textAlign: TextAlign.center,
                    style: AppTypography.body.copyWith(color: AppColors.onDark),
                  ),
                  Gaps.v20,
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      if (onRetry != null)
                        AppButton(
                          label: 'Try again',
                          icon: Icons.refresh_rounded,
                          variant: AppButtonVariant.secondary,
                          onPressed: onRetry,
                        ),
                      if (onSignOut != null)
                        AppButton(label: 'Sign out', variant: AppButtonVariant.secondary, onPressed: onSignOut),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
