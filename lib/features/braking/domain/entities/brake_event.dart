import 'package:equatable/equatable.dart';

class BrakeEvent extends Equatable {
  const BrakeEvent({
    this.id,
    required this.driverId,
    this.lat,
    this.lng,
    required this.magnitude,
    required this.detectedAt,
    this.simulated = false,
    this.alertTriggered = false,
  });

  final int? id;
  final String driverId;
  final double? lat;
  final double? lng;

  /// Fuerza neta del frenazo en m/s².
  final double magnitude;
  final DateTime detectedAt;
  final bool simulated;

  /// true si este frenazo, junto al anterior, generó alerta de conducción brusca.
  final bool alertTriggered;

  bool get hasPosition => lat != null && lng != null;

  @override
  List<Object?> get props => [
    id,
    driverId,
    lat,
    lng,
    magnitude,
    detectedAt,
    simulated,
    alertTriggered,
  ];
}
