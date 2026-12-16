import 'dart:async';

import 'package:flutter_application_1/features/braking/domain/entities/accel_reading.dart';
import 'package:flutter_application_1/features/braking/domain/entities/brake_event.dart';
import 'package:flutter_application_1/features/braking/domain/entities/driving_alert.dart';
import 'package:flutter_application_1/features/braking/domain/repositories/brake_repository.dart';
import 'package:flutter_application_1/features/braking/domain/services/brake_detector.dart';
import 'package:flutter_application_1/features/braking/domain/services/dangerous_driving_policy.dart';
import 'package:flutter_application_1/features/braking/domain/services/gravity_filter.dart';
import 'package:flutter_application_1/features/braking/domain/usecases/register_brake.dart';
import 'package:flutter_application_1/features/chat/domain/entities/chat_message.dart';
import 'package:flutter_application_1/features/chat/domain/repositories/chat_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

class FakeBrakeRepository implements BrakeRepository {
  final brakes = <BrakeEvent>[];
  final alerts = <DrivingAlert>[];

  @override
  Future<BrakeEvent?> lastBrake(String driverId) async =>
      brakes.isEmpty ? null : brakes.last;

  @override
  Future<BrakeEvent> save(BrakeEvent b) async {
    final saved = BrakeEvent(
      id: brakes.length + 1,
      driverId: b.driverId,
      lat: b.lat,
      lng: b.lng,
      magnitude: b.magnitude,
      detectedAt: b.detectedAt,
      simulated: b.simulated,
      alertTriggered: b.alertTriggered,
    );
    brakes.add(saved);
    return saved;
  }

  @override
  Future<void> createAlert(DrivingAlert alert) async => alerts.add(alert);

  @override
  Stream<List<DrivingAlert>> watchAlerts(String driverId) =>
      const Stream.empty();

  @override
  Future<void> acknowledgeAlert(int id) async {}
}

class FakeChatRepository implements ChatRepository {
  final system = <String>[];

  @override
  Future<void> send(ChatSender sender, String content) async {}

  @override
  Future<void> sendSystem(String content) async => system.add(content);

  @override
  Stream<List<ChatMessage>> watchMessages() => const Stream.empty();
}

void main() {
  final t0 = DateTime(2026, 12, 16, 10, 0, 0);
  const pos = LatLng(-0.25, -78.51);

  group('Regla de conducción peligrosa', () {
    const policy = DangerousDrivingPolicy();

    test('sin frenazo previo no es peligroso', () {
      expect(policy.isDangerous(previous: null, current: t0), isFalse);
    });
    test('segundo frenazo a los 30 s es peligroso', () {
      expect(
        policy.isDangerous(
          previous: t0,
          current: t0.add(const Duration(seconds: 30)),
        ),
        isTrue,
      );
    });
    test('segundo frenazo a los 59 s es peligroso', () {
      expect(
        policy.isDangerous(
          previous: t0,
          current: t0.add(const Duration(seconds: 59)),
        ),
        isTrue,
      );
    });
    test('segundo frenazo a los 61 s NO es peligroso', () {
      expect(
        policy.isDangerous(
          previous: t0,
          current: t0.add(const Duration(seconds: 61)),
        ),
        isFalse,
      );
    });
  });

  group('Detector de frenazos', () {
    test('ignora fuerzas bajo el umbral', () {
      expect(BrakeDetector().process(2.0, t0), isFalse);
    });
    test(
      'detecta fuerza sobre el umbral y no cuenta dos veces el mismo frenazo',
      () {
        final d = BrakeDetector();
        expect(d.process(8.0, t0), isTrue);
        expect(
          d.process(8.0, t0.add(const Duration(milliseconds: 200))),
          isFalse,
        );
        expect(d.process(8.0, t0.add(const Duration(seconds: 4))), isTrue);
      },
    );
    test(
      'el filtro de gravedad elimina la gravedad y resalta la desaceleración',
      () {
        final f = GravityFilter();
        AccelReading r(double z) =>
            AccelReading(x: 0, y: 9.81, z: z, timestamp: t0, simulated: true);
        for (var i = 0; i < 30; i++) {
          f.netForce(r(0));
        }
        expect(f.netForce(r(0)), lessThan(0.1));
        expect(f.netForce(r(-8.5)), greaterThan(6.0));
      },
    );
  });

  group('RegisterBrake (escenarios)', () {
    late FakeBrakeRepository brakes;
    late FakeChatRepository chat;
    late RegisterBrake register;

    setUp(() {
      brakes = FakeBrakeRepository();
      chat = FakeChatRepository();
      register = RegisterBrake(brakes, chat);
    });

    Future<BrakeRegistration> brakeAt(DateTime at) => register(
      driverId: 'C1',
      magnitude: 7.5,
      detectedAt: at,
      simulated: true,
      position: pos,
    );

    test('Frenazo aislado: se guarda con posición y no avisa', () async {
      final r = await brakeAt(t0);
      expect(r.dangerous, isFalse);
      expect(brakes.brakes.single.lat, pos.latitude);
      expect(brakes.brakes.single.lng, pos.longitude);
      expect(brakes.alerts, isEmpty);
      expect(chat.system, isEmpty);
    });

    test('Conducción brusca: segundo frenazo antes de 1 min crea alerta y mensaje del sistema', () async {
      await brakeAt(t0);
      final r = await brakeAt(t0.add(const Duration(seconds: 20)));
      expect(r.dangerous, isTrue);
      expect(brakes.alerts, hasLength(1));
      expect(chat.system, hasLength(1));
      expect(chat.system.single, contains('Conducción brusca'));
    });

    test(
      'Frenazos separados: segundo frenazo después de 1 min no avisa',
      () async {
        await brakeAt(t0);
        final r = await brakeAt(t0.add(const Duration(seconds: 75)));
        expect(r.dangerous, isFalse);
        expect(brakes.brakes, hasLength(2));
        expect(brakes.alerts, isEmpty);
        expect(chat.system, isEmpty);
      },
    );
  });
}
