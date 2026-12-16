import '../../domain/entities/chat_message.dart';

class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    super.id,
    required super.sender,
    required super.content,
    required super.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> j) => ChatMessageModel(
    id: (j['id'] as num?)?.toInt(),
    sender: ChatSender.parse(j['sender'] as String),
    content: j['content'] as String,
    createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
  );
}
