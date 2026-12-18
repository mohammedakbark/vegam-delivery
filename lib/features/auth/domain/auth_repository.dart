import 'package:vegham_delivery/features/auth/domain/app_user.dart';

/// Authentication. Implementations throw `AppFailure` on error.
abstract interface class AuthRepository {
  /// Emits the current user (with role) and every change; null when signed out.
  Stream<AppUser?> watchCurrentUser();

  Future<AppUser> signIn({required String email, required String password});

  /// Creates a shop-owner account (the role is assigned by the server).
  Future<AppUser> signUp({required String email, required String password});

  Future<void> signOut();
}
