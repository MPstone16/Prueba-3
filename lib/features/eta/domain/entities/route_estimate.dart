import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class RouteEstimate extends Equatable {
  const RouteEstimate({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.geometry,
    required this.provider,
    this.hasToll,
    this.hasHighway,
  });

  final double distanceMeters;
  final double durationSeconds;

  /// Trazado de la ruta por carretera.
  final List<LatLng> geometry;

  /// Motor de rutas que respondió (Valhalla u OSRM).
  final String provider;

  /// Datos extra (solo los entrega Valhalla; null si el proveedor no los da).
  final bool? hasToll;
  final bool? hasHighway;

  @override
  List<Object?> get props => [
    distanceMeters,
    durationSeconds,
    geometry,
    provider,
    hasToll,
    hasHighway,
  ];
}

class RouteException implements Exception {
  const RouteException(this.message);
  final String message;

  @override
  String toString() => 'RouteException: $message';
}
