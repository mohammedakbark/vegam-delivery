import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vegham_delivery/core/design_system/theme/app_theme.dart';

extension PumpApp on WidgetTester {
  /// Pumps [child] inside a themed MaterialApp + Scaffold.
  Future<void> pumpApp(Widget child) => pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}
