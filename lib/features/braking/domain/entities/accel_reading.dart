import 'dart:math';

import 'package:equatable/equatable.dart';

/// Lectura cruda del acelerómetro (incluye gravedad), en m/s².
class AccelReading extends Equatable {
  const AccelReading({
    required this.x,
    required this.y,
    required this.z,
    required this.timestamp,
    required this.simulated,
  });

  final double x;
  final double y;
  final double z;
  final DateTime timestamp;

  /// true si la lectura no viene del sensor físico.
  final bool simulated;

  double get magnitude => sqrt(x * x + y * y + z * z);

  @override
  List<Object?> get props => [x, y, z, timestamp, simulated];
}
