import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/features/products/data/product_providers.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/my_shop_provider.dart';

/// The signed-in owner's products, live and newest first.
/// Re-subscribes only when the shop id changes (not on every shop update).
final ownerProductsProvider = StreamProvider<List<Product>>((ref) {
  final shopId = ref.watch(myShopProvider.select((value) => value.value?.id));
  if (shopId == null) return Stream.value(const []);
  return ref.watch(productRepositoryProvider).watchProducts(shopId);
});
