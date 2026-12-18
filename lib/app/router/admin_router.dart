import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/admin_shell_page.dart';
import 'package:vegham_delivery/app/router/router_refresh.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/app/splash_page.dart';
import 'package:vegham_delivery/features/auth/data/auth_providers.dart';
import 'package:vegham_delivery/features/auth/presentation/admin/admin_login_page.dart';
import 'package:vegham_delivery/features/auth/presentation/shared/auth_providers.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/dashboard_page.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_detail_page.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shop_form_page.dart';
import 'package:vegham_delivery/features/shops/presentation/admin/shops_list_page.dart';

final adminRouterProvider = Provider<GoRouter>((ref) {
  final refresh = RouterRefresh();
  ref.listen(currentUserProvider, (_, next) {
    // A restored session that isn't an admin is signed out (UX gate; RLS is the real guard).
    final user = next.value;
    if (user != null && !user.isAdmin) ref.read(authRepositoryProvider).signOut().ignore();
    refresh.refresh();
  });

  final router = GoRouter(
    initialLocation: AdminRoutes.dashboard,
    refreshListenable: refresh,
    redirect: (context, state) => _redirect(ref, state),
    routes: [
      GoRoute(path: AdminRoutes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: AdminRoutes.login, builder: (_, _) => const AdminLoginPage()),
      ShellRoute(
        builder: (context, state, child) => AdminShellPage(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(path: AdminRoutes.dashboard, pageBuilder: (_, state) => _fade(state, const DashboardPage())),
          GoRoute(
            path: AdminRoutes.shops,
            pageBuilder: (_, state) => _fade(state, const ShopsListPage()),
            routes: [
              GoRoute(path: 'new', pageBuilder: (_, state) => _fade(state, const ShopFormPage())),
              GoRoute(
                path: ':id',
                pageBuilder: (_, state) => _fade(state, ShopDetailPage(shopId: state.pathParameters['id']!)),
                routes: [
                  GoRoute(
                    path: 'edit',
                    pageBuilder: (_, state) => _fade(state, ShopFormPage(shopId: state.pathParameters['id'])),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

/// Admins only. Unknown/loading auth → splash (remembering the deep link,
/// useful on web refresh); signed out or not admin → login.
String? _redirect(Ref ref, GoRouterState state) {
  final auth = ref.read(currentUserProvider);
  final location = state.matchedLocation;
  final from = state.uri.queryParameters['from'];

  if (!auth.hasValue && !auth.hasError) {
    return location == AdminRoutes.splash
        ? null
        : '${AdminRoutes.splash}?from=${Uri.encodeComponent(state.uri.toString())}';
  }
  final isAdmin = auth.value?.isAdmin ?? false;
  if (!isAdmin) {
    if (location == AdminRoutes.login) return null;
    return from != null ? '${AdminRoutes.login}?from=${Uri.encodeComponent(from)}' : AdminRoutes.login;
  }
  if (location == AdminRoutes.login || location == AdminRoutes.splash) {
    return (from != null && from.startsWith('/') && !from.startsWith(AdminRoutes.login)) ? from : AdminRoutes.dashboard;
  }
  return null;
}

CustomTransitionPage<void> _fade(GoRouterState state, Widget child) => CustomTransitionPage<void>(
  key: state.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 180),
  transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
);
