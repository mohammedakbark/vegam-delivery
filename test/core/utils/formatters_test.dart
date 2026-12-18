import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/core/constants/product_unit.dart';
import 'package:vegham_delivery/core/utils/formatters.dart';

void main() {
  test('rupees uses Indian grouping and drops .00', () {
    expect(Formatters.rupees(125000), '₹1,25,000');
    expect(Formatters.rupees(62.5), '₹62.50');
  });

  test('price per unit and quantity', () {
    expect(Formatters.pricePerUnit(68, ProductUnit.kg), '₹68 / kg');
    expect(Formatters.quantity(2.5, ProductUnit.litre), '2.5 L');
    expect(Formatters.quantity(12, ProductUnit.piece), '12 pc');
  });

  test('mobile formatting round-trip', () {
    expect(Formatters.mobile('+919847012345'), '+91 98470 12345');
    expect(Formatters.toE164('9847012345'), '+919847012345');
    expect(Formatters.toNational('+919847012345'), '9847012345');
  });
}
