import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppButton', () {
    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await tester.pumpApp(AppButton(label: 'Save', onPressed: () => taps++));
      await tester.tap(find.text('Save'));
      expect(taps, 1);
    });

    testWidgets('loading state shows a spinner and blocks taps', (tester) async {
      var taps = 0;
      await tester.pumpApp(AppButton(label: 'Save', isLoading: true, onPressed: () => taps++));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Save'), findsNothing);
      await tester.tap(find.byType(AppButton));
      expect(taps, 0);
    });

    testWidgets('null onPressed is disabled', (tester) async {
      await tester.pumpApp(const AppButton(label: 'Save', onPressed: null));
      final semantics = tester.getSemantics(find.byType(AppButton));
      expect(semantics, containsSemantics(label: 'Save', isButton: true, isEnabled: false));
    });
  });

  group('StatusBadge', () {
    testWidgets('renders label with an accessible status', (tester) async {
      await tester.pumpApp(const StatusBadge(label: 'Pending', tone: StatusTone.warning));
      expect(find.text('Pending'), findsOneWidget);
      expect(find.bySemanticsLabel('Status: Pending'), findsOneWidget);
    });
  });

  group('AppTextField', () {
    testWidgets('shows validator message after interaction', (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpApp(
        Form(
          key: formKey,
          child: const AppTextField(label: 'Shop name', validator: _required),
        ),
      );
      formKey.currentState!.validate();
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
    });

    testWidgets('password toggle reveals text', (tester) async {
      await tester.pumpApp(const AppTextField(label: 'Password', obscure: true, initialValue: 'secret12'));
      EditableText editable() => tester.widget<EditableText>(find.byType(EditableText));
      expect(editable().obscureText, isTrue);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(editable().obscureText, isFalse);
    });
  });

  group('StepProgressBar', () {
    testWidgets('announces the current step', (tester) async {
      await tester.pumpApp(const SizedBox(width: 300, child: StepProgressBar(stepCount: 4, currentStep: 1)));
      expect(find.bySemanticsLabel('Step 2 of 4'), findsOneWidget);
    });
  });

  group('AppSegmentedControl', () {
    testWidgets('reports the tapped segment', (tester) async {
      String? selected;
      await tester.pumpApp(
        AppSegmentedControl<String>(
          segments: const [Segment('all', 'All'), Segment('pending', 'Pending', count: 3)],
          selected: 'all',
          onChanged: (v) => selected = v,
        ),
      );
      expect(find.text('3'), findsOneWidget);
      await tester.tap(find.text('Pending'));
      expect(selected, 'pending');
    });
  });

  group('ZoneBarChart', () {
    testWidgets('renders one bar label per zone', (tester) async {
      await tester.pumpApp(
        const SizedBox(
          width: 400,
          child: ZoneBarChart(values: [MapEntry('Z1', 3), MapEntry('Z2', 0), MapEntry('Z3', 5)]),
        ),
      );
      expect(find.text('Z1'), findsOneWidget);
      expect(find.text('Z3'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });
  });

  group('AsyncValueView', () {
    testWidgets('shows AppFailure message on error', (tester) async {
      await tester.pumpApp(
        AsyncValueView<int>(
          value: const AsyncError<int>('raw error', StackTrace.empty),
          data: (v) => Text('$v'),
          onRetry: () {},
        ),
      );
      expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('shows data', (tester) async {
      await tester.pumpApp(AsyncValueView<int>(value: const AsyncData(7), data: (v) => Text('value $v')));
      expect(find.text('value 7'), findsOneWidget);
    });
  });
}

String? _required(String? v) => (v == null || v.isEmpty) ? 'Required' : null;
