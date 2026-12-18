import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/constants/delivery_zone.dart';
import 'package:vegham_delivery/core/constants/shop_category.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/dashboard/domain/dashboard_stats.dart';
import 'package:vegham_delivery/features/shops/domain/shop_filter.dart';
import 'package:vegham_delivery/features/shops/domain/shop_status.dart';

/// Search + category + zone + status filters for the shops list.
/// Stateless about the filter itself: it renders [filter] and reports changes.
class ShopsFilterBar extends StatefulWidget {
  const ShopsFilterBar({
    required this.filter,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onZoneChanged,
    required this.onStatusChanged,
    super.key,
    this.stats,
  });

  final ShopFilter filter;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<ShopCategory?> onCategoryChanged;
  final ValueChanged<int?> onZoneChanged;
  final ValueChanged<ShopStatus?> onStatusChanged;

  /// Live counts for the status segments (optional).
  final DashboardStats? stats;

  static const Duration searchDebounce = Duration(milliseconds: 350);

  /// The status counts are totals across all shops: only shown while no
  /// other filter narrows the list, so they never contradict it.
  DashboardStats? get statusCounts =>
      filter.category == null && filter.zone == null && filter.search.trim().isEmpty ? stats : null;

  @override
  State<ShopsFilterBar> createState() => _ShopsFilterBarState();
}

class _ShopsFilterBarState extends State<ShopsFilterBar> {
  late final TextEditingController _search = TextEditingController(text: widget.filter.search);
  Timer? _debounce;

  @override
  void didUpdateWidget(ShopsFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Filters cleared from outside ("Clear filters"): reset the text too.
    if (widget.filter.search.isEmpty && oldWidget.filter.search.isNotEmpty && _search.text.trim().isNotEmpty) {
      _debounce?.cancel();
      _search.clear();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {}); // toggles the clear button
    _debounce?.cancel();
    _debounce = Timer(ShopsFilterBar.searchDebounce, () => widget.onSearchChanged(value));
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    setState(() {});
    widget.onSearchChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final filter = widget.filter;
    final search = AppTextField(
      label: 'Search',
      controller: _search,
      hint: 'Shop, owner or mobile number',
      prefixIcon: Icons.search_rounded,
      textInputAction: TextInputAction.search,
      onChanged: _onSearchChanged,
      suffix: _search.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'Clear search',
              icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
              onPressed: _clearSearch,
            ),
    );
    // A FormField only reads its initial value once; the key resets it when
    // the filter changes from outside.
    final category = AppDropdownField<ShopCategory?>(
      key: ValueKey('category-${filter.category?.value}'),
      label: 'Category',
      hint: 'All categories',
      value: filter.category,
      onChanged: widget.onCategoryChanged,
      options: [
        const DropdownOption(null, 'All categories'),
        for (final c in ShopCategory.values) DropdownOption(c, c.label, icon: c.icon),
      ],
    );
    final zone = AppDropdownField<int?>(
      key: ValueKey('zone-${filter.zone}'),
      label: 'Delivery zone',
      hint: 'All zones',
      value: filter.zone,
      onChanged: widget.onZoneChanged,
      options: [
        const DropdownOption(null, 'All zones'),
        for (final z in DeliveryZone.all) DropdownOption(z, DeliveryZone.label(z)),
      ],
    );

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: search),
                    Gaps.h16,
                    Expanded(flex: 2, child: category),
                    Gaps.h16,
                    Expanded(flex: 2, child: zone),
                  ],
                )
              else ...[
                // Phones: the four status segments don't fit (and a mouse can't
                // drag-scroll them), so status becomes a dropdown next to zone.
                search,
                Gaps.v16,
                category,
                Gaps.v16,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: zone),
                    Gaps.h12,
                    Expanded(child: _statusDropdown(filter.status)),
                  ],
                ),
              ],
              if (wide) ...[
                Gaps.v20,
                AppSegmentedControl<ShopStatus?>(
                  selected: filter.status,
                  onChanged: widget.onStatusChanged,
                  segments: _statusSegments(widget.statusCounts),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _statusDropdown(ShopStatus? status) => AppDropdownField<ShopStatus?>(
    key: ValueKey('status-${status?.value}'),
    label: 'Status',
    hint: 'All statuses',
    value: status,
    onChanged: widget.onStatusChanged,
    options: [
      for (final segment in _statusSegments(widget.statusCounts))
        DropdownOption(
          segment.value,
          segment.count == null ? segment.label : '${segment.label} (${segment.count})',
        ),
    ],
  );

  static List<Segment<ShopStatus?>> _statusSegments(DashboardStats? s) => [
    Segment(null, 'All', count: s?.totalShops),
    Segment(ShopStatus.pending, 'Pending', count: s?.pendingShops),
    Segment(ShopStatus.approved, 'Approved', count: s == null ? null : s.totalShops - s.pendingShops - s.rejectedShops),
    Segment(ShopStatus.rejected, 'Rejected', count: s?.rejectedShops),
  ];
}
