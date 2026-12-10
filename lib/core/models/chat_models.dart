class ConversationPgModel {
  final String id;
  final String demandeId;
  final String? demandeurId;
  final String? prestataireId;
  final String? lastMessage;
  final String? demandeurNom;
  final String? demandeurPrenom;
  final String? prestataireNom;
  final String? prestatairePrenom;
  final DateTime creeLe;

  const ConversationPgModel({
    required this.id,
    required this.demandeId,
    this.demandeurId,
    this.prestataireId,
    this.lastMessage,
    this.demandeurNom,
    this.demandeurPrenom,
    this.prestataireNom,
    this.prestatairePrenom,
    required this.creeLe,
  });

  factory ConversationPgModel.fromMap(Map<String, dynamic> map) {
    return ConversationPgModel(
      id: map['id'].toString(),
      demandeId: map['demandeid'].toString(),
      demandeurId: map['demandeurid']?.toString(),
      prestataireId: map['prestataireid']?.toString(),
      lastMessage: map['derniermessage'] as String?,
      demandeurNom: map['demandeurnom'] as String?,
      demandeurPrenom: map['demandeurprenom'] as String?,
      prestataireNom: map['prestatairenom'] as String?,
      prestatairePrenom: map['prestataireprenom'] as String?,
      creeLe: map['creele'] != null
          ? DateTime.tryParse(map['creele'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class MessagePgModel {
  final String id;
  final String conversationId;
  final String expediteurId;
  final String contenu;
  final DateTime envoyeLe;
  final DateTime? luLe;
  final String? expediteurNom;
  final String? expediteurPrenom;

  const MessagePgModel({
    required this.id,
    required this.conversationId,
    required this.expediteurId,
    required this.contenu,
    required this.envoyeLe,
    this.luLe,
    this.expediteurNom,
    this.expediteurPrenom,
  });

  factory MessagePgModel.fromMap(Map<String, dynamic> map) {
    return MessagePgModel(
      id: map['id'].toString(),
      conversationId: map['conversationid'].toString(),
      expediteurId: map['expediteurid'].toString(),
      contenu: map['contenu'] as String? ?? '',
      envoyeLe: map['envoyele'] != null
          ? DateTime.tryParse(map['envoyele'].toString()) ?? DateTime.now()
          : DateTime.now(),
      luLe: map['lule'] != null
          ? DateTime.tryParse(map['lule'].toString())
          : null,
      expediteurNom: map['expediteurnom'] as String?,
      expediteurPrenom: map['expediteurprenom'] as String?,
    );
  }
}
