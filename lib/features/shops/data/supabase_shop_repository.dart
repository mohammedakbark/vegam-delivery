import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/core/errors/error_mapper.dart';
import 'package:vegham_delivery/core/models/paged_result.dart';
import 'package:vegham_delivery/core/network/realtime_watch.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/domain/shop_draft.dart';
import 'package:vegham_delivery/features/shops/domain/shop_filter.dart';
import 'package:vegham_delivery/features/shops/domain/shop_repository.dart';
import 'package:vegham_delivery/features/shops/domain/shop_status.dart';

class SupabaseShopRepository implements ShopRepository {
  SupabaseShopRepository(this._client);

  final SupabaseClient _client;

  static const _table = 'shops';
  static const _watched = ['shops'];

  SupabaseQueryBuilder get _shops => _client.from(_table);

  String get _uid {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw const AuthFailure(
        'Your session has expired. Please sign in again.',
      );
    }
    return id;
  }

  // ---- Shop owner -----------------------------------------------------------

  @override
  Stream<Shop?> watchMyShop() => realtimeWatch(
    client: _client,
    tables: _watched,
    fetch: () async {
      final row = await _shops.select().eq('owner_id', _uid).maybeSingle();
      return row == null ? null : Shop.fromJson(row);
    },
  );

  @override
  Future<Shop> registerShop(ShopDraft draft) => guard(() async {
    // status/is_active are forced server-side (guard trigger); owner_id must be ours (RLS).
    final row = await _shops.insert({...draft.toJson(), 'owner_id': _uid}).select().single();
    return Shop.fromJson(row);
  });

  // ---- Admin ----------------------------------------------------------------

  @override
  Stream<PagedResult<Shop>> watchShops(ShopFilter filter) => realtimeWatch(
    client: _client,
    tables: _watched,
    fetch: () async {
      var query = _shops.select();
      if (filter.category != null) {
        query = query.eq('category', filter.category!.value);
      }
      if (filter.zone != null) query = query.eq('zone', filter.zone!);
      if (filter.status != null) {
        query = query.eq('status', filter.status!.value);
      }
      final term = sanitizeSearchTerm(filter.search);
      if (term.isNotEmpty) {
        query = query.or(
          'shop_name.ilike.*$term*,owner_name.ilike.*$term*,mobile.ilike.*$term*',
        );
      }
      final from = filter.page * filter.pageSize;
      final res = await query
          .order('created_at', ascending: false)
          .range(from, from + filter.pageSize - 1)
          .count(CountOption.exact);
      return PagedResult(
        items: res.data.map(Shop.fromJson).toList(),
        totalCount: res.count,
        page: filter.page,
        pageSize: filter.pageSize,
      );
    },
  );

  @override
  Stream<Shop> watchShop(String shopId) => realtimeWatch(
    client: _client,
    tables: _watched,
    fetch: () async => Shop.fromJson(await _shops.select().eq('id', shopId).single()),
  );

  @override
  Stream<List<Shop>> watchPendingShops({int limit = 5}) => realtimeWatch(
    client: _client,
    tables: _watched,
    fetch: () async {
      final rows = await _shops
          .select()
          .eq('status', ShopStatus.pending.value)
          .order('created_at', ascending: false)
          .limit(limit);
      return rows.map(Shop.fromJson).toList();
    },
  );

  @override
  Future<Shop> createShop(ShopDraft draft) => guard(() async {
    final row = await _shops
        .insert({
          ...draft.toJson(),
          'status': ShopStatus.approved.value,
          'is_active': true,
        })
        .select()
        .single();
    return Shop.fromJson(row);
  });

  @override
  Future<Shop> updateShop(String shopId, ShopDraft draft) => guard(() async {
    final row = await _shops.update(draft.toJson()).eq('id', shopId).select().single();
    return Shop.fromJson(row);
  });

  @override
  Future<void> approveShop(String shopId) => _updateWorkflow(shopId, {
    'status': ShopStatus.approved.value,
    'is_active': true,
  });

  @override
  Future<void> rejectShop(String shopId, {String? reason}) {
    final trimmed = reason?.trim();
    return _updateWorkflow(shopId, {
      'status': ShopStatus.rejected.value,
      'is_active': false,
      'rejection_reason': (trimmed == null || trimmed.isEmpty) ? null : trimmed,
    });
  }

  @override
  Future<void> setShopActive(String shopId, {required bool isActive}) =>
      _updateWorkflow(shopId, {'is_active': isActive});

  /// `.select().single()` turns "0 rows updated" (missing or hidden by RLS)
  /// into an error instead of a silent no-op.
  Future<void> _updateWorkflow(String shopId, Map<String, dynamic> values) => guard(() async {
    await _shops.update(values).eq('id', shopId).select('id').single();
  });
}

/// Makes free text safe to embed in a PostgREST `or=(...)` filter: strips the
/// filter-syntax characters (`, ( ) * % \ "`) and caps the length.
String sanitizeSearchTerm(String input) {
  final cleaned = input.replaceAll(RegExp(r'[,()*%\\"]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  return cleaned.length > 50 ? cleaned.substring(0, 50) : cleaned;
}
