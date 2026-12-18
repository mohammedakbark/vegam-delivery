import 'package:vegham_delivery/app/shop_app.dart';
import 'package:vegham_delivery/bootstrap.dart';
import 'package:vegham_delivery/core/config/app_flavor.dart';

/// Shop owner app (Android).
/// flutter run -t lib/main_shop.dart --dart-define-from-file=env.json
Future<void> main() => bootstrap(AppFlavor.shop, ShopApp.new);
