/// Demo logins created by `tool/seed.dart` and used by `tool/security_check.dart`.
/// Documented in README.md (Test login credentials). Sample data only.
abstract final class DemoAccounts {
  static const domain = 'vegham.test';

  static const admin = DemoAccount('admin@$domain', 'Admin@1234');

  /// Approved and active shop: full product management.
  static const activeOwner = DemoAccount('owner.active@$domain', 'Owner@1234');

  /// Shop awaiting approval.
  static const pendingOwner = DemoAccount(
    'owner.pending@$domain',
    'Owner@1234',
  );

  /// Rejected shop.
  static const rejectedOwner = DemoAccount(
    'owner.rejected@$domain',
    'Owner@1234',
  );

  /// Approved but deactivated by admin.
  static const inactiveOwner = DemoAccount(
    'owner.inactive@$domain',
    'Owner@1234',
  );

  static const List<DemoAccount> all = [
    admin,
    activeOwner,
    pendingOwner,
    rejectedOwner,
    inactiveOwner,
  ];
}

class DemoAccount {
  const DemoAccount(this.email, this.password);
  final String email;
  final String password;
}
