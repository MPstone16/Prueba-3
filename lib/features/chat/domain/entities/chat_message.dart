import 'package:equatable/equatable.dart';

enum ChatSender {
  conductor,
  supervisor,
  sistema;

  String get label => switch (this) {
    ChatSender.conductor => 'Conductor',
    ChatSender.supervisor => 'Supervisor',
    ChatSender.sistema => 'Sistema',
  };

  static ChatSender parse(String v) => ChatSender.values.firstWhere(
    (s) => s.name == v,
    orElse: () => ChatSender.sistema,
  );
}

class ChatMessage extends Equatable {
  const ChatMessage({
    this.id,
    required this.sender,
    required this.content,
    required this.createdAt,
  });

  final int? id;
  final ChatSender sender;
  final String content;
  final DateTime createdAt;

  bool get isSystem => sender == ChatSender.sistema;

  @override
  List<Object?> get props => [id, sender, content, createdAt];
}
