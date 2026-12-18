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
        builder: ({required compact}) => [
          for (var i = 0; i < 5; i++) Skeleton(height: compact ? 120 : 168, radius: AppRadii.lgAll),
        ],
      );
    }
    String shopsWith(ShopStatus status) => '${AdminRoutes.shops}?status=${status.value}';
    return _TileGrid(
      builder: ({required compact}) => [
        StatCard(
          compact: compact,
          label: 'Total registered shops',
          value: Formatters.count(s.totalShops),
          icon: Icons.storefront_rounded,
          caption: 'All registrations',
          isLive: true,
          onTap: () => context.go(AdminRoutes.shops),
        ),
        StatCard(
          compact: compact,
          label: 'Active shops',
          value: Formatters.count(s.activeShops),
          icon: Icons.verified_rounded,
          color: AppColors.success,
          background: AppColors.successBg,
          caption: 'Approved and live',
          isLive: true,
        ),
        StatCard(
          compact: compact,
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
          compact: compact,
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
          compact: compact,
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

/// Tiles laid out in rows: 5 per row on desktop, 3 on tablets, 2 (compact)
/// on phones. Tiles in a row share one height, and a short last row stretches
/// to the full width, so the grid never ends with an empty hole.
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.builder});

  /// Builds the tiles; compact is true on phone widths.
  final List<Widget> Function({required bool compact}) builder;

  static const double _phoneMax = 600;
  static const double _tabletMax = 1000;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final compact = width < _phoneMax;
        final columns = compact ? 2 : (width < _tabletMax ? 3 : 5);
        final tiles = builder(compact: compact);
        final gap = compact ? AppSpacing.md : AppSpacing.lg;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var start = 0; start < tiles.length; start += columns) ...[
              if (start > 0) SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = start; i < start + columns && i < tiles.length; i++) ...[
                      if (i > start) SizedBox(width: gap),
                      Expanded(child: tiles[i]),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
