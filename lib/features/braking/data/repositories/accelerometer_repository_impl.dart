import 'dart:async';

import '../../../../core/simulation/simulation_settings.dart';
import '../../domain/entities/accel_reading.dart';
import '../../domain/repositories/accelerometer_repository.dart';
import '../datasources/sensor_accelerometer_datasource.dart';
import '../datasources/simulated_accelerometer_datasource.dart';

class AccelerometerRepositoryImpl implements AccelerometerRepository {
  AccelerometerRepositoryImpl(this._settings, this._real, this._simulated);

  final SimulationSettings _settings;
  final SensorAccelerometerDataSource _real;
  final SimulatedAccelerometerDataSource _simulated;
  final _injected = StreamController<AccelReading>.broadcast();
  AccelReading? _lastReal;

  @override
  bool get isSimulated => _settings.enabled;

  @override
  Stream<AccelReading> readings() {
    if (_settings.enabled) return _simulated.readings();

    // Sensor real + frenazos inyectados con el botón.
    StreamSubscription<AccelReading>? a;
    StreamSubscription<AccelReading>? b;
    late final StreamController<AccelReading> controller;
    controller = StreamController<AccelReading>(
      onListen: () {
        a = _real.readings().listen((r) {
          _lastReal = r;
          controller.add(r);
        }, onError: controller.addError);
        b = _injected.stream.listen(controller.add);
      },
      onCancel: () async {
        await a?.cancel();
        await b?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  void setVehicleAtRest(bool atRest) => _simulated.atRest = atRest;

  @override
  void injectBrake() {
    if (_settings.enabled) {
      _simulated.injectBrake();
      return;
    }
    // Sobre la última lectura real se suma una desaceleración brusca de 9 m/s².
    final base = _lastReal;
    _injected.add(
      AccelReading(
        x: base?.x ?? 0,
        y: base?.y ?? 9.81,
        z: (base?.z ?? 0) - 9.0,
        timestamp: DateTime.now(),
        simulated: true,
      ),
    );
  }
}
