import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/network/supabase_providers.dart';
import 'package:vegham_delivery/features/dashboard/data/supabase_dashboard_repository.dart';
import 'package:vegham_delivery/features/dashboard/domain/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => SupabaseDashboardRepository(ref.watch(supabaseClientProvider)),
);
