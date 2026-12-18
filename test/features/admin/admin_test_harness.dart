import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/theme/app_theme.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/core/models/paged_result.dart';
import 'package:vegham_delivery/features/dashboard/domain/dashboard_stats.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/dashboard_page.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/products/domain/product_draft.dart';
import 'package:vegham_delivery/features/products/domain/product_repository.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/domain/shop_draft.dart';
import 'package:vegham_delivery/features/shops/domain/shop_filter.dart';
import 'package:vegham_delivery/features/shops/domain/shop_repository.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_detail_page.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_form_page.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shops_list_page.dart';

import '../../helpers/fixtures.dart';

/// Desktop-sized surface, so the admin pages use their wide layouts.
const Size desktopSize = Size(1440, 1000);

/// Phone-sized surface (narrow layouts).
const Size phoneSize = Size(420, 900);

Shop shop({
  required String id,
  required String name,
  String status = 'approved',
  bool isActive = true,
  String? ownerId = 'user-1',
}) => Shop.fromJson({...shopRow(id: id, status: status, isActive: isActive, ownerId: ownerId), 'shop_name': name});

final List<Shop> sampleShops = [
  shop(id: 'shop-1', name: 'FreshMart Supermarket'),
  shop(id: 'shop-2', name: 'Green Leaf Organics', status: 'pending', isActive: false),
  shop(id: 'shop-3', name: 'Sea Catch Fish Market', status: 'rejected', isActive: false),
];

const DashboardStats sampleStats = DashboardStats(
  totalShops: 40,
  activeShops: 25,
  pendingShops: 6,
  rejectedShops: 3,
  totalProducts: 230,
  shopsByZone: {1: 11, 2: 9, 3: 8, 4: 5, 5: 4, 6: 3},
);

/// In-memory [ShopRepository] that records what the UI asked for.
class FakeShopRepository implements ShopRepository {
  FakeShopRepository([List<Shop>? shops]) : shops = shops ?? sampleShops;

  final List<Shop> shops;
  final List<ShopFilter> watchedFilters = [];
  final List<String> approved = [];
  final List<(String, String?)> rejected = [];
  final List<(String, bool)> activeChanges = [];
  final List<ShopDraft> created = [];
  final List<(String, ShopDraft)> updated = [];

  @override
  Stream<PagedResult<Shop>> watchShops(ShopFilter filter) {
    watchedFilters.add(filter);
    final term = filter.search.toLowerCase();
    final matches = shops
        .where((s) => filter.status == null || s.status == filter.status)
        .where((s) => filter.category == null || s.category == filter.category)
        .where((s) => filter.zone == null || s.zone == filter.zone)
        .where((s) => term.isEmpty || s.shopName.toLowerCase().contains(term))
        .toList();
    return Stream.value(
      PagedResult(
        items: matches.skip(filter.page * filter.pageSize).take(filter.pageSize).toList(),
        totalCount: matches.length,
        page: filter.page,
        pageSize: filter.pageSize,
      ),
    );
  }

  @override
  Stream<List<Shop>> watchPendingShops({int limit = 5}) =>
      Stream.value(shops.where((s) => s.isPending).take(limit).toList());

  @override
  Stream<Shop> watchShop(String shopId) {
    final match = shops.where((s) => s.id == shopId).firstOrNull;
    return match == null ? Stream.error(const NotFoundFailure()) : Stream.value(match);
  }

  @override
  Stream<Shop?> watchMyShop() => Stream.value(null);

  @override
  Future<void> approveShop(String shopId) async => approved.add(shopId);

  @override
  Future<void> rejectShop(String shopId, {String? reason}) async => rejected.add((shopId, reason));

  @override
  Future<void> setShopActive(String shopId, {required bool isActive}) async => activeChanges.add((shopId, isActive));

  @override
  Future<Shop> createShop(ShopDraft draft) async {
    created.add(draft);
    return shops.first;
  }

  @override
  Future<Shop> registerShop(ShopDraft draft) => throw UnimplementedError();

  @override
  Future<Shop> updateShop(String shopId, ShopDraft draft) async {
    updated.add((shopId, draft));
    return shops.firstWhere((s) => s.id == shopId).copyWith(shopName: draft.shopName);
  }
}

/// Pumps the admin pages under a minimal router at [location].
/// Unless [realShopPages] is set, the detail/new/edit routes render a marker
/// text so navigation can be asserted without their dependencies.
Future<GoRouter> pumpAdmin(
  WidgetTester tester, {
  required String location,
  required List<Override> overrides,
  Size size = desktopSize,
  bool realShopPages = false,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: AdminRoutes.dashboard,
        builder: (_, _) => const Scaffold(body: DashboardPage()),
      ),
      GoRoute(
        path: AdminRoutes.shops,
        builder: (_, _) => const Scaffold(body: ShopsListPage()),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, _) => Scaffold(body: realShopPages ? const ShopFormPage() : const Text('route:new-shop')),
          ),
          GoRoute(
            path: ':id',
            builder: (_, state) {
              final id = state.pathParameters['id']!;
              return Scaffold(body: realShopPages ? ShopDetailPage(shopId: id) : Text('route:shop $id'));
            },
            routes: [
              GoRoute(
                path: 'edit',
                builder: (_, state) => Scaffold(
                  body: realShopPages
                      ? ShopFormPage(shopId: state.pathParameters['id'])
                      : Text('route:edit ${state.pathParameters['id']}'),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      retry: (_, _) => null,
      child: MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
    ),
  );
  await settle(tester);
  return router;
}

/// The admin pages have endless animations (live pulse, skeleton shimmer), so
/// `pumpAndSettle` would never return: pump a few frames instead.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Read-only products for the detail page.
class FakeProductRepository implements ProductRepository {
  FakeProductRepository([List<Product>? products]) : products = products ?? [Product.fromJson(productRow())];

  final List<Product> products;

  @override
  Stream<List<Product>> watchProducts(String shopId) =>
      Stream.value(products.where((p) => p.shopId == shopId).toList());

  @override
  Future<Product> createProduct(String shopId, ProductDraft draft) => throw UnimplementedError();

  @override
  Future<Product> updateProduct(String productId, ProductDraft draft) => throw UnimplementedError();

  @override
  Future<void> deleteProduct(String productId) => throw UnimplementedError();

  @override
  Future<void> setAvailability(String productId, {required bool isAvailable}) => throw UnimplementedError();
}
