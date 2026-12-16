import 'package:equatable/equatable.dart';

/// Aviso de conducción brusca para el supervisor.
class DrivingAlert extends Equatable {
  const DrivingAlert({
    this.id,
    required this.driverId,
    this.brakeId,
    required this.message,
    this.lat,
    this.lng,
    required this.createdAt,
    this.acknowledged = false,
  });

  final int? id;
  final String driverId;
  final int? brakeId;
  final String message;
  final double? lat;
  final double? lng;
  final DateTime createdAt;
  final bool acknowledged;

  @override
  List<Object?> get props => [
    id,
    driverId,
    brakeId,
    message,
    lat,
    lng,
    createdAt,
    acknowledged,
  ];
}
