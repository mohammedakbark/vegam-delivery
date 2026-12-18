import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/features/media/data/media_providers.dart';
import 'package:vegham_delivery/features/media/domain/image_repository.dart';
import 'package:vegham_delivery/features/products/data/product_providers.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';

/// Quick actions from the product list: availability toggle and delete.
/// Errors surface as toasts via `listenForMutationErrors`.
final productActionsControllerProvider = AsyncNotifierProvider.autoDispose<ProductActionsController, void>(
  ProductActionsController.new,
);

class ProductActionsController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Marks the product available / out of stock. Returns true on success.
  Future<bool> setAvailability(Product product, {required bool isAvailable}) {
    final products = ref.read(productRepositoryProvider);
    return _run(() => products.setAvailability(product.id, isAvailable: isAvailable));
  }

  /// Deletes the product, then (best effort) its image.
  Future<bool> delete(Product product) {
    final products = ref.read(productRepositoryProvider);
    final images = ref.read(imageRepositoryProvider);
    return _run(() async {
      await products.deleteProduct(product.id);
      final imageUrl = product.imageUrl;
      if (imageUrl != null) await images.deleteByUrl(imageUrl, ImageBucket.productImages);
    });
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    if (ref.mounted) state = result;
    return !result.hasError;
  }
}
