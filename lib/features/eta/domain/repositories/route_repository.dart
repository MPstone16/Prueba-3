import 'package:latlong2/latlong.dart';

import '../entities/route_estimate.dart';

abstract class RouteRepository {
  /// Distancia y tiempo por carretera. Lanza [RouteException] si falla.
  Future<RouteEstimate> estimate(LatLng from, LatLng to);
}
