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

  Future<void> pumpDetail(WidgetTester tester, String shopId, {Size size = desktopSize}) => pumpAdmin(
    tester,
    location: AdminRoutes.shop(shopId),
    size: size,
    realShopPages: true,
    overrides: [
      dashboardStatsProvider.overrideWith((ref) => Stream.value(sampleStats)),
      shopRepositoryProvider.overrideWithValue(repo),
      productRepositoryProvider.overrideWithValue(FakeProductRepository()),
    ],
  );

  Finder button(String label) => find.widgetWithText(AppButton, label);

  testWidgets('shows details, products and the live-shop actions', (tester) async {
    await pumpDetail(tester, 'shop-1');

    expect(find.text('FreshMart Supermarket'), findsOneWidget);
    expect(find.text('+91 98470 12345'), findsOneWidget);
    expect(find.text('Zone 1'), findsOneWidget);
    expect(find.text('Open in Maps'), findsOneWidget);
    expect(find.text('Products (1)'), findsOneWidget);
    expect(find.text('Matta Rice'), findsOneWidget);

    expect(button('Deactivate'), findsOneWidget);
    expect(button('Edit'), findsOneWidget);
    expect(button('Approve'), findsNothing);
    expect(button('Reject'), findsNothing);
  });

  testWidgets('pending shop: approve in one click', (tester) async {
    await pumpDetail(tester, 'shop-2');

    expect(button('Reject'), findsOneWidget);
    await tester.tap(button('Approve'));
    await settle(tester);

    expect(repo.approved, ['shop-2']);
  });

  testWidgets('deactivating asks for confirmation first', (tester) async {
    await pumpDetail(tester, 'shop-1');

    await tester.tap(button('Deactivate'));
    await settle(tester);
    expect(find.text('Deactivate FreshMart Supermarket?'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Cancel')));
    await settle(tester);
    expect(repo.activeChanges, isEmpty);

    await tester.tap(button('Deactivate'));
    await settle(tester);
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Deactivate')));
    await settle(tester);
    expect(repo.activeChanges, [('shop-1', false)]);
  });

  testWidgets('an unknown shop shows a not-found state', (tester) async {
    await pumpDetail(tester, 'missing');

    expect(find.text('This shop does not exist'), findsOneWidget);
    expect(find.text('Back to shops'), findsOneWidget);
  });

  testWidgets('stacks on a phone without overflowing', (tester) async {
    await pumpDetail(tester, 'shop-1', size: phoneSize);

    expect(find.text('Matta Rice'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
