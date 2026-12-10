class UtilisateurModel {
  final String id;
  final String nom;
  final String prenom;
  final String courriel;
  final String numeroTelephone;
  final int wilayaId;
  final int? communeId;
  final String? biographie;
  final bool estPrestataireFondateur;
  final DateTime creeLe;

  const UtilisateurModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.courriel,
    required this.numeroTelephone,
    required this.wilayaId,
    this.communeId,
    this.biographie,
    this.estPrestataireFondateur = false,
    required this.creeLe,
  });

  String get fullName => '$prenom $nom';

  factory UtilisateurModel.fromMap(Map<String, dynamic> map) {
    return UtilisateurModel(
      id: map['id'].toString(),
      nom: map['nom'] as String? ?? '',
      prenom: map['prenom'] as String? ?? '',
      courriel: map['courriel'] as String? ?? '',
      numeroTelephone: map['numerotelephone'] as String? ?? '',
      wilayaId: map['wilayaid'] as int? ?? 16,
      communeId: map['communeid'] as int?,
      biographie: map['biographie'] as String?,
      estPrestataireFondateur: map['estprestatairefondateur'] as bool? ?? false,
      creeLe: map['creele'] != null
          ? DateTime.tryParse(map['creele'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'nom': nom,
    'prenom': prenom,
    'courriel': courriel,
    'numerotelephone': numeroTelephone,
    'wilayaid': wilayaId,
    'communeid': communeId,
    'biographie': biographie,
    'estprestatairefondateur': estPrestataireFondateur,
    'creele': creeLe.toIso8601String(),
  };
}
