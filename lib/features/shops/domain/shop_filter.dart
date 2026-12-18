import 'package:meta/meta.dart';
import 'package:vegham_delivery/core/constants/shop_category.dart';
import 'package:vegham_delivery/features/shops/domain/shop_status.dart';

/// Admin shop-list query: filters + search + page. Value object (used as a
/// Riverpod family key, so it implements ==/hashCode).
@immutable
class ShopFilter {
  const ShopFilter({
    this.category,
    this.zone,
    this.status,
    this.search = '',
    this.page = 0,
    this.pageSize = 20,
  });

  final ShopCategory? category;
  final int? zone;
  final ShopStatus? status;
  final String search;

  /// Zero-based.
  final int page;
  final int pageSize;

  bool get hasFilters => category != null || zone != null || status != null || search.trim().isNotEmpty;

  /// Changing any filter resets to the first page.
  ShopFilter copyWith({
    ShopCategory? Function()? category,
    int? Function()? zone,
    ShopStatus? Function()? status,
    String? search,
    int? page,
  }) {
    final filtersChanged = category != null || zone != null || status != null || search != null;
    return ShopFilter(
      category: category != null ? category() : this.category,
      zone: zone != null ? zone() : this.zone,
      status: status != null ? status() : this.status,
      search: search ?? this.search,
      page: page ?? (filtersChanged ? 0 : this.page),
      pageSize: pageSize,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ShopFilter &&
      other.category == category &&
      other.zone == zone &&
      other.status == status &&
      other.search == search &&
      other.page == page &&
      other.pageSize == pageSize;

  @override
  int get hashCode => Object.hash(category, zone, status, search, page, pageSize);
}
