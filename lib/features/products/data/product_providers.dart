import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/network/supabase_providers.dart';
import 'package:vegham_delivery/features/products/data/supabase_product_repository.dart';
import 'package:vegham_delivery/features/products/domain/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => SupabaseProductRepository(ref.watch(supabaseClientProvider)),
);
