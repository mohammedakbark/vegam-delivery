import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';

/// Back + Continue/Submit bar pinned under the wizard (stays above the keyboard).
class RegistrationNavBar extends StatelessWidget {
  const RegistrationNavBar({
    required this.primaryLabel,
    required this.onPrimary,
    super.key,
    this.primaryIcon,
    this.onBack,
    this.showBack = true,
    this.isLoading = false,
  });

  final String primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback? onPrimary;
  final VoidCallback? onBack;
  final bool showBack;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
          child: Row(
            children: [
              if (showBack) ...[
                Expanded(
                  child: AppButton(
                    label: 'Back',
                    variant: AppButtonVariant.secondary,
                    expand: true,
                    onPressed: isLoading ? null : onBack,
                  ),
                ),
                Gaps.h12,
              ],
              Expanded(
                flex: 2,
                child: AppButton(
                  label: primaryLabel,
                  icon: primaryIcon,
                  expand: true,
                  isLoading: isLoading,
                  onPressed: onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
