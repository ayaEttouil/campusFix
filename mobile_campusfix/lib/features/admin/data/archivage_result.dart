import 'annee_academique.dart';

enum ChoixArchivage {
  cloturer('CLOTURER', 'Clôturer'),
  reporter('REPORTER', 'Reporter');

  const ChoixArchivage(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

class ArchivageResult {
  const ArchivageResult({
    required this.anneeArchivee,
    required this.nouvelleAnnee,
    required this.choix,
    required this.ticketsArchives,
    required this.ticketsCloturesAutomatiquement,
    required this.ticketsReportes,
  });

  final AnneeAcademique anneeArchivee;
  final AnneeAcademique nouvelleAnnee;
  final ChoixArchivage choix;
  final int ticketsArchives;
  final int ticketsCloturesAutomatiquement;
  final int ticketsReportes;

  factory ArchivageResult.fromJson(Map<String, dynamic> json) {
    final archivee = json['anneeArchivee'];
    final nouvelle = json['nouvelleAnnee'];
    final choixBrut = json['choix'] as String?;
    final archives = json['ticketsArchives'];
    final clotures = json['ticketsCloturesAutomatiquement'];
    final reportes = json['ticketsReportes'];

    if (archivee is! Map ||
        nouvelle is! Map ||
        choixBrut == null ||
        archives is! num ||
        clotures is! num ||
        reportes is! num) {
      throw const FormatException('Résultat d’archivage invalide.');
    }

    final choix = ChoixArchivage.values.firstWhere(
      (element) => element.apiValue == choixBrut,
      orElse: () => throw const FormatException('Choix d’archivage inconnu.'),
    );

    return ArchivageResult(
      anneeArchivee: AnneeAcademique.fromJson(
        Map<String, dynamic>.from(archivee),
      ),
      nouvelleAnnee: AnneeAcademique.fromJson(
        Map<String, dynamic>.from(nouvelle),
      ),
      choix: choix,
      ticketsArchives: archives.toInt(),
      ticketsCloturesAutomatiquement: clotures.toInt(),
      ticketsReportes: reportes.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'anneeArchivee': anneeArchivee.toJson(),
        'nouvelleAnnee': nouvelleAnnee.toJson(),
        'choix': choix.apiValue,
        'ticketsArchives': ticketsArchives,
        'ticketsCloturesAutomatiquement': ticketsCloturesAutomatiquement,
        'ticketsReportes': ticketsReportes,
      };
}
