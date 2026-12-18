/// Compile-time configuration, injected with `--dart-define-from-file=env.json`.
///
/// Only PUBLIC values belong here: the Supabase URL and the anon/publishable
/// key (safe to ship because every table is protected by RLS, ADR-0005).
/// The service-role key must never appear in the apps.
abstract final class Env {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Fails fast with a clear message instead of a confusing network error.
  static void ensureConfigured() {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw StateError(
        'Supabase is not configured. Run with '
        '--dart-define-from-file=env.json (see env.example.json).',
      );
    }
  }
}
