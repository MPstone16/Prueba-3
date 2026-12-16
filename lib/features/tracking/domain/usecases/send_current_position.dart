import '../entities/vehicle_position.dart';
import '../repositories/device_location_repository.dart';
import '../repositories/position_repository.dart';

/// Lee la ubicación actual del teléfono y la guarda en el servidor.
class SendCurrentPosition {
  SendCurrentPosition(this._location, this._positions);

  final DeviceLocationRepository _location;
  final PositionRepository _positions;

  Future<VehiclePosition> call(String driverId) async {
    final point = await _location.currentLocation();
    final position = VehiclePosition(
      driverId: driverId,
      lat: point.latitude,
      lng: point.longitude,
      recordedAt: DateTime.now(),
      simulated: _location.isSimulated,
    );
    await _positions.save(position);
    return position;
  }
}
