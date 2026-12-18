import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/dashboard_providers.dart';
import 'package:vegham_delivery/features/products/data/product_providers.dart';
import 'package:vegham_delivery/features/shops/data/shop_providers.dart';

import 'admin_test_harness.dart';

void main() {
  late FakeShopRepository repo;

  setUp(() => repo = FakeShopRepository());

  Future<void> pumpForm(WidgetTester tester, String location) => pumpAdmin(
    tester,
    location: location,
    realShopPages: true,
    overrides: [
      dashboardStatsProvider.overrideWith((ref) => Stream.value(sampleStats)),
      shopRepositoryProvider.overrideWithValue(repo),
      productRepositoryProvider.overrideWithValue(FakeProductRepository()),
    ],
  );

  Future<void> tapSave(WidgetTester tester, String label) async {
    final save = find.widgetWithText(AppButton, label);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await settle(tester);
  }

  testWidgets('add: explains the outcome and validates required fields', (tester) async {
    await pumpForm(tester, AdminRoutes.newShop);

    expect(find.textContaining('approved and active immediately'), findsOneWidget);

    await tapSave(tester, 'Add shop');

    expect(find.text('Owner name is required'), findsOneWidget);
    expect(find.text('Mobile number is required'), findsOneWidget);
    expect(find.text('Select a category'), findsWidgets);
    expect(find.text('Latitude is required'), findsOneWidget);
    expect(repo.created, isEmpty);
  });

  testWidgets('edit: prefills the shop and saves the changes', (tester) async {
    await pumpForm(tester, AdminRoutes.editShop('shop-1'));

    expect(find.text('Edit shop'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'FreshMart Supermarket'), findsOneWidget);
    expect(find.widgetWithText(TextField, '9847012345'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'FreshMart Supermarket'), 'FreshMart Express');
    await tapSave(tester, 'Save changes');

    expect(repo.updated, hasLength(1));
    final (id, draft) = repo.updated.single;
    expect(id, 'shop-1');
    expect(draft.shopName, 'FreshMart Express');
    expect(draft.mobile, '+919847012345');
    expect(draft.latitude, 9.9816);
    expect(find.text('Changes saved'), findsOneWidget);
  });
}
