import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class RouteEstimate extends Equatable {
  const RouteEstimate({required this.distanceMeters, required this.durationSeconds, required this.geometry});

  final double distanceMeters;
  final double durationSeconds;

  /// Trazado de la ruta por carretera.
  final List<LatLng> geometry;

  @override
  List<Object?> get props => [distanceMeters, durationSeconds, geometry];
}

class RouteException implements Exception {
  const RouteException(this.message);
  final String message;

  @override
  String toString() => 'RouteException: $message';
}
