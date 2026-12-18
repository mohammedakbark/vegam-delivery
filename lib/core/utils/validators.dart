import 'package:vegham_delivery/core/constants/delivery_zone.dart';

/// Form validators. Each returns `null` when valid, or a user-facing message.
///
/// These MIRROR the CHECK constraints in
/// `supabase/migrations/20261218100000_init_schema.sql`. The database is the
/// source of truth; these give instant feedback. Change both together.
abstract final class Validators {
  static final RegExp _email = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _indianMobile = RegExp(r'^[6-9]\d{9}$');
  static final RegExp _personName = RegExp(r"^[A-Za-z][A-Za-z .'-]*$");
  static final RegExp _decimal2 = RegExp(r'^\d+(\.\d{1,2})?$');
  static final RegExp _hasLetter = RegExp('[A-Za-z]');
  static final RegExp _hasDigit = RegExp(r'\d');

  static const double maxAmount = 1000000;

  static String? required(String? value, {String field = 'This field'}) =>
      (value == null || value.trim().isEmpty) ? '$field is required' : null;

  static String? personName(String? value, {String field = 'Name'}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$field is required';
    if (v.length < 2) return '$field must be at least 2 characters';
    if (v.length > 80) return '$field must be at most 80 characters';
    if (!_personName.hasMatch(v)) {
      return "$field can contain only letters, spaces and . ' -";
    }
    return null;
  }

  static String? shopName(String? value) => _lengthBetween(value, 'Shop name', 2, 100);

  static String? productName(String? value) => _lengthBetween(value, 'Product name', 2, 100);

  static String? address(String? value) => _lengthBetween(value, 'Address', 10, 300);

  /// Expects the 10-digit national number (the UI shows a fixed +91 prefix).
  static String? indianMobile(String? value) {
    final v = value?.replaceAll(' ', '') ?? '';
    if (v.isEmpty) return 'Mobile number is required';
    if (!_indianMobile.hasMatch(v)) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (v.length > 254 || !_email.hasMatch(v)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Sign-up password policy: ≥ 8 chars with letters and digits
  /// (matches Supabase Auth settings).
  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Use at least 8 characters';
    if (!_hasLetter.hasMatch(v) || !_hasDigit.hasMatch(v)) {
      return 'Use both letters and numbers';
    }
    return null;
  }

  /// Sign-in: only presence is checked (never leak the policy on login).
  static String? password(String? value) => (value == null || value.isEmpty) ? 'Password is required' : null;

  static String? zone(int? value) => (value == null || !DeliveryZone.isValid(value)) ? 'Select a delivery zone' : null;

  static String? latitude(String? value) => _coordinate(value, 'Latitude', 90);

  static String? longitude(String? value) => _coordinate(value, 'Longitude', 180);

  static String? sellingPrice(String? value) {
    final error = _amount(value, 'Selling price');
    if (error != null) return error;
    if (double.parse(value!.trim()) <= 0) {
      return 'Selling price must be greater than 0';
    }
    return null;
  }

  /// Optional; when given it must be > 0 and not above the selling price.
  static String? offerPrice(String? value, {required String? sellingPrice}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final error = _amount(v, 'Offer price');
    if (error != null) return error;
    final offer = double.parse(v);
    if (offer <= 0) return 'Offer price must be greater than 0';
    final selling = double.tryParse(sellingPrice?.trim() ?? '');
    if (selling != null && offer > selling) {
      return 'Offer price cannot exceed selling price';
    }
    return null;
  }

  static String? quantity(String? value) => _amount(value, 'Quantity');

  static String? description(String? value) =>
      (value != null && value.trim().length > 1000) ? 'Description must be at most 1000 characters' : null;

  static String? rejectionReason(String? value) =>
      (value != null && value.trim().length > 300) ? 'Reason must be at most 300 characters' : null;

  // ---------------------------------------------------------------------------

  static String? _lengthBetween(String? value, String field, int min, int max) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$field is required';
    if (v.length < min) return '$field must be at least $min characters';
    if (v.length > max) return '$field must be at most $max characters';
    return null;
  }

  static String? _amount(String? value, String field) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$field is required';
    if (!_decimal2.hasMatch(v)) return 'Enter a valid number (max 2 decimals)';
    if (double.parse(v) > maxAmount) return '$field is too large';
    return null;
  }

  static String? _coordinate(String? value, String field, double limit) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$field is required';
    final parsed = double.tryParse(v);
    if (parsed == null) return 'Enter a valid $field';
    if (parsed < -limit || parsed > limit) {
      return '$field must be between -$limit and $limit';
    }
    return null;
  }
}
