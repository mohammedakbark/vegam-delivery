import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/core/constants/shop_category.dart';
import 'package:vegham_delivery/features/shops/data/supabase_shop_repository.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';
import 'package:vegham_delivery/features/shops/domain/shop_draft.dart';
import 'package:vegham_delivery/features/shops/domain/shop_filter.dart';
import 'package:vegham_delivery/features/shops/domain/shop_status.dart';

import '../../helpers/fixtures.dart';

void main() {
  group('Shop', () {
    test('fromJson maps every column', () {
      final shop = Shop.fromJson(shopRow());
      expect(shop.shopName, 'FreshMart Supermarket');
      expect(shop.category, ShopCategory.grocery);
      expect(shop.zone, 1);
      expect(shop.status, ShopStatus.approved);
      expect(shop.latitude, 9.9816);
      expect(shop.reviewedAt, isNotNull);
    });

    test('toJson/fromJson round-trip is lossless', () {
      final shop = Shop.fromJson(shopRow());
      expect(Shop.fromJson(shop.toJson()), shop);
    });

    test('workflow getters', () {
      expect(Shop.fromJson(shopRow()).isLive, isTrue);
      expect(Shop.fromJson(shopRow(isActive: false)).isDeactivated, isTrue);
      expect(Shop.fromJson(shopRow(status: 'pending', isActive: false)).isPending, isTrue);
      expect(Shop.fromJson(shopRow(status: 'rejected', isActive: false)).isRejected, isTrue);
    });

    test('integer coordinates from JSON are accepted', () {
      final row = shopRow()..['latitude'] = 10;
      expect(Shop.fromJson(row).latitude, 10.0);
    });
  });

  group('ShopDraft', () {
    test('toJson trims text and lower-cases email, never sends workflow fields', () {
      final draft = ShopDraft.fromShop(Shop.fromJson(shopRow()));
      final json = ShopDraft(
        ownerName: '  ${draft.ownerName} ',
        shopName: draft.shopName,
        mobile: draft.mobile,
        email: ' Owner@Vegham.TEST ',
        category: draft.category,
        address: draft.address,
        zone: draft.zone,
        latitude: draft.latitude,
        longitude: draft.longitude,
      ).toJson();
      expect(json['owner_name'], 'Arun Kumar');
      expect(json['email'], 'owner@vegham.test');
      expect(json.containsKey('status'), isFalse);
      expect(json.containsKey('is_active'), isFalse);
      expect(json.containsKey('owner_id'), isFalse);
    });
  });

  group('ShopFilter', () {
    test('changing a filter resets to the first page', () {
      const filter = ShopFilter(page: 3);
      expect(filter.copyWith(zone: () => 2).page, 0);
      expect(filter.copyWith(page: 4).page, 4);
    });

    test('value equality (used as a provider family key)', () {
      expect(const ShopFilter(zone: 1), const ShopFilter(zone: 1));
      expect(const ShopFilter(zone: 1) == const ShopFilter(zone: 2), isFalse);
    });

    test('filters can be cleared', () {
      const filter = ShopFilter(zone: 3, category: ShopCategory.bakery);
      final cleared = filter.copyWith(zone: () => null, category: () => null);
      expect(cleared.zone, isNull);
      expect(cleared.category, isNull);
    });
  });

  group('sanitizeSearchTerm', () {
    test('strips PostgREST filter syntax characters', () {
      expect(sanitizeSearchTerm('fresh,status.eq.approved)'), 'fresh status.eq.approved');
      expect(sanitizeSearchTerm(r'a*b%c(d)"e\f'), 'a b c d e f');
    });
    test('trims and caps length', () {
      expect(sanitizeSearchTerm('  mart  '), 'mart');
      expect(sanitizeSearchTerm('x' * 80).length, 50);
    });
  });
}
