double? _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return value == null ? null : double.tryParse(value.toString());
}

class ServiceModel {
  final String id;
  final int categorieId;
  final String titre;
  final String description;
  final String type; // 'service' or 'demande'
  final double prixMin;
  final double? prixMax;
  final double? prixFinal;
  final int wilayaId;
  final int? communeId;
  final String utilisateurId;
  final String? categorieNom;
  final String? wilayaNom;
  final String? communeNom;
  final String? utilisateurNom;
  final String? utilisateurPrenom;
  final String? utilisateurTel;
  final DateTime creeLe;

  const ServiceModel({
    required this.id,
    required this.categorieId,
    required this.titre,
    required this.description,
    this.type = 'service',
    required this.prixMin,
    this.prixMax,
    this.prixFinal,
    required this.wilayaId,
    this.communeId,
    required this.utilisateurId,
    this.categorieNom,
    this.wilayaNom,
    this.communeNom,
    this.utilisateurNom,
    this.utilisateurPrenom,
    this.utilisateurTel,
    required this.creeLe,
  });

  String get authorName => '${utilisateurPrenom ?? ''} ${utilisateurNom ?? ''}'.trim();

  factory ServiceModel.fromMap(Map<String, dynamic> map) {
    return ServiceModel(
      id: map['id'].toString(),
      categorieId: map['categorieid'] as int? ?? 1,
      titre: map['titre'] as String? ?? '',
      description: map['description'] as String? ?? '',
      type: map['type'] as String? ?? 'service',
      prixMin: _toDouble(map['prixmin']) ?? 0.0,
      prixMax: _toDouble(map['prixmax']),
      prixFinal: _toDouble(map['prixfinal']),
      wilayaId: map['wilayaid'] as int? ?? 16,
      communeId: map['communeid'] as int?,
      utilisateurId: map['utilisateurid'].toString(),
      categorieNom: map['categorienom'] as String?,
      wilayaNom: map['wilayanom'] as String?,
      communeNom: map['communenom'] as String?,
      utilisateurNom: map['utilisateurnom'] as String?,
      utilisateurPrenom: map['utilisateurprenom'] as String?,
      utilisateurTel: map['utilisateurtel'] as String?,
      creeLe: map['creele'] != null
          ? DateTime.tryParse(map['creele'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
