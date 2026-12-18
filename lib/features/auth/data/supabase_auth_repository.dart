import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/core/errors/error_mapper.dart';
import 'package:vegham_delivery/features/auth/domain/app_user.dart';
import 'package:vegham_delivery/features/auth/domain/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  // Events that don't change who is signed in (avoid needless profile reloads).
  static const Set<AuthChangeEvent> _ignoredEvents = {
    AuthChangeEvent.initialSession,
    AuthChangeEvent.tokenRefreshed,
    AuthChangeEvent.userUpdated,
    AuthChangeEvent.mfaChallengeVerified,
  };

  @override
  Stream<AppUser?> watchCurrentUser() => _watch().distinct();

  Stream<AppUser?> _watch() async* {
    yield await guard(() => _loadAppUser(_client.auth.currentUser));
    yield* _client.auth.onAuthStateChange
        .where((state) => !_ignoredEvents.contains(state.event))
        .asyncMap((state) => guard(() => _loadAppUser(state.session?.user)));
  }

  @override
  Future<AppUser> signIn({required String email, required String password}) => guard(() async {
    final res = await _client.auth.signInWithPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
    return (await _loadAppUser(res.user))!;
  });

  @override
  Future<AppUser> signUp({required String email, required String password}) => guard(() async {
    final res = await _client.auth.signUp(
      email: email.trim().toLowerCase(),
      password: password,
    );
    if (res.session == null) {
      // Project has "Confirm email" enabled.
      throw const AuthFailure(
        'Account created. Please confirm your email, then sign in.',
      );
    }
    return (await _loadAppUser(res.user))!;
  });

  @override
  Future<void> signOut() => guard(_client.auth.signOut);

  /// Reads the server-assigned role from `profiles` (RLS: own row only).
  Future<AppUser?> _loadAppUser(User? user) async {
    if (user == null) return null;
    final row = await _client.from('profiles').select('role').eq('id', user.id).single();
    return AppUser(
      id: user.id,
      email: user.email ?? '',
      role: UserRole.fromValue(row['role'] as String),
    );
  }
}
