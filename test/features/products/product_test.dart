import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/core/constants/product_unit.dart';
import 'package:vegham_delivery/features/products/domain/product.dart';
import 'package:vegham_delivery/features/products/domain/product_draft.dart';

import '../../helpers/fixtures.dart';

void main() {
  test('fromJson parses numeric columns returned as int or double', () {
    final product = Product.fromJson(productRow(offerPrice: 62.5));
    expect(product.sellingPrice, 68.0);
    expect(product.offerPrice, 62.5);
    expect(product.unit, ProductUnit.kg);
  });

  test('round-trip is lossless', () {
    final product = Product.fromJson(productRow());
    expect(Product.fromJson(product.toJson()), product);
  });

  test('offer maths', () {
    final product = Product.fromJson(productRow(sellingPrice: 100, offerPrice: 91));
    expect(product.hasOffer, isTrue);
    expect(product.effectivePrice, 91);
    expect(product.discountPercent, 9);
  });

  test('no offer when offer price is null or equal', () {
    expect(Product.fromJson(productRow(offerPrice: null)).hasOffer, isFalse);
    expect(Product.fromJson(productRow(sellingPrice: 50, offerPrice: 50)).hasOffer, isFalse);
  });

  test('in stock requires availability and quantity', () {
    expect(Product.fromJson(productRow()).isInStock, isTrue);
    expect(Product.fromJson(productRow(isAvailable: false)).isInStock, isFalse);
    expect(Product.fromJson(productRow(quantity: 0)).isInStock, isFalse);
  });

  test('draft sends null for blank description', () {
    final draft = ProductDraft.fromProduct(Product.fromJson(productRow()));
    final json = ProductDraft(
      name: ' ${draft.name} ',
      category: draft.category,
      sellingPrice: draft.sellingPrice,
      unit: draft.unit,
      quantity: draft.quantity,
      isAvailable: draft.isAvailable,
      description: '   ',
    ).toJson();
    expect(json['name'], 'Matta Rice');
    expect(json['description'], isNull);
    expect(json.containsKey('shop_id'), isFalse);
  });
}
