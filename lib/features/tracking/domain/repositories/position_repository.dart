import '../entities/vehicle_position.dart';

/// Posiciones guardadas en el servidor.
abstract class PositionRepository {
  Future<void> save(VehiclePosition position);

  Future<VehiclePosition?> latest(String driverId);

  /// Emite la última posición cada vez que llega una nueva (tiempo real).
  Stream<VehiclePosition> watchLatest(String driverId);
}
