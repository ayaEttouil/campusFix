import '../../tickets/data/utilisateur_resume.dart';
import 'statut_rapport.dart';

class Rapport {
  const Rapport({
    required this.id,
    required this.titre,
    required this.periode,
    required this.contenu,
    required this.dateCreation,
    required this.statut,
    required this.auteur,
  });

  final int id;
  final String titre;
  final String periode;
  final String contenu;
  final DateTime dateCreation;
  final StatutRapport statut;
  final UtilisateurResume auteur;

  bool get estModifiable => statut == StatutRapport.brouillon;

  factory Rapport.fromJson(Map<String, dynamic> json) {
    final idBrut = json['id'];
    final titre = json['titre'] as String?;
    final periode = json['periode'] as String?;
    final contenu = json['contenu'] as String?;
    final dateBrute = json['dateCreation'] as String?;
    final statutBrut = json['statut'] as String?;
    final auteurBrut = json['auteur'];

    if (idBrut is! num ||
        titre == null ||
        periode == null ||
        contenu == null ||
        dateBrute == null ||
        statutBrut == null ||
        auteurBrut is! Map) {
      throw const FormatException('Rapport invalide.');
    }

    final dateCreation = DateTime.tryParse(dateBrute);
    if (dateCreation == null) {
      throw const FormatException('Date de rapport invalide.');
    }

    return Rapport(
      id: idBrut.toInt(),
      titre: titre,
      periode: periode,
      contenu: contenu,
      dateCreation: dateCreation,
      statut: StatutRapport.fromApi(statutBrut),
      auteur: UtilisateurResume.fromJson(
        Map<String, dynamic>.from(auteurBrut),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titre': titre,
        'periode': periode,
        'contenu': contenu,
        'dateCreation': dateCreation.toIso8601String(),
        'statut': statut.apiValue,
        'auteur': auteur.toJson(),
      };
}
