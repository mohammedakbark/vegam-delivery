import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/core/utils/app_logger.dart';

/// Runs [action] and converts ANY thrown error into an [AppFailure], keeping
/// the original stack trace. Every repository method goes through this.
Future<T> guard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on Object catch (error, stackTrace) {
    final failure = mapError(error);
    if (failure is UnknownFailure) {
      AppLogger.error('Unexpected error', error, stackTrace);
    }
    Error.throwWithStackTrace(failure, stackTrace);
  }
}

/// Maps Supabase / platform errors to user-safe [AppFailure]s.
AppFailure mapError(Object error) => switch (error) {
  AppFailure() => error,
  AuthRetryableFetchException() => NetworkFailure(cause: error),
  AuthException() => _mapAuth(error),
  PostgrestException() => _mapPostgrest(error),
  StorageException() => _mapStorage(error),
  TimeoutException() => NetworkFailure(cause: error),
  _ when _looksLikeNetworkError(error) => NetworkFailure(cause: error),
  _ => UnknownFailure(cause: error),
};

AppFailure _mapAuth(AuthException e) {
  final code = e.code ?? '';
  final message = e.message.toLowerCase();
  if (code == 'invalid_credentials' || message.contains('invalid login credentials')) {
    return AuthFailure('Incorrect email or password.', cause: e);
  }
  if (code == 'user_already_exists' || code == 'email_exists' || message.contains('already registered')) {
    return AuthFailure(
      'An account with this email already exists. Please sign in.',
      cause: e,
    );
  }
  if (code == 'weak_password' || e is AuthWeakPasswordException) {
    return AuthFailure(
      'Password is too weak. Use at least 8 characters with letters and numbers.',
      cause: e,
    );
  }
  if (code == 'email_not_confirmed') {
    return AuthFailure(
      'Please confirm your email address before signing in.',
      cause: e,
    );
  }
  if (code == 'over_request_rate_limit' || code == 'over_email_send_rate_limit' || e.statusCode == '429') {
    return AuthFailure(
      'Too many attempts. Please wait a minute and try again.',
      cause: e,
    );
  }
  if (code == 'email_address_invalid') {
    return AuthFailure('Please enter a valid email address.', cause: e);
  }
  if (code == 'session_not_found' || code == 'refresh_token_not_found') {
    return AuthFailure(
      'Your session has expired. Please sign in again.',
      cause: e,
    );
  }
  return AuthFailure(e.message, cause: e);
}

AppFailure _mapPostgrest(PostgrestException e) {
  switch (e.code) {
    case '42501': // insufficient_privilege: RLS policy or guard trigger
      return e.message.contains('approval status')
          ? PermissionFailure(message: e.message, cause: e)
          : PermissionFailure(cause: e);
    case '23505': // unique_violation
      if (e.message.contains('shops_owner_id_key')) {
        return ValidationFailure(
          'You have already registered a shop.',
          cause: e,
        );
      }
      return ValidationFailure('This record already exists.', cause: e);
    case '23514': // check_violation: DB-side validation (mirrors the form validators)
    case '23502': // not_null_violation
    case '22P02': // invalid_text_representation
      return ValidationFailure(
        'Some details are invalid. Please review the form and try again.',
        cause: e,
      );
    case '23503': // foreign_key_violation
      return ValidationFailure(
        'A related record no longer exists. Please refresh.',
        cause: e,
      );
    case 'PGRST116': // .single() found no row (missing, or hidden by RLS)
      return NotFoundFailure(cause: e);
  }
  if (_looksLikeNetworkError(e)) return NetworkFailure(cause: e);
  return UnknownFailure(cause: e);
}

AppFailure _mapStorage(StorageException e) {
  final message = e.message.toLowerCase();
  if (e.statusCode == '413' || message.contains('maximum allowed size') || message.contains('too large')) {
    return StorageFailure(
      'Image is too large. Please choose one under 5 MB.',
      cause: e,
    );
  }
  if (e.statusCode == '415' || message.contains('mime type')) {
    return StorageFailure(
      'Unsupported image type. Use JPG, PNG or WebP.',
      cause: e,
    );
  }
  if (e.statusCode == '403' || message.contains('row-level security') || message.contains('unauthorized')) {
    return PermissionFailure(cause: e);
  }
  return StorageFailure('Image upload failed. Please try again.', cause: e);
}

bool _looksLikeNetworkError(Object error) {
  final text = error.toString();
  const markers = [
    'SocketException',
    'Failed host lookup',
    'ClientException',
    'XMLHttpRequest error',
    'Connection refused',
    'Connection closed',
    'Network is unreachable',
    'HandshakeException',
    'Failed to fetch',
  ];
  return markers.any(text.contains);
}
