import 'dart:math';

class Utils {
  /// Calculates the distance between two geographic points using the Haversine formula
  /// Returns distance in meters
  static double haversineDistance(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const double earthRadius = 6371000; // Earth's radius in meters

    // Convert degrees to radians
    double lat1Rad = _degreesToRadians(lat1);
    double lng1Rad = _degreesToRadians(lng1);
    double lat2Rad = _degreesToRadians(lat2);
    double lng2Rad = _degreesToRadians(lng2);

    // Haversine formula
    double deltaLat = lat2Rad - lat1Rad;
    double deltaLng = lng2Rad - lng1Rad;

    double a =
        sin(deltaLat / 2) * sin(deltaLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(deltaLng / 2) * sin(deltaLng / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }

  /// Formats distance for display
  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)}m';
    } else {
      return '${(meters / 1000).toStringAsFixed(1)}km';
    }
  }

  /// Generates a random location within radius for demo purposes
  static Map<String, double> generateRandomLocationWithinRadius(
    double centerLat,
    double centerLng,
    double radiusMeters,
  ) {
    const double earthRadius = 6371000;

    // Random distance within radius
    double distance = Random().nextDouble() * radiusMeters;

    // Random bearing
    double bearing = Random().nextDouble() * 2 * pi;

    // Calculate new coordinates
    double angularDistance = distance / earthRadius;
    double lat1 = _degreesToRadians(centerLat);
    double lng1 = _degreesToRadians(centerLng);

    double lat2 = asin(
      sin(lat1) * cos(angularDistance) +
          cos(lat1) * sin(angularDistance) * cos(bearing),
    );

    double lng2 =
        lng1 +
        atan2(
          sin(bearing) * sin(angularDistance) * cos(lat1),
          cos(angularDistance) - sin(lat1) * sin(lat2),
        );

    return {
      'latitude': _radiansToDegrees(lat2),
      'longitude': _radiansToDegrees(lng2),
    };
  }

  static double _radiansToDegrees(double radians) {
    return radians * (180 / pi);
  }
}
