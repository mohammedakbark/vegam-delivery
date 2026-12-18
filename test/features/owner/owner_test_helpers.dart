import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vegham_delivery/core/constants/product_category.dart';
import 'package:vegham_delivery/core/constants/product_unit.dart';
import 'package:vegham_delivery/core/constants/shop_category.dart';
import 'package:vegham_delivery/core/design_system/theme/app_theme.dart';
import 'package:vegham_delivery/features/media/domain/image_repository.dart';
import 'package:vegham_delivery/features/media/domain/picked_image.dart';
import 'package:vegham_delivery/features/products/domain/product_draft.dart';
import 'package:vegham_delivery/features/products/domain/product_repository.dart';
import 'package:vegham_delivery/features/shops/domain/shop_draft.dart';
import 'package:vegham_delivery/features/shops/domain/shop_repository.dart';

class MockShopRepository extends Mock implements ShopRepository {}

class MockImageRepository extends Mock implements ImageRepository {}

class MockProductRepository extends Mock implements ProductRepository {}

final samplePhoto = PickedImage(bytes: Uint8List.fromList(const [1, 2, 3]), fileName: 'shop.jpg');

const sampleShopDraft = ShopDraft(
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

const sampleProductDraft = ProductDraft(
  name: 'Matta Rice',
  category: ProductCategory.staples,
  sellingPrice: 68,
  offerPrice: 62,
  unit: ProductUnit.kg,
  quantity: 120,
  isAvailable: true,
);

/// mocktail needs a fallback for every non-primitive type used with `any()`.
void registerOwnerFallbacks() {
  registerFallbackValue(samplePhoto);
  registerFallbackValue(sampleShopDraft);
  registerFallbackValue(sampleProductDraft);
  registerFallbackValue(ImageBucket.shopPhotos);
}

/// Pumps an owner page at phone size inside a themed app with [overrides].
Future<void> pumpOwnerPage(WidgetTester tester, Widget page, {List<Override> overrides = const []}) async {
  tester.view
    ..physicalSize = const Size(1170, 2532)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(theme: AppTheme.light(), home: page),
    ),
  );
  await tester.pump();
}

/// The text input inside the field with [key] (an `AppTextField` key).
Finder fieldInput(Key key) => find.descendant(of: find.byKey(key), matching: find.byType(TextFormField));
