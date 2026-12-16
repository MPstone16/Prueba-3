import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatState extends Equatable {
  const ChatState({
    this.messages = const [],
    this.loading = true,
    this.sending = false,
    this.error,
  });

  final List<ChatMessage> messages;
  final bool loading;
  final bool sending;
  final String? error;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? loading,
    bool? sending,
    String? error,
    bool clearError = false,
  }) => ChatState(
    messages: messages ?? this.messages,
    loading: loading ?? this.loading,
    sending: sending ?? this.sending,
    error: clearError ? null : (error ?? this.error),
  );

  @override
  List<Object?> get props => [messages, loading, sending, error];
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._chat, this.me) : super(const ChatState());

  final ChatRepository _chat;
  final ChatSender me;
  StreamSubscription<List<ChatMessage>>? _sub;

  void start() {
    _sub = _chat.watchMessages().listen(
      (msgs) {
        if (!isClosed) {
          emit(
            state.copyWith(messages: msgs, loading: false, clearError: true),
          );
        }
      },
      onError: (_) {
        if (!isClosed) {
          emit(
            state.copyWith(loading: false, error: 'Sin conexión con el chat.'),
          );
        }
      },
    );
  }

  Future<bool> send(String text) async {
    if (text.trim().isEmpty || state.sending) return false;
    emit(state.copyWith(sending: true, clearError: true));
    try {
      await _chat.send(me, text);
      if (!isClosed) emit(state.copyWith(sending: false));
      return true;
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            sending: false,
            error: 'No se pudo enviar el mensaje.',
          ),
        );
      }
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
