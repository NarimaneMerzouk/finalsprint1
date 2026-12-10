class DemandeServiceModel {
  final String id;
  final String serviceId;
  final String demandeurId;
  final String prestataireId;
  final String message;
  final DateTime? dateSouhaitee;
  final String statut; // 'en_attente', 'acceptee', 'refusee', 'terminee'
  final String? missionId;
  final String? missionStatut;
  final double? servicePrixMin;
  final String? serviceTitre;
  final String? demandeurNom;
  final String? demandeurPrenom;
  final String? prestataireNom;
  final String? prestatairePrenom;
  final DateTime creeLe;
  final DateTime? reponduLe;

  const DemandeServiceModel({
    required this.id,
    required this.serviceId,
    required this.demandeurId,
    required this.prestataireId,
    required this.message,
    this.dateSouhaitee,
    required this.statut,
    this.missionId,
    this.missionStatut,
    this.servicePrixMin,
    this.serviceTitre,
    this.demandeurNom,
    this.demandeurPrenom,
    this.prestataireNom,
    this.prestatairePrenom,
    required this.creeLe,
    this.reponduLe,
  });

  factory DemandeServiceModel.fromMap(Map<String, dynamic> map) {
    return DemandeServiceModel(
      id: map['id'].toString(),
      serviceId: map['serviceid'].toString(),
      demandeurId: map['demandeurid'].toString(),
      prestataireId: map['prestataireid'].toString(),
      message: map['message'] as String? ?? '',
      dateSouhaitee: map['datesouhaitee'] == null
          ? null
          : DateTime.tryParse(map['datesouhaitee'].toString()),
      statut: map['statut'] as String? ?? 'en_attente',
      missionId: map['missionid']?.toString(),
      missionStatut: map['missionstatut'] as String?,
      servicePrixMin: map['serviceprixmin'] is num
          ? (map['serviceprixmin'] as num).toDouble()
          : double.tryParse(map['serviceprixmin']?.toString() ?? ''),
      serviceTitre: map['servicetitre'] as String?,
      demandeurNom: map['demandeurnom'] as String?,
      demandeurPrenom: map['demandeurprenom'] as String?,
      prestataireNom: map['prestatairenom'] as String?,
      prestatairePrenom: map['prestataireprenom'] as String?,
      creeLe: map['creele'] != null
          ? DateTime.tryParse(map['creele'].toString()) ?? DateTime.now()
          : DateTime.now(),
      reponduLe: map['repondule'] != null
          ? DateTime.tryParse(map['repondule'].toString())
          : null,
    );
  }
}
