import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/core/utils/validators.dart';

void main() {
  group('Validators.indianMobile', () {
    test('accepts 10 digits starting 6-9', () {
      expect(Validators.indianMobile('9847012345'), isNull);
      expect(Validators.indianMobile('6000000000'), isNull);
    });
    test('rejects empty, short, long and wrong prefix', () {
      expect(Validators.indianMobile(''), isNotNull);
      expect(Validators.indianMobile('98470'), isNotNull);
      expect(Validators.indianMobile('98470123456'), isNotNull);
      expect(Validators.indianMobile('5847012345'), isNotNull);
      expect(Validators.indianMobile('98470abc45'), isNotNull);
    });
  });

  group('Validators.email', () {
    test('accepts valid emails', () {
      expect(Validators.email('owner@vegham.test'), isNull);
      expect(Validators.email(' a.b+c@shop.co.in '), isNull);
    });
    test('rejects invalid emails', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('owner@'), isNotNull);
      expect(Validators.email('owner.vegham.test'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
    });
  });

  group('Validators.newPassword', () {
    test('requires 8+ chars with letters and digits', () {
      expect(Validators.newPassword('Owner@1234'), isNull);
      expect(Validators.newPassword('abc123'), isNotNull);
      expect(Validators.newPassword('abcdefgh'), isNotNull);
      expect(Validators.newPassword('12345678'), isNotNull);
    });
  });

  group('Validators.personName', () {
    test('accepts realistic names', () {
      expect(Validators.personName('Arun Kumar'), isNull);
      expect(Validators.personName("D'Souza"), isNull);
      expect(Validators.personName('Dr. Anjali Das'), isNull);
    });
    test('rejects digits, too short and empty', () {
      expect(Validators.personName('A'), isNotNull);
      expect(Validators.personName('Arun 2'), isNotNull);
      expect(Validators.personName('  '), isNotNull);
    });
  });

  group('Validators.address / shopName', () {
    test('enforces DB length limits', () {
      expect(Validators.address('Short'), isNotNull);
      expect(Validators.address('MG Road, Kochi 682016'), isNull);
      expect(Validators.address('x' * 301), isNotNull);
      expect(Validators.shopName('F'), isNotNull);
      expect(Validators.shopName('FreshMart'), isNull);
    });
  });

  group('Validators.zone', () {
    test('only zones 1-6', () {
      expect(Validators.zone(1), isNull);
      expect(Validators.zone(6), isNull);
      expect(Validators.zone(0), isNotNull);
      expect(Validators.zone(7), isNotNull);
      expect(Validators.zone(null), isNotNull);
    });
  });

  group('Validators.coordinates', () {
    test('range checks', () {
      expect(Validators.latitude('9.98'), isNull);
      expect(Validators.latitude('91'), isNotNull);
      expect(Validators.longitude('-180'), isNull);
      expect(Validators.longitude('abc'), isNotNull);
    });
  });

  group('Validators prices', () {
    test('selling price must be positive with max 2 decimals', () {
      expect(Validators.sellingPrice('68'), isNull);
      expect(Validators.sellingPrice('68.50'), isNull);
      expect(Validators.sellingPrice('0'), isNotNull);
      expect(Validators.sellingPrice('68.505'), isNotNull);
      expect(Validators.sellingPrice(''), isNotNull);
      expect(Validators.sellingPrice('2000000'), isNotNull);
    });
    test('offer price is optional but never above selling price', () {
      expect(Validators.offerPrice('', sellingPrice: '68'), isNull);
      expect(Validators.offerPrice('62', sellingPrice: '68'), isNull);
      expect(Validators.offerPrice('68', sellingPrice: '68'), isNull);
      expect(Validators.offerPrice('70', sellingPrice: '68'), isNotNull);
      expect(Validators.offerPrice('0', sellingPrice: '68'), isNotNull);
    });
    test('quantity allows zero', () {
      expect(Validators.quantity('0'), isNull);
      expect(Validators.quantity('2.5'), isNull);
      expect(Validators.quantity('-1'), isNotNull);
    });
  });
}
