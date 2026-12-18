import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/widgets/reject_reason_dialog.dart';

import '../../helpers/pump_app.dart';

void main() {
  /// Opens the dialog from a button and records what it resolved to.
  Future<List<String?>> openDialog(WidgetTester tester) async {
    final results = <String?>[];
    await tester.pumpApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(await RejectReasonDialog.show(context, shopName: 'Green Leaf')),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return results;
  }

  Finder dialogText(String text) => find.descendant(of: find.byType(Dialog), matching: find.text(text));

  testWidgets('returns the typed reason, trimmed', (tester) async {
    final results = await openDialog(tester);
    expect(find.text('Reject Green Leaf?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Shop photo is blurry  ');
    await tester.tap(dialogText('Reject'));
    await tester.pumpAndSettle();

    expect(results, ['Shop photo is blurry']);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('a blank reason still rejects (empty string, not null)', (tester) async {
    final results = await openDialog(tester);

    await tester.tap(dialogText('Reject'));
    await tester.pumpAndSettle();

    expect(results, ['']);
  });

  testWidgets('Cancel resolves to null', (tester) async {
    final results = await openDialog(tester);

    await tester.enterText(find.byType(TextField), 'something');
    await tester.tap(dialogText('Cancel'));
    await tester.pumpAndSettle();

    expect(results, [null]);
  });

  testWidgets('the close button resolves to null', (tester) async {
    final results = await openDialog(tester);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(results, [null]);
  });
}
