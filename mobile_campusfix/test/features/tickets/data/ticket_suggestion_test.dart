import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:campusfix_mobile/features/tickets/data/ticket_suggestion.dart';
import 'package:campusfix_mobile/features/tickets/data/transitions_ticket.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TicketSuggestion', () {
    test('parse une suggestion', () {
      final suggestion = TicketSuggestion.fromJson(<String, dynamic>{
        'categorieId': 2,
        'categorie': 'Matériel',
        'priorite': 'HAUTE',
      });

      expect(suggestion.categorieId, 2);
      expect(suggestion.categorie, 'Matériel');
      expect(suggestion.priorite, Priorite.haute);
      expect(suggestion.toJson()['priorite'], 'HAUTE');
    });

    test('rejette une suggestion incomplète', () {
      expect(
        () => TicketSuggestion.fromJson(<String, dynamic>{
          'categorieId': 1,
        }),
        throwsFormatException,
      );
    });
  });

  group('TransitionsTicket', () {
    test('expose les transitions autorisées', () {
      expect(
        TransitionsTicket.statutsSuivants(StatutTicket.nouvelle),
        containsAll([StatutTicket.enCours, StatutTicket.cloturee]),
      );
      expect(
        TransitionsTicket.statutsSuivants(StatutTicket.enCours),
        containsAll([StatutTicket.enAttente, StatutTicket.cloturee]),
      );
      expect(
        TransitionsTicket.statutsSuivants(StatutTicket.enAttente),
        containsAll([StatutTicket.enCours, StatutTicket.cloturee]),
      );
      expect(
        TransitionsTicket.statutsSuivants(StatutTicket.cloturee),
        isEmpty,
      );
    });

    test('valide et refuse les transitions', () {
      expect(
        TransitionsTicket.estAutorisee(
          StatutTicket.nouvelle,
          StatutTicket.enCours,
        ),
        isTrue,
      );
      expect(
        TransitionsTicket.estAutorisee(
          StatutTicket.nouvelle,
          StatutTicket.enAttente,
        ),
        isFalse,
      );
      expect(
        TransitionsTicket.estAutorisee(
          StatutTicket.cloturee,
          StatutTicket.enCours,
        ),
        isFalse,
      );
      expect(
        TransitionsTicket.estAutorisee(
          StatutTicket.enCours,
          StatutTicket.enCours,
        ),
        isFalse,
      );
    });
  });
}
