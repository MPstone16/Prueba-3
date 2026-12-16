import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/chat_message_model.dart';

class ChatRemoteDataSource {
  ChatRemoteDataSource(this._client);

  final SupabaseClient _client;

  Stream<List<ChatMessageModel>> watch() => _client
      .from('messages')
      .stream(primaryKey: ['id'])
      .order('id', ascending: true)
      .map((rows) => rows.map(ChatMessageModel.fromJson).toList());

  Future<void> insert(String sender, String content) =>
      _client.from('messages').insert({'sender': sender, 'content': content});
}
