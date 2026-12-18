import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/mutation_listener.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/domain/shop_status.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/admin_shop_providers.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_action_flows.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_admin_controllers.dart';
import 'package:vegham_delivery/features/shops/presentation/shared/shop_card.dart';

/// Newest registrations waiting for review, with one-click approve / reject.
/// Live: a new registration appears here without a refresh.
class PendingApprovalsCard extends ConsumerWidget {
  const PendingApprovalsCard({super.key, this.pendingCount});

  /// Total pending (the list itself shows at most five).
  final int? pendingCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingShopsProvider);
    final count = pendingCount;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Pending approvals',
            subtitle: count == null || count == 0
                ? 'New registrations appear here instantly'
                : '$count ${count == 1 ? 'shop is' : 'shops are'} waiting for review',
            trailing: AppButton(
              label: 'View all',
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.small,
              onPressed: () => context.go('${AdminRoutes.shops}?status=${ShopStatus.pending.value}'),
            ),
          ),
          Gaps.v16,
          AsyncValueView<List<Shop>>(
            value: pending,
            compact: true,
            onRetry: () => ref.invalidate(pendingShopsProvider),
            loading: Column(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  const Skeleton(height: 80, radius: AppRadii.lgAll),
                  Gaps.v12,
                ],
              ],
            ),
            data: (shops) => shops.isEmpty
                ? const EmptyState(
                    compact: true,
                    icon: Icons.task_alt_rounded,
                    title: 'All caught up',
                    message: 'There are no registrations waiting for review.',
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < shops.length; i++) ...[
                        if (i > 0) Gaps.v12,
                        _PendingShopTile(shop: shops[i]),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _PendingShopTile extends ConsumerWidget {
  const _PendingShopTile({required this.shop});

  final Shop shop;

  /// Below this tile width the text buttons become icon buttons.
  static const double _textButtonsMinWidth = 520;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = shopActionsProvider(shop.id);
    listenForMutationErrors(ref, context, provider);
    final busy = ref.watch(provider.select((s) => s.isLoading));

    Future<void> approve() => ShopActionFlows.approve(context, ref, shop);
    Future<void> reject() => ShopActionFlows.reject(context, ref, shop);

    return LayoutBuilder(
      builder: (context, constraints) {
        final roomy = constraints.maxWidth >= _textButtonsMinWidth;
        final Widget actions;
        if (busy) {
          actions = const SizedBox.square(
            dimension: 36,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.sm),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        } else if (roomy) {
          actions = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                label: 'Reject',
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.small,
                onPressed: reject,
              ),
              Gaps.h8,
              AppButton(
                label: 'Approve',
                icon: Icons.check_rounded,
                variant: AppButtonVariant.tonal,
                size: AppButtonSize.small,
                onPressed: approve,
              ),
            ],
          );
        } else {
          actions = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconButton(icon: Icons.close_rounded, tooltip: 'Reject', size: 36, onPressed: reject),
              Gaps.h8,
              AppIconButton(
                icon: Icons.check_rounded,
                tooltip: 'Approve',
                size: 36,
                variant: AppIconButtonVariant.filled,
                onPressed: approve,
              ),
            ],
          );
        }
        return ShopCard(
          shop: shop,
          // Everything in this list is pending: the badge would only take room from the name.
          showStatus: false,
          compact: !roomy,
          onTap: () => context.go(AdminRoutes.shop(shop.id)),
          trailing: actions,
        );
      },
    );
  }
}
