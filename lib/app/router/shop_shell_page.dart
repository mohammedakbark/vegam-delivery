import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';

/// Bottom-navigation shell of the shop app (keeps each tab's state).
class ShopShellPage extends StatelessWidget {
  const ShopShellPage({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
        items: const [
          AppBottomNavItem(label: 'Home', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
          AppBottomNavItem(
            label: 'Products',
            icon: Icons.inventory_2_outlined,
            selectedIcon: Icons.inventory_2_rounded,
          ),
          AppBottomNavItem(label: 'Profile', icon: Icons.storefront_outlined, selectedIcon: Icons.storefront_rounded),
        ],
      ),
    );
  }
}
