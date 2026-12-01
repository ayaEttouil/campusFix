import '../../../core/models/enums.dart';
import 'annee_resume.dart';
import 'categorie.dart';
import 'utilisateur_resume.dart';

class TicketResume {
  const TicketResume({
    required this.id,
    required this.reference,
    required this.titre,
    required this.description,
    required this.dateCreation,
    required this.priorite,
    required this.statut,
    required this.categorie,
    required this.createur,
    required this.agentAssigne,
    required this.anneeAcademique,
    required this.archive,
  });

  final int id;
  final String reference;
  final String titre;
  final String description;
  final DateTime dateCreation;
  final Priorite priorite;
  final StatutTicket statut;
  final Categorie categorie;
  final UtilisateurResume createur;
  final UtilisateurResume? agentAssigne;
  final AnneeResume anneeAcademique;
  final bool archive;

  bool get estLectureSeule => archive || statut.estCloture;

  factory TicketResume.fromJson(Map<String, dynamic> json) {
    final idBrut = json['id'];
    final reference = json['reference'] as String?;
    final titre = json['titre'] as String?;
    final description = json['description'] as String?;
    final dateCreationBrute = json['dateCreation'] as String?;
    final prioriteBrute = json['priorite'] as String?;
    final statutBrut = json['statut'] as String?;
    final categorieBrute = json['categorie'];
    final createurBrut = json['createur'];
    final anneeBrute = json['anneeAcademique'];
    final agentBrut = json['agentAssigne'];

    if (idBrut is! num ||
        reference == null ||
        reference.isEmpty ||
        titre == null ||
        description == null ||
        dateCreationBrute == null ||
        prioriteBrute == null ||
        statutBrut == null ||
        categorieBrute is! Map ||
        createurBrut is! Map ||
        anneeBrute is! Map) {
      throw const FormatException('Ticket invalide.');
    }

    final dateCreation = DateTime.tryParse(dateCreationBrute);
    if (dateCreation == null) {
      throw const FormatException('Date de création invalide.');
    }

    return TicketResume(
      id: idBrut.toInt(),
      reference: reference,
      titre: titre,
      description: description,
      dateCreation: dateCreation,
      priorite: Priorite.fromApi(prioriteBrute),
      statut: StatutTicket.fromApi(statutBrut),
      categorie: Categorie.fromJson(
        Map<String, dynamic>.from(categorieBrute),
      ),
      createur: UtilisateurResume.fromJson(
        Map<String, dynamic>.from(createurBrut),
      ),
      agentAssigne: agentBrut is Map
          ? UtilisateurResume.fromJson(Map<String, dynamic>.from(agentBrut))
          : null,
      anneeAcademique: AnneeResume.fromJson(
        Map<String, dynamic>.from(anneeBrute),
      ),
      archive: json['archive'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'reference': reference,
        'titre': titre,
        'description': description,
        'dateCreation': dateCreation.toIso8601String(),
        'priorite': priorite.apiValue,
        'statut': statut.apiValue,
        'categorie': categorie.toJson(),
        'createur': createur.toJson(),
        'agentAssigne': agentAssigne?.toJson(),
        'anneeAcademique': anneeAcademique.toJson(),
        'archive': archive,
      };
}
