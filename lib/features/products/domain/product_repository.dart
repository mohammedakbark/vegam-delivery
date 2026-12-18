import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/products/domain/product_draft.dart';

/// Product data access. Implementations throw `AppFailure` on error.
///
/// Owners can only write while their shop is approved and active; this is enforced by
/// RLS, so a deactivated owner gets a `PermissionFailure`.
abstract interface class ProductRepository {
  /// Live list of a shop's products, newest first.
  Stream<List<Product>> watchProducts(String shopId);

  Future<Product> createProduct(String shopId, ProductDraft draft);

  Future<Product> updateProduct(String productId, ProductDraft draft);

  Future<void> deleteProduct(String productId);

  Future<void> setAvailability(String productId, {required bool isAvailable});
}
