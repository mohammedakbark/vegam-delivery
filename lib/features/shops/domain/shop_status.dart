/// Approval workflow state. Mirrors the Postgres enum `public.shop_status`.
enum ShopStatus {
  pending('pending', 'Pending'),
  approved('approved', 'Approved'),
  rejected('rejected', 'Rejected')
  ;

  const ShopStatus(this.value, this.label);

  final String value;
  final String label;

  static ShopStatus fromValue(String value) => values.firstWhere(
    (s) => s.value == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown shop status'),
  );
}
