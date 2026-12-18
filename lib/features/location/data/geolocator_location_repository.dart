import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/features/location/domain/geo_point.dart';
import 'package:vegham_delivery/features/location/domain/location_repository.dart';

class GeolocatorLocationRepository implements LocationRepository {
  @override
  Future<GeoPoint> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(
        'Location is turned off. Turn on GPS to capture your shop location.',
        reason: LocationFailureReason.serviceDisabled,
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(
        'Location permission is needed to capture your shop location.',
        reason: LocationFailureReason.denied,
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
        'Location permission is blocked. Enable it in Settings to continue.',
        reason: LocationFailureReason.deniedForever,
      );
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return GeoPoint(
        position.latitude,
        position.longitude,
        accuracyMeters: position.accuracy,
      );
    } on TimeoutException catch (error) {
      throw LocationFailure(
        'Could not get a GPS fix. Move near a window or outdoors and try again.',
        reason: LocationFailureReason.unavailable,
        cause: error,
      );
    } on Object catch (error) {
      throw LocationFailure(
        'Could not read your location. Please try again.',
        reason: LocationFailureReason.unavailable,
        cause: error,
      );
    }
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
