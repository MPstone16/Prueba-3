import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._remote);

  final ChatRemoteDataSource _remote;

  @override
  Stream<List<ChatMessage>> watchMessages() => _remote.watch();

  @override
  Future<void> send(ChatSender sender, String content) =>
      _remote.insert(sender.name, content.trim());

  @override
  Future<void> sendSystem(String content) =>
      _remote.insert(ChatSender.sistema.name, content);
}
