import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/app/router/admin_router.dart';
import 'package:vegham_delivery/core/config/app_flavor.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';

class AdminApp extends ConsumerWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: AppFlavor.admin.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: ref.watch(adminRouterProvider),
    );
  }
}
