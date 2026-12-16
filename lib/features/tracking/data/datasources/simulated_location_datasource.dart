import 'dart:math';

import 'package:latlong2/latlong.dart';

/// GPS simulado: el vehículo avanza desde el patio del concesionario
/// hasta el punto de entrega en [tripDuration].
class SimulatedLocationDataSource {
  SimulatedLocationDataSource({required this.destination});

  /// Patio del concesionario (punto de partida simulado, sur de Quito).
  static const origin = LatLng(-0.2650, -78.5230);
  static const tripDuration = Duration(minutes: 5);

  final LatLng destination;
  final _rnd = Random();
  DateTime _startedAt = DateTime.now();

  void reset() => _startedAt = DateTime.now();

  LatLng currentLocation() {
    final elapsed = DateTime.now().difference(_startedAt).inMilliseconds;
    final t = (elapsed / tripDuration.inMilliseconds).clamp(0.0, 1.0);
    final jitter = t >= 1 ? 0.0 : 0.0004;
    double noise() => (_rnd.nextDouble() - 0.5) * jitter;
    return LatLng(
      origin.latitude + (destination.latitude - origin.latitude) * t + noise(),
      origin.longitude +
          (destination.longitude - origin.longitude) * t +
          noise(),
    );
  }
}
