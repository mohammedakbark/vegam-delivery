import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vegham_delivery/core/errors/error_mapper.dart';
import 'package:vegham_delivery/core/network/realtime_watch.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/products/domain/product_draft.dart';
import 'package:vegham_delivery/features/products/domain/product_repository.dart';

class SupabaseProductRepository implements ProductRepository {
  SupabaseProductRepository(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _products => _client.from('products');

  @override
  Stream<List<Product>> watchProducts(String shopId) => realtimeWatch(
    client: _client,
    tables: const ['products'],
    fetch: () async {
      final rows = await _products.select().eq('shop_id', shopId).order('created_at', ascending: false);
      return rows.map(Product.fromJson).toList();
    },
  );

  @override
  Future<Product> createProduct(String shopId, ProductDraft draft) => guard(() async {
    final row = await _products.insert({...draft.toJson(), 'shop_id': shopId}).select().single();
    return Product.fromJson(row);
  });

  @override
  Future<Product> updateProduct(String productId, ProductDraft draft) => guard(() async {
    final row = await _products.update(draft.toJson()).eq('id', productId).select().single();
    return Product.fromJson(row);
  });

  @override
  Future<void> deleteProduct(String productId) => guard(() async {
    await _products.delete().eq('id', productId).select('id').single();
  });

  @override
  Future<void> setAvailability(String productId, {required bool isAvailable}) => guard(() async {
    await _products.update({'is_available': isAvailable}).eq('id', productId).select('id').single();
  });
}
