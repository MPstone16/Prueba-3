import 'package:latlong2/latlong.dart';

import '../../domain/entities/route_estimate.dart';

/// Contrato común para cada motor de rutas (Valhalla, OSRM, ...).
abstract class RoutingProvider {
  /// Nombre visible del proveedor.
  String get name;

  /// Lanza [RouteException] si el servicio falla.
  Future<RouteEstimate> route(LatLng from, LatLng to);
}
