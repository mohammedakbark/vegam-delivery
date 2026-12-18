import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/router_refresh.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/app/router/shop_shell_page.dart';
import 'package:vegham_delivery/app/shop_gate_page.dart';
import 'package:vegham_delivery/features/auth/data/auth_providers.dart';
import 'package:vegham_delivery/features/auth/presentation/owner/owner_auth_page.dart';
import 'package:vegham_delivery/features/auth/presentation/owner/owner_profile_page.dart';
import 'package:vegham_delivery/features/auth/presentation/shared/auth_providers.dart';
import 'package:vegham_delivery/features/products/presentation/owner/product_form_page.dart';
import 'package:vegham_delivery/features/products/presentation/owner/product_list_page.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/my_shop_provider.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/owner_home_page.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/shop_registration_page.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/shop_status_page.dart';

final shopRouterProvider = Provider<GoRouter>((ref) {
  final refresh = RouterRefresh();
  ref
    ..listen(currentUserProvider, (_, next) {
      final user = next.value;
      if (user != null && !user.isShopOwner) ref.read(authRepositoryProvider).signOut().ignore();
      refresh.refresh();
    })
    ..listen(myShopProvider, (_, _) => refresh.refresh());

  final router = GoRouter(
    initialLocation: ShopRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => _redirect(ref, state.matchedLocation),
    routes: [
      GoRoute(path: ShopRoutes.splash, builder: (_, _) => const ShopGatePage()),
      GoRoute(
        path: ShopRoutes.login,
        builder: (_, _) => const OwnerAuthPage(mode: OwnerAuthMode.signIn),
      ),
      GoRoute(
        path: ShopRoutes.signup,
        builder: (_, _) => const OwnerAuthPage(mode: OwnerAuthMode.signUp),
      ),
      GoRoute(path: ShopRoutes.register, builder: (_, _) => const ShopRegistrationPage()),
      GoRoute(path: ShopRoutes.status, builder: (_, _) => const ShopStatusPage()),
      GoRoute(path: ShopRoutes.newProduct, builder: (_, _) => const ProductFormPage()),
      GoRoute(
        path: '/products/:id/edit',
        builder: (_, state) => ProductFormPage(productId: state.pathParameters['id']),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) => ShopShellPage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: ShopRoutes.home, builder: (_, _) => const OwnerHomePage())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: ShopRoutes.products, builder: (_, _) => const ProductListPage())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: ShopRoutes.profile, builder: (_, _) => const OwnerProfilePage())],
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

/// The owner journey as a state machine:
///   signed out → login/signup
///   no shop    → register
///   pending / rejected / deactivated → status
///   approved + active → app (home, products, profile)
String? _redirect(Ref ref, String location) {
  final auth = ref.read(currentUserProvider);
  if (!auth.hasValue && !auth.hasError) return _stay(location, ShopRoutes.splash);

  final user = auth.value;
  final atAuth = location == ShopRoutes.login || location == ShopRoutes.signup;
  if (user == null || !user.isShopOwner) return atAuth ? null : ShopRoutes.login;

  final shopState = ref.read(myShopProvider);
  if (!shopState.hasValue) return _stay(location, ShopRoutes.splash); // loading or error → gate
  final shop = shopState.value;
  if (shop == null) return _stay(location, ShopRoutes.register);
  if (!shop.isLive) return _stay(location, ShopRoutes.status);

  const onboarding = {ShopRoutes.splash, ShopRoutes.login, ShopRoutes.signup, ShopRoutes.register, ShopRoutes.status};
  return onboarding.contains(location) ? ShopRoutes.home : null;
}

String? _stay(String location, String target) => location == target ? null : target;
