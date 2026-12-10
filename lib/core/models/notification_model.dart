class NotificationPgModel {
  final String id;
  final String utilisateurId;
  final String? serviceId;
  final String
  type; // 'nouvelle_demande', 'message', 'confirmation', 'rappel', 'termine'
  final String? titre; // vrai titre reçu (push Firebase)
  final String? corps; // vrai message reçu (push Firebase)
  final DateTime envoyeLe;
  final DateTime? luLe;

  const NotificationPgModel({
    required this.id,
    required this.utilisateurId,
    this.serviceId,
    required this.type,
    this.titre,
    this.corps,
    required this.envoyeLe,
    this.luLe,
  });

  bool get isRead => luLe != null;

  factory NotificationPgModel.fromMap(Map<String, dynamic> map) {
    return NotificationPgModel(
      id: map['id'].toString(),
      utilisateurId: map['utilisateurid'].toString(),
      serviceId: map['serviceid']?.toString(),
      type: map['type'] as String? ?? 'message',
      titre: map['titre']?.toString(),
      corps: map['corps']?.toString(),
      envoyeLe: map['envoyele'] != null
          ? DateTime.tryParse(map['envoyele'].toString()) ?? DateTime.now()
          : DateTime.now(),
      luLe: map['lule'] != null
          ? DateTime.tryParse(map['lule'].toString())
          : null,
    );
  }
}
