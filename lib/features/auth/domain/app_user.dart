import 'package:meta/meta.dart';

/// Role from `public.profiles.role` (server-assigned, never client-chosen).
enum UserRole {
  admin('admin'),
  shopOwner('shop_owner')
  ;

  const UserRole(this.value);

  final String value;

  static UserRole fromValue(String value) => values.firstWhere(
    (r) => r.value == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown role'),
  );
}

/// The signed-in user with their role.
@immutable
class AppUser {
  const AppUser({required this.id, required this.email, required this.role});

  final String id;
  final String email;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;
  bool get isShopOwner => role == UserRole.shopOwner;

  @override
  bool operator ==(Object other) => other is AppUser && other.id == id && other.email == email && other.role == role;

  @override
  int get hashCode => Object.hash(id, email, role);

  @override
  String toString() => 'AppUser($email, ${role.value})';
}
