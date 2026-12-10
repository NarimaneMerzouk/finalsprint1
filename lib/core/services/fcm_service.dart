import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mool_e_task/core/database/api_dbhelper.dart';
import 'package:mool_e_task/core/database/local_dbhelper.dart';

typedef FcmMessageCallback =
    Future<void> Function({
      String? title,
      String? body,
      String? type,
      String? eventId,
      String? recipientId,
      String? serviceId,
    });

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final eventId = message.data['eventId']?.toString() ?? message.messageId;
  final recipientId = message.data['recipientId']?.toString();
  if (recipientId == null) return;
  await LocalDbHelper.instance.insertNotification(
    titre: message.notification?.title ?? message.data['title']?.toString(),
    corps: message.notification?.body ?? message.data['body']?.toString(),
    type: message.data['type']?.toString(),
    serviceId: message.data['serviceId']?.toString(),
    sourceId: eventId,
    expectedUserId: recipientId,
  );
}

class FcmService {
  FcmService._();
  static final FcmService instance = FcmService._();

  bool _enabled = false;
  bool _initStarted = false;
  final Set<String> _handledIds = {};
  FcmMessageCallback? _onMessage;

  Future<void> init({required FcmMessageCallback onMessage}) async {
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.android) return;
    if (_initStarted) return;
    _initStarted = true;

    try {
      if (Firebase.apps.isEmpty) {
        debugPrint('FCM is disabled because Firebase was not initialized.');
        return;
      }
      _onMessage = onMessage;

      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(
          firebaseMessagingBackgroundHandler,
        );
      }

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();

      FirebaseMessaging.onMessage.listen(_handle);
      FirebaseMessaging.onMessageOpenedApp.listen(_handle);
      messaging.onTokenRefresh.listen(_saveToken);

      _enabled = true;

      // Si un utilisateur est déjà connecté, on enregistre son token.
      unawaited(saveTokenForCurrentUser());

      final initial = await messaging.getInitialMessage();
      if (initial != null) await _handle(initial);
    } catch (e) {
      debugPrint('FCM init failed: $e');
    }
  }

  Future<void> saveTokenForCurrentUser() async {
    if (!_enabled) return;
    try {
      const vapidKey = String.fromEnvironment('FIREBASE_WEB_VAPID_KEY');
      final token = await FirebaseMessaging.instance.getToken(
        vapidKey: kIsWeb && vapidKey.isNotEmpty ? vapidKey : null,
      );
      if (token != null) await _saveToken(token);
    } catch (e) {
      debugPrint('FCM token failed: $e');
    }
  }

  /// À appeler AVANT la déconnexion, pour que cet appareil ne reçoive plus
  /// les notifications de l'utilisateur qui part.
  Future<void> removeTokenForCurrentUser() async {
    if (!_enabled) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      try {
        await ApiDbHelper.instance.removeFcmToken(token);
      } catch (error) {
        debugPrint('Removing FCM token from API failed: $error');
      }
      if (kIsWeb) {
        final preferences = await SharedPreferences.getInstance();
        await preferences.remove('mool_task_fcm_token');
      } else {
        await LocalDbHelper.instance.removeDeviceToken(token);
      }
    } catch (e) {
      debugPrint('FCM token removal failed: $e');
    }
  }

  Future<void> _saveToken(String token) async {
    if (kIsWeb) {
      try {
        final preferences = await SharedPreferences.getInstance();
        await preferences.setString('mool_task_fcm_token', token);
      } catch (error) {
        debugPrint('Saving local FCM token failed: $error');
      }
    } else {
      try {
        await LocalDbHelper.instance.saveDeviceToken(token);
      } catch (error) {
        debugPrint('Saving local FCM token failed: $error');
      }
    }
    try {
      await ApiDbHelper.instance.registerFcmToken(token);
    } catch (error) {
      debugPrint('Registering FCM token with API failed: $error');
    }
  }

  Future<void> _handle(RemoteMessage message) async {
    final id = message.messageId;
    if (id != null && !_handledIds.add(id)) return;

    await _onMessage?.call(
      title: message.notification?.title ?? message.data['title']?.toString(),
      body: message.notification?.body ?? message.data['body']?.toString(),
      type: message.data['type']?.toString(),
      eventId: message.data['eventId']?.toString() ?? id,
      recipientId: message.data['recipientId']?.toString(),
      serviceId: message.data['serviceId']?.toString(),
    );
  }
}
