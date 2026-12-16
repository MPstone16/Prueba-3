import '../entities/accel_reading.dart';

abstract class AccelerometerRepository {
  /// true si las lecturas vienen del simulador.
  bool get isSimulated;

  Stream<AccelReading> readings();

  /// Inyecta un frenazo en el flujo de lecturas (botón "Simular frenazo").
  void injectBrake();
}
