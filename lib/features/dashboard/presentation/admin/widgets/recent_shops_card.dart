import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/models/paged_result.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/domain/shop_filter.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/admin_shop_providers.dart';
import 'package:vegham_delivery/features/shops/presentation/shared/shop_status_badge.dart';

/// The five newest shops of any status, live.
class RecentShopsCard extends ConsumerWidget {
  const RecentShopsCard({super.key});

  static const ShopFilter filter = ShopFilter(pageSize: 5);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(shopsPageProvider(filter));
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(title: 'Recently added', subtitle: 'Newest shops, any status'),
          Gaps.v12,
          AsyncValueView<PagedResult<Shop>>(
            value: recent,
            compact: true,
            onRetry: () => ref.invalidate(shopsPageProvider(filter)),
            loading: Column(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  const Skeleton(height: 44),
                  Gaps.v8,
                ],
              ],
            ),
            data: (page) => page.items.isEmpty
                ? const EmptyState(compact: true, icon: Icons.storefront_outlined, title: 'No shops yet')
                : Column(
                    children: [
                      for (final shop in page.items) _RecentShopRow(shop: shop),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _RecentShopRow extends StatelessWidget {
  const _RecentShopRow({required this.shop});

  final Shop shop;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadii.smAll,
      onTap: () => context.go(AdminRoutes.shop(shop.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
        child: Row(
          children: [
            AppNetworkImage(
              url: shop.photoUrl,
              width: 36,
              height: 36,
              radius: AppRadii.smAll,
              placeholderIcon: shop.category.icon,
            ),
            Gaps.h12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(shop.shopName, style: AppTypography.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(Formatters.date(shop.createdAt), style: AppTypography.caption),
                ],
              ),
            ),
            Gaps.h8,
            ShopStatusBadge(shop: shop),
          ],
        ),
      ),
    );
  }
}
