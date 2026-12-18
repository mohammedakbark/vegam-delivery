import 'package:meta/meta.dart';

/// A captured GPS position.
@immutable
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude, {this.accuracyMeters});

  final double latitude;
  final double longitude;

  /// Horizontal accuracy radius, when known.
  final double? accuracyMeters;

  /// Google Maps link for viewing the location.
  Uri get mapsUri => Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '$latitude,$longitude',
  });

  @override
  bool operator ==(Object other) => other is GeoPoint && other.latitude == latitude && other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}
