import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/models/paged_result.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';

/// "Showing 21–40 of 57" with previous / next page buttons.
class PaginationFooter extends StatelessWidget {
  const PaginationFooter({required this.page, required this.onPageChanged, super.key});

  final PagedResult<Object?> page;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final range = page.totalCount == 0
        ? 'No results'
        : 'Showing ${page.firstItemNumber}–${page.lastItemNumber} of ${Formatters.count(page.totalCount)}';
    return Row(
      children: [
        Expanded(child: Text(range, style: AppTypography.label)),
        _PageButton(
          icon: Icons.chevron_left_rounded,
          tooltip: 'Previous page',
          onPressed: page.hasPrevious ? () => onPageChanged(page.page - 1) : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text('Page ${page.page + 1} of ${page.pageCount}', style: AppTypography.label),
        ),
        _PageButton(
          icon: Icons.chevron_right_rounded,
          tooltip: 'Next page',
          onPressed: page.hasNext ? () => onPageChanged(page.page + 1) : null,
        ),
      ],
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? 0.4 : 1,
    child: AppIconButton(icon: icon, tooltip: tooltip, onPressed: onPressed, size: 36),
  );
}
