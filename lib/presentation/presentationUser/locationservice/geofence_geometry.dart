import 'dart:math' as math;

import '../geofence/data/models/boundary_point_dto.dart';

/// Polygon helpers used to detect leaving the project boundary.
/// The polygon is closed implicitly: the first point is not repeated.
class GeofenceGeometry {
  static const _metersPerDegreeLat = 110540.0;
  static const _metersPerDegreeLngAtEquator = 111320.0;

  /// Ray casting point-in-polygon test.
  static bool isInside(double lat, double lng, List<BoundaryPointDto> polygon) {
    var inside = false;
    for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final yi = polygon[i].lat ?? 0, xi = polygon[i].lng ?? 0;
      final yj = polygon[j].lat ?? 0, xj = polygon[j].lng ?? 0;
      final intersects = ((yi > lat) != (yj > lat)) &&
          (lng < (xj - xi) * (lat - yi) / (yj - yi) + xi);
      if (intersects) inside = !inside;
    }
    return inside;
  }

  /// Shortest distance in meters from the point to the nearest polygon edge,
  /// on a flat projection around the polygon.
  static double distanceToPolygonMeters(
      double lat, double lng, List<BoundaryPointDto> polygon) {
    final originLat =
        polygon.map((e) => e.lat ?? 0).reduce((a, b) => a + b) / polygon.length;
    final metersPerDegreeLng =
        _metersPerDegreeLngAtEquator * math.cos(originLat * math.pi / 180);

    double toX(double lng) => lng * metersPerDegreeLng;
    double toY(double lat) => lat * _metersPerDegreeLat;

    final px = toX(lng), py = toY(lat);
    var minDistance = double.infinity;
    for (var i = 0; i < polygon.length; i++) {
      final a = polygon[i];
      final b = polygon[(i + 1) % polygon.length];
      final distance = _distanceToSegment(
        px, py,
        toX(a.lng ?? 0), toY(a.lat ?? 0),
        toX(b.lng ?? 0), toY(b.lat ?? 0),
      );
      if (distance < minDistance) minDistance = distance;
    }
    return minDistance;
  }

  static double _distanceToSegment(
      double px, double py, double ax, double ay, double bx, double by) {
    final dx = bx - ax, dy = by - ay;
    final lengthSquared = dx * dx + dy * dy;
    var t = lengthSquared == 0
        ? 0.0
        : ((px - ax) * dx + (py - ay) * dy) / lengthSquared;
    t = t.clamp(0.0, 1.0);
    final cx = ax + t * dx, cy = ay + t * dy;
    return math.sqrt((px - cx) * (px - cx) + (py - cy) * (py - cy));
  }
}
