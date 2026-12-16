import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/braking/data/datasources/brake_remote_datasource.dart';
import '../../features/braking/data/datasources/sensor_accelerometer_datasource.dart';
import '../../features/braking/data/datasources/simulated_accelerometer_datasource.dart';
import '../../features/braking/data/repositories/accelerometer_repository_impl.dart';
import '../../features/braking/data/repositories/brake_repository_impl.dart';
import '../../features/braking/domain/repositories/accelerometer_repository.dart';
import '../../features/braking/domain/repositories/brake_repository.dart';
import '../../features/braking/domain/usecases/register_brake.dart';
import '../../features/chat/data/datasources/chat_remote_datasource.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/eta/data/datasources/osrm_route_datasource.dart';
import '../../features/eta/data/datasources/valhalla_route_datasource.dart';
import '../../features/eta/data/repositories/route_repository_impl.dart';
import '../../features/eta/domain/repositories/route_repository.dart';
import '../../features/tracking/data/datasources/geolocator_location_datasource.dart';
import '../../features/tracking/data/datasources/position_remote_datasource.dart';
import '../../features/tracking/data/datasources/simulated_location_datasource.dart';
import '../../features/tracking/data/repositories/device_location_repository_impl.dart';
import '../../features/tracking/data/repositories/driver_session_repository_impl.dart';
import '../../features/tracking/data/repositories/position_repository_impl.dart';
import '../../features/tracking/domain/repositories/driver_session_repository.dart';
import '../network/server_connection_monitor.dart';
import '../../features/tracking/domain/repositories/device_location_repository.dart';
import '../../features/tracking/domain/repositories/position_repository.dart';
import '../../features/tracking/domain/usecases/notify_arrival.dart';
import '../../features/tracking/domain/usecases/send_current_position.dart';
import '../config/app_config.dart';
import '../simulation/simulation_settings.dart';

/// Composición de dependencias (raíz de la arquitectura limpia).
class AppDependencies {
  AppDependencies._({
    required this.simulation,
    required this.deviceLocation,
    required this.positions,
    required this.accelerometer,
    required this.brakes,
    required this.chat,
    required this.routes,
    required this.driverSessions,
    required this.connectionMonitor,
  });

  factory AppDependencies.create(SupabaseClient client) {
    final simulation = SimulationSettings();
    final chat = ChatRepositoryImpl(ChatRemoteDataSource(client));
    final httpClient = http.Client();
    return AppDependencies._(
      simulation: simulation,
      deviceLocation: DeviceLocationRepositoryImpl(
        simulation,
        GeolocatorLocationDataSource(),
        SimulatedLocationDataSource(destination: AppConfig.deliveryPoint),
      ),
      positions: PositionRepositoryImpl(PositionRemoteDataSource(client)),
      accelerometer: AccelerometerRepositoryImpl(
        simulation,
        SensorAccelerometerDataSource(),
        SimulatedAccelerometerDataSource(),
      ),
      brakes: BrakeRepositoryImpl(BrakeRemoteDataSource(client)),
      chat: chat,
      // Valhalla principal, OSRM respaldo.
      driverSessions: DriverSessionRepositoryImpl(client),
      connectionMonitor: ServerConnectionMonitor(httpClient),
      routes: FailoverRouteRepository(simulation, [
        ValhallaRouteDataSource(httpClient),
        OsrmRouteDataSource(httpClient),
      ]),
    );
  }

  final SimulationSettings simulation;
  final DeviceLocationRepository deviceLocation;
  final PositionRepository positions;
  final AccelerometerRepository accelerometer;
  final BrakeRepository brakes;
  final ChatRepository chat;
  final RouteRepository routes;
  final DriverSessionRepository driverSessions;
  final ServerConnectionMonitor connectionMonitor;

  SendCurrentPosition get sendCurrentPosition =>
      SendCurrentPosition(deviceLocation, positions);

  RegisterBrake get registerBrake => RegisterBrake(brakes, chat);

  NotifyArrival get notifyArrival => NotifyArrival(chat);
}
