import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/components/inputs/field_label.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// One option of an [AppDropdownField].
class DropdownOption<T> {
  const DropdownOption(this.value, this.label, {this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Dropdown with a label above it, styled like `AppTextField`.
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    required this.label,
    required this.options,
    required this.onChanged,
    super.key,
    this.value,
    this.hint,
    this.validator,
    this.isRequired = false,
    this.enabled = true,
  });

  final String label;
  final List<DropdownOption<T>> options;
  final ValueChanged<T?> onChanged;
  final T? value;
  final String? hint;
  final FormFieldValidator<T>? validator;
  final bool isRequired;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(label, isRequired: isRequired),
        DropdownButtonFormField<T>(
          initialValue: value,
          validator: validator,
          isExpanded: true,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          borderRadius: AppRadii.mdAll,
          dropdownColor: AppColors.surface,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
          hint: hint == null ? null : Text(hint!, style: AppTypography.body.copyWith(color: AppColors.textTertiary)),
          style: AppTypography.body,
          onChanged: enabled ? onChanged : null,
          items: [
            for (final option in options)
              DropdownMenuItem<T>(
                value: option.value,
                child: Row(
                  children: [
                    if (option.icon != null) ...[Icon(option.icon, size: 18, color: AppColors.primary), Gaps.h12],
                    Flexible(child: Text(option.label, overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
