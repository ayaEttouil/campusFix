import 'package:campusfix_mobile/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('accepte une adresse valide', () {
      expect(Validators.email('etudiant@campusfix.ma'), isNull);
    });

    test('refuse une adresse vide ou invalide', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('etudiant'), isNotNull);
      expect(Validators.email('etudiant@'), isNotNull);
    });
  });

  group('Validators.titreTicket', () {
    test('accepte un titre entre 5 et 100 caractères', () {
      expect(Validators.titreTicket('Wifi en panne'), isNull);
    });

    test('refuse un titre trop court ou trop long', () {
      expect(Validators.titreTicket('Wifi'), isNotNull);
      expect(Validators.titreTicket('a' * 101), isNotNull);
    });
  });

  group('Validators.descriptionTicket', () {
    test('accepte une description non vide', () {
      expect(Validators.descriptionTicket('Le wifi ne fonctionne plus.'), isNull);
    });

    test('refuse une description vide ou trop longue', () {
      expect(Validators.descriptionTicket('   '), isNotNull);
      expect(Validators.descriptionTicket('a' * 4001), isNotNull);
    });
  });

  group('Validators.commentaire', () {
    test('accepte un commentaire non vide', () {
      expect(Validators.commentaire('Merci pour la prise en charge.'), isNull);
    });

    test('refuse un commentaire vide ou trop long', () {
      expect(Validators.commentaire(''), isNotNull);
      expect(Validators.commentaire('a' * 2001), isNotNull);
    });
  });

  group('Validators rapport', () {
    test('accepte des valeurs valides', () {
      expect(Validators.titreRapport('Bilan annuel'), isNull);
      expect(Validators.periodeRapport('2026-2027'), isNull);
      expect(Validators.contenuRapport('Contenu du bilan.'), isNull);
    });

    test('refuse les valeurs vides', () {
      expect(Validators.titreRapport(''), isNotNull);
      expect(Validators.periodeRapport(' '), isNotNull);
      expect(Validators.contenuRapport(''), isNotNull);
    });
  });
}
