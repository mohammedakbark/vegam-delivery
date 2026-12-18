import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/features/media/data/media_providers.dart';
import 'package:vegham_delivery/features/media/domain/image_repository.dart';
import 'package:vegham_delivery/features/products/data/product_providers.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/products/domain/product_draft.dart';
import 'package:vegham_delivery/features/products/presentation/owner/product_actions_controller.dart';
import 'package:vegham_delivery/features/products/presentation/owner/product_form_controller.dart';

import '../../helpers/fixtures.dart';
import 'owner_test_helpers.dart';

void main() {
  const oldUrl = 'https://example.supabase.co/storage/v1/object/public/product-images/u1/old.jpg';
  const newUrl = 'https://example.supabase.co/storage/v1/object/public/product-images/u1/new.jpg';
  const bucket = ImageBucket.productImages;
  final product = Product.fromJson({...productRow(), 'image_url': oldUrl});

  late MockProductRepository products;
  late MockImageRepository images;
  late ProviderContainer container;

  setUpAll(registerOwnerFallbacks);

  setUp(() {
    products = MockProductRepository();
    images = MockImageRepository();
    container =
        ProviderContainer.test(
            overrides: [
              productRepositoryProvider.overrideWithValue(products),
              imageRepositoryProvider.overrideWithValue(images),
            ],
          )
          ..listen(productFormControllerProvider, (_, _) {})
          ..listen(productActionsControllerProvider, (_, _) {});
    when(() => images.deleteByUrl(any(), any())).thenAnswer((_) async {});
    when(() => images.upload(any(), any())).thenAnswer((_) async => newUrl);
    when(() => products.createProduct(any(), any())).thenAnswer((_) async => product);
    when(() => products.updateProduct(any(), any())).thenAnswer((_) async => product);
  });

  ProductFormController form() => container.read(productFormControllerProvider.notifier);

  group('ProductFormController', () {
    test('create uploads the picked image and saves its URL', () async {
      final ok = await form().save(shopId: 'shop-1', draft: sampleProductDraft, newImage: samplePhoto);

      expect(ok, isTrue);
      final draft = verify(() => products.createProduct('shop-1', captureAny())).captured.single as ProductDraft;
      expect(draft.imageUrl, newUrl);
      verifyNever(() => images.deleteByUrl(any(), any()));
    });

    test('a failed create deletes the image it just uploaded', () async {
      when(
        () => products.createProduct(any(), any()),
      ).thenAnswer((_) async => throw const ValidationFailure('Invalid value'));

      final ok = await form().save(shopId: 'shop-1', draft: sampleProductDraft, newImage: samplePhoto);

      expect(ok, isFalse);
      expect(container.read(productFormControllerProvider).error, isA<ValidationFailure>());
      verify(() => images.deleteByUrl(newUrl, bucket)).called(1);
    });

    test('replacing the image deletes the old file after a successful update', () async {
      final ok = await form().save(
        shopId: product.shopId,
        draft: sampleProductDraft,
        original: product,
        newImage: samplePhoto,
      );

      expect(ok, isTrue);
      final draft = verify(() => products.updateProduct(product.id, captureAny())).captured.single as ProductDraft;
      expect(draft.imageUrl, newUrl);
      verify(() => images.deleteByUrl(oldUrl, bucket)).called(1);
    });

    test('removing the image clears it and deletes the old file', () async {
      final ok = await form().save(
        shopId: product.shopId,
        draft: sampleProductDraft,
        original: product,
        removeImage: true,
      );

      expect(ok, isTrue);
      final draft = verify(() => products.updateProduct(product.id, captureAny())).captured.single as ProductDraft;
      expect(draft.imageUrl, isNull);
      verifyNever(() => images.upload(any(), any()));
      verify(() => images.deleteByUrl(oldUrl, bucket)).called(1);
    });

    test('an edit without image changes keeps the stored image', () async {
      final ok = await form().save(shopId: product.shopId, draft: sampleProductDraft, original: product);

      expect(ok, isTrue);
      final draft = verify(() => products.updateProduct(product.id, captureAny())).captured.single as ProductDraft;
      expect(draft.imageUrl, oldUrl);
      verifyNever(() => images.deleteByUrl(any(), any()));
    });
  });

  group('ProductActionsController', () {
    test('delete removes the product, then its image', () async {
      when(() => products.deleteProduct(any())).thenAnswer((_) async {});

      final ok = await container.read(productActionsControllerProvider.notifier).delete(product);

      expect(ok, isTrue);
      verifyInOrder([
        () => products.deleteProduct(product.id),
        () => images.deleteByUrl(oldUrl, bucket),
      ]);
    });

    test('a refused availability change reports the failure', () async {
      when(
        () => products.setAvailability(any(), isAvailable: any(named: 'isAvailable')),
      ).thenAnswer((_) async => throw const PermissionFailure());

      final ok = await container
          .read(productActionsControllerProvider.notifier)
          .setAvailability(product, isAvailable: false);

      expect(ok, isFalse);
      expect(container.read(productActionsControllerProvider).error, isA<PermissionFailure>());
    });
  });
}
