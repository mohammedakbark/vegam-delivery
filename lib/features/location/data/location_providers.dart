import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/features/location/data/geolocator_location_repository.dart';
import 'package:vegham_delivery/features/location/domain/location_repository.dart';

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => GeolocatorLocationRepository(),
);
