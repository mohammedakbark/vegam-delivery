import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_admin_controllers.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/reject_reason_dialog.dart';

/// The admin workflow actions as complete UI flows (dialog → action → toast),
/// shared by the dashboard, the shops list and the shop detail page.
///
/// Errors are surfaced by the calling widget, which listens to
/// [shopActionsProvider] with `listenForMutationErrors`.
abstract final class ShopActionFlows {
  static Future<void> approve(BuildContext context, WidgetRef ref, Shop shop) async {
    final ok = await ref.read(shopActionsProvider(shop.id).notifier).approve();
    if (ok && context.mounted) AppToast.success(context, '${shop.shopName} is approved and live');
  }

  static Future<void> reject(BuildContext context, WidgetRef ref, Shop shop) async {
    final reason = await RejectReasonDialog.show(context, shopName: shop.shopName);
    if (reason == null || !context.mounted) return;
    final ok = await ref.read(shopActionsProvider(shop.id).notifier).reject(reason: reason);
    if (ok && context.mounted) AppToast.success(context, '${shop.shopName} was rejected');
  }

  /// Deactivating asks for confirmation first; activating does not.
  static Future<void> setActive(BuildContext context, WidgetRef ref, Shop shop, {required bool isActive}) async {
    if (!isActive) {
      final confirmed = await showConfirmDialog(
        context,
        title: 'Deactivate ${shop.shopName}?',
        message: 'The shop goes offline and its owner cannot manage products until you activate it again.',
        confirmLabel: 'Deactivate',
        destructive: true,
      );
      if (!confirmed || !context.mounted) return;
    }
    final ok = await ref.read(shopActionsProvider(shop.id).notifier).setActive(isActive: isActive);
    if (ok && context.mounted) {
      AppToast.success(context, isActive ? '${shop.shopName} is live again' : '${shop.shopName} was deactivated');
    }
  }
}
