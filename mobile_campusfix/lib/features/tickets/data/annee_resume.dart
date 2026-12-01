class AnneeResume {
  const AnneeResume({required this.id, required this.libelle});

  final int id;
  final String libelle;

  factory AnneeResume.fromJson(Map<String, dynamic> json) {
    final idBrut = json['id'];
    final libelle = json['libelle'] as String?;

    if (idBrut is! num || libelle == null || libelle.trim().isEmpty) {
      throw const FormatException('Année académique invalide.');
    }

    return AnneeResume(id: idBrut.toInt(), libelle: libelle.trim());
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'libelle': libelle,
      };
}
