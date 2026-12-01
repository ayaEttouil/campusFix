import 'annee_academique.dart';

class PrevisualisationArchivage {
  const PrevisualisationArchivage({
    required this.annee,
    required this.totalTickets,
    required this.ticketsClotures,
    required this.ticketsNonClotures,
    required this.nouvelleAnneeLibelle,
    required this.nouvelleDateDebut,
    required this.nouvelleDateFin,
  });

  final AnneeAcademique annee;
  final int totalTickets;
  final int ticketsClotures;
  final int ticketsNonClotures;
  final String nouvelleAnneeLibelle;
  final DateTime nouvelleDateDebut;
  final DateTime nouvelleDateFin;

  factory PrevisualisationArchivage.fromJson(Map<String, dynamic> json) {
    final anneeBrute = json['annee'];
    final total = json['totalTickets'];
    final clotures = json['ticketsClotures'];
    final nonClotures = json['ticketsNonClotures'];
    final libelle = json['nouvelleAnneeLibelle'] as String?;
    final debutBrut = json['nouvelleDateDebut'] as String?;
    final finBrute = json['nouvelleDateFin'] as String?;

    final debut = debutBrut == null ? null : DateTime.tryParse(debutBrut);
    final fin = finBrute == null ? null : DateTime.tryParse(finBrute);

    if (anneeBrute is! Map ||
        total is! num ||
        clotures is! num ||
        nonClotures is! num ||
        libelle == null ||
        debut == null ||
        fin == null) {
      throw const FormatException('Prévisualisation d’archivage invalide.');
    }

    return PrevisualisationArchivage(
      annee: AnneeAcademique.fromJson(
        Map<String, dynamic>.from(anneeBrute),
      ),
      totalTickets: total.toInt(),
      ticketsClotures: clotures.toInt(),
      ticketsNonClotures: nonClotures.toInt(),
      nouvelleAnneeLibelle: libelle,
      nouvelleDateDebut: debut,
      nouvelleDateFin: fin,
    );
  }

  Map<String, dynamic> toJson() => {
        'annee': annee.toJson(),
        'totalTickets': totalTickets,
        'ticketsClotures': ticketsClotures,
        'ticketsNonClotures': ticketsNonClotures,
        'nouvelleAnneeLibelle': nouvelleAnneeLibelle,
        'nouvelleDateDebut':
            nouvelleDateDebut.toIso8601String().split('T').first,
        'nouvelleDateFin':
            nouvelleDateFin.toIso8601String().split('T').first,
      };
}
