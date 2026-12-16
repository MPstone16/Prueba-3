import '../../domain/entities/vehicle_position.dart';

class VehiclePositionModel extends VehiclePosition {
  const VehiclePositionModel({
    super.id,
    required super.driverId,
    required super.lat,
    required super.lng,
    required super.recordedAt,
    super.simulated,
  });

  factory VehiclePositionModel.fromJson(Map<String, dynamic> json) => VehiclePositionModel(
        id: (json['id'] as num?)?.toInt(),
        driverId: json['driver_id'] as String,
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
        recordedAt: DateTime.parse(json['recorded_at'] as String).toLocal(),
        simulated: json['simulated'] as bool? ?? false,
      );

  static Map<String, dynamic> toInsert(VehiclePosition p) => {
        'driver_id': p.driverId,
        'lat': p.lat,
        'lng': p.lng,
        'simulated': p.simulated,
        'recorded_at': p.recordedAt.toUtc().toIso8601String(),
      };
}
