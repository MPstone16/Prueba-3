import 'package:flutter_application_1/features/tracking/domain/entities/driver_session.dart';
import 'package:flutter_application_1/features/tracking/domain/entities/vehicle_position.dart';
import 'package:flutter_application_1/features/tracking/presentation/cubit/supervisor_map_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const lostAfter = Duration(seconds: 45);
  final now = DateTime(2026, 12, 16, 12);
  VehiclePosition pos(int secondsAgo) => VehiclePosition(
    driverId: 'C1',
    lat: 0,
    lng: 0,
    recordedAt: now.subtract(Duration(seconds: secondsAgo)),
  );
  DriverSession session(bool active) => DriverSession(driverId: 'C1', active: active, updatedAt: now);

  test('posición reciente con sesión activa = EN VIVO', () {
    final s = SupervisorMapState(now: now, position: pos(10), session: session(true));
    expect(s.signal(lostAfter), VehicleSignal.live);
  });
  test('sesión activa sin posiciones por más de 45 s = SIN SEÑAL', () {
    final s = SupervisorMapState(now: now, position: pos(50), session: session(true));
    expect(s.signal(lostAfter), VehicleSignal.lost);
  });
  test('conductor que presionó Salir = FUERA DE LÍNEA (no es pérdida de señal)', () {
    final s = SupervisorMapState(now: now, position: pos(300), session: session(false));
    expect(s.signal(lostAfter), VehicleSignal.offline);
  });
  test('sin tabla de sesiones, posición vieja = SIN SEÑAL', () {
    final s = SupervisorMapState(now: now, position: pos(120));
    expect(s.signal(lostAfter), VehicleSignal.lost);
  });
}
