import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mool_e_task/core/database/database_backend.dart';

class DatabaseOperationException implements Exception {
  const DatabaseOperationException(
    this.message, {
    this.statusCode,
    this.isConnectivityFailure = false,
  });

  final String message;
  final int? statusCode;
  final bool isConnectivityFailure;

  @override
  String toString() => message;
}

/// HTTP client for the MoulèTask API. Database credentials remain on the API.
class ApiDbHelper extends DatabaseBackend {
  static final ApiDbHelper instance = ApiDbHelper._internal();
  factory ApiDbHelper() => instance;
  ApiDbHelper._internal();

  static const String _apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://moole-e-task.onrender.com/api',
  );
  static const _databaseErrorMessage =
      'Unable to reach the service. Check your connection and try again.';

  final http.Client _client = http.Client();
  String? _accessToken;

  static const _tokenKey = 'mool_task_api_token';

  Future<void> _loadAccessToken() async {
    if (_accessToken != null) return;
    final preferences = await SharedPreferences.getInstance();
    _accessToken = preferences.getString(_tokenKey);
  }

  Future<void> _storeAccessToken(String? token) async {
    _accessToken = token;
    final preferences = await SharedPreferences.getInstance();
    if (token == null) {
      await preferences.remove(_tokenKey);
    } else {
      await preferences.setString(_tokenKey, token);
    }
  }

  Future<void> registerFcmToken(String token) async {
    await _request('POST', '/devices/fcm-token', body: {'token': token});
  }

  Future<void> removeFcmToken(String token) async {
    await _request('DELETE', '/devices/fcm-token', body: {'token': token});
  }

  Future<List<Map<String, dynamic>>> fetchNotificationInbox({
    int limit = 100,
    int offset = 0,
  }) async {
    _validatePagination(limit, offset);
    return _mapList(
      await _request(
        'GET',
        '/notifications/inbox',
        query: {'limit': limit, 'offset': offset},
      ),
    );
  }

  Future<void> acknowledgeNotificationInbox(List<String> ids) async {
    if (ids.isEmpty) return;
    await _request('POST', '/notifications/inbox/ack', body: {'ids': ids});
  }

  void _validatePagination(int limit, int offset) {
    if (limit < 1 || limit > 100 || offset < 0) {
      throw ArgumentError('Pagination requires limit 1-100 and offset >= 0.');
    }
  }

  String? _dateOnlyValue(DateTime? date) {
    if (date == null) return null;
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Uri _uri(String path, [Map<String, Object?>? query]) {
    final base = _apiBaseUrl.endsWith('/')
        ? _apiBaseUrl.substring(0, _apiBaseUrl.length - 1)
        : _apiBaseUrl;
    final apiBase = base.endsWith('/api') ? base : '$base/api';
    final queryParameters = <String, String>{
      for (final entry in (query ?? {}).entries)
        if (entry.value != null) entry.key: entry.value.toString(),
    };
    return Uri.parse('$apiBase$path').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, Object?>? query,
    Map<String, Object?>? body,
    bool authenticated = true,
  }) async {
    if (authenticated) await _loadAccessToken();
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (authenticated && _accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    if (authenticated && _accessToken == null) {
      throw const DatabaseOperationException(
        'Please sign in to continue.',
        statusCode: 401,
      );
    }

    try {
      final request = http.Request(method, _uri(path, query))
        ..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 25));
      final response = await http.Response.fromStream(streamed);
      final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = decoded is Map && decoded['error'] is String
            ? decoded['error'] as String
            : _databaseErrorMessage;
        throw DatabaseOperationException(
          message,
          statusCode: response.statusCode,
        );
      }
      return decoded;
    } catch (error) {
      if (error is DatabaseOperationException) rethrow;
      if (error is TimeoutException) {
        throw const DatabaseOperationException(
          'The service took too long to respond. Please try again.',
          isConnectivityFailure: true,
        );
      }
      if (error is FormatException) {
        throw const DatabaseOperationException(
          'The service returned an invalid response.',
        );
      }
      if (error is http.ClientException) {
        throw const DatabaseOperationException(
          _databaseErrorMessage,
          isConnectivityFailure: true,
        );
      }
      throw const DatabaseOperationException(_databaseErrorMessage);
    }
  }

  Map<String, dynamic> _map(dynamic value) {
    if (value is! Map) {
      throw const DatabaseOperationException(
        'The service returned an invalid response.',
      );
    }
    return Map<String, dynamic>.from(value);
  }

  List<Map<String, dynamic>> _mapList(dynamic value) {
    if (value is! List) {
      throw const DatabaseOperationException(
        'The service returned an invalid response.',
      );
    }
    return value.map(_map).toList(growable: false);
  }

  @override
  Future<Map<String, dynamic>?> loginUser({
    required String courriel,
    required String password,
  }) async {
    try {
      final response = _map(
        await _request(
          'POST',
          '/auth/login',
          authenticated: false,
          body: {'courriel': courriel, 'password': password},
        ),
      );
      final user = response['user'];
      if (user == null) return null;
      await _storeAccessToken(response['token'] as String?);
      return _map(user);
    } on DatabaseOperationException catch (error) {
      if (error.statusCode == 401) return null;
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> insertUtilisateur({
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
    final response = _map(
      await _request(
        'POST',
        '/auth/register',
        authenticated: false,
        body: {
          'nom': nom,
          'prenom': prenom,
          'courriel': courriel,
          'password': password,
          'numeroTelephone': numeroTelephone,
          'wilayaId': wilayaId,
          'communeId': communeId,
          'biographie': biographie,
          'estPrestataire': estPrestataire,
        },
      ),
    );
    await _storeAccessToken(response['token'] as String?);
    return _map(response['user']);
  }

  @override
  Future<Map<String, dynamic>?> getCurrentUser() async {
    await _loadAccessToken();
    if (_accessToken == null) return null;
    try {
      final response = _map(await _request('GET', '/auth/me'));
      return _map(response['user']);
    } on DatabaseOperationException catch (error) {
      if (error.statusCode == 401) {
        await _storeAccessToken(null);
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> updateCurrentUser({
    required String prenom,
    required String nom,
    required String numeroTelephone,
    required int wilayaId,
    int? communeId,
  }) async {
    final response = _map(
      await _request(
        'PATCH',
        '/users/me',
        body: {
          'prenom': prenom,
          'nom': nom,
          'numeroTelephone': numeroTelephone,
          'wilayaId': wilayaId,
          'communeId': communeId,
        },
      ),
    );
    return _map(response['user']);
  }

  @override
  Future<Map<String, dynamic>?> getUtilisateurById(String uuidStr) async {
    final result = await _request(
      'GET',
      '/users/${Uri.encodeComponent(uuidStr)}',
    );
    return result == null ? null : _map(result);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchCategories() async =>
      _mapList(await _request('GET', '/categories', authenticated: false));

  @override
  Future<List<Map<String, dynamic>>> fetchWilayas() async =>
      _mapList(await _request('GET', '/wilayas', authenticated: false));

  @override
  Future<List<Map<String, dynamic>>> fetchCommunesByWilaya(
    int wilayaId,
  ) async => _mapList(
    await _request('GET', '/wilayas/$wilayaId/communes', authenticated: false),
  );

  @override
  Future<List<Map<String, dynamic>>> fetchServices({
    String? type,
    int? categorieId,
    int? wilayaId,
    String? search,
    int limit = 50,
    int offset = 0,
  }) async {
    _validatePagination(limit, offset);
    return _mapList(
      await _request(
        'GET',
        '/services',
        authenticated: false,
        query: {
          'type': type,
          'categorieId': categorieId,
          'wilayaId': wilayaId,
          'search': search,
          'limit': limit,
          'offset': offset,
        },
      ),
    );
  }

  @override
  Future<Map<String, dynamic>> insertService({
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
    if (photoPaths.isNotEmpty) {
      throw UnsupportedError(
        'Photo upload is not available in the API backend.',
      );
    }
    return _map(
      await _request(
        'POST',
        '/services',
        body: {
          'categorieId': categorieId,
          'wilayaId': wilayaId,
          'communeId': communeId,
          'titre': titre,
          'description': description,
          'type': type,
          'prixMin': prixMin,
          'prixMax': prixMax,
        },
      ),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> fetchPhotosForService(
    String serviceId,
  ) async => _mapList(
    await _request(
      'GET',
      '/services/${Uri.encodeComponent(serviceId)}/photos',
      authenticated: false,
    ),
  );

  @override
  Future<List<Map<String, dynamic>>> fetchDemandesForUser(
    String userId,
  ) async => _mapList(await _request('GET', '/demandes'));

  @override
  Future<Map<String, dynamic>> insertDemandeService({
    required String serviceId,
    required String demandeurId,
    required String prestataireId,
    required String message,
    DateTime? dateSouhaitee,
  }) async => _map(
    await _request(
      'POST',
      '/demandes',
      body: {
        'serviceId': serviceId,
        'prestataireId': prestataireId,
        'message': message,
        'dateSouhaitee': _dateOnlyValue(dateSouhaitee),
      },
    ),
  );

  @override
  Future<void> updateDemandeStatut(String demandeId, String statut) async {
    await _request(
      'PATCH',
      '/demandes/${Uri.encodeComponent(demandeId)}/status',
      body: {'statut': statut},
    );
  }

  @override
  Future<void> confirmMission(String missionId) async {
    await _request(
      'PATCH',
      '/missions/${Uri.encodeComponent(missionId)}/confirm',
    );
  }

  @override
  Future<Map<String, dynamic>> createDemandeAndConversation({
    required String serviceId,
    required String demandeurId,
    required String prestataireId,
    required String message,
    DateTime? dateSouhaitee,
  }) async => _map(
    await _request(
      'POST',
      '/chat/start',
      body: {
        'serviceId': serviceId,
        'demandeurId': demandeurId,
        'prestataireId': prestataireId,
        'message': message,
        'dateSouhaitee': _dateOnlyValue(dateSouhaitee),
      },
    ),
  );

  @override
  Future<List<Map<String, dynamic>>> fetchConversationsForUser(
    String userId, {
    int limit = 50,
    int offset = 0,
  }) async {
    _validatePagination(limit, offset);
    return _mapList(
      await _request(
        'GET',
        '/conversations',
        query: {'limit': limit, 'offset': offset},
      ),
    );
  }

  @override
  Future<List<Map<String, dynamic>>> fetchMessagesForConversation(
    String conversationId, {
    int limit = 50,
    int offset = 0,
  }) async {
    _validatePagination(limit, offset);
    return _mapList(
      await _request(
        'GET',
        '/conversations/${Uri.encodeComponent(conversationId)}/messages',
        query: {'limit': limit, 'offset': offset},
      ),
    );
  }

  @override
  Future<Map<String, dynamic>> insertMessage({
    required String conversationId,
    required String expediteurId,
    required String contenu,
  }) async => _map(
    await _request(
      'POST',
      '/conversations/${Uri.encodeComponent(conversationId)}/messages',
      body: {'contenu': contenu},
    ),
  );

  @override
  Future<List<Map<String, dynamic>>> fetchAvisForPrestataire(
    String prestataireId,
  ) async => _mapList(
    await _request(
      'GET',
      '/providers/${Uri.encodeComponent(prestataireId)}/avis',
      authenticated: false,
    ),
  );

  @override
  Future<Map<String, dynamic>> insertAvis({
    required String missionId,
    required String demandeurId,
    required String prestataireId,
    required int note,
    required String commentaire,
  }) async => _map(
    await _request(
      'POST',
      '/avis',
      body: {
        'missionId': missionId,
        'prestataireId': prestataireId,
        'note': note,
        'commentaire': commentaire,
      },
    ),
  );

  @override
  Future<List<Map<String, dynamic>>> fetchNotificationsForUser(
    String userId, {
    int limit = 50,
    int offset = 0,
  }) async {
    _validatePagination(limit, offset);
    return _mapList(
      await _request(
        'GET',
        '/notifications',
        query: {'limit': limit, 'offset': offset},
      ),
    );
  }

  @override
  Future<void> markNotificationRead(String notificationId) async {
    await _request(
      'PATCH',
      '/notifications/${Uri.encodeComponent(notificationId)}/read',
    );
  }

  @override
  Future<void> markAllNotificationsRead() async {
    await _request('PATCH', '/notifications/read-all');
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    await _request(
      'DELETE',
      '/notifications/${Uri.encodeComponent(notificationId)}',
    );
  }

  @override
  Future<List<Map<String, dynamic>>> fetchPlacementsPublicitaires({
    String? emplacement,
  }) async => _mapList(
    await _request(
      'GET',
      '/placements',
      authenticated: false,
      query: {'emplacement': emplacement},
    ),
  );

  @override
  Future<void> logout() => _storeAccessToken(null);

  @override
  Future<void> close() async {
    await logout();
    _client.close();
  }
}
