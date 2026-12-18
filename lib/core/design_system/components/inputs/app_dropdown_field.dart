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
          // The closed field shows the bare option (no empty icon slot)...
          selectedItemBuilder: (context) => [
            for (final option in options)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _OptionRow(option: option),
              ),
          ],
          // ...while the open menu keeps one icon column, so every label lines up.
          items: [
            for (final option in options)
              DropdownMenuItem<T>(
                value: option.value,
                child: _OptionRow(option: option, reserveIconSlot: options.any((o) => o.icon != null)),
              ),
          ],
        ),
      ],
    );
  }
}

class _OptionRow<T> extends StatelessWidget {
  const _OptionRow({required this.option, this.reserveIconSlot = false});

  final DropdownOption<T> option;

  /// Keep the icon's space for options without one (aligned menus).
  final bool reserveIconSlot;

  static const double _iconSize = 18;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (option.icon != null)
          Icon(option.icon, size: _iconSize, color: AppColors.primary)
        else if (reserveIconSlot)
          const SizedBox(width: _iconSize),
        if (option.icon != null || reserveIconSlot) Gaps.h12,
        Flexible(child: Text(option.label, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
