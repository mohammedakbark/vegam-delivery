/// Delivery zones 1–6 (CHECK constraint on `shops.zone`).
abstract final class DeliveryZone {
  static const int min = 1;
  static const int max = 6;
  static const List<int> all = [1, 2, 3, 4, 5, 6];

  static String label(int zone) => 'Zone $zone';

  static bool isValid(int zone) => zone >= min && zone <= max;
}
