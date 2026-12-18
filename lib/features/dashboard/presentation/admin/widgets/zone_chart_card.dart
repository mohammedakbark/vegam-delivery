import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/constants/delivery_zone.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/dashboard/domain/dashboard_stats.dart';

/// Registered shops per delivery zone (all statuses), live.
class ZoneChartCard extends StatelessWidget {
  const ZoneChartCard({required this.stats, super.key});

  /// Null while loading.
  final DashboardStats? stats;

  @override
  Widget build(BuildContext context) {
    final s = stats;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(title: 'Shops by zone', subtitle: 'Registered shops in each delivery zone'),
          Gaps.v20,
          if (s == null)
            const Skeleton(height: 180, radius: AppRadii.mdAll)
          else
            ZoneBarChart(
              height: 180,
              values: [for (final zone in DeliveryZone.all) MapEntry('Z$zone', s.shopsInZone(zone))],
              labelBuilder: (label, value) => 'Zone ${label.substring(1)}: $value ${value == 1 ? 'shop' : 'shops'}',
            ),
        ],
      ),
    );
  }
}
