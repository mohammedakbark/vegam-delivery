import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';
import 'package:vegham_delivery/features/dashboard/domain/dashboard_stats.dart';
import 'package:vegham_delivery/features/shops/domain/shop_status.dart';

/// The five live headline figures, in a grid that reflows with the width.
/// A null [stats] renders same-sized loading placeholders.
class StatGrid extends StatelessWidget {
  const StatGrid({required this.stats, super.key});

  final DashboardStats? stats;

  @override
  Widget build(BuildContext context) {
    final s = stats;
    if (s == null) {
      return _TileGrid(
        children: [for (var i = 0; i < 5; i++) const Skeleton(height: 168, radius: AppRadii.lgAll)],
      );
    }
    String shopsWith(ShopStatus status) => '${AdminRoutes.shops}?status=${status.value}';
    return _TileGrid(
      children: [
        StatCard(
          label: 'Total registered shops',
          value: Formatters.count(s.totalShops),
          icon: Icons.storefront_rounded,
          caption: 'All registrations',
          isLive: true,
          onTap: () => context.go(AdminRoutes.shops),
        ),
        StatCard(
          label: 'Active shops',
          value: Formatters.count(s.activeShops),
          icon: Icons.verified_rounded,
          color: AppColors.success,
          background: AppColors.successBg,
          caption: 'Approved and live',
          isLive: true,
        ),
        StatCard(
          label: 'Pending approvals',
          value: Formatters.count(s.pendingShops),
          icon: Icons.hourglass_top_rounded,
          color: AppColors.warning,
          background: AppColors.warningBg,
          caption: 'Waiting for review',
          isLive: true,
          onTap: () => context.go(shopsWith(ShopStatus.pending)),
        ),
        StatCard(
          label: 'Rejected shops',
          value: Formatters.count(s.rejectedShops),
          icon: Icons.block_rounded,
          color: AppColors.danger,
          background: AppColors.dangerBg,
          caption: 'Not approved',
          isLive: true,
          onTap: () => context.go(shopsWith(ShopStatus.rejected)),
        ),
        StatCard(
          label: 'Total products',
          value: Formatters.count(s.totalProducts),
          icon: Icons.inventory_2_rounded,
          color: AppColors.info,
          background: AppColors.infoBg,
          caption: 'Across all shops',
          isLive: true,
        ),
      ],
    );
  }
}

/// Equal-width tiles: as many per row as fit (up to five).
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.children});

  final List<Widget> children;

  static const double _minTileWidth = 190;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = responsiveColumns(width, max: 5, minTileWidth: _minTileWidth);
        final tileWidth = (width - AppSpacing.lg * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: [for (final child in children) SizedBox(width: tileWidth, child: child)],
        );
      },
    );
  }
}
