import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:campusfix_mobile/features/dashboard/data/statistiques_globales.dart';
import 'package:campusfix_mobile/features/tickets/data/ticket_resume.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parse les statistiques globales du backend', () {
    final statistiques = StatistiquesGlobales.fromJson(<String, dynamic>{
      'totalTickets': 2,
      'ticketsNonClotures': 2,
      'ticketsClotures': 0,
      'ticketsArchives': 0,
      'delaiMoyenResolutionHeures': 0.0,
      'parStatut': [
        {'statut': 'NOUVELLE', 'nombre': 2},
        {'statut': 'EN_COURS', 'nombre': 0},
        {'statut': 'EN_ATTENTE', 'nombre': 0},
        {'statut': 'CLOTUREE', 'nombre': 0},
      ],
      'parPriorite': [
        {'priorite': 'BASSE', 'nombre': 0},
        {'priorite': 'MOYENNE', 'nombre': 1},
        {'priorite': 'HAUTE', 'nombre': 1},
      ],
      'parCategorie': [
        {
          'categorieId': 1,
          'categorieNom': 'Réseau',
          'nombre': 2,
        },
      ],
      'evolutionMensuelle': [
        {'annee': 2026, 'mois': 11, 'nombre': 2},
      ],
    });

    expect(statistiques.totalTickets, 2);
    expect(statistiques.ticketsNonClotures, 2);
    expect(statistiques.parStatut, hasLength(4));
    expect(statistiques.parPriorite, hasLength(3));
    expect(statistiques.parCategorie.first.categorieNom, 'Réseau');
    expect(statistiques.evolutionMensuelle.first.nombre, 2);
  });

  test('calcule les statistiques locales d’un agent', () {
    final tickets = [
      _ticket(id: 1, statut: 'NOUVELLE', priorite: 'HAUTE'),
      _ticket(id: 2, statut: 'CLOTUREE', priorite: 'BASSE'),
    ];

    final statistiques = StatistiquesGlobales.depuisTickets(tickets);

    expect(statistiques.totalTickets, 2);
    expect(statistiques.ticketsNonClotures, 1);
    expect(statistiques.ticketsClotures, 1);
    expect(
      statistiques.parStatut
          .firstWhere((e) => e.statut == StatutTicket.nouvelle)
          .nombre,
      1,
    );
    expect(
      statistiques.parPriorite
          .firstWhere((e) => e.priorite == Priorite.haute)
          .nombre,
      1,
    );
    expect(statistiques.parCategorie.single.nombre, 2);
    expect(statistiques.evolutionMensuelle.single.nombre, 2);
  });

  test('parse les statistiques par agent', () {
    final agent = StatistiquesAgent.fromJson(<String, dynamic>{
      'agentId': 3,
      'agentNom': 'Agent CampusFix',
      'totalTickets': 4,
      'ticketsActifs': 2,
      'ticketsClotures': 2,
    });

    expect(agent.agentId, 3);
    expect(agent.agentNom, 'Agent CampusFix');
    expect(agent.totalTickets, 4);
    expect(agent.ticketsActifs, 2);
    expect(agent.ticketsClotures, 2);
  });
}

TicketResume _ticket({
  required int id,
  required String statut,
  required String priorite,
}) {
  return TicketResume.fromJson(<String, dynamic>{
    'id': id,
    'reference': 'CF-2026-000$id',
    'titre': 'Ticket $id',
    'description': 'Description $id.',
    'dateCreation': '2026-11-23T00:40:09.3592',
    'priorite': priorite,
    'statut': statut,
    'categorie': {'id': 1, 'nom': 'Réseau'},
    'createur': {
      'id': 4,
      'nom': 'Créateur',
      'email': 'user@campusfix.ma',
      'role': 'USER',
    },
    'agentAssigne': {
      'id': 3,
      'nom': 'Agent',
      'email': 'agent@campusfix.ma',
      'role': 'AGENT',
    },
    'anneeAcademique': {'id': 1, 'libelle': '2026-2027'},
    'archive': false,
  });
}
