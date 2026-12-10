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

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationRepository _repository;
  String? _userId;
  Timer? _pollTimer;
  bool _pollInProgress = false;
  bool _loading = false;

  NotificationsCubit({NotificationRepository? repository})
    : _repository = repository ?? NotificationRepository(),
      super(const NotificationsInitial());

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
    if (_userId != userId) {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
    _userId = userId;
    _startPolling(userId);
    if (_loading) return;
    _loading = true;
    if (!silent) emit(const NotificationsLoading());
    try {
      if (_userId != userId) return;
      final notifications = await _repository.getNotifications(
        userId,
        limit: limit,
        offset: offset,
      );
      if (isClosed || _userId != userId) return;
      emit(NotificationsLoaded(notifications));
    } catch (e) {
      if (_userId == userId) {
        _fail('Erreur chargement notifications: $e');
      }
    } finally {
      _loading = false;
      final currentUserId = _userId;
      if (!isClosed && currentUserId != null && currentUserId != userId) {
        unawaited(loadNotifications(currentUserId, silent: true));
      }
    }
  }

  void _startPolling(String userId) {
    if (_pollTimer != null) return;
    _pollTimer = Timer.periodic(const Duration(seconds: 15), (_) async {
      if (_userId != userId || _pollInProgress || isClosed) return;
      _pollInProgress = true;
      try {
        await loadNotifications(userId, silent: true);
      } finally {
        _pollInProgress = false;
      }
    });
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

  /// Called when Firebase delivers a message to this application.
  Future<void> onFcmMessage({String? recipientId}) async {
    try {
      final userId = _userId ?? await _repository.currentUserId();
      if (userId == null) return;
      if (recipientId != null && recipientId != userId) return;
      _userId = userId;
      await loadNotifications(userId, silent: true);
    } catch (e) {
      debugPrint('Loading Firebase notification failed: $e');
    }
  }

  /// À appeler à la déconnexion : on oublie l'utilisateur et sa liste.
  void reset() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _userId = null;
    _pollInProgress = false;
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
    _pollTimer?.cancel();
    await super.close();
  }
}
