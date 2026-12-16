import 'package:flutter_application_1/core/simulation/simulation_settings.dart';
import 'package:flutter_application_1/features/eta/data/datasources/routing_provider.dart';
import 'package:flutter_application_1/features/eta/data/datasources/valhalla_route_datasource.dart';
import 'package:flutter_application_1/features/eta/data/repositories/route_repository_impl.dart';
import 'package:flutter_application_1/features/eta/domain/entities/route_estimate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

class FakeProvider implements RoutingProvider {
  FakeProvider(this.name, {this.fail = false});

  @override
  final String name;
  bool fail;
  int calls = 0;

  @override
  Future<RouteEstimate> route(LatLng from, LatLng to) async {
    calls++;
    if (fail) throw RouteException('$name caído');
    return RouteEstimate(
      distanceMeters: 1000,
      durationSeconds: 60,
      geometry: const [],
      provider: name,
    );
  }
}

void main() {
  const a = LatLng(-0.265, -78.523);
  const b = LatLng(-0.2105, -78.491);

  late SimulationSettings settings;
  late FakeProvider valhalla;
  late FakeProvider osrm;
  late DateTime now;
  late FailoverRouteRepository repo;

  setUp(() {
    settings = SimulationSettings();
    valhalla = FakeProvider('Valhalla');
    osrm = FakeProvider('OSRM');
    now = DateTime(2026, 12, 16, 12);
    repo = FailoverRouteRepository(settings, [
      valhalla,
      osrm,
    ], clock: () => now);
  });

  test('usa Valhalla como principal', () async {
    final r = await repo.estimate(a, b);
    expect(r.provider, 'Valhalla');
    expect(osrm.calls, 0);
  });

  test('si Valhalla falla responde OSRM (respaldo)', () async {
    valhalla.fail = true;
    final r = await repo.estimate(a, b);
    expect(r.provider, 'OSRM');
  });

  test(
    'un proveedor caído se omite durante el enfriamiento y vuelve después',
    () async {
      valhalla.fail = true;
      await repo.estimate(a, b);
      valhalla.fail = false;
      now = now.add(const Duration(seconds: 30));
      expect((await repo.estimate(a, b)).provider, 'OSRM');
      expect(valhalla.calls, 1);
      now = now.add(const Duration(minutes: 3));
      expect((await repo.estimate(a, b)).provider, 'Valhalla');
    },
  );

  test(
    'si ambos fallan se lanza RouteException (escenario Falla de la API)',
    () async {
      valhalla.fail = true;
      osrm.fail = true;
      expect(repo.estimate(a, b), throwsA(isA<RouteException>()));
    },
  );

  test(
    'interruptores de simulación fuerzan la falla de cada proveedor',
    () async {
      settings.failValhalla = true;
      expect((await repo.estimate(a, b)).provider, 'OSRM');
      settings.failOsrm = true;
      now = now.add(const Duration(minutes: 5));
      expect(repo.estimate(a, b), throwsA(isA<RouteException>()));
    },
  );

  test('decodifica polilínea de precisión 6 de Valhalla', () {
    // Ejemplo de la documentación de Valhalla (polyline6).
    final pts = decodePolyline6('_izlhA~rlgdF_{geC~ywl@_kwzCn`{nI');
    expect(pts.first.latitude, closeTo(38.5, 1e-6));
    expect(pts.first.longitude, closeTo(-120.2, 1e-6));
    expect(pts, hasLength(3));
  });
}
