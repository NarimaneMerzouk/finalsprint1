import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/cubits/chat_cubit.dart';
import 'package:mool_e_task/core/models/chat_models.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/core/widgets/bottomBar.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/chat_header.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/chat_message.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/contact_card.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/conversation_list.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/message_composer.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/mission_summary.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/quick_replies.dart';
import 'package:mool_e_task/features/chat/presentation/widgets/safety_notice.dart';

// ignore: camel_case_types
class chat extends StatefulWidget {
  final ConversationPgModel conversation;
  final String currentUserId;

  const chat({
    super.key,
    required this.conversation,
    required this.currentUserId,
  });

  @override
  State<chat> createState() => _ChatState();
}

class _ChatState extends State<chat> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatCubit>().loadMessages(widget.conversation.id);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage([String? customText]) async {
    final text = (customText ?? _messageController.text).trim();
    if (text.isEmpty) return;

    final sent = await context.read<ChatCubit>().sendMessage(
      conversationId: widget.conversation.id,
      expediteurId: widget.currentUserId,
      contenu: text,
    );
    if (!mounted || !sent) return;
    if (customText == null) _messageController.clear();
    _scrollToBottom();
  }

  Map<String, List<ChatMessage>> _messagesByDate(
    List<MessagePgModel> messages,
  ) {
    final grouped = <String, List<ChatMessage>>{};
    final today = DateTime.now();
    for (final message in messages) {
      final date = message.envoyeLe.toLocal();
      final isToday =
          date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;
      final dateKey = isToday
          ? 'Aujourd’hui'
          : '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      grouped
          .putIfAbsent(dateKey, () => [])
          .add(
            ChatMessage(
              text: message.contenu,
              time:
                  '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
              isMine: message.expediteurId == widget.currentUserId,
            ),
          );
    }
    return grouped;
  }

  String _contactName() {
    if (widget.conversation.demandeurId == widget.currentUserId) {
      return '${widget.conversation.prestatairePrenom ?? ''} ${widget.conversation.prestataireNom ?? ''}'
          .trim();
    }
    return '${widget.conversation.demandeurPrenom ?? ''} ${widget.conversation.demandeurNom ?? ''}'
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final contactName = _contactName();
    return Scaffold(
      backgroundColor: styling.background_white,
      appBar: ChatHeader(
        chatName: contactName.isEmpty ? 'Contact' : contactName,
      ),
      body: Column(
        children: [
          const MissionSummary(),
          ContactCard(chatName: contactName.isEmpty ? 'Contact' : contactName),
          const SafetyNotice(),
          Expanded(
            child: BlocConsumer<ChatCubit, ChatState>(
              listener: (context, state) {
                if (state is ChatError) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.message)));
                }
                if (state is MessagesLoaded &&
                    state.conversationId == widget.conversation.id) {
                  _scrollToBottom();
                }
              },
              builder: (context, state) {
                if (state is ChatLoading || state is ChatInitial) {
                  return const Center(
                    child: CircularProgressIndicator(color: styling.green),
                  );
                }
                if (state is ChatError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(state.message, textAlign: TextAlign.center),
                    ),
                  );
                }
                if (state is! MessagesLoaded ||
                    state.conversationId != widget.conversation.id) {
                  return const SizedBox.shrink();
                }
                return ConversationList(
                  messagesByDate: _messagesByDate(state.messages),
                  controller: _scrollController,
                );
              },
            ),
          ),
          QuickReplies(onReplySelected: (reply) => _sendMessage(reply)),
          MessageComposer(controller: _messageController, onSend: _sendMessage),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: -1),
    );
  }
}
