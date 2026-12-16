import '../../../../core/utils/formatters.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../entities/vehicle_position.dart';

/// Avisa por el chat (mensaje del sistema) que el vehículo llegó al punto de entrega.
class NotifyArrival {
  NotifyArrival(this._chat);

  final ChatRepository _chat;

  Future<void> call(VehiclePosition position) => _chat.sendSystem(
    'LLEGADA · ${position.driverId} llegó al punto de entrega a las '
    '${formatTime(position.recordedAt)} '
    '(${formatCoord(position.lat)}, ${formatCoord(position.lng)}).',
  );
}
