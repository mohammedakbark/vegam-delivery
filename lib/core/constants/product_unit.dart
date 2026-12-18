/// Selling units. `value` must match the CHECK constraint on `products.unit`.
enum ProductUnit {
  kg('kg', 'Kilogram', 'kg'),
  gram('gram', 'Gram', 'g'),
  litre('litre', 'Litre', 'L'),
  ml('ml', 'Millilitre', 'ml'),
  piece('piece', 'Piece', 'pc'),
  dozen('dozen', 'Dozen', 'dozen'),
  packet('packet', 'Packet', 'pkt')
  ;

  const ProductUnit(this.value, this.label, this.short);

  final String value;
  final String label;

  /// Compact form for prices, e.g. "₹68 / kg".
  final String short;

  static ProductUnit fromValue(String value) => values.firstWhere(
    (u) => u.value == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown unit'),
  );
}
