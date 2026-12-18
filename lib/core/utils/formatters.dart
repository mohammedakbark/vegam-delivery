import 'package:intl/intl.dart';
import 'package:vegham_delivery/core/constants/product_unit.dart';

/// Display formatting (₹ prices, quantities, dates, phone numbers).
abstract final class Formatters {
  static final NumberFormat _rupeeWhole = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );
  static final NumberFormat _rupeeDecimal = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
  );
  static final NumberFormat _count = NumberFormat.decimalPattern('en_IN');
  static final DateFormat _date = DateFormat('d MMM yyyy');
  static final DateFormat _dateTime = DateFormat('d MMM yyyy, h:mm a');

  /// ₹1,250 or ₹62.50 (decimals only when needed).
  static String rupees(double amount) =>
      amount == amount.roundToDouble() ? _rupeeWhole.format(amount) : _rupeeDecimal.format(amount);

  /// "₹68 / kg"
  static String pricePerUnit(double amount, ProductUnit unit) => '${rupees(amount)} / ${unit.short}';

  /// "12 kg", "2.5 L", "750 g"
  static String quantity(double qty, ProductUnit unit) => '${trimNumber(qty)} ${unit.short}';

  /// 12.0 → "12", 2.50 → "2.5"
  static String trimNumber(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toString();

  static String count(int value) => _count.format(value);

  static String date(DateTime value) => _date.format(value);

  static String dateTime(DateTime value) => _dateTime.format(value);

  /// "+91 98470 12345"
  static String mobile(String e164) {
    final digits = e164.replaceFirst('+91', '');
    if (digits.length != 10) return e164;
    return '+91 ${digits.substring(0, 5)} ${digits.substring(5)}';
  }

  /// 10-digit national number → E.164.
  static String toE164(String nationalNumber) => '+91${nationalNumber.replaceAll(' ', '')}';

  /// E.164 → 10-digit national number (for editing).
  static String toNational(String e164) => e164.replaceFirst('+91', '');

  /// "9.98160, 76.28080"
  static String coordinates(double lat, double lng) => '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
}
