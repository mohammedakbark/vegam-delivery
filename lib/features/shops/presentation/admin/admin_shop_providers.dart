import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/constants/shop_category.dart';
import 'package:vegham_delivery/core/models/paged_result.dart';
import 'package:vegham_delivery/features/products/data/product_providers.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/shops/data/shop_providers.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/domain/shop_filter.dart';
import 'package:vegham_delivery/features/shops/domain/shop_status.dart';

/// Live reads for the admin panel. All are auto-disposed with the screen that
/// shows them, which also closes their realtime channels (ADR-0006).

/// One page of the filtered shop list. Keyed by the whole filter, so every
/// filter/page combination is its own live query.
final shopsPageProvider = StreamProvider.autoDispose.family<PagedResult<Shop>, ShopFilter>(
  (ref, filter) => ref.watch(shopRepositoryProvider).watchShops(filter),
);

/// The most recent registrations awaiting review (dashboard).
final pendingShopsProvider = StreamProvider.autoDispose<List<Shop>>(
  (ref) => ref.watch(shopRepositoryProvider).watchPendingShops(),
);

/// A single shop (detail and edit screens).
final adminShopProvider = StreamProvider.autoDispose.family<Shop, String>(
  (ref, shopId) => ref.watch(shopRepositoryProvider).watchShop(shopId),
);

/// A shop's products, read-only for admins.
final shopProductsProvider = StreamProvider.autoDispose.family<List<Product>, String>(
  (ref, shopId) => ref.watch(productRepositoryProvider).watchProducts(shopId),
);

/// Filter state of the shops list. Keyed by the status that came in through
/// the URL (`/shops?status=pending`), so a dashboard deep link always opens a
/// fresh, correctly filtered list.
final shopListFilterProvider = NotifierProvider.autoDispose.family<ShopListFilter, ShopFilter, ShopStatus?>(
  ShopListFilter.new,
);

class ShopListFilter extends Notifier<ShopFilter> {
  ShopListFilter(this.initialStatus);

  final ShopStatus? initialStatus;

  @override
  ShopFilter build() => ShopFilter(status: initialStatus);

  void setSearch(String value) {
    final trimmed = value.trim();
    if (trimmed != state.search) state = state.copyWith(search: trimmed);
  }

  void setCategory(ShopCategory? category) => state = state.copyWith(category: () => category);

  void setZone(int? zone) => state = state.copyWith(zone: () => zone);

  void setStatus(ShopStatus? status) => state = state.copyWith(status: () => status);

  void setPage(int page) => state = state.copyWith(page: page < 0 ? 0 : page);

  void clear() => state = const ShopFilter();
}
