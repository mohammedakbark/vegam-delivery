import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/app/splash_page.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/features/auth/presentation/shared/auth_providers.dart';
import 'package:vegham_delivery/features/shops/presentation/owner/my_shop_provider.dart';

/// Shown while the owner's session/shop are loading, or when that failed.
class ShopGatePage extends ConsumerWidget {
  const ShopGatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(myShopProvider);
    if (!shop.hasError) return const SplashPage();
    return SplashPage(
      errorMessage: AsyncValueView.messageFor(shop.error!),
      onRetry: () => ref.invalidate(myShopProvider),
      onSignOut: () => ref.read(authControllerProvider.notifier).signOut(),
    );
  }
}
