import 'dart:io';

/// Loads `tool/.env` (KEY=VALUE lines, git-ignored) for local tool scripts.
///
/// Required keys:
/// - SUPABASE_URL
/// - SUPABASE_ANON_KEY          (security_check.dart)
/// - SUPABASE_SERVICE_ROLE_KEY  (seed.dart only, NEVER shipped in the apps)
Map<String, String> loadToolEnv() {
  final file = File('tool/.env');
  if (!file.existsSync()) {
    stderr.writeln(
      'Missing tool/.env. Copy tool/.env.example to tool/.env and fill it in.',
    );
    exit(64);
  }
  final env = <String, String>{};
  for (final raw in file.readAsLinesSync()) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final eq = line.indexOf('=');
    if (eq <= 0) continue;
    env[line.substring(0, eq).trim()] = line.substring(eq + 1).trim();
  }
  return env;
}

String requireKey(Map<String, String> env, String key) {
  final value = env[key];
  if (value == null || value.isEmpty || value.startsWith('YOUR-')) {
    stderr.writeln('tool/.env is missing $key');
    exit(64);
  }
  return value;
}
