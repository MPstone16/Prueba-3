import 'package:latlong2/latlong.dart';

/// Regla de llegada: el vehículo está en el punto de entrega cuando su
/// posición queda a [radiusMeters] o menos (margen para el error del GPS).
class ArrivalPolicy {
  const ArrivalPolicy({this.radiusMeters = 50});

  final double radiusMeters;
  static const _distance = Distance();

  double distanceMeters(LatLng position, LatLng destination) =>
      _distance.as(LengthUnit.Meter, position, destination);

  bool hasArrived(LatLng position, LatLng destination) =>
      distanceMeters(position, destination) <= radiusMeters;
}
