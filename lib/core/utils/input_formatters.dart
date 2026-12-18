import 'package:flutter/services.dart';

/// Reusable keyboard input restrictions (validation still runs on submit).
abstract final class AppInputFormatters {
  /// Digits only, max [length] (e.g. a 10-digit mobile number).
  static List<TextInputFormatter> digits({int? length}) => [
    FilteringTextInputFormatter.digitsOnly,
    if (length != null) LengthLimitingTextInputFormatter(length),
  ];

  /// Non-negative decimal with at most 2 fraction digits (prices, quantity).
  static List<TextInputFormatter> decimal() => [
    FilteringTextInputFormatter.allow(RegExp(r'^\d{0,7}(\.\d{0,2})?')),
  ];

  /// Signed decimal for coordinates.
  static List<TextInputFormatter> coordinate() => [
    FilteringTextInputFormatter.allow(RegExp(r'^-?\d{0,3}(\.\d{0,7})?')),
  ];
}
