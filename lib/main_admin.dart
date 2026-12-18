import 'package:vegham_delivery/app/admin_app.dart';
import 'package:vegham_delivery/bootstrap.dart';
import 'package:vegham_delivery/core/config/app_flavor.dart';

/// Admin panel (Flutter Web).
/// flutter run -d chrome -t lib/main_admin.dart --dart-define-from-file=env.json
Future<void> main() => bootstrap(AppFlavor.admin, AdminApp.new);
