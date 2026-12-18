import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/mutation_listener.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_action_flows.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_admin_controllers.dart';

enum _ShopMenuAction { view, edit, approve, reject, activate, deactivate }

/// "⋯" menu with the actions that make sense for the shop's current state.
/// Shows a spinner while one of them is running.
class ShopActionsMenu extends ConsumerWidget {
  const ShopActionsMenu({required this.shop, super.key});

  final Shop shop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = shopActionsProvider(shop.id);
    listenForMutationErrors(ref, context, provider);
    final busy = ref.watch(provider.select((s) => s.isLoading));

    if (busy) {
      return const SizedBox.square(
        dimension: 40,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    return PopupMenuButton<_ShopMenuAction>(
      tooltip: 'Actions for ${shop.shopName}',
      icon: const Icon(Icons.more_horiz_rounded, color: AppColors.textSecondary),
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
      color: AppColors.surface,
      onSelected: (action) => _onSelected(context, ref, action),
      itemBuilder: (_) => [
        _item(_ShopMenuAction.view, 'View details', Icons.visibility_outlined),
        _item(_ShopMenuAction.edit, 'Edit', Icons.edit_outlined),
        if (shop.isPending || shop.isRejected) ...[
          const PopupMenuDivider(),
          _item(_ShopMenuAction.approve, 'Approve', Icons.check_circle_outline_rounded),
        ],
        if (shop.isPending) _item(_ShopMenuAction.reject, 'Reject', Icons.cancel_outlined, danger: true),
        if (shop.isDeactivated) ...[
          const PopupMenuDivider(),
          _item(_ShopMenuAction.activate, 'Activate', Icons.toggle_on_outlined),
        ],
        if (shop.isLive) ...[
          const PopupMenuDivider(),
          _item(_ShopMenuAction.deactivate, 'Deactivate', Icons.toggle_off_outlined, danger: true),
        ],
      ],
    );
  }

  PopupMenuItem<_ShopMenuAction> _item(_ShopMenuAction value, String label, IconData icon, {bool danger = false}) {
    final color = danger ? AppColors.danger : AppColors.textPrimary;
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          Gaps.h12,
          Text(label, style: AppTypography.body.copyWith(color: color)),
        ],
      ),
    );
  }

  Future<void> _onSelected(BuildContext context, WidgetRef ref, _ShopMenuAction action) => switch (action) {
    _ShopMenuAction.view => Future.sync(() => context.go(AdminRoutes.shop(shop.id))),
    _ShopMenuAction.edit => Future.sync(() => context.go(AdminRoutes.editShop(shop.id))),
    _ShopMenuAction.approve => ShopActionFlows.approve(context, ref, shop),
    _ShopMenuAction.reject => ShopActionFlows.reject(context, ref, shop),
    _ShopMenuAction.activate => ShopActionFlows.setActive(context, ref, shop, isActive: true),
    _ShopMenuAction.deactivate => ShopActionFlows.setActive(context, ref, shop, isActive: false),
  };
}
