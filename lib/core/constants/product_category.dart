/// Product categories. `value` must match the CHECK constraint on `products.category`.
enum ProductCategory {
  vegetables('vegetables', 'Vegetables'),
  fruits('fruits', 'Fruits'),
  dairyEggs('dairy_eggs', 'Dairy & Eggs'),
  meatFish('meat_fish', 'Meat & Fish'),
  bakery('bakery', 'Bakery'),
  beverages('beverages', 'Beverages'),
  snacks('snacks', 'Snacks'),
  staples('staples', 'Staples & Grains'),
  personalCare('personal_care', 'Personal Care'),
  household('household', 'Household'),
  medicines('medicines', 'Medicines'),
  other('other', 'Other')
  ;

  const ProductCategory(this.value, this.label);

  final String value;
  final String label;

  static ProductCategory fromValue(String value) => values.firstWhere(
    (c) => c.value == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown product category'),
  );
}
