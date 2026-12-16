import 'package:sensors_plus/sensors_plus.dart';

import '../../domain/entities/accel_reading.dart';

/// Acelerómetro físico del teléfono.
class SensorAccelerometerDataSource {
  Stream<AccelReading> readings() =>
      accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).map(
        (e) => AccelReading(
          x: e.x,
          y: e.y,
          z: e.z,
          timestamp: DateTime.now(),
          simulated: false,
        ),
      );
}
