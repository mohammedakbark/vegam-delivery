import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/features/media/data/media_providers.dart';
import 'package:vegham_delivery/features/media/domain/image_repository.dart';
import 'package:vegham_delivery/features/media/domain/picked_image.dart';
import 'package:vegham_delivery/features/shops/data/shop_providers.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/domain/shop_draft.dart';

/// Workflow actions on ONE shop (approve / reject / activate / deactivate).
///
/// A family keyed by shop id, so each row on a list shows its own spinner
/// and actions on different shops don't block each other. The database guard
/// trigger is the real authority (ADR-0005); this only drives the UI state.
final shopActionsProvider = AsyncNotifierProvider.autoDispose.family<ShopActionsController, void, String>(
  ShopActionsController.new,
);

class ShopActionsController extends AsyncNotifier<void> {
  ShopActionsController(this.shopId);

  final String shopId;

  @override
  FutureOr<void> build() {}

  /// Approves and activates the shop.
  Future<bool> approve() => _run(() => ref.read(shopRepositoryProvider).approveShop(shopId));

  /// [reason] is optional; blank means "no reason given".
  Future<bool> reject({String? reason}) =>
      _run(() => ref.read(shopRepositoryProvider).rejectShop(shopId, reason: reason));

  Future<bool> setActive({required bool isActive}) =>
      _run(() => ref.read(shopRepositoryProvider).setShopActive(shopId, isActive: isActive));

  Future<bool> _run(Future<void> Function() action) async {
    if (state.isLoading) return false; // ignore double taps
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    if (ref.mounted) state = result;
    return !result.hasError;
  }
}

/// Create / edit a shop from the admin form, including the photo upload.
final shopEditorProvider = AsyncNotifierProvider.autoDispose<ShopEditorController, void>(ShopEditorController.new);

class ShopEditorController extends AsyncNotifier<void> {
  static const ImageBucket _bucket = ImageBucket.shopPhotos;

  @override
  FutureOr<void> build() {}

  /// Admin-onboarded shop: created approved and active. Returns null on
  /// failure (the error is in [state]).
  Future<Shop?> create(ShopDraft draft, {PickedImage? photo}) => _run(() async {
    final uploaded = photo == null ? null : await _images.upload(photo, _bucket);
    try {
      return await ref.read(shopRepositoryProvider).createShop(_withPhoto(draft, uploaded));
    } on Object {
      if (uploaded != null) await _images.deleteByUrl(uploaded, _bucket); // no orphaned files
      rethrow;
    }
  });

  /// Saves [draft]. A new [photo] replaces the current one; [removePhoto]
  /// clears it. The replaced file is deleted afterwards (best effort).
  Future<Shop?> edit(
    String shopId,
    ShopDraft draft, {
    PickedImage? photo,
    bool removePhoto = false,
    String? currentPhotoUrl,
  }) => _run(() async {
    final uploaded = photo == null ? null : await _images.upload(photo, _bucket);
    final photoUrl = uploaded ?? (removePhoto ? null : currentPhotoUrl);
    final Shop shop;
    try {
      shop = await ref.read(shopRepositoryProvider).updateShop(shopId, _withPhoto(draft, photoUrl));
    } on Object {
      if (uploaded != null) await _images.deleteByUrl(uploaded, _bucket);
      rethrow;
    }
    if (currentPhotoUrl != null && currentPhotoUrl != photoUrl) {
      await _images.deleteByUrl(currentPhotoUrl, _bucket);
    }
    return shop;
  });

  ImageRepository get _images => ref.read(imageRepositoryProvider);

  Future<Shop?> _run(Future<Shop> Function() action) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    if (ref.mounted) {
      state = result.hasError ? AsyncError<void>(result.error!, result.stackTrace!) : const AsyncData<void>(null);
    }
    return result.value;
  }
}

/// [ShopDraft.copyWith] cannot clear the photo, so rebuild the draft.
ShopDraft _withPhoto(ShopDraft draft, String? photoUrl) => ShopDraft(
  ownerName: draft.ownerName,
  shopName: draft.shopName,
  mobile: draft.mobile,
  email: draft.email,
  category: draft.category,
  address: draft.address,
  zone: draft.zone,
  latitude: draft.latitude,
  longitude: draft.longitude,
  photoUrl: photoUrl,
);
