import 'package:vegham_delivery/features/location/domain/geo_point.dart';

/// Device location. Throws `LocationFailure` with a precise reason.
abstract interface class LocationRepository {
  Future<GeoPoint> currentPosition();

  /// For `deniedForever`: lets the user fix permissions.
  Future<void> openAppSettings();

  /// For `serviceDisabled`: opens the GPS toggle.
  Future<void> openLocationSettings();
}
