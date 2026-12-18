import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vegham_delivery/core/config/app_flavor.dart';
import 'package:vegham_delivery/core/config/env.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/core/storage/secure_session_storage.dart';
import 'package:vegham_delivery/core/utils/app_logger.dart';

/// Shared start-up for both apps (ADR-0001): config check, global error hooks,
/// Supabase init, then the app inside a ProviderScope.
Future<void> bootstrap(AppFlavor flavor, Widget Function() appBuilder) async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    AppLogger.error('Flutter error', details.exception, details.stack);
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Uncaught error', error, stack);
    return true;
  };

  Env.ensureConfigured();
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
    // Mobile: tokens in the platform keystore. Web: default (localStorage).
    authOptions: FlutterAuthClientOptions(localStorage: kIsWeb ? null : SecureSessionStorage()),
  );
  AppLogger.info('${flavor.appName} started');

  runApp(
    ProviderScope(
      // Riverpod 3 retries failed providers automatically. Retry only
      // transient network failures; permission/validation errors won't fix themselves.
      retry: (retryCount, error) =>
          (error is NetworkFailure && retryCount < 3) ? Duration(seconds: 1 << retryCount) : null,
      child: appBuilder(),
    ),
  );
}
