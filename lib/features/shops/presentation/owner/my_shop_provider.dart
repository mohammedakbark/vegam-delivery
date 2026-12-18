import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/features/auth/presentation/shared/auth_providers.dart';
import 'package:vegham_delivery/features/shops/data/shop_providers.dart';
import 'package:vegham_delivery/features/shops/domain/shop.dart';

/// The signed-in owner's shop, live (null = not registered yet).
/// Drives the shop app's routing: register → pending/rejected/deactivated → app.
/// Rebuilds (and re-subscribes) when the signed-in user changes.
final myShopProvider = StreamProvider<Shop?>((ref) {
  final user = ref.watch(currentUserProvider.select((value) => value.value));
  if (user == null || !user.isShopOwner) return Stream.value(null);
  return ref.watch(shopRepositoryProvider).watchMyShop();
});
