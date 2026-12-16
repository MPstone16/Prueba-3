import 'dart:async';
import 'dart:math';

import '../../domain/entities/accel_reading.dart';

/// Acelerómetro simulado: teléfono vertical en el soporte con la vibración
/// normal de la marcha. [injectBrake] produce una desaceleración brusca.
class SimulatedAccelerometerDataSource {
  static const _period = Duration(milliseconds: 100);
  static const _gravity = 9.81;

  final _rnd = Random();
  int _spikeRemaining = 0;

  Stream<AccelReading> readings() {
    Timer? timer;
    double phase = 0;
    late final StreamController<AccelReading> controller;
    controller = StreamController<AccelReading>(
      onListen: () {
        timer = Timer.periodic(_period, (_) {
          phase += 0.35;
          double noise(double a) => (_rnd.nextDouble() - 0.5) * a;
          var x = 0.35 * sin(phase) + noise(0.3);
          var y = _gravity + 0.25 * sin(phase * 1.7) + noise(0.3);
          var z = 0.5 * cos(phase * 0.8) + noise(0.4);
          if (_spikeRemaining > 0) {
            // Desaceleración brusca en el eje longitudinal del vehículo.
            z -= 8.5 + noise(1.0);
            x += noise(1.2);
            _spikeRemaining--;
          }
          controller.add(
            AccelReading(
              x: x,
              y: y,
              z: z,
              timestamp: DateTime.now(),
              simulated: true,
            ),
          );
        });
      },
      onCancel: () => timer?.cancel(),
    );
    return controller.stream;
  }

  void injectBrake() => _spikeRemaining = 4;
}
