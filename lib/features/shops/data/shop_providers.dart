import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/network/supabase_providers.dart';
import 'package:vegham_delivery/features/shops/data/supabase_shop_repository.dart';
import 'package:vegham_delivery/features/shops/domain/shop_repository.dart';

final shopRepositoryProvider = Provider<ShopRepository>(
  (ref) => SupabaseShopRepository(ref.watch(supabaseClientProvider)),
);
