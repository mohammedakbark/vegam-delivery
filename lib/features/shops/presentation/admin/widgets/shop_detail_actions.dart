import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_action_flows.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_admin_controllers.dart';

/// Header buttons of the shop detail page, chosen by the shop's state:
/// pending → Reject + Approve · rejected → Approve · approved → Deactivate /
/// Activate. Edit is always available.
class ShopDetailActions extends ConsumerWidget {
  const ShopDetailActions({required this.shop, super.key});

  final Shop shop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(shopActionsProvider(shop.id).select((s) => s.isLoading));
    // While an action runs, every button is disabled; the primary one spins.
    VoidCallback? guard(VoidCallback action) => busy ? null : action;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        AppButton(
          label: 'Edit',
          icon: Icons.edit_outlined,
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.small,
          onPressed: guard(() => context.go(AdminRoutes.editShop(shop.id))),
        ),
        if (shop.isPending)
          AppButton(
            label: 'Reject',
            icon: Icons.close_rounded,
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.small,
            onPressed: guard(() => ShopActionFlows.reject(context, ref, shop)),
          ),
        if (shop.isPending || shop.isRejected)
          AppButton(
            label: 'Approve',
            icon: Icons.check_rounded,
            size: AppButtonSize.small,
            isLoading: busy,
            onPressed: () => ShopActionFlows.approve(context, ref, shop),
          ),
        if (shop.isLive)
          AppButton(
            label: 'Deactivate',
            icon: Icons.toggle_off_outlined,
            variant: AppButtonVariant.danger,
            size: AppButtonSize.small,
            isLoading: busy,
            onPressed: () => ShopActionFlows.setActive(context, ref, shop, isActive: false),
          ),
        if (shop.isDeactivated)
          AppButton(
            label: 'Activate',
            icon: Icons.toggle_on_outlined,
            size: AppButtonSize.small,
            isLoading: busy,
            onPressed: () => ShopActionFlows.setActive(context, ref, shop, isActive: true),
          ),
      ],
    );
  }
}
