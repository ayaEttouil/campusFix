import '../../tickets/data/utilisateur_resume.dart';

class Commentaire {
  const Commentaire({
    required this.id,
    required this.texte,
    required this.date,
    required this.auteur,
  });

  final int id;
  final String texte;
  final DateTime date;
  final UtilisateurResume auteur;

  factory Commentaire.fromJson(Map<String, dynamic> json) {
    final idBrut = json['id'];
    final texte = json['texte'] as String?;
    final dateBrute = json['date'] as String?;
    final auteurBrut = json['auteur'];

    if (idBrut is! num ||
        texte == null ||
        dateBrute == null ||
        auteurBrut is! Map) {
      throw const FormatException('Commentaire invalide.');
    }

    final date = DateTime.tryParse(dateBrute);
    if (date == null) {
      throw const FormatException('Date de commentaire invalide.');
    }

    return Commentaire(
      id: idBrut.toInt(),
      texte: texte,
      date: date,
      auteur: UtilisateurResume.fromJson(
        Map<String, dynamic>.from(auteurBrut),
      ),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'texte': texte,
        'date': date.toIso8601String(),
        'auteur': auteur.toJson(),
      };
}
