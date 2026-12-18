import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/network/supabase_providers.dart';
import 'package:vegham_delivery/features/media/data/supabase_image_repository.dart';
import 'package:vegham_delivery/features/media/domain/image_repository.dart';

final imageRepositoryProvider = Provider<ImageRepository>(
  (ref) => SupabaseImageRepository(ref.watch(supabaseClientProvider)),
);
