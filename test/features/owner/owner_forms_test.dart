import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/features/auth/domain/app_user.dart';
import 'package:vegham_delivery/features/auth/presentation/shared/auth_providers.dart';
import 'package:vegham_delivery/features/products/presentation/owner/product_form_page.dart';
import 'package:vegham_delivery/features/products/presentation/owner/product_form_view.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/shop_registration_page.dart';

import 'owner_test_helpers.dart';

void main() {
  group('ShopRegistrationPage', () {
    const owner = AppUser(id: 'user-1', email: 'owner@vegham.test', role: UserRole.shopOwner);

    Future<void> pumpPage(WidgetTester tester) => pumpOwnerPage(
      tester,
      const ShopRegistrationPage(),
      overrides: [currentUserProvider.overrideWith((ref) => Stream.value(owner))],
    );

    // Step 1 fields, in order: owner name, mobile, email.
    Finder input(int index) => find.byType(TextFormField).at(index);

    testWidgets('prefills the account email', (tester) async {
      await pumpPage(tester);
      expect(find.text('owner@vegham.test'), findsOneWidget);
    });

    testWidgets('step 1 shows field errors and stays put when Continue is tapped empty', (tester) async {
      await pumpPage(tester);
      expect(find.text('Step 1 of 4 · Owner details'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Owner name is required'), findsOneWidget);
      expect(find.text('Mobile number is required'), findsOneWidget);
      expect(find.text('Step 1 of 4 · Owner details'), findsOneWidget);
    });

    testWidgets('rejects an invalid mobile number', (tester) async {
      await pumpPage(tester);
      await tester.enterText(input(0), 'Arun Kumar');
      await tester.enterText(input(1), '12345');

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);
      expect(find.text('Step 1 of 4 · Owner details'), findsOneWidget);
    });

    testWidgets('valid owner details move to the shop step, and Back keeps them', (tester) async {
      await pumpPage(tester);
      await tester.enterText(input(0), 'Arun Kumar');
      await tester.enterText(input(1), '9847012345');

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 4 · Shop details'), findsOneWidget);

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 4 · Owner details'), findsOneWidget);
      expect(find.text('Arun Kumar'), findsOneWidget);
    });
  });

  group('ProductFormPage', () {
    testWidgets('offer price above the selling price is rejected and re-checked when the price changes', (
      tester,
    ) async {
      await pumpOwnerPage(tester, const ProductFormPage());
      await tester.enterText(fieldInput(ProductFormView.sellingPriceKey), '50');
      await tester.enterText(fieldInput(ProductFormView.offerPriceKey), '60');
      await tester.pump();

      expect(find.text('Offer price cannot exceed selling price'), findsOneWidget);

      await tester.enterText(fieldInput(ProductFormView.sellingPriceKey), '80');
      await tester.pump();

      expect(find.text('Offer price cannot exceed selling price'), findsNothing);
    });

    testWidgets('saving an empty form shows the required-field errors', (tester) async {
      await pumpOwnerPage(tester, const ProductFormPage());

      await tester.ensureVisible(find.byKey(ProductFormView.saveKey));
      await tester.tap(find.byKey(ProductFormView.saveKey));
      await tester.pumpAndSettle();

      expect(find.text('Product name is required'), findsOneWidget);
      expect(find.text('Selling price is required'), findsOneWidget);
      expect(find.text('Quantity is required'), findsOneWidget);
      expect(find.text('Select a category'), findsOneWidget);
      expect(find.text('Select a unit'), findsOneWidget);
    });
  });
}
