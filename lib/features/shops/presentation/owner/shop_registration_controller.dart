import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/features/media/data/media_providers.dart';
import 'package:vegham_delivery/features/media/domain/image_repository.dart';
import 'package:vegham_delivery/features/media/domain/picked_image.dart';
import 'package:vegham_delivery/features/shops/data/shop_providers.dart';
import 'package:vegham_delivery/features/shops/domain/shop_draft.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/my_shop_provider.dart';

/// Submit state of the registration wizard (loading / error for the UI).
final shopRegistrationControllerProvider = AsyncNotifierProvider.autoDispose<ShopRegistrationController, void>(
  ShopRegistrationController.new,
);

/// Registers the signed-in owner's shop:
///   1. upload the shop photo into the owner's storage folder,
///   2. insert the shop (the database forces status = pending).
/// If step 2 fails, the photo from step 1 is deleted again, so a failed
/// registration leaves no orphaned file behind.
class ShopRegistrationController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Returns true on success. Ignores calls while a submit is in flight.
  Future<bool> submit({required ShopDraft draft, required PickedImage photo}) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => _register(draft, photo));
    if (!ref.mounted) return !result.hasError;
    state = result;
    if (result.hasError) return false;
    // Realtime normally delivers the new row; refetching as well makes the
    // move to the status screen immediate even if the event is late.
    ref.invalidate(myShopProvider);
    return true;
  }

  Future<void> _register(ShopDraft draft, PickedImage photo) async {
    final images = ref.read(imageRepositoryProvider);
    final shops = ref.read(shopRepositoryProvider);

    final photoUrl = await images.upload(photo, ImageBucket.shopPhotos);
    try {
      await shops.registerShop(draft.copyWith(photoUrl: photoUrl));
    } on Object {
      await images.deleteByUrl(photoUrl, ImageBucket.shopPhotos);
      rethrow;
    }
  }
}
