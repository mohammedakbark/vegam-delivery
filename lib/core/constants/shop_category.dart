/// Shop categories. `value` must match the CHECK constraint on `shops.category`.
enum ShopCategory {
  grocery('grocery', 'Grocery'),
  fruitsVegetables('fruits_vegetables', 'Fruits & Vegetables'),
  meatFish('meat_fish', 'Meat & Fish'),
  bakery('bakery', 'Bakery'),
  dairy('dairy', 'Dairy'),
  restaurant('restaurant', 'Restaurant'),
  pharmacy('pharmacy', 'Pharmacy'),
  generalStore('general_store', 'General Store')
  ;

  const ShopCategory(this.value, this.label);

  final String value;
  final String label;

  static ShopCategory fromValue(String value) => values.firstWhere(
    (c) => c.value == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown shop category'),
  );
}
