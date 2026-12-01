import 'package:campusfix_mobile/features/admin/data/annee_academique.dart';
import 'package:campusfix_mobile/features/admin/data/archivage_result.dart';
import 'package:campusfix_mobile/features/admin/data/page_utilisateurs.dart';
import 'package:campusfix_mobile/features/admin/data/previsualisation_archivage.dart';
import 'package:campusfix_mobile/features/admin/data/utilisateur_gestion.dart';
import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parse une année académique', () {
    final annee = AnneeAcademique.fromJson(_anneeJson());

    expect(annee.id, 1);
    expect(annee.libelle, '2026-2027');
    expect(annee.active, isTrue);
    expect(annee.archivee, isFalse);
    expect(annee.compteurReference, 4);
  });

  test('parse la prévisualisation d’archivage', () {
    final preview = PrevisualisationArchivage.fromJson(<String, dynamic>{
      'annee': _anneeJson(),
      'totalTickets': 4,
      'ticketsClotures': 1,
      'ticketsNonClotures': 3,
      'nouvelleAnneeLibelle': '2027-2028',
      'nouvelleDateDebut': '2027-09-01',
      'nouvelleDateFin': '2028-08-31',
    });

    expect(preview.totalTickets, 4);
    expect(preview.ticketsNonClotures, 3);
    expect(preview.nouvelleAnneeLibelle, '2027-2028');
  });

  test('parse la page d’utilisateurs', () {
    final page = PageUtilisateurs.fromJson(<String, dynamic>{
      'contenu': [
        {
          'id': 1,
          'nom': 'Administrateur CampusFix',
          'email': 'admin@campusfix.ma',
          'role': 'ADMIN',
          'actif': true,
        },
      ],
      'page': 0,
      'taille': 100,
      'totalElements': 1,
      'totalPages': 1,
    });

    expect(page.contenu, hasLength(1));
    expect(page.contenu.single.role, Role.admin);
    expect(page.contenu.single.actif, isTrue);
    expect(page.totalElements, 1);
  });

  test('parse le résultat d’archivage', () {
    final resultat = ArchivageResult.fromJson(<String, dynamic>{
      'anneeArchivee': {
        ..._anneeJson(),
        'active': false,
        'archivee': true,
      },
      'nouvelleAnnee': {
        'id': 2,
        'libelle': '2027-2028',
        'dateDebut': '2027-09-01',
        'dateFin': '2028-08-31',
        'active': true,
        'archivee': false,
        'compteurReference': 0,
      },
      'choix': 'CLOTURER',
      'ticketsArchives': 4,
      'ticketsCloturesAutomatiquement': 3,
      'ticketsReportes': 0,
    });

    expect(resultat.anneeArchivee.archivee, isTrue);
    expect(resultat.nouvelleAnnee.libelle, '2027-2028');
    expect(resultat.choix, ChoixArchivage.cloturer);
    expect(resultat.ticketsArchives, 4);
    expect(resultat.ticketsCloturesAutomatiquement, 3);
  });

  test('parse un utilisateur de gestion', () {
    final utilisateur = UtilisateurGestion.fromJson(<String, dynamic>{
      'id': 1,
      'nom': 'Administrateur CampusFix',
      'email': 'admin@campusfix.ma',
      'role': 'ADMIN',
      'actif': true,
    });

    expect(utilisateur.nom, 'Administrateur CampusFix');
    expect(utilisateur.role, Role.admin);
  });
}

Map<String, dynamic> _anneeJson() {
  return <String, dynamic>{
    'id': 1,
    'libelle': '2026-2027',
    'dateDebut': '2026-09-01',
    'dateFin': '2027-08-31',
    'active': true,
    'archivee': false,
    'compteurReference': 4,
  };
}
