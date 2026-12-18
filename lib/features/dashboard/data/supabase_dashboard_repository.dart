import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vegham_delivery/core/network/realtime_watch.dart';
import 'package:vegham_delivery/features/dashboard/domain/dashboard_repository.dart';
import 'package:vegham_delivery/features/dashboard/domain/dashboard_stats.dart';

class SupabaseDashboardRepository implements DashboardRepository {
  SupabaseDashboardRepository(this._client);

  final SupabaseClient _client;

  /// One RPC computes every figure server-side; refetched on any shop or
  /// product change.
  @override
  Stream<DashboardStats> watchStats() => realtimeWatch(
    client: _client,
    tables: const ['shops', 'products'],
    fetch: () async {
      final json = await _client.rpc<Map<String, dynamic>>(
        'admin_dashboard_stats',
      );
      return DashboardStats.fromJson(json);
    },
  );
}
