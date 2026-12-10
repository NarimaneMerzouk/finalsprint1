class WilayaModel {
  final int id;
  final int code;
  final String nomFr;

  const WilayaModel({
    required this.id,
    required this.code,
    required this.nomFr,
  });

  factory WilayaModel.fromMap(Map<String, dynamic> map) {
    return WilayaModel(
      id: map['id'] as int,
      code: map['code'] as int,
      nomFr: map['nomfr'] as String? ?? '',
    );
  }
}

class CommuneModel {
  final int id;
  final String nomFr;
  final int wilayaId;

  const CommuneModel({
    required this.id,
    required this.nomFr,
    required this.wilayaId,
  });

  factory CommuneModel.fromMap(Map<String, dynamic> map) {
    return CommuneModel(
      id: map['id'] as int,
      nomFr: map['nomfr'] as String? ?? '',
      wilayaId: map['wilayaid'] as int,
    );
  }
}
