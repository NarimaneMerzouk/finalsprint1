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
  final _localDb = LocalDbHelper.instance;
  static const _webRequestsCacheKey = 'mool_task_cached_requests_';
  static const _webPendingStatusesKey = 'mool_task_pending_request_statuses_';

  DemandeServiceRepository({DatabaseBackend? backend})
    : _db = backend ?? DbHelper.external;

  Future<DemandeServiceSnapshot> getDemandesForUser(String userId) async {
    try {
      var rows = await _db.fetchDemandesForUser(userId);
      if (identical(_db, DbHelper.external)) {
        final pending = await _getPendingStatuses(userId);
        for (final operation in pending) {
          await _db.updateDemandeStatut(
            operation['demandeid'] as String,
            operation['statut'] as String,
          );
          await _removePendingStatus(
            userId,
            operation['operationid'] as String,
          );
        }
        if (pending.isNotEmpty) rows = await _db.fetchDemandesForUser(userId);
      }
      try {
        await _saveCachedDemandes(userId, rows);
      } catch (error) {
        debugPrint('Caching requests for offline use failed: $error');
      }
      return DemandeServiceSnapshot(
        rows.map(DemandeServiceModel.fromMap).toList(),
        isOffline: false,
      );
    } on DatabaseOperationException catch (error) {
      if (!_canUseOfflineData(error)) rethrow;
      final cachedRows = await _getCachedDemandes(userId);
      return DemandeServiceSnapshot(
        cachedRows.map(DemandeServiceModel.fromMap).toList(),
        isOffline: true,
      );
    }
  }

  Future<void> _saveCachedDemandes(
    String userId,
    List<Map<String, dynamic>> demandes,
  ) async {
    if (kIsWeb) {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        '$_webRequestsCacheKey$userId',
        jsonEncode(demandes),
      );
      return;
    }
    await _localDb.cacheDemandesForUser(userId, demandes);
  }

  Future<List<Map<String, dynamic>>> _getCachedDemandes(String userId) async {
    if (!kIsWeb) return _localDb.fetchCachedDemandesForUser(userId);

    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString('$_webRequestsCacheKey$userId');
    if (stored == null) return [];
    final decoded = jsonDecode(stored);
    if (decoded is! List) {
      throw const FormatException('Cached requests are invalid.');
    }
    return decoded.map((item) {
      if (item is! Map) {
        throw const FormatException('Cached requests are invalid.');
      }
      return Map<String, dynamic>.from(item);
    }).toList();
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

  Future<void> changeStatut(
    String demandeId,
    String statut,
    String userId,
  ) async {
    if (!identical(_db, DbHelper.external)) {
      await _db.updateDemandeStatut(demandeId, statut);
      return;
    }

    try {
      await _syncPendingStatuses(userId);
      await _db.updateDemandeStatut(demandeId, statut);
      await _cacheDemandeStatus(userId, demandeId, statut, queueForSync: false);
    } on DatabaseOperationException catch (error) {
      if (!_canUseOfflineData(error)) rethrow;
      await _cacheDemandeStatus(userId, demandeId, statut, queueForSync: true);
    }
  }

  bool _canUseOfflineData(DatabaseOperationException error) =>
      error.isConnectivityFailure ||
      (error.statusCode != null && error.statusCode! >= 500);

  Future<void> _syncPendingStatuses(String userId) async {
    final pending = await _getPendingStatuses(userId);
    for (final operation in pending) {
      await _db.updateDemandeStatut(
        operation['demandeid'] as String,
        operation['statut'] as String,
      );
      await _removePendingStatus(userId, operation['operationid'] as String);
    }
  }

  Future<List<Map<String, dynamic>>> _getPendingStatuses(String userId) async {
    if (!kIsWeb) {
      final rows = await _localDb.fetchPendingDemandeStatuses(userId);
      return rows
          .map(
            (row) => {
              'operationid': row['id'].toString(),
              'demandeid': row['demandeid'] as String,
              'statut': row['statut'] as String,
            },
          )
          .toList();
    }

    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString('$_webPendingStatusesKey$userId');
    if (stored == null) return [];
    final decoded = jsonDecode(stored);
    if (decoded is! List) {
      throw const FormatException('Pending request changes are invalid.');
    }
    return decoded.map((item) {
      if (item is! Map) {
        throw const FormatException('Pending request changes are invalid.');
      }
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  Future<void> _removePendingStatus(String userId, String operationId) async {
    if (!kIsWeb) {
      await _localDb.deletePendingDemandeStatus(operationId);
      return;
    }

    final preferences = await SharedPreferences.getInstance();
    final pending = await _getPendingStatuses(userId);
    pending.removeWhere((item) => item['operationid'] == operationId);
    await preferences.setString(
      '$_webPendingStatusesKey$userId',
      jsonEncode(pending),
    );
  }

  Future<void> _cacheDemandeStatus(
    String userId,
    String demandeId,
    String statut, {
    required bool queueForSync,
  }) async {
    if (!kIsWeb) {
      await _localDb.updateCachedDemandeStatus(
        userId: userId,
        demandeId: demandeId,
        statut: statut,
        queueForSync: queueForSync,
      );
      return;
    }

    final requests = await _getCachedDemandes(userId);
    final index = requests.indexWhere(
      (request) => request['id']?.toString() == demandeId,
    );
    if (index < 0) {
      if (queueForSync) {
        throw StateError('Request is not available in the offline cache.');
      }
      return;
    }
    final request = requests[index];
    _validateCachedTransition(request, userId, statut);
    request['statut'] = statut;
    request['repondule'] = DateTime.now().toIso8601String();
    if (statut == 'acceptee') request['missionstatut'] = 'en_cours';
    if (statut == 'terminee') {
      request['missionstatut'] = 'en_attente_de_confirmation';
    }
    if (queueForSync) {
      final preferences = await SharedPreferences.getInstance();
      final pending = await _getPendingStatuses(userId);
      pending.add({
        'operationid':
            '${DateTime.now().microsecondsSinceEpoch}-${pending.length}',
        'demandeid': demandeId,
        'statut': statut,
      });
      await preferences.setString(
        '$_webPendingStatusesKey$userId',
        jsonEncode(pending),
      );
    }
    await _saveCachedDemandes(userId, requests);
  }

  void _validateCachedTransition(
    Map<String, dynamic> request,
    String userId,
    String statut,
  ) {
    if (request['prestataireid']?.toString() != userId) {
      throw StateError('Only the service provider can update this request.');
    }
    final currentStatus = request['statut']?.toString();
    final allowed =
        currentStatus == statut ||
        ((currentStatus == 'en_attente' || currentStatus == 'attente') &&
            (statut == 'acceptee' || statut == 'refusee')) ||
        ((currentStatus == 'acceptee' || currentStatus == 'en_cours') &&
            (statut == 'terminee' || statut == 'refusee'));
    if (!allowed) {
      throw StateError('This request status transition is not allowed.');
    }
  }

  Future<void> confirmMission(String missionId) =>
      _db.confirmMission(missionId);
}

class DemandeServiceSnapshot {
  final List<DemandeServiceModel> demandes;
  final bool isOffline;

  const DemandeServiceSnapshot(this.demandes, {required this.isOffline});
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
  final _db = DbHelper.external;

  Future<List<NotificationPgModel>> getNotifications(
    String userId, {
    int limit = 50,
    int offset = 0,
  }) async {
    final list = await _db.fetchNotificationsForUser(
      userId,
      limit: limit,
      offset: offset,
    );
    return list.map(NotificationPgModel.fromMap).toList();
  }

  Future<void> markRead(String notificationId) =>
      _db.markNotificationRead(notificationId);

  Future<void> markAllRead() => _db.markAllNotificationsRead();

  Future<void> deleteNotification(String notificationId) =>
      _db.deleteNotification(notificationId);

  /// Id de l'utilisateur connecté, ou null si personne n'est connecté.
  Future<String?> currentUserId() async {
    final user = await _db.getCurrentUser();
    return user?['id']?.toString();
  }
}
