import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/neo_widgets.dart';
import '../../../../core/widgets/truck_loader.dart';
import '../../domain/entities/chat_message.dart';
import '../cubit/chat_cubit.dart';
import '../widgets/message_bubble.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key, required this.me});

  final ChatSender me;

  static Route<void> route(ChatSender me) =>
      MaterialPageRoute(builder: (_) => ChatPage(me: me));

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    return BlocProvider(
      create: (_) => ChatCubit(deps.chat, me)..start(),
      child: _ChatView(me: me),
    );
  }
}

class _ChatView extends StatefulWidget {
  const _ChatView({required this.me});

  final ChatSender me;

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _text = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final ok = await context.read<ChatCubit>().send(_text.text);
    if (ok) _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final other = widget.me == ChatSender.conductor
        ? 'Supervisor'
        : 'Conductor';
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 10),
              decoration: const BoxDecoration(
                color: AppColors.route,
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.ink,
                    width: AppTheme.borderWidth,
                  ),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Volver',
                    icon: const Icon(Icons.arrow_back, color: AppColors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CHAT CON ${other.toUpperCase()}',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          'Escribes como ${widget.me.label}',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const NeoBadge('EN VIVO', icon: Icons.bolt),
                ],
              ),
            ),
            Expanded(
              child: BlocConsumer<ChatCubit, ChatState>(
                listenWhen: (a, b) => a.messages.length != b.messages.length,
                listener: (_, _) => _toBottom(),
                builder: (context, s) {
                  if (s.loading) {
                    return const Center(
                      child: TruckLoader(message: 'Cargando mensajes…'),
                    );
                  }
                  if (s.messages.isEmpty) {
                    return const Center(
                      child: Text(
                        'Sin mensajes todavía.',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.muted,
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(12),
                    itemCount: s.messages.length,
                    itemBuilder: (_, i) {
                      final m = s.messages[i];
                      return MessageBubble(
                        message: m,
                        mine: m.sender == widget.me,
                      );
                    },
                  );
                },
              ),
            ),
            BlocBuilder<ChatCubit, ChatState>(
              buildWhen: (a, b) => a.error != b.error || a.sending != b.sending,
              builder: (context, s) => Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(
                    top: BorderSide(
                      color: AppColors.ink,
                      width: AppTheme.borderWidth,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (s.error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          s.error!,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _text,
                            minLines: 1,
                            maxLines: 3,
                            maxLength: 1000,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                            decoration: const InputDecoration(
                              hintText: 'Escribe un mensaje…',
                              counterText: '',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        NeoButton(
                          label: 'Enviar',
                          icon: Icons.send,
                          expand: false,
                          compact: true,
                          onPressed: s.sending ? null : _send,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
