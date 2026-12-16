import 'package:latlong2/latlong.dart';

enum LocationAccessStatus { granted, denied, deniedForever, serviceDisabled }

/// Ubicación del teléfono del conductor (GPS real o simulado).
abstract class DeviceLocationRepository {
  bool get isSimulated;

  /// Pide el permiso de ubicación y devuelve el resultado.
  Future<LocationAccessStatus> requestAccess();

  Future<LatLng> currentLocation();

  /// Reinicia el recorrido simulado desde el patio del concesionario.
  void resetSimulation();

  Future<void> openSettings();
}
