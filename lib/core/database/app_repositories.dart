import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mool_e_task/core/database/dbhelper.dart';
import 'package:mool_e_task/core/models/utilisateur_model.dart';
import 'package:mool_e_task/core/models/categorie_model.dart';
import 'package:mool_e_task/core/models/location_models.dart';
import 'package:mool_e_task/core/models/service_model.dart';
import 'package:mool_e_task/core/models/demande_service_model.dart';
import 'package:mool_e_task/core/models/chat_models.dart';
import 'package:mool_e_task/core/models/avis_model.dart';
import 'package:mool_e_task/core/models/notification_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:mool_e_task/core/database/dbhelper.dart';
export 'package:mool_e_task/core/models/utilisateur_model.dart';
export 'package:mool_e_task/core/models/categorie_model.dart';
export 'package:mool_e_task/core/models/location_models.dart';
export 'package:mool_e_task/core/models/service_model.dart';
export 'package:mool_e_task/core/models/demande_service_model.dart';
export 'package:mool_e_task/core/models/chat_models.dart';
export 'package:mool_e_task/core/models/avis_model.dart';
export 'package:mool_e_task/core/models/notification_model.dart';

class UserRepository {
  final _db = DbHelper.external;
  final _localDb = DbHelper.local;

  Future<void> _syncLocalUserIfSupported(Map<String, dynamic> user) async {
    if (kIsWeb) return;
    await _localDb.synchronizeExternalUser(user);
  }

  Future<UtilisateurModel?> login(String email, String password) async {
    final userMap = await _db.loginUser(courriel: email, password: password);
    if (userMap == null) return null;
    await _syncLocalUserIfSupported(userMap);
    return UtilisateurModel.fromMap(userMap);
  }

  Future<UtilisateurModel> register({
    required String nom,
    required String prenom,
    required String courriel,
    required String password,
    required String numeroTelephone,
    required int wilayaId,
    int? communeId,
    String? biographie,
    bool estPrestataire = false,
  }) async {
    final res = await _db.insertUtilisateur(
      nom: nom,
      prenom: prenom,
      courriel: courriel,
      password: password,
      numeroTelephone: numeroTelephone,
      wilayaId: wilayaId,
      communeId: communeId,
      biographie: biographie,
      estPrestataire: estPrestataire,
    );
    await _syncLocalUserIfSupported(res);
    return UtilisateurModel.fromMap(res);
  }

  Future<UtilisateurModel?> getById(String id) async {
    final userMap = await _db.getUtilisateurById(id);
    if (userMap != null) return UtilisateurModel.fromMap(userMap);
    return null;
  }

  Future<UtilisateurModel> updateProfile({
    required String prenom,
    required String nom,
    required String numeroTelephone,
    required int wilayaId,
    int? communeId,
  }) async {
    final map = await _db.updateCurrentUser(
      prenom: prenom,
      nom: nom,
      numeroTelephone: numeroTelephone,
      wilayaId: wilayaId,
      communeId: communeId,
    );
    await _syncLocalUserIfSupported(map);
    return UtilisateurModel.fromMap(map);
  }

  Future<UtilisateurModel?> restoreSession() async {
    final userMap = await _db.getCurrentUser();
    if (userMap == null) return null;
    await _syncLocalUserIfSupported(userMap);
    return UtilisateurModel.fromMap(userMap);
  }

  Future<void> logout() async {
    await _db.logout();
    await _localDb.logout();
  }
}

class CategoriesRepository {
  final _db = DbHelper.external;

  Future<List<CategorieModel>> getActiveCategories() async {
    final list = await _db.fetchCategories();
    return list.map(CategorieModel.fromMap).toList();
  }
}

class LocationRepository {
  final _db = DbHelper.external;

  Future<List<WilayaModel>> getWilayas() async {
    final list = await _db.fetchWilayas();
    return list.map(WilayaModel.fromMap).toList();
  }

  Future<List<CommuneModel>> getCommunes(int wilayaId) async {
    final list = await _db.fetchCommunesByWilaya(wilayaId);
    return list.map(CommuneModel.fromMap).toList();
  }
}

class ServiceRepository {
  final _externalDb = DbHelper.external;

  Future<List<ServiceModel>> getServices({
    String? type,
    int? categorieId,
    int? wilayaId,
    String? search,
    int limit = 50,
    int offset = 0,
  }) async {
    final list = await _externalDb.fetchServices(
      type: type,
      categorieId: categorieId,
      wilayaId: wilayaId,
      search: search,
      limit: limit,
      offset: offset,
    );
    return list.map(ServiceModel.fromMap).toList();
  }

  Future<ServiceModel> publishService({
    required String utilisateurId,
    required int categorieId,
    required int wilayaId,
    int? communeId,
    required String titre,
    required String description,
    String type = 'service',
    required double prixMin,
    double? prixMax,
    List<String> photoPaths = const [],
  }) async {
    final map = await _externalDb.insertService(
      utilisateurId: utilisateurId,
      categorieId: categorieId,
      wilayaId: wilayaId,
      communeId: communeId,
      titre: titre,
      description: description,
      type: type,
      prixMin: prixMin,
      prixMax: prixMax,
      photoPaths: photoPaths,
    );
    return ServiceModel.fromMap(map);
  }
}

class DemandeServiceRepository {
  final DatabaseBackend _db;

  DemandeServiceRepository({DatabaseBackend? backend})
    : _db = backend ?? DbHelper.external;

  Future<List<DemandeServiceModel>> getDemandesForUser(String userId) async {
    final list = await _db.fetchDemandesForUser(userId);
    return list.map(DemandeServiceModel.fromMap).toList();
  }

  Future<DemandeServiceModel> createDemande({
    required String serviceId,
    required String demandeurId,
    required String prestataireId,
    required String message,
    DateTime? dateSouhaitee,
  }) async {
    final map = await _db.insertDemandeService(
      serviceId: serviceId,
      demandeurId: demandeurId,
      prestataireId: prestataireId,
      message: message,
      dateSouhaitee: dateSouhaitee,
    );
    return DemandeServiceModel.fromMap(map);
  }

  Future<void> changeStatut(String demandeId, String statut) async {
    await _db.updateDemandeStatut(demandeId, statut);
  }

  Future<void> confirmMission(String missionId) =>
      _db.confirmMission(missionId);
}

class ChatRepository {
  final _db = DbHelper.external;

  Future<List<ConversationPgModel>> getConversations(
    String userId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final list = await _db.fetchConversationsForUser(
      userId,
      limit: limit,
      offset: offset,
    );
    return list.map(ConversationPgModel.fromMap).toList();
  }

  Future<List<MessagePgModel>> getMessages(
    String conversationId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final list = await _db.fetchMessagesForConversation(
      conversationId,
      limit: limit,
      offset: offset,
    );
    return list.map(MessagePgModel.fromMap).toList();
  }

  Future<ConversationPgModel> createDemandeAndConversation({
    required String serviceId,
    required String demandeurId,
    required String prestataireId,
    required String message,
    DateTime? dateSouhaitee,
  }) async {
    final map = await _db.createDemandeAndConversation(
      serviceId: serviceId,
      demandeurId: demandeurId,
      prestataireId: prestataireId,
      message: message,
      dateSouhaitee: dateSouhaitee,
    );
    return ConversationPgModel.fromMap(map);
  }

  Future<MessagePgModel> sendMessage({
    required String conversationId,
    required String expediteurId,
    required String contenu,
  }) async {
    final map = await _db.insertMessage(
      conversationId: conversationId,
      expediteurId: expediteurId,
      contenu: contenu,
    );
    return MessagePgModel.fromMap(map);
  }
}

class AvisRepository {
  final _db = DbHelper.external;

  Future<List<AvisPgModel>> getAvis(String prestataireId) async {
    final list = await _db.fetchAvisForPrestataire(prestataireId);
    return list.map(AvisPgModel.fromMap).toList();
  }

  Future<AvisPgModel> postAvis({
    required String missionId,
    required String demandeurId,
    required String prestataireId,
    required int note,
    required String commentaire,
  }) async {
    final map = await _db.insertAvis(
      missionId: missionId,
      demandeurId: demandeurId,
      prestataireId: prestataireId,
      note: note,
      commentaire: commentaire,
    );
    return AvisPgModel.fromMap(map);
  }
}

class NotificationRepository {
  final _db = DbHelper.local;
  static const _webNotificationsKey = 'mool_task_web_notifications_';

  Future<void> syncInboxNotifications(String userId) async {
    if (await currentUserId() != userId) return;
    final remote = await ApiDbHelper.instance.fetchNotificationInbox();
    final ids = <String>[];
    for (final notification in remote) {
      final id = notification['id']?.toString();
      if (id == null) continue;
      await saveNotification(
        title: notification['titre']?.toString(),
        body: notification['corps']?.toString(),
        type: notification['type']?.toString(),
        eventId: id,
        recipientId: notification['utilisateurid']?.toString(),
        serviceId: notification['serviceid']?.toString(),
        authenticatedUserId: userId,
      );
      ids.add(id);
    }
    await ApiDbHelper.instance.acknowledgeNotificationInbox(ids);
  }

  Future<List<Map<String, dynamic>>> _getWebNotifications(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString('$_webNotificationsKey$userId');
    if (stored == null) return [];
    final decoded = jsonDecode(stored);
    if (decoded is! List) {
      throw const FormatException('Stored web notifications are invalid.');
    }
    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<void> _saveWebNotifications(
    String userId,
    List<Map<String, dynamic>> notifications,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      '$_webNotificationsKey$userId',
      jsonEncode(notifications),
    );
  }

  Future<List<NotificationPgModel>> getNotifications(
    String userId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final list = kIsWeb
        ? (await _getWebNotifications(
            userId,
          )).reversed.skip(offset).take(limit).toList()
        : await _db.fetchNotificationsForUser(
            userId,
            limit: limit,
            offset: offset,
          );
    return list.map(NotificationPgModel.fromMap).toList();
  }

  Future<void> markRead(String notificationId) async {
    if (!kIsWeb) {
      await _db.markNotificationRead(notificationId);
      return;
    }
    final userId = await currentUserId();
    if (userId == null) throw StateError('Please sign in to continue.');
    final notifications = await _getWebNotifications(userId);
    for (final notification in notifications) {
      if (notification['id'] == notificationId) {
        notification['lule'] = DateTime.now().toIso8601String();
        break;
      }
    }
    await _saveWebNotifications(userId, notifications);
  }

  Future<void> markAllRead() async {
    if (!kIsWeb) {
      await _db.markAllNotificationsRead();
      return;
    }
    final userId = await currentUserId();
    if (userId == null) throw StateError('Please sign in to continue.');
    final now = DateTime.now().toIso8601String();
    final notifications = await _getWebNotifications(userId);
    for (final notification in notifications) {
      notification['lule'] ??= now;
    }
    await _saveWebNotifications(userId, notifications);
  }

  Future<void> deleteNotification(String notificationId) async {
    if (!kIsWeb) {
      await LocalDbHelper.instance.deleteNotification(notificationId);
      return;
    }

    final userId = await currentUserId();
    if (userId == null) throw StateError('Please sign in to continue.');
    final notifications = await _getWebNotifications(userId);
    notifications.removeWhere(
      (notification) => notification['id'] == notificationId,
    );
    await _saveWebNotifications(userId, notifications);
  }

  /// Enregistre un message push reçu (titre + message) pour l'utilisateur
  /// connecté.
  Future<void> saveNotification({
    String? title,
    String? body,
    String? type,
    String? eventId,
    String? recipientId,
    String? serviceId,
    String? authenticatedUserId,
  }) async {
    final userId = authenticatedUserId ?? await currentUserId();
    if (userId == null) throw StateError('Please sign in to continue.');
    if (recipientId != null && recipientId != userId) return;
    if (kIsWeb) {
      final notifications = await _getWebNotifications(userId);
      if (eventId != null &&
          notifications.any(
            (notification) => notification['sourceid'] == eventId,
          )) {
        return;
      }
      final validTypes = {
        'nouvelle_demande',
        'message',
        'confirmation',
        'rappel',
        'termine',
      };
      notifications.add({
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
        'utilisateurid': userId,
        'serviceid': null,
        'type': validTypes.contains(type) ? type : 'message',
        'titre': title,
        'corps': body,
        'sourceid': eventId,
        'envoyele': DateTime.now().toIso8601String(),
        'lule': null,
      });
      await _saveWebNotifications(userId, notifications);
      return;
    }
    await LocalDbHelper.instance.insertNotification(
      type: type,
      titre: title,
      corps: body,
      serviceId: serviceId,
      sourceId: eventId,
      expectedUserId: recipientId,
    );
  }

  /// Id de l'utilisateur connecté, ou null si personne n'est connecté.
  Future<String?> currentUserId() async {
    final user = await (kIsWeb ? DbHelper.external : _db).getCurrentUser();
    return user?['id']?.toString();
  }
}
