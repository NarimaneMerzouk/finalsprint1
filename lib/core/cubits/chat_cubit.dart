import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/database/app_repositories.dart';

abstract class ChatState {
  const ChatState();
}

class ChatInitial extends ChatState {
  const ChatInitial();
}

class ChatLoading extends ChatState {
  const ChatLoading();
}

class ConversationsLoaded extends ChatState {
  final List<ConversationPgModel> conversations;
  const ConversationsLoaded(this.conversations);
}

class ConversationStarted extends ChatState {
  final ConversationPgModel conversation;
  const ConversationStarted(this.conversation);
}

class MessagesLoaded extends ChatState {
  final String conversationId;
  final List<MessagePgModel> messages;
  const MessagesLoaded(this.conversationId, this.messages);
}

class MessageSentSuccess extends ChatState {
  final MessagePgModel message;
  const MessageSentSuccess(this.message);
}

class ChatError extends ChatState {
  final String message;
  const ChatError(this.message);
}

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository _repository;

  ChatCubit({ChatRepository? repository})
    : _repository = repository ?? ChatRepository(),
      super(const ChatInitial());

  Future<void> loadConversations(
    String userId, {
    int limit = 50,
    int offset = 0,
  }) async {
    emit(const ChatLoading());
    try {
      final conversations = await _repository.getConversations(
        userId,
        limit: limit,
        offset: offset,
      );
      emit(ConversationsLoaded(conversations));
    } catch (e) {
      emit(ChatError('Erreur chargement conversations: $e'));
    }
  }

  Future<ConversationPgModel?> startConversation({
    required String serviceId,
    required String demandeurId,
    required String prestataireId,
    required String message,
  }) async {
    emit(const ChatLoading());
    try {
      final conversation = await _repository.createDemandeAndConversation(
        serviceId: serviceId,
        demandeurId: demandeurId,
        prestataireId: prestataireId,
        message: message,
      );
      emit(ConversationStarted(conversation));
      return conversation;
    } catch (e) {
      emit(ChatError('Erreur de création de la conversation: $e'));
      return null;
    }
  }

  Future<void> loadMessages(
    String conversationId, {
    int limit = 50,
    int offset = 0,
  }) async {
    emit(const ChatLoading());
    try {
      final messages = await _repository.getMessages(
        conversationId,
        limit: limit,
        offset: offset,
      );
      emit(MessagesLoaded(conversationId, messages));
    } catch (e) {
      emit(ChatError('Erreur chargement messages: $e'));
    }
  }

  Future<bool> sendMessage({
    required String conversationId,
    required String expediteurId,
    required String contenu,
  }) async {
    try {
      final msg = await _repository.sendMessage(
        conversationId: conversationId,
        expediteurId: expediteurId,
        contenu: contenu,
      );
      emit(MessageSentSuccess(msg));
      await loadMessages(conversationId);
      return true;
    } catch (e) {
      emit(ChatError('Erreur d\'envoi du message: $e'));
      return false;
    }
  }
}
