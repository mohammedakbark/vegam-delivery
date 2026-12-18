import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/features/media/data/media_providers.dart';
import 'package:vegham_delivery/features/media/domain/image_repository.dart';
import 'package:vegham_delivery/features/media/domain/picked_image.dart';
import 'package:vegham_delivery/features/products/data/product_providers.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/products/domain/product_draft.dart';

/// Save state of the product form (loading / error for the UI).
final productFormControllerProvider = AsyncNotifierProvider.autoDispose<ProductFormController, void>(
  ProductFormController.new,
);

/// Creates or updates a product, including its image:
///   * a newly picked image is uploaded first;
///   * if the save fails, that upload is deleted again (no orphans);
///   * if the save succeeds and the old image was replaced or removed, the old
///     file is deleted (best effort).
class ProductFormController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// [original] null = create in [shopId]; otherwise update it.
  /// Returns true on success. Ignores calls while a save is in flight.
  Future<bool> save({
    required String shopId,
    required ProductDraft draft,
    Product? original,
    PickedImage? newImage,
    bool removeImage = false,
  }) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _save(shopId: shopId, draft: draft, original: original, newImage: newImage, removeImage: removeImage),
    );
    if (ref.mounted) state = result;
    return !result.hasError;
  }

  Future<void> _save({
    required String shopId,
    required ProductDraft draft,
    required Product? original,
    required PickedImage? newImage,
    required bool removeImage,
  }) async {
    final products = ref.read(productRepositoryProvider);
    final images = ref.read(imageRepositoryProvider);
    const bucket = ImageBucket.productImages;

    final oldUrl = original?.imageUrl;
    final uploadedUrl = newImage == null ? null : await images.upload(newImage, bucket);
    final imageUrl = uploadedUrl ?? (removeImage ? null : oldUrl);
    final payload = _withImage(draft, imageUrl);

    try {
      if (original == null) {
        await products.createProduct(shopId, payload);
      } else {
        await products.updateProduct(original.id, payload);
      }
    } on Object {
      if (uploadedUrl != null) await images.deleteByUrl(uploadedUrl, bucket);
      rethrow;
    }

    if (oldUrl != null && oldUrl != imageUrl) await images.deleteByUrl(oldUrl, bucket);
  }

  // ProductDraft.copyWith cannot clear the image, so rebuild explicitly.
  static ProductDraft _withImage(ProductDraft draft, String? imageUrl) => ProductDraft(
    name: draft.name,
    category: draft.category,
    sellingPrice: draft.sellingPrice,
    offerPrice: draft.offerPrice,
    unit: draft.unit,
    quantity: draft.quantity,
    description: draft.description,
    isAvailable: draft.isAvailable,
    imageUrl: imageUrl,
  );
}
