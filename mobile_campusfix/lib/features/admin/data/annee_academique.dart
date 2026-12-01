class AnneeAcademique {
  const AnneeAcademique({
    required this.id,
    required this.libelle,
    required this.dateDebut,
    required this.dateFin,
    required this.active,
    required this.archivee,
    required this.compteurReference,
  });

  final int id;
  final String libelle;
  final DateTime dateDebut;
  final DateTime dateFin;
  final bool active;
  final bool archivee;
  final int compteurReference;

  factory AnneeAcademique.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final libelle = json['libelle'] as String?;
    final debutBrut = json['dateDebut'] as String?;
    final finBrute = json['dateFin'] as String?;
    final compteur = json['compteurReference'];

    final debut = debutBrut == null ? null : DateTime.tryParse(debutBrut);
    final fin = finBrute == null ? null : DateTime.tryParse(finBrute);

    if (id is! num ||
        libelle == null ||
        debut == null ||
        fin == null ||
        compteur is! num) {
      throw const FormatException('Année académique invalide.');
    }

    return AnneeAcademique(
      id: id.toInt(),
      libelle: libelle,
      dateDebut: debut,
      dateFin: fin,
      active: json['active'] as bool? ?? false,
      archivee: json['archivee'] as bool? ?? false,
      compteurReference: compteur.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'libelle': libelle,
        'dateDebut': dateDebut.toIso8601String().split('T').first,
        'dateFin': dateFin.toIso8601String().split('T').first,
        'active': active,
        'archivee': archivee,
        'compteurReference': compteurReference,
      };
}
