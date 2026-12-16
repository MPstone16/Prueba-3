import 'package:latlong2/latlong.dart';

import '../../../../core/utils/formatters.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../entities/brake_event.dart';
import '../entities/driving_alert.dart';
import '../repositories/brake_repository.dart';
import '../services/dangerous_driving_policy.dart';

class BrakeRegistration {
  const BrakeRegistration({
    required this.brake,
    required this.dangerous,
    this.previous,
  });

  final BrakeEvent brake;
  final bool dangerous;
  final BrakeEvent? previous;
}

/// Guarda el frenazo con su posición. Si hubo otro en el último minuto,
/// crea una alerta para el supervisor y un mensaje del sistema en el chat.
class RegisterBrake {
  RegisterBrake(
    this._brakes,
    this._chat, {
    this.policy = const DangerousDrivingPolicy(),
  });

  final BrakeRepository _brakes;
  final ChatRepository _chat;
  final DangerousDrivingPolicy policy;

  Future<BrakeRegistration> call({
    required String driverId,
    required double magnitude,
    required DateTime detectedAt,
    required bool simulated,
    LatLng? position,
  }) async {
    final previous = await _brakes.lastBrake(driverId);
    final dangerous = policy.isDangerous(
      previous: previous?.detectedAt,
      current: detectedAt,
    );

    final saved = await _brakes.save(
      BrakeEvent(
        driverId: driverId,
        lat: position?.latitude,
        lng: position?.longitude,
        magnitude: magnitude,
        detectedAt: detectedAt,
        simulated: simulated,
        alertTriggered: dangerous,
      ),
    );

    if (dangerous) {
      final gap = detectedAt.difference(previous!.detectedAt).inSeconds;
      final where = position == null
          ? 'sin posición'
          : '${formatCoord(position.latitude)}, ${formatCoord(position.longitude)}';
      final text =
          'ALERTA · Conducción brusca: $driverId registró 2 frenazos en $gap s '
          '(${formatTime(previous.detectedAt)} y ${formatTime(detectedAt)}). Ubicación: $where.';
      await _brakes.createAlert(
        DrivingAlert(
          driverId: driverId,
          brakeId: saved.id,
          message: text,
          lat: position?.latitude,
          lng: position?.longitude,
          createdAt: detectedAt,
        ),
      );
      await _chat.sendSystem(text);
    }

    return BrakeRegistration(
      brake: saved,
      dangerous: dangerous,
      previous: previous,
    );
  }
}
