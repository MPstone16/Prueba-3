import 'dart:math';

import 'package:flutter_application_1/features/braking/data/datasources/simulated_accelerometer_datasource.dart';
import 'package:flutter_application_1/features/chat/domain/entities/chat_message.dart';
import 'package:flutter_application_1/features/chat/domain/repositories/chat_repository.dart';
import 'package:flutter_application_1/features/tracking/domain/entities/vehicle_position.dart';
import 'package:flutter_application_1/features/tracking/domain/repositories/device_location_repository.dart';
import 'package:flutter_application_1/features/tracking/domain/repositories/position_repository.dart';
import 'package:flutter_application_1/features/tracking/domain/services/arrival_policy.dart';
import 'package:flutter_application_1/features/tracking/domain/usecases/notify_arrival.dart';
import 'package:flutter_application_1/features/tracking/domain/usecases/send_current_position.dart';
import 'package:flutter_application_1/features/tracking/presentation/cubit/driver_tracking_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

const delivery = LatLng(-0.2105, -78.4910);

class FakeLocation implements DeviceLocationRepository {
  LatLng current = const LatLng(-0.2650, -78.5230);

  @override
  bool get isSimulated => true;
  @override
  Future<LatLng> currentLocation() async => current;
  @override
  Future<void> openSettings() async {}
  @override
  Future<LocationAccessStatus> requestAccess() async =>
      LocationAccessStatus.granted;
  @override
  void resetSimulation() {}
}

class FakePositions implements PositionRepository {
  @override
  Future<VehiclePosition?> latest(String driverId) async => null;
  @override
  Future<void> save(VehiclePosition position) async {}
  @override
  Stream<VehiclePosition> watchLatest(String driverId) => const Stream.empty();
}

class FakeChat implements ChatRepository {
  final system = <String>[];
  @override
  Future<void> send(ChatSender sender, String content) async {}
  @override
  Future<void> sendSystem(String content) async => system.add(content);
  @override
  Stream<List<ChatMessage>> watchMessages() => const Stream.empty();
}

void main() {
  group('Regla de llegada (50 m)', () {
    const policy = ArrivalPolicy();
    test(
      'en el punto exacto ha llegado',
      () => expect(policy.hasArrived(delivery, delivery), isTrue),
    );
    test('a ~30 m ha llegado', () {
      expect(
        policy.hasArrived(const LatLng(-0.21077, -78.4910), delivery),
        isTrue,
      );
    });
    test('a ~1 km no ha llegado', () {
      expect(
        policy.hasArrived(const LatLng(-0.2195, -78.4910), delivery),
        isFalse,
      );
    });
  });

  test(
    'al llegar se avisa una sola vez por el chat y el estado queda en llegada',
    () async {
      final location = FakeLocation();
      final chat = FakeChat();
      final cubit = DriverTrackingCubit(
        location: location,
        sendPosition: SendCurrentPosition(location, FakePositions()),
        driverId: 'C1',
        interval: const Duration(milliseconds: 40),
        notifyArrival: NotifyArrival(chat),
        destination: delivery,
      );
      await cubit.start();
      expect(cubit.state.arrived, isFalse);
      expect(cubit.state.distanceToDelivery, greaterThan(1000));

      location.current = delivery;
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(cubit.state.arrived, isTrue);
      expect(chat.system, hasLength(1));
      expect(chat.system.single, contains('LLEGADA'));
      await cubit.close();
    },
  );

  test('el acelerómetro simulado en reposo solo mide la gravedad', () async {
    final sim = SimulatedAccelerometerDataSource()..atRest = true;
    final readings = await sim.readings().take(10).toList();
    for (final r in readings) {
      final net = sqrt(r.x * r.x + pow(r.y - 9.81, 2) + r.z * r.z);
      expect(net, lessThan(0.05));
    }
  });
}
