import 'package:vegham_delivery/features/dashboard/domain/dashboard_stats.dart';

/// Admin dashboard data. Implementations throw `AppFailure` on error.
abstract interface class DashboardRepository {
  /// Live stats: re-emitted whenever shops or products change.
  Stream<DashboardStats> watchStats();
}
