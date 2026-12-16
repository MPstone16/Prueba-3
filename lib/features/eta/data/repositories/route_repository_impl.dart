import 'package:latlong2/latlong.dart';

import '../../../../core/simulation/simulation_settings.dart';
import '../../domain/entities/route_estimate.dart';
import '../../domain/repositories/route_repository.dart';
import '../datasources/osrm_route_datasource.dart';

class RouteRepositoryImpl implements RouteRepository {
  RouteRepositoryImpl(this._settings, this._osrm);

  final SimulationSettings _settings;
  final OsrmRouteDataSource _osrm;

  @override
  Future<RouteEstimate> estimate(LatLng from, LatLng to) async {
    if (_settings.failRoute) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      throw const RouteException('Falla simulada de la API de rutas');
    }
    return _osrm.route(from, to);
  }
}
