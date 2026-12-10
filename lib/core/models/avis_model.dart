class AvisPgModel {
  final String id;
  final String missionId;
  final String demandeurId;
  final String prestataireId;
  final int note;
  final String commentaire;
  final String? reponsePrestataire;
  final String? demandeurNom;
  final String? demandeurPrenom;
  final DateTime creeLe;

  const AvisPgModel({
    required this.id,
    required this.missionId,
    required this.demandeurId,
    required this.prestataireId,
    required this.note,
    required this.commentaire,
    this.reponsePrestataire,
    this.demandeurNom,
    this.demandeurPrenom,
    required this.creeLe,
  });

  factory AvisPgModel.fromMap(Map<String, dynamic> map) {
    return AvisPgModel(
      id: map['id'].toString(),
      missionId: map['missionid'].toString(),
      demandeurId: map['demandeurid'].toString(),
      prestataireId: map['prestataireid'].toString(),
      note: map['note'] as int? ?? 5,
      commentaire: map['commentaire'] as String? ?? '',
      reponsePrestataire: map['reponseprestataire'] as String?,
      demandeurNom: map['demandeurnom'] as String?,
      demandeurPrenom: map['demandeurprenom'] as String?,
      creeLe: map['creele'] != null
          ? DateTime.tryParse(map['creele'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
