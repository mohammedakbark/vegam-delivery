import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/auth/presentation/shared/auth_providers.dart';
import 'package:vegham_delivery/features/dashboard/presentation/admin/dashboard_providers.dart';

/// Connects the [AdminShell] layout to routing, the signed-in user and the
/// live pending-approvals badge.
class AdminShellPage extends ConsumerWidget {
  const AdminShellPage({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  static const List<String> _destinations = [AdminRoutes.dashboard, AdminRoutes.shops];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final email = ref.watch(currentUserProvider.select((u) => u.value?.email ?? ''));
    final pending = ref.watch(dashboardStatsProvider.select((s) => s.value?.pendingShops));
    final selected = location.startsWith(AdminRoutes.shops) ? 1 : 0;

    return AdminShell(
      selectedIndex: selected,
      userEmail: email,
      onSelect: (i) => context.go(_destinations[i]),
      onSignOut: () => ref.read(authControllerProvider.notifier).signOut(),
      items: [
        const AdminNavItem(
          label: 'Dashboard',
          icon: Icons.space_dashboard_outlined,
          selectedIcon: Icons.space_dashboard_rounded,
        ),
        AdminNavItem(
          label: 'Shops',
          icon: Icons.storefront_outlined,
          selectedIcon: Icons.storefront_rounded,
          badge: pending,
        ),
      ],
      child: child,
    );
  }
}
