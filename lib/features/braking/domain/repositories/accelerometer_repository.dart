import '../entities/accel_reading.dart';

abstract class AccelerometerRepository {
  /// true si las lecturas vienen del simulador.
  bool get isSimulated;

  Stream<AccelReading> readings();

  /// Inyecta un frenazo en el flujo de lecturas (botón "Simular frenazo").
  void injectBrake();

  /// Vehículo detenido (llegó al destino): el sensor simulado deja de vibrar.
  /// No afecta al sensor real, que refleja el teléfono físico.
  void setVehicleAtRest(bool atRest);
}
