import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/dashboard_providers.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/widgets/pending_approvals_card.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/widgets/stat_grid.dart';
import 'package:vegham_delivery/features/shops/data/shop_providers.dart';

import 'admin_test_harness.dart';

void main() {
  late FakeShopRepository repo;

  setUp(() => repo = FakeShopRepository());

  Future<void> pumpDashboard(WidgetTester tester, {Size size = desktopSize}) => pumpAdmin(
    tester,
    location: AdminRoutes.dashboard,
    size: size,
    overrides: [
      dashboardStatsProvider.overrideWith((ref) => Stream.value(sampleStats)),
      shopRepositoryProvider.overrideWithValue(repo),
    ],
  );

  Finder inStats(String text) => find.descendant(of: find.byType(StatGrid), matching: find.text(text));

  testWidgets('shows the five live stats', (tester) async {
    await pumpDashboard(tester);

    expect(find.byType(StatCard), findsNWidgets(5));
    expect(inStats('40'), findsOneWidget); // total
    expect(inStats('25'), findsOneWidget); // active
    expect(inStats('6'), findsOneWidget); // pending
    expect(inStats('3'), findsOneWidget); // rejected
    expect(inStats('230'), findsOneWidget); // products
    expect(find.text('Pending approvals'), findsWidgets);
  });

  testWidgets('lists pending shops and approves one in a click', (tester) async {
    await pumpDashboard(tester);

    final card = find.byType(PendingApprovalsCard);
    expect(find.descendant(of: card, matching: find.text('Green Leaf Organics')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('FreshMart Supermarket')), findsNothing);

    await tester.tap(find.descendant(of: card, matching: find.text('Approve')));
    await settle(tester);

    expect(repo.approved, ['shop-2']);
    expect(find.text('Green Leaf Organics is approved and live'), findsOneWidget);
  });

  testWidgets('shows "All caught up" when nothing is pending', (tester) async {
    repo = FakeShopRepository([sampleShops.first]);
    await pumpDashboard(tester);

    expect(find.text('All caught up'), findsOneWidget);
  });

  testWidgets('tapping the pending stat opens the pending shops list', (tester) async {
    await pumpDashboard(tester);

    await tester.tap(inStats('6'));
    await settle(tester);

    expect(find.text('Shops'), findsOneWidget);
    expect(repo.watchedFilters.last.status?.value, 'pending');
  });

  testWidgets('stacks the sections on a phone without overflowing', (tester) async {
    await pumpDashboard(tester, size: phoneSize);

    expect(find.byType(StatCard), findsNWidgets(5));
    expect(tester.takeException(), isNull);
  });
}
