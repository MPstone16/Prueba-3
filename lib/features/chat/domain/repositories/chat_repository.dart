import '../entities/chat_message.dart';

abstract class ChatRepository {
  /// Historial completo en orden cronológico, actualizado en tiempo real.
  Stream<List<ChatMessage>> watchMessages();

  Future<void> send(ChatSender sender, String content);

  /// Mensaje automático del sistema (alertas).
  Future<void> sendSystem(String content);
}
