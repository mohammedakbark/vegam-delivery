import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/features/auth/data/auth_providers.dart';
import 'package:vegham_delivery/features/auth/domain/app_user.dart';

/// Who is signed in (with role). Drives both routers.
final currentUserProvider = StreamProvider<AppUser?>((ref) => ref.watch(authRepositoryProvider).watchCurrentUser());

/// Sign-in / sign-up / sign-out actions with loading + error state.
final authControllerProvider = AsyncNotifierProvider.autoDispose<AuthController, void>(AuthController.new);

class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Signs in and enforces the app's role (admin app → admins only, shop app
  /// → shop owners only). This is a UX gate; data access is enforced by RLS.
  Future<bool> signIn({required String email, required String password, required UserRole requiredRole}) =>
      _run(() async {
        final repo = ref.read(authRepositoryProvider);
        final user = await repo.signIn(email: email, password: password);
        if (user.role != requiredRole) {
          await repo.signOut();
          throw PermissionFailure(
            message: requiredRole == UserRole.admin
                ? 'This account does not have admin access.'
                : 'Admin accounts cannot use the shop app. Please use the admin panel.',
          );
        }
      });

  Future<bool> signUp({required String email, required String password}) =>
      _run(() => ref.read(authRepositoryProvider).signUp(email: email, password: password));

  Future<bool> signOut() => _run(() => ref.read(authRepositoryProvider).signOut());

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    if (ref.mounted) state = result;
    return !result.hasError;
  }
}
