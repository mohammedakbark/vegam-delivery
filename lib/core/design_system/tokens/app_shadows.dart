import 'package:flutter/widgets.dart';

/// A single soft elevation level (premium, not "material" heavy).
abstract final class AppShadows {
  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x0F10241A), blurRadius: 24, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x1A10241A), blurRadius: 32, offset: Offset(0, 12)),
  ];
}
