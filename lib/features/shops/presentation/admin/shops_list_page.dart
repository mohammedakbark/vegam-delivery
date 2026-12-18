import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/models/paged_result.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/dashboard_providers.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/domain/shop_filter.dart';
import 'package:vegham_delivery/features/shops/domain/shop_status.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/admin_shop_providers.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/pagination_footer.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/shop_actions_menu.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/shops_filter_bar.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/shops_table.dart';
import 'package:vegham_delivery/features/shops/presentation/shared/shop_card.dart';

/// Admin shop management: search, filters, live paginated list.
/// `?status=pending|approved|rejected` preselects the status filter.
class ShopsListPage extends ConsumerStatefulWidget {
  const ShopsListPage({super.key});

  @override
  ConsumerState<ShopsListPage> createState() => _ShopsListPageState();
}

class _ShopsListPageState extends ConsumerState<ShopsListPage> {
  /// Last page shown, kept on screen while the next filter/page loads.
  PagedResult<Shop>? _lastResult;

  @override
  Widget build(BuildContext context) {
    final statusParam = GoRouterState.of(context).uri.queryParameters['status'];
    final initialStatus = ShopStatus.values.where((s) => s.value == statusParam).firstOrNull;
    final filterProvider = shopListFilterProvider(initialStatus);
    final filter = ref.watch(filterProvider);
    final controller = ref.read(filterProvider.notifier);
    final stats = ref.watch(dashboardStatsProvider).value;

    final value = ref.watch(shopsPageProvider(filter));
    if (value.hasValue) _lastResult = value.requireValue;
    final shown = value.hasValue || value.hasError || _lastResult == null ? value : AsyncData(_lastResult!);
    final isRefreshing = !value.hasValue && !value.hasError && _lastResult != null;
    final total = shown.value?.totalCount;

    return AdminPage(
      title: 'Shops',
      subtitle: total == null
          ? 'Manage registrations and shop status'
          : '${Formatters.count(total)} ${total == 1 ? 'shop' : 'shops'}${filter.hasFilters ? (total == 1 ? ' matches your filters' : ' match your filters') : ''}',
      actions: [
        AppButton(
          label: 'Add shop',
          icon: Icons.add_rounded,
          size: AppButtonSize.small,
          onPressed: () => context.go(AdminRoutes.newShop),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShopsFilterBar(
            // A new URL status (e.g. from the sidebar) starts a fresh bar.
            key: ValueKey(initialStatus),
            filter: filter,
            stats: stats,
            onSearchChanged: controller.setSearch,
            onCategoryChanged: controller.setCategory,
            onZoneChanged: controller.setZone,
            onStatusChanged: controller.setStatus,
          ),
          Gaps.v20,
          SizedBox(
            height: 3,
            child: isRefreshing ? const LinearProgressIndicator(minHeight: 3) : null,
          ),
          Gaps.v4,
          AsyncValueView<PagedResult<Shop>>(
            value: shown,
            onRetry: () => ref.invalidate(shopsPageProvider(filter)),
            loading: const _ListSkeleton(),
            data: (result) => _ShopsResults(
              result: result,
              filter: filter,
              onPageChanged: controller.setPage,
              onClearFilters: controller.clear,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopsResults extends StatelessWidget {
  const _ShopsResults({
    required this.result,
    required this.filter,
    required this.onPageChanged,
    required this.onClearFilters,
  });

  final PagedResult<Shop> result;
  final ShopFilter filter;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onClearFilters;

  /// Below this content width the table gets cramped; cards are used instead.
  static const double _tableMinWidth = 760;

  /// Below this width cards use their compact layout (name gets two lines).
  static const double _compactCardMaxWidth = 520;

  @override
  Widget build(BuildContext context) {
    if (result.items.isEmpty && result.totalCount > 0 && result.page > 0) {
      // The page emptied under us (e.g. its last shop was approved): step back.
      WidgetsBinding.instance.addPostFrameCallback((_) => onPageChanged(result.pageCount - 1));
    }
    if (result.totalCount == 0) {
      return AppCard(
        child: filter.hasFilters
            ? EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matching shops',
                message: 'Try a different search, or clear the filters to see every shop.',
                action: AppButton(
                  label: 'Clear filters',
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  onPressed: onClearFilters,
                ),
              )
            : EmptyState(
                icon: Icons.storefront_rounded,
                title: 'No shops yet',
                message: 'Registrations from the shop app appear here instantly. You can also add a shop yourself.',
                action: AppButton(
                  label: 'Add shop',
                  icon: Icons.add_rounded,
                  size: AppButtonSize.small,
                  onPressed: () => context.go(AdminRoutes.newShop),
                ),
              ),
      );
    }

    void open(Shop shop) => context.go(AdminRoutes.shop(shop.id));
    final footer = PaginationFooter(page: result, onPageChanged: onPageChanged);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _tableMinWidth) {
          return ShopsTable(shops: result.items, onOpen: open, footer: footer);
        }
        final compact = constraints.maxWidth < _compactCardMaxWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final shop in result.items) ...[
              ShopCard(
                shop: shop,
                compact: compact,
                onTap: () => open(shop),
                trailing: ShopActionsMenu(shop: shop),
              ),
              Gaps.v12,
            ],
            footer,
          ],
        );
      },
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < 6; i++) ...[
        const Skeleton(height: 64, radius: AppRadii.mdAll),
        Gaps.v12,
      ],
    ],
  );
}
