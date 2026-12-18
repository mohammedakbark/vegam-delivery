import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/components/buttons/app_button.dart';
import 'package:vegham_delivery/core/design_system/components/inputs/field_label.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// GPS capture: idle → loading → captured (or error with a fix-it action).
class LocationCaptureField extends StatelessWidget {
  const LocationCaptureField({
    required this.onCapture,
    super.key,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.isLoading = false,
    this.errorText,
    this.errorActionLabel,
    this.onErrorAction,
    this.onOpenMap,
    this.isRequired = false,
  });

  final VoidCallback? onCapture;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final bool isLoading;
  final String? errorText;

  /// E.g. "Open settings" when permission is permanently denied.
  final String? errorActionLabel;
  final VoidCallback? onErrorAction;
  final VoidCallback? onOpenMap;
  final bool isRequired;

  bool get _captured => latitude != null && longitude != null;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel('GPS location', isRequired: isRequired),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: _captured ? AppColors.primaryTint : AppColors.surface,
            borderRadius: AppRadii.lgAll,
            border: Border.all(color: hasError ? AppColors.danger : AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: _captured ? AppColors.primary : AppColors.surfaceMuted,
                child: Icon(
                  _captured ? Icons.my_location_rounded : Icons.location_searching_rounded,
                  color: _captured ? AppColors.onDark : AppColors.textSecondary,
                  size: 22,
                ),
              ),
              Gaps.h12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _captured ? 'Location captured' : 'Location not captured',
                      style: AppTypography.bodyStrong,
                    ),
                    Text(
                      _captured
                          ? '${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}'
                                '${accuracyMeters != null ? '  ·  ±${accuracyMeters!.round()} m' : ''}'
                          : 'Stand inside your shop and capture its location.',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Gaps.v12,
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppButton(
              label: _captured ? 'Recapture' : 'Capture current location',
              icon: Icons.gps_fixed_rounded,
              variant: _captured ? AppButtonVariant.secondary : AppButtonVariant.primary,
              size: AppButtonSize.small,
              isLoading: isLoading,
              onPressed: onCapture,
            ),
            if (_captured && onOpenMap != null)
              AppButton(
                label: 'View on map',
                icon: Icons.map_outlined,
                variant: AppButtonVariant.ghost,
                size: AppButtonSize.small,
                onPressed: onOpenMap,
              ),
          ],
        ),
        if (hasError) ...[
          Gaps.v8,
          Row(
            children: [
              const Icon(Icons.error_outline_rounded, size: 16, color: AppColors.danger),
              Gaps.h4,
              Expanded(
                child: Text(errorText!, style: AppTypography.caption.copyWith(color: AppColors.danger)),
              ),
              if (errorActionLabel != null && onErrorAction != null)
                TextButton(onPressed: onErrorAction, child: Text(errorActionLabel!)),
            ],
          ),
        ],
      ],
    );
  }
}
