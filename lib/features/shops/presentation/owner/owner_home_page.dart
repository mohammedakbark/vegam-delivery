import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/constants/delivery_zone.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/products/presentation/owner/owner_products_provider.dart';
import 'package:vegham_delivery/features/products/presentation/shared/product_card.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/my_shop_provider.dart';
import 'package:vegham_delivery/features/shops/presentation/shared/shop_status_badge.dart';

/// Owner dashboard: greeting, shop summary, live inventory counts, quick add
/// and the most recently added products.
class OwnerHomePage extends ConsumerWidget {
  const OwnerHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(myShopProvider);
    final ownerName = shop.value?.ownerName;

    return GreenHeaderScaffold(
      headerActions: [if (ownerName != null) AppAvatar(name: ownerName, onDark: true)],
      body: AsyncValueView(
        value: shop,
        onRetry: () => ref.invalidate(myShopProvider),
        data: (shop) => shop == null ? const SizedBox.shrink() : _HomeBody(shop: shop),
      ),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.shop});

  final Shop shop;

  static const int _recentCount = 3;

  String get _firstName {
    final parts = shop.ownerName.trim().split(RegExp(r'\s+'));
    return parts.first.isEmpty ? 'there' : parts.first;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(ownerProductsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xxl, AppSpacing.xl, AppSpacing.xxxl),
      children: [
        Text('Hello, $_firstName', style: AppTypography.display),
        Gaps.v4,
        const Text("Here's how your shop is doing.", style: AppTypography.label),
        Gaps.v20,
        _ShopOverviewCard(shop: shop, onTap: () => context.go(ShopRoutes.profile)),
        Gaps.v24,
        const SectionHeader(title: 'Inventory'),
        Gaps.v12,
        AsyncValueView(
          value: products,
          compact: true,
          onRetry: () => ref.invalidate(ownerProductsProvider),
          loading: const _StatsSkeleton(),
          data: (items) => _InventoryStats(products: items),
        ),
        Gaps.v20,
        AppButton(
          label: 'Add product',
          icon: Icons.add_rounded,
          size: AppButtonSize.large,
          expand: true,
          onPressed: () => context.push(ShopRoutes.newProduct),
        ),
        Gaps.v24,
        SectionHeader(
          title: 'Recently added',
          trailing: TextButton(onPressed: () => context.go(ShopRoutes.products), child: const Text('See all')),
        ),
        Gaps.v12,
        AsyncValueView(
          value: products,
          compact: true,
          onRetry: () => ref.invalidate(ownerProductsProvider),
          loading: const SkeletonList(itemCount: 2),
          data: (items) => _RecentProducts(products: items.take(_recentCount).toList()),
        ),
      ],
    );
  }
}

class _ShopOverviewCard extends StatelessWidget {
  const _ShopOverviewCard({required this.shop, required this.onTap});

  final Shop shop;
  final VoidCallback onTap;

  static const double _photoSize = 64;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      elevated: true,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          AppNetworkImage(
            url: shop.photoUrl,
            width: _photoSize,
            height: _photoSize,
            radius: AppRadii.mdAll,
            placeholderIcon: shop.category.icon,
          ),
          Gaps.h12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(shop.shopName, style: AppTypography.headline, maxLines: 1, overflow: TextOverflow.ellipsis),
                Gaps.v4,
                Text(
                  '${shop.category.label} · ${DeliveryZone.label(shop.zone)}',
                  style: AppTypography.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Gaps.v8,
                ShopStatusBadge(shop: shop),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
        ],
      ),
    );
  }
}

class _InventoryStats extends StatelessWidget {
  const _InventoryStats({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final inStock = products.where((p) => p.isInStock).length;
    final outOfStock = products.length - inStock;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StatCard(
          label: 'Total products',
          value: Formatters.count(products.length),
          icon: Icons.inventory_2_outlined,
          isLive: true,
        ),
        Gaps.v12,
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'In stock',
                value: Formatters.count(inStock),
                icon: Icons.check_circle_outline_rounded,
                color: AppColors.success,
                background: AppColors.successBg,
              ),
            ),
            Gaps.h12,
            Expanded(
              child: StatCard(
                label: 'Out of stock',
                value: Formatters.count(outOfStock),
                icon: Icons.remove_shopping_cart_outlined,
                color: AppColors.danger,
                background: AppColors.dangerBg,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatsSkeleton extends StatelessWidget {
  const _StatsSkeleton();

  static const double _height = 132;

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Skeleton(height: _height, radius: AppRadii.lgAll),
        Gaps.v12,
        Row(
          children: [
            Expanded(
              child: Skeleton(height: _height, radius: AppRadii.lgAll),
            ),
            Gaps.h12,
            Expanded(
              child: Skeleton(height: _height, radius: AppRadii.lgAll),
            ),
          ],
        ),
      ],
    );
  }
}

class _RecentProducts extends StatelessWidget {
  const _RecentProducts({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const EmptyState(
        compact: true,
        icon: Icons.inventory_2_outlined,
        title: 'No products yet',
        message: 'Add your first product so customers can find it.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final product in products) ...[
          ProductCard(
            key: ValueKey(product.id),
            product: product,
            onTap: () => context.push(ShopRoutes.editProduct(product.id)),
          ),
          if (product != products.last) Gaps.v12,
        ],
      ],
    );
  }
}
