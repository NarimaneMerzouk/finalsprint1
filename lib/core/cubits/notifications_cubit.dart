import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/database/app_repositories.dart';

abstract class NotificationsState {
  const NotificationsState();
}

class NotificationsInitial extends NotificationsState {
  const NotificationsInitial();
}

class NotificationsLoading extends NotificationsState {
  const NotificationsLoading();
}

class NotificationsLoaded extends NotificationsState {
  final List<NotificationPgModel> notifications;
  const NotificationsLoaded(this.notifications);
}

class NotificationsError extends NotificationsState {
  final String message;
  const NotificationsError(this.message);
}

// Message reçu avant que l'utilisateur soit connecté (ex. app ouverte en
// touchant une notification). Il est enregistré dès la connexion.
class _PendingMessage {
  final String? title;
  final String? body;
  final String? type;
  final String? eventId;
  final String? recipientId;
  final String? serviceId;
  const _PendingMessage({
    this.title,
    this.body,
    this.type,
    this.eventId,
    this.recipientId,
    this.serviceId,
  });
}

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationRepository _repository;
  String? _userId;
  final List<_PendingMessage> _pending = [];
  late final StreamSubscription<void> _notificationChanges;

  NotificationsCubit({NotificationRepository? repository})
    : _repository = repository ?? NotificationRepository(),
      super(const NotificationsInitial()) {
    _notificationChanges = LocalDbHelper.notificationChanges.listen((_) {
      final userId = _userId;
      if (userId != null) {
        unawaited(loadNotifications(userId, silent: true));
      }
    });
  }

  int get unreadCount {
    final current = state;
    if (current is! NotificationsLoaded) return 0;
    return current.notifications.where((n) => !n.isRead).length;
  }

  Future<void> loadNotifications(
    String userId, {
    int limit = 50,
    int offset = 0,
    bool silent = false,
  }) async {
    _userId = userId;
    if (!silent) emit(const NotificationsLoading());
    try {
      await _savePendingFor(userId);
      try {
        await _repository.syncFcmNotifications(userId);
      } catch (error) {
        debugPrint('Syncing push notifications failed: $error');
      }
      final notifications = await _repository.getNotifications(
        userId,
        limit: limit,
        offset: offset,
      );
      if (isClosed) return;
      emit(NotificationsLoaded(notifications));
    } catch (e) {
      _fail('Erreur chargement notifications: $e');
    }
  }

  Future<void> markRead(String notificationId, String userId) async {
    try {
      await _repository.markRead(notificationId);
      await loadNotifications(userId, silent: true);
    } catch (e) {
      _fail('Erreur de mise à jour notification: $e');
    }
  }

  Future<void> markAllRead(String userId) async {
    try {
      await _repository.markAllRead();
      await loadNotifications(userId, silent: true);
    } catch (e) {
      _fail('Erreur de mise à jour notifications: $e');
    }
  }

  Future<void> deleteNotification(String notificationId, String userId) async {
    try {
      await _repository.deleteNotification(notificationId);
      await loadNotifications(userId, silent: true);
    } catch (e) {
      _fail('Erreur de suppression notification: $e');
    }
  }

  /// Appelé par FcmService quand un message push arrive.
  Future<void> onFcmMessage({
    String? title,
    String? body,
    String? type,
    String? eventId,
    String? recipientId,
    String? serviceId,
  }) async {
    try {
      final userId = _userId ?? await _repository.currentUserId();
      if (userId == null) {
        _pending.add(
          _PendingMessage(
            title: title,
            body: body,
            type: type,
            eventId: eventId,
            recipientId: recipientId,
            serviceId: serviceId,
          ),
        );
        return;
      }
      if (recipientId != null && recipientId != userId) return;
      _userId = userId;
      await _repository.saveNotification(
        title: title,
        body: body,
        type: type,
        eventId: eventId,
        recipientId: recipientId,
        serviceId: serviceId,
        authenticatedUserId: userId,
      );
      await loadNotifications(userId, silent: true);
    } catch (e) {
      debugPrint('Saving FCM notification failed: $e');
    }
  }

  /// À appeler quand l'utilisateur vient de se connecter : enregistre les
  /// messages reçus avant la connexion.
  Future<void> flushPending() async {
    if (_pending.isEmpty) return;
    try {
      final userId = _userId ?? await _repository.currentUserId();
      if (userId == null) return;
      _userId = userId;
      await _savePendingFor(userId);
      await loadNotifications(userId, silent: true);
    } catch (e) {
      debugPrint('Flushing pending notifications failed: $e');
    }
  }

  Future<void> _savePendingFor(String userId) async {
    for (final message in List<_PendingMessage>.from(_pending)) {
      await _repository.saveNotification(
        title: message.title,
        body: message.body,
        type: message.type,
        eventId: message.eventId,
        recipientId: message.recipientId,
        serviceId: message.serviceId,
        authenticatedUserId: userId,
      );
      _pending.remove(message);
    }
  }

  /// À appeler à la déconnexion : on oublie l'utilisateur et sa liste.
  void reset() {
    _userId = null;
    _pending.clear();
    if (!isClosed) emit(const NotificationsInitial());
  }

  void _fail(String message) {
    if (isClosed) return;
    if (state is NotificationsLoaded) {
      debugPrint(message);
      return;
    }
    emit(NotificationsError(message));
  }

  @override
  Future<void> close() async {
    await _notificationChanges.cancel();
    await super.close();
  }
}
