import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/features/media/data/media_providers.dart';
import 'package:vegham_delivery/features/media/domain/image_repository.dart';
import 'package:vegham_delivery/features/shops/data/shop_providers.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/domain/shop_draft.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/shop_registration_controller.dart';

import '../../helpers/fixtures.dart';
import 'owner_test_helpers.dart';

void main() {
  const photoUrl = 'https://example.supabase.co/storage/v1/object/public/shop-photos/u1/a.jpg';
  final pendingShop = Shop.fromJson(shopRow(status: 'pending', isActive: false));

  late MockShopRepository shops;
  late MockImageRepository images;
  late ProviderContainer container;

  setUpAll(registerOwnerFallbacks);

  setUp(() {
    shops = MockShopRepository();
    images = MockImageRepository();
    container =
        ProviderContainer.test(
            overrides: [
              shopRepositoryProvider.overrideWithValue(shops),
              imageRepositoryProvider.overrideWithValue(images),
            ],
          )
          // Keep the auto-dispose controller alive for the whole test.
          ..listen(shopRegistrationControllerProvider, (_, _) {});
    when(() => images.deleteByUrl(any(), any())).thenAnswer((_) async {});
  });

  Future<bool> submit() =>
      container.read(shopRegistrationControllerProvider.notifier).submit(draft: sampleShopDraft, photo: samplePhoto);

  test('uploads the photo first, then registers the shop with its URL', () async {
    when(() => images.upload(any(), any())).thenAnswer((_) async => photoUrl);
    when(() => shops.registerShop(any())).thenAnswer((_) async => pendingShop);

    final ok = await submit();

    expect(ok, isTrue);
    expect(container.read(shopRegistrationControllerProvider).hasError, isFalse);
    final results = verifyInOrder([
      () => images.upload(samplePhoto, ImageBucket.shopPhotos),
      () => shops.registerShop(captureAny()),
    ]);
    final sent = results[1].captured.single as ShopDraft;
    expect(sent.photoUrl, photoUrl);
    expect(sent.shopName, sampleShopDraft.shopName);
    verifyNever(() => images.deleteByUrl(any(), any()));
  });

  test('deletes the uploaded photo when registration fails, and reports the error', () async {
    when(() => images.upload(any(), any())).thenAnswer((_) async => photoUrl);
    when(() => shops.registerShop(any())).thenAnswer((_) async => throw const PermissionFailure());

    final ok = await submit();

    expect(ok, isFalse);
    expect(container.read(shopRegistrationControllerProvider).error, isA<PermissionFailure>());
    verify(() => images.deleteByUrl(photoUrl, ImageBucket.shopPhotos)).called(1);
  });

  test('does not register when the photo upload fails', () async {
    when(
      () => images.upload(any(), any()),
    ).thenAnswer((_) async => throw const StorageFailure('Image is too large. Please choose one under 5 MB.'));

    final ok = await submit();

    expect(ok, isFalse);
    expect(container.read(shopRegistrationControllerProvider).error, isA<StorageFailure>());
    verifyNever(() => shops.registerShop(any()));
    verifyNever(() => images.deleteByUrl(any(), any()));
  });
}
