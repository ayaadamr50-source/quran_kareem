import 'dart:math' as math;

class QiblaUtils {
  static const double kaabaLat = 21.422487;
  static const double kaabaLng = 39.826206;

  /// Calculates initial great-circle bearing from (lat, lng) to the Kaaba in degrees [0, 360).
  static double calculateQiblaBearing(double latitude, double longitude) {
    final lat1 = _degToRad(latitude);
    final lng1 = _degToRad(longitude);
    final lat2 = _degToRad(kaabaLat);
    final lng2 = _degToRad(kaabaLng);

    final dLng = lng2 - lng1;
    final y = math.sin(dLng);
    final x = math.cos(lat1) * math.tan(lat2) - math.sin(lat1) * math.cos(dLng);

    final bearingRad = math.atan2(y, x);
    return (_radToDeg(bearingRad) + 360.0) % 360.0;
  }

  /// Calculates great-circle distance to the Kaaba in kilometers.
  static double distanceToKaabaKm(double latitude, double longitude) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(kaabaLat - latitude);
    final dLng = _degToRad(kaabaLng - longitude);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(latitude)) *
            math.cos(_degToRad(kaabaLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  /// Returns shortest signed angle difference in degrees [-180, 180].
  static double normalizeDelta(double target, double heading) {
    var diff = (target - heading) % 360.0;
    if (diff > 180.0) diff -= 360.0;
    if (diff < -180.0) diff += 360.0;
    return diff;
  }

  static String directionLabelAr(double bearing) {
    const labels = [
      'الشمال',
      'الشمال الشرقي',
      'الشرق',
      'الجنوب الشرقي',
      'الجنوب',
      'الجنوب الغربي',
      'الغرب',
      'الشمال الغربي',
    ];
    final idx = ((bearing + 22.5) / 45.0).floor() % 8;
    return labels[idx];
  }

  static double _degToRad(double deg) => deg * (math.pi / 180.0);
  static double _radToDeg(double rad) => rad * (180.0 / math.pi);
}
