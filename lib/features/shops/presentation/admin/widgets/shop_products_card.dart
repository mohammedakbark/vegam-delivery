import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/products/presentation/shared/product_card.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/admin_shop_providers.dart';

/// Read-only, live list of a shop's products (admins can view, not edit).
class ShopProductsCard extends ConsumerWidget {
  const ShopProductsCard({required this.shopId, super.key});

  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(shopProductsProvider(shopId));
    final list = products.value;
    final inStock = list?.where((p) => p.isInStock).length ?? 0;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: list == null ? 'Products' : 'Products (${list.length})',
            subtitle: list == null || list.isEmpty ? null : '$inStock in stock · ${list.length - inStock} unavailable',
          ),
          Gaps.v16,
          AsyncValueView<List<Product>>(
            value: products,
            compact: true,
            onRetry: () => ref.invalidate(shopProductsProvider(shopId)),
            loading: Column(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  const Skeleton(height: 92, radius: AppRadii.lgAll),
                  Gaps.v12,
                ],
              ],
            ),
            data: (items) => items.isEmpty
                ? const EmptyState(
                    compact: true,
                    icon: Icons.inventory_2_outlined,
                    title: 'No products yet',
                    message: 'Products appear here as soon as the owner adds them in the shop app.',
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0) Gaps.v12,
                        ProductCard(product: items[i]),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
