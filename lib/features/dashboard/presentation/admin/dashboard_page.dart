import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/dashboard_providers.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/widgets/pending_approvals_card.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/widgets/recent_shops_card.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/widgets/stat_grid.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/widgets/zone_chart_card.dart';

/// Admin home: live headline figures, the approval queue and zone coverage.
/// Every section updates by itself when shops or products change (ADR-0006).
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  /// Content width from which the lower sections sit side by side.
  static const double _twoColumnMinWidth = 880;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsValue = ref.watch(dashboardStatsProvider);
    final stats = statsValue.value;

    return AdminPage(
      title: 'Dashboard',
      subtitle: 'Live overview of your delivery network',
      actions: const [StatusBadge(label: 'Live', tone: StatusTone.success)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (statsValue.hasError && stats == null)
            AppCard(
              child: ErrorState(
                compact: true,
                message: AsyncValueView.messageFor(statsValue.error!),
                onRetry: () => ref.invalidate(dashboardStatsProvider),
              ),
            )
          else
            StatGrid(stats: stats),
          Gaps.v24,
          LayoutBuilder(
            builder: (context, constraints) {
              final pending = PendingApprovalsCard(pendingCount: stats?.pendingShops);
              final zones = ZoneChartCard(stats: stats);
              const recent = RecentShopsCard();
              if (constraints.maxWidth >= _twoColumnMinWidth) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: pending),
                    Gaps.h24,
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [zones, Gaps.v24, recent],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [pending, Gaps.v24, zones, Gaps.v24, recent],
              );
            },
          ),
        ],
      ),
    );
  }
}
