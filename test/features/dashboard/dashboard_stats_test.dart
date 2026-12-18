import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/features/dashboard/domain/dashboard_stats.dart';

void main() {
  test('parses RPC json including zone map', () {
    final stats = DashboardStats.fromJson(const {
      'total_shops': 10,
      'active_shops': 4,
      'pending_shops': 3,
      'rejected_shops': 2,
      'total_products': 23,
      'shops_by_zone': {'1': 2, '5': 3},
    });
    expect(stats.totalShops, 10);
    expect(stats.activeShops, 4);
    expect(stats.shopsInZone(1), 2);
    expect(stats.shopsInZone(5), 3);
    expect(stats.shopsInZone(6), 0);
  });

  test('missing zone map means zero everywhere', () {
    final stats = DashboardStats.fromJson(const {
      'total_shops': 0,
      'active_shops': 0,
      'pending_shops': 0,
      'rejected_shops': 0,
      'total_products': 0,
      'shops_by_zone': null,
    });
    expect(stats.shopsByZone, isEmpty);
  });
}
