import '../entities/driver_session.dart';

abstract class DriverSessionRepository {
  Future<void> setActive(String driverId, bool active);

  /// Sesión del conductor en tiempo real (null si nunca inició).
  Stream<DriverSession?> watch(String driverId);
}
