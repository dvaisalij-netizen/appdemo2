import 'dart:math' as math;

/// Returns the great-circle distance in kilometres between two coordinates.
double distanceKmBetween(
  double startLatitude,
  double startLongitude,
  double endLatitude,
  double endLongitude,
) {
  const earthRadiusKm = 6371.0;
  final lat1 = startLatitude * math.pi / 180;
  final lat2 = endLatitude * math.pi / 180;
  final deltaLat = (endLatitude - startLatitude) * math.pi / 180;
  final deltaLng = (endLongitude - startLongitude) * math.pi / 180;

  final a =
      math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
      math.cos(lat1) *
          math.cos(lat2) *
          math.sin(deltaLng / 2) *
          math.sin(deltaLng / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadiusKm * c;
}

String formatDistance(double? kilometres) {
  if (kilometres == null) return '';
  if (kilometres < 1) {
    return '${(kilometres * 1000).round()} m away';
  }
  return '${kilometres.toStringAsFixed(1)} km away';
}
