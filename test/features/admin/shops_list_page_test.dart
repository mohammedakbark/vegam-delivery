import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/dashboard_providers.dart';
import 'package:vegham_delivery/features/shops/data/shop_providers.dart';
import 'package:vegham_delivery/features/shops/domain/shop_status.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/shops_filter_bar.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/shops_table.dart';
import 'package:vegham_delivery/features/shops/presentation/shared/shop_card.dart';

import 'admin_test_harness.dart';

void main() {
  late FakeShopRepository repo;

  setUp(() => repo = FakeShopRepository());

  Future<void> pumpList(WidgetTester tester, {String location = AdminRoutes.shops, Size size = desktopSize}) =>
      pumpAdmin(
        tester,
        location: location,
        size: size,
        overrides: [
          dashboardStatsProvider.overrideWith((ref) => Stream.value(sampleStats)),
          shopRepositoryProvider.overrideWithValue(repo),
        ],
      );

  Finder segment(String label) =>
      find.descendant(of: find.byType(AppSegmentedControl<ShopStatus?>), matching: find.text(label));

  testWidgets('renders every shop as a table row on desktop', (tester) async {
    await pumpList(tester);

    expect(find.byType(ShopsTable), findsOneWidget);
    expect(find.text('FreshMart Supermarket'), findsOneWidget);
    expect(find.text('Green Leaf Organics'), findsOneWidget);
    expect(find.text('Sea Catch Fish Market'), findsOneWidget);
    expect(find.text('3 shops'), findsOneWidget);
    expect(find.text('Showing 1–3 of 3'), findsOneWidget);
    expect(repo.watchedFilters.single.status, isNull);
  });

  testWidgets('status segment queries with the matching filter', (tester) async {
    await pumpList(tester);

    await tester.tap(segment('Pending'));
    await settle(tester);

    final filter = repo.watchedFilters.last;
    expect(filter.status, ShopStatus.pending);
    expect(filter.page, 0);
    expect(find.text('Green Leaf Organics'), findsOneWidget);
    expect(find.text('FreshMart Supermarket'), findsNothing);
  });

  testWidgets('a ?status= deep link preselects the filter', (tester) async {
    await pumpList(tester, location: '${AdminRoutes.shops}?status=rejected');

    expect(repo.watchedFilters.first.status, ShopStatus.rejected);
    expect(find.text('Sea Catch Fish Market'), findsOneWidget);
    expect(find.text('Green Leaf Organics'), findsNothing);
  });

  testWidgets('search is debounced before querying', (tester) async {
    await pumpList(tester);
    final before = repo.watchedFilters.length;

    await tester.enterText(find.byType(TextField).first, 'fresh');
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.watchedFilters.length, before, reason: 'no query while typing');

    await tester.pump(ShopsFilterBar.searchDebounce);
    await settle(tester);

    expect(repo.watchedFilters.last.search, 'fresh');
    expect(find.text('FreshMart Supermarket'), findsOneWidget);
    expect(find.text('Green Leaf Organics'), findsNothing);
  });

  testWidgets('no matches shows an empty state that clears the filters', (tester) async {
    await pumpList(tester);

    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pump(ShopsFilterBar.searchDebounce);
    await settle(tester);

    expect(find.text('No matching shops'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await settle(tester);

    expect(repo.watchedFilters.last.hasFilters, isFalse);
    expect(find.text('FreshMart Supermarket'), findsOneWidget);
  });

  testWidgets('tapping a row opens the shop', (tester) async {
    await pumpList(tester);

    await tester.tap(find.text('Green Leaf Organics'));
    await settle(tester);

    expect(find.text('route:shop shop-2'), findsOneWidget);
  });

  testWidgets('uses compact cards and a status dropdown instead of a table on a phone', (tester) async {
    await pumpList(tester, size: phoneSize);

    expect(find.byType(ShopsTable), findsNothing);
    expect(find.byType(ShopCard), findsNWidgets(3));
    expect(tester.widgetList<ShopCard>(find.byType(ShopCard)).every((card) => card.compact), isTrue);
    // The four status segments don't fit a phone: status is a dropdown there.
    expect(find.byType(AppSegmentedControl<ShopStatus?>), findsNothing);
    expect(find.text('Status'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('row menu rejects a pending shop with a reason', (tester) async {
    await pumpList(tester);

    await tester.tap(find.byTooltip('Actions for Green Leaf Organics'));
    await settle(tester);
    await tester.tap(find.text('Reject'));
    await settle(tester);

    await tester.enterText(
      find.descendant(of: find.byType(Dialog), matching: find.byType(TextField)),
      'Photo is blurry',
    );
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Reject')));
    await settle(tester);

    expect(repo.rejected, [('shop-2', 'Photo is blurry')]);
  });
}
