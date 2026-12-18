import 'package:meta/meta.dart';

/// Admin dashboard figures, from the `admin_dashboard_stats()` RPC.
@immutable
class DashboardStats {
  const DashboardStats({
    required this.totalShops,
    required this.activeShops,
    required this.pendingShops,
    required this.rejectedShops,
    required this.totalProducts,
    required this.shopsByZone,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    final zones = (json['shops_by_zone'] as Map<String, dynamic>?) ?? const {};
    return DashboardStats(
      totalShops: (json['total_shops'] as num).toInt(),
      activeShops: (json['active_shops'] as num).toInt(),
      pendingShops: (json['pending_shops'] as num).toInt(),
      rejectedShops: (json['rejected_shops'] as num).toInt(),
      totalProducts: (json['total_products'] as num).toInt(),
      shopsByZone: {
        for (final e in zones.entries) int.parse(e.key): (e.value as num).toInt(),
      },
    );
  }

  final int totalShops;

  /// Approved AND switched on.
  final int activeShops;
  final int pendingShops;
  final int rejectedShops;
  final int totalProducts;

  /// zone (1–6) → shop count. Zones without shops are absent.
  final Map<int, int> shopsByZone;

  int shopsInZone(int zone) => shopsByZone[zone] ?? 0;

  @override
  bool operator ==(Object other) =>
      other is DashboardStats &&
      other.totalShops == totalShops &&
      other.activeShops == activeShops &&
      other.pendingShops == pendingShops &&
      other.rejectedShops == rejectedShops &&
      other.totalProducts == totalProducts &&
      _mapEquals(other.shopsByZone, shopsByZone);

  @override
  int get hashCode => Object.hash(
    totalShops,
    activeShops,
    pendingShops,
    rejectedShops,
    totalProducts,
    Object.hashAllUnordered(
      shopsByZone.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}

bool _mapEquals(Map<int, int> a, Map<int, int> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
