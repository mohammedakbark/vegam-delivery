/// Every error that crosses a repository boundary is one of these, with a
/// message that is safe to show to the user. Raw exceptions never reach the UI.
sealed class AppFailure implements Exception {
  const AppFailure(this.message, {this.cause});

  final String message;

  /// Original error, for logging only.
  final Object? cause;

  @override
  String toString() => 'AppFailure: $message';
}

/// No connection / timeout.
final class NetworkFailure extends AppFailure {
  const NetworkFailure({
    String message = 'No internet connection. Please check your network and try again.',
    Object? cause,
  }) : super(message, cause: cause);
}

/// Wrong credentials, expired session, account problems.
final class AuthFailure extends AppFailure {
  const AuthFailure(super.message, {super.cause});
}

/// The server refused the action (RLS / guard trigger / role gate).
final class PermissionFailure extends AppFailure {
  const PermissionFailure({
    String message = "You don't have permission to do that.",
    Object? cause,
  }) : super(message, cause: cause);
}

/// Data rejected by a constraint (invalid value, duplicate, ...).
final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, {super.cause});
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure({
    String message = 'The requested item was not found.',
    Object? cause,
  }) : super(message, cause: cause);
}

/// Image upload / storage problems.
final class StorageFailure extends AppFailure {
  const StorageFailure(super.message, {super.cause});
}

/// Device location problems (GPS off, permission denied, ...).
final class LocationFailure extends AppFailure {
  const LocationFailure(super.message, {required this.reason, super.cause});

  final LocationFailureReason reason;
}

enum LocationFailureReason {
  serviceDisabled,
  denied,
  deniedForever,
  unavailable,
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure({
    String message = 'Something went wrong. Please try again.',
    Object? cause,
  }) : super(message, cause: cause);
}
