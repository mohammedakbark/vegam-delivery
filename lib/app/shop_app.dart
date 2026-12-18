import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/app/router/shop_router.dart';
import 'package:vegham_delivery/core/config/app_flavor.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';

class ShopApp extends ConsumerWidget {
  const ShopApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Light status-bar icons over the green header.
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: MaterialApp.router(
        title: AppFlavor.shop.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: ref.watch(shopRouterProvider),
      ),
    );
  }
}
