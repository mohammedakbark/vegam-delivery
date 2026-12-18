import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vegham_delivery/core/constants/shop_category.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/features/media/data/media_providers.dart';
import 'package:vegham_delivery/features/media/domain/image_repository.dart';
import 'package:vegham_delivery/features/media/domain/picked_image.dart';
import 'package:vegham_delivery/features/shops/data/shop_providers.dart';
import 'package:vegham_delivery/features/shops/domain/shop_draft.dart';
import 'package:vegham_delivery/features/shops/domain/shop_repository.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_admin_controllers.dart';

import 'admin_test_harness.dart';

class MockShopRepository extends Mock implements ShopRepository {}

class MockImageRepository extends Mock implements ImageRepository {}

const _draft = ShopDraft(
  ownerName: 'Arun Kumar',
  shopName: 'FreshMart Supermarket',
  mobile: '+919847012345',
  email: 'owner@vegham.test',
  category: ShopCategory.grocery,
  address: 'MG Road, Ernakulam, Kochi 682016',
  zone: 1,
  latitude: 9.9816,
  longitude: 76.2808,
);

final _photo = PickedImage(bytes: Uint8List.fromList([1, 2, 3]), fileName: 'shop.jpg');

void main() {
  late MockShopRepository shops;
  late MockImageRepository images;
  late ProviderContainer container;

  setUpAll(() {
    registerFallbackValue(_draft);
    registerFallbackValue(_photo);
    registerFallbackValue(ImageBucket.shopPhotos);
  });

  setUp(() {
    shops = MockShopRepository();
    images = MockImageRepository();
    container = ProviderContainer(
      overrides: [
        shopRepositoryProvider.overrideWithValue(shops),
        imageRepositoryProvider.overrideWithValue(images),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    when(() => images.deleteByUrl(any(), any())).thenAnswer((_) async {});
  });

  group('ShopActionsController', () {
    ShopActionsController actionsFor(String id) {
      container.listen(shopActionsProvider(id), (_, _) {}); // keep the auto-dispose provider alive
      return container.read(shopActionsProvider(id).notifier);
    }

    test('reject passes the shop id and the reason to the repository', () async {
      when(() => shops.rejectShop(any(), reason: any(named: 'reason'))).thenAnswer((_) async {});

      final ok = await actionsFor('shop-2').reject(reason: 'Photo is blurry');

      expect(ok, isTrue);
      verify(() => shops.rejectShop('shop-2', reason: 'Photo is blurry')).called(1);
      expect(container.read(shopActionsProvider('shop-2')), isA<AsyncData<void>>());
    });

    test('a refused action reports false and keeps the failure in state', () async {
      when(() => shops.approveShop(any())).thenThrow(const PermissionFailure());

      final ok = await actionsFor('shop-2').approve();

      expect(ok, isFalse);
      expect(container.read(shopActionsProvider('shop-2')).error, isA<PermissionFailure>());
    });

    test('deactivate calls setShopActive(false)', () async {
      when(() => shops.setShopActive(any(), isActive: any(named: 'isActive'))).thenAnswer((_) async {});

      await actionsFor('shop-1').setActive(isActive: false);

      verify(() => shops.setShopActive('shop-1', isActive: false)).called(1);
    });
  });

  group('ShopEditorController', () {
    ShopEditorController editor() {
      container.listen(shopEditorProvider, (_, _) {});
      return container.read(shopEditorProvider.notifier);
    }

    const uploadedUrl = 'https://cdn.test/shop-photos/admin/new.jpg';
    const oldUrl = 'https://cdn.test/shop-photos/owner/old.jpg';

    test('create uploads the photo first and saves its URL', () async {
      when(() => images.upload(any(), any())).thenAnswer((_) async => uploadedUrl);
      when(() => shops.createShop(any())).thenAnswer((_) async => sampleShops.first);

      final saved = await editor().create(_draft, photo: _photo);

      expect(saved, sampleShops.first);
      final draft = verify(() => shops.createShop(captureAny())).captured.single as ShopDraft;
      expect(draft.photoUrl, uploadedUrl);
      verify(() => images.upload(_photo, ImageBucket.shopPhotos)).called(1);
    });

    test('a failed create deletes the just-uploaded photo', () async {
      when(() => images.upload(any(), any())).thenAnswer((_) async => uploadedUrl);
      when(() => shops.createShop(any())).thenThrow(const ValidationFailure('Invalid'));

      final saved = await editor().create(_draft, photo: _photo);

      expect(saved, isNull);
      expect(container.read(shopEditorProvider).error, isA<ValidationFailure>());
      verify(() => images.deleteByUrl(uploadedUrl, ImageBucket.shopPhotos)).called(1);
    });

    test('editing with a new photo replaces and then deletes the old one', () async {
      when(() => images.upload(any(), any())).thenAnswer((_) async => uploadedUrl);
      when(() => shops.updateShop(any(), any())).thenAnswer((_) async => sampleShops.first);

      await editor().edit('shop-1', _draft, photo: _photo, currentPhotoUrl: oldUrl);

      final draft = verify(() => shops.updateShop('shop-1', captureAny())).captured.single as ShopDraft;
      expect(draft.photoUrl, uploadedUrl);
      verify(() => images.deleteByUrl(oldUrl, ImageBucket.shopPhotos)).called(1);
    });

    test('removing the photo saves null and deletes the old file', () async {
      when(() => shops.updateShop(any(), any())).thenAnswer((_) async => sampleShops.first);

      await editor().edit('shop-1', _draft, removePhoto: true, currentPhotoUrl: oldUrl);

      final draft = verify(() => shops.updateShop('shop-1', captureAny())).captured.single as ShopDraft;
      expect(draft.photoUrl, isNull);
      verifyNever(() => images.upload(any(), any()));
      verify(() => images.deleteByUrl(oldUrl, ImageBucket.shopPhotos)).called(1);
    });

    test('keeping the photo leaves storage untouched', () async {
      when(() => shops.updateShop(any(), any())).thenAnswer((_) async => sampleShops.first);

      await editor().edit('shop-1', _draft, currentPhotoUrl: oldUrl);

      final draft = verify(() => shops.updateShop('shop-1', captureAny())).captured.single as ShopDraft;
      expect(draft.photoUrl, oldUrl);
      verifyNever(() => images.deleteByUrl(any(), any()));
    });
  });
}
