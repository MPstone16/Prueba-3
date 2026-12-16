import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../../../core/config/app_config.dart';
import '../../domain/entities/route_estimate.dart';
import 'routing_provider.dart';

/// Valhalla: servidor público gratuito de FOSSGIS sobre OpenStreetMap.
/// Tiempo más realista en ciudad (penaliza giros e intersecciones) e indica
/// peajes/autopistas. Proveedor principal.
class ValhallaRouteDataSource implements RoutingProvider {
  ValhallaRouteDataSource(this._http);

  final http.Client _http;

  @override
  String get name => 'Valhalla';

  @override
  Future<RouteEstimate> route(LatLng from, LatLng to) async {
    final request = jsonEncode({
      'locations': [
        {'lat': from.latitude, 'lon': from.longitude},
        {'lat': to.latitude, 'lon': to.longitude},
      ],
      'costing': 'auto',
      'units': 'kilometers',
      'directions_type': 'none',
    });
    final uri = Uri.parse('${AppConfig.valhallaBaseUrl}/route')
        .replace(queryParameters: {'json': request});

    final http.Response res;
    try {
      res = await _http
          .get(uri, headers: {'User-Agent': AppConfig.userAgentPackage})
          .timeout(AppConfig.routeTimeout);
    } catch (e) {
      throw RouteException('Valhalla sin respuesta: $e');
    }
    if (res.statusCode != 200) {
      throw RouteException('Valhalla HTTP ${res.statusCode}');
    }

    final trip =
        (jsonDecode(res.body) as Map<String, dynamic>)['trip']
            as Map<String, dynamic>?;
    final legs = trip?['legs'] as List?;
    if (trip == null || trip['status'] != 0 || legs == null || legs.isEmpty) {
      throw const RouteException('Valhalla: ruta no encontrada');
    }
    final summary = trip['summary'] as Map<String, dynamic>;
    final geometry = <LatLng>[
      for (final leg in legs)
        ...decodePolyline6((leg as Map<String, dynamic>)['shape'] as String),
    ];
    return RouteEstimate(
      distanceMeters: (summary['length'] as num).toDouble() * 1000,
      durationSeconds: (summary['time'] as num).toDouble(),
      geometry: geometry,
      provider: name,
      hasToll: summary['has_toll'] as bool?,
      hasHighway: summary['has_highway'] as bool?,
    );
  }
}

/// Decodifica una polilínea codificada con precisión 6 (formato de Valhalla).
List<LatLng> decodePolyline6(String encoded) {
  final points = <LatLng>[];
  var index = 0, lat = 0, lng = 0;
  int next() {
    var result = 0, shift = 0, b = 0;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      result |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20);
    return (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
  }

  while (index < encoded.length) {
    lat += next();
    lng += next();
    points.add(LatLng(lat / 1e6, lng / 1e6));
  }
  return points;
}
