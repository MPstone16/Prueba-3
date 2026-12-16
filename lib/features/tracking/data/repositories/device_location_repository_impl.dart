import 'package:latlong2/latlong.dart';

import '../../../../core/simulation/simulation_settings.dart';
import '../../domain/repositories/device_location_repository.dart';
import '../datasources/geolocator_location_datasource.dart';
import '../datasources/simulated_location_datasource.dart';

class DeviceLocationRepositoryImpl implements DeviceLocationRepository {
  DeviceLocationRepositoryImpl(this._settings, this._real, this._simulated);

  final SimulationSettings _settings;
  final GeolocatorLocationDataSource _real;
  final SimulatedLocationDataSource _simulated;

  @override
  bool get isSimulated => _settings.enabled;

  @override
  Future<LocationAccessStatus> requestAccess() async {
    if (_settings.enabled) {
      return _settings.denyLocation
          ? LocationAccessStatus.denied
          : LocationAccessStatus.granted;
    }
    return _real.requestAccess();
  }

  @override
  Future<LatLng> currentLocation() async => _settings.enabled
      ? _simulated.currentLocation()
      : _real.currentLocation();

  @override
  void resetSimulation() => _simulated.reset();

  @override
  Future<void> openSettings() => _real.openSettings();
}
