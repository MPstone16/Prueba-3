import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../../../core/config/app_config.dart';
import '../../domain/entities/route_estimate.dart';
import 'routing_provider.dart';

/// OSRM (Open Source Routing Machine): servidor público gratuito sobre OpenStreetMap.
/// Rápido y con el trazado listo para el mapa. Se usa como respaldo.
class OsrmRouteDataSource implements RoutingProvider {
  OsrmRouteDataSource(this._http);

  final http.Client _http;

  @override
  String get name => 'OSRM';

  @override
  Future<RouteEstimate> route(LatLng from, LatLng to) async {
    final uri = Uri.parse(
      '${AppConfig.osrmBaseUrl}/route/v1/driving/'
      '${from.longitude},${from.latitude};${to.longitude},${to.latitude}'
      '?overview=full&geometries=geojson',
    );
    final http.Response res;
    try {
      res = await _http
          .get(uri, headers: {'User-Agent': AppConfig.userAgentPackage})
          .timeout(AppConfig.routeTimeout);
    } catch (e) {
      throw RouteException('OSRM sin respuesta: $e');
    }
    if (res.statusCode != 200) {
      throw RouteException('OSRM HTTP ${res.statusCode}');
    }

    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final routes = body['routes'] as List?;
    if (body['code'] != 'Ok' || routes == null || routes.isEmpty) {
      throw RouteException('OSRM: ruta no encontrada (${body['code']})');
    }
    final r = routes.first as Map<String, dynamic>;
    final coords = (r['geometry']['coordinates'] as List)
        .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
        .toList();
    return RouteEstimate(
      distanceMeters: (r['distance'] as num).toDouble(),
      durationSeconds: (r['duration'] as num).toDouble(),
      geometry: coords,
      provider: name,
    );
  }
}
