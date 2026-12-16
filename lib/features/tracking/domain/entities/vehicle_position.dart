import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class VehiclePosition extends Equatable {
  const VehiclePosition({
    this.id,
    required this.driverId,
    required this.lat,
    required this.lng,
    required this.recordedAt,
    this.simulated = false,
  });

  final int? id;
  final String driverId;
  final double lat;
  final double lng;
  final DateTime recordedAt;
  final bool simulated;

  LatLng get latLng => LatLng(lat, lng);

  @override
  List<Object?> get props => [id, driverId, lat, lng, recordedAt, simulated];
}
