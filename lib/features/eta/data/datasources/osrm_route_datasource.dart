import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../../../core/config/app_config.dart';
import '../../domain/entities/route_estimate.dart';

/// OSRM (Open Source Routing Machine) — servidor público gratuito sobre datos de OpenStreetMap.
class OsrmRouteDataSource {
  OsrmRouteDataSource(this._http);

  final http.Client _http;

  Future<RouteEstimate> route(LatLng from, LatLng to) async {
    final uri = Uri.parse(
      '${AppConfig.osrmBaseUrl}/route/v1/driving/'
      '${from.longitude},${from.latitude};${to.longitude},${to.latitude}'
      '?overview=full&geometries=geojson',
    );
    final http.Response res;
    try {
      res = await _http.get(uri, headers: {'User-Agent': AppConfig.userAgentPackage}).timeout(AppConfig.routeTimeout);
    } catch (e) {
      throw RouteException('Sin respuesta del servicio de rutas: $e');
    }
    if (res.statusCode != 200) throw RouteException('HTTP ${res.statusCode}');

    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final routes = body['routes'] as List?;
    if (body['code'] != 'Ok' || routes == null || routes.isEmpty) {
      throw RouteException('Ruta no encontrada (${body['code']})');
    }
    final r = routes.first as Map<String, dynamic>;
    final coords = (r['geometry']['coordinates'] as List)
        .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
        .toList();
    return RouteEstimate(
      distanceMeters: (r['distance'] as num).toDouble(),
      durationSeconds: (r['duration'] as num).toDouble(),
      geometry: coords,
    );
  }
}
