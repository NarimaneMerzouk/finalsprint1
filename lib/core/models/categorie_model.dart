class CategorieModel {
  final int id;
  final String nomFr;
  final bool estActive;

  const CategorieModel({
    required this.id,
    required this.nomFr,
    this.estActive = true,
  });

  factory CategorieModel.fromMap(Map<String, dynamic> map) {
    return CategorieModel(
      id: map['id'] as int,
      nomFr: map['nomfr'] as String? ?? '',
      estActive: map['estactive'] as bool? ?? true,
    );
  }
}
