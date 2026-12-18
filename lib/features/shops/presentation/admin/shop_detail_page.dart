import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/core/utils/mutation_listener.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/admin_shop_providers.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_admin_controllers.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/shop_detail_actions.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/shop_details_card.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/shop_products_card.dart';

/// One shop, live: photo, details, workflow actions and its products.
class ShopDetailPage extends ConsumerWidget {
  const ShopDetailPage({required this.shopId, super.key});

  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenForMutationErrors(ref, context, shopActionsProvider(shopId));
    final shop = ref.watch(adminShopProvider(shopId));
    void back() => context.go(AdminRoutes.shops);

    // Missing (or a malformed id in the URL, which Postgres rejects as invalid).
    if (!shop.hasValue && (shop.error is NotFoundFailure || shop.error is ValidationFailure)) {
      return AdminPage(
        title: 'Shop not found',
        onBack: back,
        child: AppCard(
          child: EmptyState(
            icon: Icons.storefront_outlined,
            title: 'This shop does not exist',
            message: 'It may have been removed, or the link is wrong.',
            action: AppButton(
              label: 'Back to shops',
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.small,
              onPressed: back,
            ),
          ),
        ),
      );
    }

    final data = shop.value;
    return AdminPage(
      title: data?.shopName ?? 'Shop',
      subtitle: data == null ? null : 'Registered ${Formatters.date(data.createdAt)}',
      onBack: back,
      actions: [if (data != null) ShopDetailActions(shop: data)],
      child: AsyncValueView<Shop>(
        value: shop,
        onRetry: () => ref.invalidate(adminShopProvider(shopId)),
        loading: const _DetailSkeleton(),
        data: (shop) => _DetailBody(shop: shop),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.shop});

  final Shop shop;

  /// Content width from which details and products sit side by side.
  static const double _twoColumnMinWidth = 880;

  @override
  Widget build(BuildContext context) {
    final photo = ClipRRect(
      borderRadius: AppRadii.lgAll,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: AppNetworkImage(url: shop.photoUrl, placeholderIcon: shop.category.icon),
      ),
    );
    final products = ShopProductsCard(shopId: shop.id);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _twoColumnMinWidth) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    photo,
                    Gaps.v20,
                    ShopDetailsCard(shop: shop),
                  ],
                ),
              ),
              Gaps.h24,
              Expanded(flex: 4, child: products),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            photo,
            Gaps.v20,
            ShopDetailsCard(shop: shop),
            Gaps.v20,
            products,
          ],
        );
      },
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Skeleton(height: 240, radius: AppRadii.lgAll),
      Gaps.v20,
      Skeleton(height: 360, radius: AppRadii.lgAll),
    ],
  );
}
