import 'package:campusfix_mobile/features/rapports/data/rapport.dart';
import 'package:campusfix_mobile/features/rapports/data/statut_rapport.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parse un rapport du backend', () {
    final rapport = Rapport.fromJson(<String, dynamic>{
      'id': 1,
      'titre': 'Bilan réseau',
      'periode': '2026-2027',
      'contenu': 'Bilan des interventions réseau.',
      'dateCreation': '2026-11-23T00:40:10.193706',
      'statut': 'BROUILLON',
      'auteur': {
        'id': 2,
        'nom': 'Adjoint CampusFix',
        'email': 'adjoint@campusfix.ma',
        'role': 'ADJOINT',
      },
    });

    expect(rapport.id, 1);
    expect(rapport.titre, 'Bilan réseau');
    expect(rapport.periode, '2026-2027');
    expect(rapport.statut, StatutRapport.brouillon);
    expect(rapport.estModifiable, isTrue);
    expect(rapport.auteur.role.isAdjoint, isTrue);
  });

  test('les statuts de rapport exposent leurs libellés', () {
    expect(StatutRapport.fromApi('ENVOYE').label, 'Envoyé');
    expect(StatutRapport.fromApi('LU').label, 'Lu');
    expect(StatutRapport.fromApi('BROUILLON').label, 'Brouillon');
    expect(
      () => StatutRapport.fromApi('ARCHIVE'),
      throwsFormatException,
    );
  });
}
