import 'dart:developer' as developer;

/// Thin logging facade. In a production app this is where Crashlytics/Sentry
/// would be wired. Never log secrets, tokens or personal data.
abstract final class AppLogger {
  static void info(String message) => developer.log(message, name: 'vegham');

  static void warn(String message, [Object? error]) => developer.log(message, name: 'vegham', level: 900, error: error);

  static void error(String message, Object error, [StackTrace? stackTrace]) => developer.log(
    message,
    name: 'vegham',
    level: 1000,
    error: error,
    stackTrace: stackTrace,
  );
}
