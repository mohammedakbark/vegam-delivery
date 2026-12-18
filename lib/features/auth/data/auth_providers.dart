import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/network/supabase_providers.dart';
import 'package:vegham_delivery/features/auth/data/supabase_auth_repository.dart';
import 'package:vegham_delivery/features/auth/domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(ref.watch(supabaseClientProvider)),
);
