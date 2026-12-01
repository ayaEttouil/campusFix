import '../../../core/models/enums.dart';
import 'utilisateur_resume.dart';

class HistoriqueStatut {
  const HistoriqueStatut({
    required this.id,
    required this.ancienStatut,
    required this.nouveauStatut,
    required this.dateChangement,
    required this.auteur,
  });

  final int id;
  final StatutTicket? ancienStatut;
  final StatutTicket nouveauStatut;
  final DateTime dateChangement;
  final UtilisateurResume auteur;

  factory HistoriqueStatut.fromJson(Map<String, dynamic> json) {
    final idBrut = json['id'];
    final ancienBrut = json['ancienStatut'] as String?;
    final nouveauBrut = json['nouveauStatut'] as String?;
    final dateBrute = json['dateChangement'] as String?;
    final auteurBrut = json['auteur'];

    if (idBrut is! num ||
        nouveauBrut == null ||
        dateBrute == null ||
        auteurBrut is! Map) {
      throw const FormatException('Historique de statut invalide.');
    }

    final dateChangement = DateTime.tryParse(dateBrute);
    if (dateChangement == null) {
      throw const FormatException('Date d’historique invalide.');
    }

    return HistoriqueStatut(
      id: idBrut.toInt(),
      ancienStatut: ancienBrut == null ? null : StatutTicket.fromApi(ancienBrut),
      nouveauStatut: StatutTicket.fromApi(nouveauBrut),
      dateChangement: dateChangement,
      auteur: UtilisateurResume.fromJson(
        Map<String, dynamic>.from(auteurBrut),
      ),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'ancienStatut': ancienStatut?.apiValue,
        'nouveauStatut': nouveauStatut.apiValue,
        'dateChangement': dateChangement.toIso8601String(),
        'auteur': auteur.toJson(),
      };
}
