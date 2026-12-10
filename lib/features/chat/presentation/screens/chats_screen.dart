import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/cubits/auth_cubit.dart';
import 'package:mool_e_task/core/cubits/chat_cubit.dart';
import 'package:mool_e_task/core/models/chat_models.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/core/widgets/bottomBar.dart';
import 'package:mool_e_task/features/chat/presentation/screens/chat_screen.dart';

class ChatsScreen extends StatefulWidget {
  final String? currentUserId;
  const ChatsScreen({super.key, this.currentUserId});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  String? get _currentUserId {
    if (widget.currentUserId != null) return widget.currentUserId;
    final authState = context.read<AuthCubit>().state;
    return authState is Authenticated ? authState.user.id : null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = _currentUserId;
      if (userId != null) {
        context.read<ChatCubit>().loadConversations(userId);
      }
    });
  }

  Future<void> _openConversation(
    ConversationPgModel conversation,
    String userId,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => chat(conversation: conversation, currentUserId: userId),
      ),
    );
    if (mounted) context.read<ChatCubit>().loadConversations(userId);
  }

  String _conversationName(ConversationPgModel conversation, String userId) {
    if (conversation.demandeurId == userId) {
      return '${conversation.prestatairePrenom ?? ''} ${conversation.prestataireNom ?? ''}'
          .trim();
    }
    return '${conversation.demandeurPrenom ?? ''} ${conversation.demandeurNom ?? ''}'
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final userId = _currentUserId;
    return Scaffold(
      backgroundColor: styling.cardSurface,
      appBar: AppBar(
        backgroundColor: styling.background_pink,
        title: const Text('Messages', style: styling.title_large),
      ),
      body: userId == null
          ? const Center(child: Text('Connectez-vous pour voir vos messages.'))
          : BlocBuilder<ChatCubit, ChatState>(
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
                if (state is! ConversationsLoaded) {
                  return const SizedBox.shrink();
                }
                final conversations = state.conversations;
                if (conversations.isEmpty) {
                  return const Center(
                    child: Text(
                      'Aucune conversation pour le moment.',
                      style: styling.body_medium,
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: conversations.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final conversation = conversations[index];
                    final name = _conversationName(conversation, userId);
                    return Material(
                      color: styling.background_white,
                      borderRadius: BorderRadius.circular(14),
                      child: ListTile(
                        key: ValueKey(conversation.id),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: const CircleAvatar(
                          backgroundColor: styling.background_pink,
                          child: Icon(
                            Icons.person_outline,
                            color: styling.text_secondary,
                          ),
                        ),
                        title: Text(
                          name.isEmpty ? 'Contact' : name,
                          style: styling.title_medium,
                        ),
                        subtitle: Text(
                          conversation.lastMessage ?? 'Aucun message',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: styling.body_medium,
                        ),
                        trailing: Text(
                          conversation.creeLe.toLocal().toString().substring(
                            11,
                            16,
                          ),
                          style: styling.caption_small,
                        ),
                        onTap: () => _openConversation(conversation, userId),
                      ),
                    );
                  },
                );
              },
            ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: -1),
    );
  }
}
