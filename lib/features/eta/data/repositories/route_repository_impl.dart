import 'package:latlong2/latlong.dart';

import '../../../../core/simulation/simulation_settings.dart';
import '../../domain/entities/route_estimate.dart';
import '../../domain/repositories/route_repository.dart';
import '../datasources/routing_provider.dart';

/// Consulta los proveedores en orden (principal → respaldo).
/// Un proveedor que falla se omite durante [cooldown] para no esperar su
/// timeout en cada consulta; si todos fallan se lanza [RouteException].
class FailoverRouteRepository implements RouteRepository {
  FailoverRouteRepository(
    this._settings,
    this._providers, {
    this.cooldown = const Duration(minutes: 2),
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final SimulationSettings _settings;
  final List<RoutingProvider> _providers;
  final Duration cooldown;
  final DateTime Function() _now;
  final _failedAt = <String, DateTime>{};

  bool _inCooldown(RoutingProvider p) {
    final at = _failedAt[p.name];
    return at != null && _now().difference(at) < cooldown;
  }

  @override
  Future<RouteEstimate> estimate(LatLng from, LatLng to) async {
    // Los proveedores en enfriamiento van al final: se prueban solo si los demás fallan.
    final ordered = [
      ..._providers.where((p) => !_inCooldown(p)),
      ..._providers.where(_inCooldown),
    ];
    final errors = <String>[];
    for (final p in ordered) {
      try {
        if (_settings.isProviderFailing(p.name)) {
          await Future<void>.delayed(const Duration(milliseconds: 400));
          throw RouteException('${p.name}: falla simulada');
        }
        final result = await p.route(from, to);
        _failedAt.remove(p.name);
        return result;
      } catch (e) {
        _failedAt[p.name] = _now();
        errors.add('$e');
      }
    }
    throw RouteException(
      'Todos los proveedores fallaron: ${errors.join(' | ')}',
    );
  }
}
