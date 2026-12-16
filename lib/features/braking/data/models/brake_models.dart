import '../../domain/entities/brake_event.dart';
import '../../domain/entities/driving_alert.dart';

double? _d(dynamic v) => (v as num?)?.toDouble();

class BrakeEventModel extends BrakeEvent {
  const BrakeEventModel({
    super.id,
    required super.driverId,
    super.lat,
    super.lng,
    required super.magnitude,
    required super.detectedAt,
    super.simulated,
    super.alertTriggered,
  });

  factory BrakeEventModel.fromJson(Map<String, dynamic> j) => BrakeEventModel(
        id: (j['id'] as num?)?.toInt(),
        driverId: j['driver_id'] as String,
        lat: _d(j['lat']),
        lng: _d(j['lng']),
        magnitude: (j['magnitude'] as num).toDouble(),
        detectedAt: DateTime.parse(j['detected_at'] as String).toLocal(),
        simulated: j['simulated'] as bool? ?? false,
        alertTriggered: j['alert_triggered'] as bool? ?? false,
      );

  static Map<String, dynamic> toInsert(BrakeEvent b) => {
        'driver_id': b.driverId,
        'lat': b.lat,
        'lng': b.lng,
        'magnitude': double.parse(b.magnitude.toStringAsFixed(2)),
        'simulated': b.simulated,
        'alert_triggered': b.alertTriggered,
        'detected_at': b.detectedAt.toUtc().toIso8601String(),
      };
}

class DrivingAlertModel extends DrivingAlert {
  const DrivingAlertModel({
    super.id,
    required super.driverId,
    super.brakeId,
    required super.message,
    super.lat,
    super.lng,
    required super.createdAt,
    super.acknowledged,
  });

  factory DrivingAlertModel.fromJson(Map<String, dynamic> j) => DrivingAlertModel(
        id: (j['id'] as num?)?.toInt(),
        driverId: j['driver_id'] as String,
        brakeId: (j['brake_id'] as num?)?.toInt(),
        message: j['message'] as String,
        lat: _d(j['lat']),
        lng: _d(j['lng']),
        createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
        acknowledged: j['acknowledged'] as bool? ?? false,
      );

  static Map<String, dynamic> toInsert(DrivingAlert a) => {
        'driver_id': a.driverId,
        'brake_id': a.brakeId,
        'message': a.message,
        'lat': a.lat,
        'lng': a.lng,
        'acknowledged': a.acknowledged,
        'created_at': a.createdAt.toUtc().toIso8601String(),
      };
}
