import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/constants/delivery_zone.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/core/utils/mutation_listener.dart';
import 'package:vegham_delivery/features/auth/presentation/shared/auth_providers.dart';
import 'package:vegham_delivery/features/location/domain/geo_point.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/my_shop_provider.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/owner_actions.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/owner_shop_summary_card.dart';

/// "My shop" tab: the registered shop and owner details (read-only for the
/// owner; only an admin can change them) and sign out.
class OwnerProfilePage extends ConsumerWidget {
  const OwnerProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenForMutationErrors(ref, context, authControllerProvider);
    final shop = ref.watch(myShopProvider);

    return GreenHeaderScaffold(
      pageTitle: 'My shop',
      body: AsyncValueView(
        value: shop,
        onRetry: () => ref.invalidate(myShopProvider),
        data: (shop) => shop == null ? const SizedBox.shrink() : _ProfileBody(shop: shop),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.shop});

  final Shop shop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GeoPoint(shop.latitude, shop.longitude);
    final isSigningOut = ref.watch(authControllerProvider).isLoading;

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xxxl),
      children: [
        OwnerShopSummaryCard(shop: shop),
        Gaps.v24,
        const SectionHeader(title: 'Owner'),
        Gaps.v8,
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          child: Column(
            children: [
              InfoRow(icon: Icons.person_outline_rounded, label: 'Owner name', value: shop.ownerName),
              InfoRow(icon: Icons.phone_outlined, label: 'Mobile', value: Formatters.mobile(shop.mobile)),
              InfoRow(icon: Icons.mail_outline_rounded, label: 'Email', value: shop.email),
            ],
          ),
        ),
        Gaps.v24,
        const SectionHeader(title: 'Shop details'),
        Gaps.v8,
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          child: Column(
            children: [
              InfoRow(icon: shop.category.icon, label: 'Category', value: shop.category.label),
              InfoRow(
                icon: Icons.local_shipping_outlined,
                label: 'Delivery zone',
                value: DeliveryZone.label(shop.zone),
              ),
              InfoRow(icon: Icons.place_outlined, label: 'Address', value: shop.address),
              InfoRow(
                icon: Icons.my_location_rounded,
                label: 'GPS location',
                value: Formatters.coordinates(shop.latitude, shop.longitude),
                trailing: AppIconButton(
                  icon: Icons.map_outlined,
                  tooltip: 'View on map',
                  onPressed: () => openInMaps(context, location),
                ),
              ),
              InfoRow(icon: Icons.event_outlined, label: 'Member since', value: Formatters.date(shop.createdAt)),
            ],
          ),
        ),
        Gaps.v8,
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Text('To change these details, please contact Vegham support.', style: AppTypography.caption),
        ),
        Gaps.v24,
        ListRowTile(
          title: 'Sign out',
          icon: Icons.logout_rounded,
          destructive: true,
          trailing: isSigningOut
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : null,
          onTap: isSigningOut ? null : () => confirmSignOut(context, ref),
        ),
      ],
    );
  }
}
