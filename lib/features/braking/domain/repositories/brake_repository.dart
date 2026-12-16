import '../entities/brake_event.dart';
import '../entities/driving_alert.dart';

abstract class BrakeRepository {
  /// Último frenazo registrado para el conductor (o null).
  Future<BrakeEvent?> lastBrake(String driverId);

  Future<BrakeEvent> save(BrakeEvent brake);

  Future<void> createAlert(DrivingAlert alert);

  /// Alertas del conductor en tiempo real (más recientes primero).
  Stream<List<DrivingAlert>> watchAlerts(String driverId);

  Future<void> acknowledgeAlert(int id);
}
