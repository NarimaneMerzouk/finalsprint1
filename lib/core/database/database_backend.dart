abstract class DatabaseBackend {
  Future<void> synchronizeExternalUser(Map<String, dynamic> user) async {}

  Future<Map<String, dynamic>?> loginUser({
    required String courriel,
    required String password,
  });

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
  });

  Future<Map<String, dynamic>?> getCurrentUser();

  Future<Map<String, dynamic>> updateCurrentUser({
    required String prenom,
    required String nom,
    required String numeroTelephone,
    required int wilayaId,
    int? communeId,
  });

  Future<Map<String, dynamic>?> getUtilisateurById(String uuidStr);

  Future<List<Map<String, dynamic>>> fetchCategories();

  Future<List<Map<String, dynamic>>> fetchWilayas();

  Future<List<Map<String, dynamic>>> fetchCommunesByWilaya(int wilayaId);

  Future<List<Map<String, dynamic>>> fetchServices({
    String? type,
    int? categorieId,
    int? wilayaId,
    String? search,
    int limit = 50,
    int offset = 0,
  });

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
  });

  Future<List<Map<String, dynamic>>> fetchPhotosForService(String serviceId);

  Future<List<Map<String, dynamic>>> fetchDemandesForUser(String userId);

  Future<Map<String, dynamic>> insertDemandeService({
    required String serviceId,
    required String demandeurId,
    required String prestataireId,
    required String message,
    DateTime? dateSouhaitee,
  });

  Future<void> updateDemandeStatut(String demandeId, String statut);

  Future<void> confirmMission(String missionId);

  Future<Map<String, dynamic>> createDemandeAndConversation({
    required String serviceId,
    required String demandeurId,
    required String prestataireId,
    required String message,
    DateTime? dateSouhaitee,
  });

  Future<List<Map<String, dynamic>>> fetchConversationsForUser(
    String userId, {
    int limit = 50,
    int offset = 0,
  });

  Future<List<Map<String, dynamic>>> fetchMessagesForConversation(
    String conversationId, {
    int limit = 50,
    int offset = 0,
  });

  Future<Map<String, dynamic>> insertMessage({
    required String conversationId,
    required String expediteurId,
    required String contenu,
  });

  Future<List<Map<String, dynamic>>> fetchAvisForPrestataire(
    String prestataireId,
  );

  Future<Map<String, dynamic>> insertAvis({
    required String missionId,
    required String demandeurId,
    required String prestataireId,
    required int note,
    required String commentaire,
  });

  Future<List<Map<String, dynamic>>> fetchNotificationsForUser(
    String userId, {
    int limit = 50,
    int offset = 0,
  });

  Future<void> markNotificationRead(String notificationId);

  Future<void> markAllNotificationsRead();

  Future<void> deleteNotification(String notificationId);

  Future<List<Map<String, dynamic>>> fetchPlacementsPublicitaires({
    String? emplacement,
  });

  Future<void> logout();

  Future<void> close();
}
