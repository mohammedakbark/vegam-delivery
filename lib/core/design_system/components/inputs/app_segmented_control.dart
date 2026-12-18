import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

class Segment<T> {
  const Segment(this.value, this.label, {this.count});

  final T value;
  final String label;

  /// Optional badge count (e.g. pending shops).
  final int? count;
}

/// Pill segmented control (the "Standard / Enhanced / Maximized" style).
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
    this.expand = false,
  });

  final List<Segment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final children = [
      for (final segment in segments)
        _SegmentButton(
          label: segment.label,
          count: segment.count,
          selected: segment.value == selected,
          onTap: () => onChanged(segment.value),
          expand: expand,
        ),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      // canvas (not surfaceMuted): stays visible on the mobile sheet and on white cards.
      decoration: const BoxDecoration(color: AppColors.canvas, borderRadius: AppRadii.pillAll),
      child: expand
          ? Row(children: children)
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(mainAxisSize: MainAxisSize.min, children: children),
            ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.expand,
    this.count,
  });

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: AppRadii.pillAll,
            boxShadow: selected ? AppShadows.soft : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: AppTypography.label.copyWith(
                  color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (count != null) ...[
                Gaps.h8,
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primarySoft : AppColors.border,
                    borderRadius: AppRadii.pillAll,
                  ),
                  child: Text('$count', style: AppTypography.caption.copyWith(color: AppColors.textPrimary)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return expand ? Expanded(child: button) : button;
  }
}
