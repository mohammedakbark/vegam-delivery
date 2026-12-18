import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/features/dashboard/data/dashboard_providers.dart';
import 'package:vegham_delivery/features/dashboard/domain/dashboard_stats.dart';

/// Live dashboard figures (refetched on any shop/product change, ADR-0006).
/// Kept alive by the admin shell, which shows the pending count as a badge.
final dashboardStatsProvider = StreamProvider<DashboardStats>(
  (ref) => ref.watch(dashboardRepositoryProvider).watchStats(),
);
