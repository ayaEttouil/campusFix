import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:campusfix_mobile/features/comments/data/commentaire.dart';
import 'package:campusfix_mobile/features/tickets/data/categorie.dart';
import 'package:campusfix_mobile/features/tickets/data/historique_statut.dart';
import 'package:campusfix_mobile/features/tickets/data/page_tickets.dart';
import 'package:campusfix_mobile/features/tickets/data/ticket_detail.dart';
import 'package:campusfix_mobile/features/tickets/data/ticket_resume.dart';
import 'package:campusfix_mobile/features/tickets/data/tickets_filtre.dart';
import 'package:campusfix_mobile/features/tickets/data/utilisateur_resume.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Categorie', () {
    test('parse une catégorie', () {
      final categorie = Categorie.fromJson(<String, dynamic>{
        'id': 1,
        'nom': 'Réseau',
      });

      expect(categorie.id, 1);
      expect(categorie.nom, 'Réseau');
      expect(categorie.toJson(), <String, dynamic>{'id': 1, 'nom': 'Réseau'});
    });
  });

  group('UtilisateurResume', () {
    test('parse un utilisateur et calcule ses initiales', () {
      final utilisateur = UtilisateurResume.fromJson(<String, dynamic>{
        'id': 4,
        'nom': 'Étudiant CampusFix',
        'email': 'user@campusfix.ma',
        'role': 'USER',
      });

      expect(utilisateur.id, 4);
      expect(utilisateur.role, Role.user);
      expect(utilisateur.initiales, 'ÉC');
    });
  });

  group('TicketResume', () {
    test('parse un ticket du backend', () {
      final ticket = TicketResume.fromJson(_ticketJson());

      expect(ticket.id, 1);
      expect(ticket.reference, 'CF-2026-0001');
      expect(ticket.titre, 'Wifi indisponible');
      expect(ticket.statut, StatutTicket.enCours);
      expect(ticket.priorite, Priorite.haute);
      expect(ticket.categorie.nom, 'Réseau');
      expect(ticket.createur.email, 'user@campusfix.ma');
      expect(ticket.agentAssigne?.nom, 'Agent CampusFix');
      expect(ticket.anneeAcademique.libelle, '2026-2027');
      expect(ticket.archive, isFalse);
      expect(ticket.estLectureSeule, isFalse);
      expect(ticket.toJson()['reference'], 'CF-2026-0001');
    });

    test('détecte un ticket clôturé en lecture seule', () {
      final json = _ticketJson();
      json['statut'] = 'CLOTUREE';
      json['archive'] = true;

      final ticket = TicketResume.fromJson(json);
      expect(ticket.estLectureSeule, isTrue);
    });
  });

  group('PageTickets', () {
    test('parse la pagination du backend', () {
      final page = PageTickets.fromJson(<String, dynamic>{
        'contenu': [_ticketJson()],
        'page': 0,
        'taille': 10,
        'totalElements': 1,
        'totalPages': 1,
        'premiere': true,
        'derniere': true,
      });

      expect(page.contenu, hasLength(1));
      expect(page.page, 0);
      expect(page.taille, 10);
      expect(page.totalElements, 1);
      expect(page.totalPages, 1);
      expect(page.premiere, isTrue);
      expect(page.derniere, isTrue);
    });

    test('retourne une page vide', () {
      final page = PageTickets.empty();
      expect(page.contenu, isEmpty);
      expect(page.derniere, isTrue);
    });
  });

  group('TicketDetail', () {
    test('parse le ticket, l’historique et les commentaires', () {
      final detail = TicketDetail.fromJson(<String, dynamic>{
        'ticket': _ticketJson(),
        'historique': [
          <String, dynamic>{
            'id': 1,
            'ancienStatut': null,
            'nouveauStatut': 'NOUVELLE',
            'dateChangement': '2026-11-23T00:40:09.36576',
            'auteur': <String, dynamic>{
              'id': 4,
              'nom': 'Étudiant CampusFix',
              'email': 'user@campusfix.ma',
              'role': 'USER',
            },
          },
          <String, dynamic>{
            'id': 2,
            'ancienStatut': 'NOUVELLE',
            'nouveauStatut': 'EN_COURS',
            'dateChangement': '2026-11-23T00:40:09.861825',
            'auteur': <String, dynamic>{
              'id': 1,
              'nom': 'Administrateur CampusFix',
              'email': 'admin@campusfix.ma',
              'role': 'ADMIN',
            },
          },
        ],
        'commentaires': [
          <String, dynamic>{
            'id': 1,
            'texte': 'Intervention planifiée avec l agent.',
            'date': '2026-11-23T00:40:09.940593',
            'auteur': <String, dynamic>{
              'id': 4,
              'nom': 'Étudiant CampusFix',
              'email': 'user@campusfix.ma',
              'role': 'USER',
            },
          },
        ],
      });

      expect(detail.ticket.reference, 'CF-2026-0001');
      expect(detail.historique, hasLength(2));
      expect(detail.historique.first.ancienStatut, isNull);
      expect(detail.historique.last.nouveauStatut, StatutTicket.enCours);
      expect(detail.commentaires, hasLength(1));
      expect(detail.commentaires.first.texte, contains('planifiée'));
    });
  });

  group('TicketsFiltre', () {
    test('construit les paramètres de requête', () {
      const filtre = TicketsFiltre(
        statut: StatutTicket.enCours,
        priorite: Priorite.haute,
        categorieId: 2,
        recherche: '  wifi  ',
      );

      final parametres = filtre.versParametres(page: 1, taille: 20);

      expect(parametres['page'], 1);
      expect(parametres['taille'], 20);
      expect(parametres['statut'], 'EN_COURS');
      expect(parametres['priorite'], 'HAUTE');
      expect(parametres['categorieId'], 2);
      expect(parametres['recherche'], 'wifi');
      expect(parametres['tri'], 'dateCreation');
      expect(parametres['direction'], 'desc');
    });

    test('compare les filtres par valeur', () {
      const premier = TicketsFiltre(
        statut: StatutTicket.enCours,
        recherche: ' wifi ',
      );
      const second = TicketsFiltre(
        statut: StatutTicket.enCours,
        recherche: 'wifi',
      );

      expect(premier, second);
      expect(premier.hashCode, second.hashCode);
    });
  });

  group('Commentaire et HistoriqueStatut', () {
    test('parse un commentaire', () {
      final commentaire = Commentaire.fromJson(<String, dynamic>{
        'id': 1,
        'texte': 'Commentaire test.',
        'date': '2026-11-23T00:40:09.940593',
        'auteur': <String, dynamic>{
          'id': 4,
          'nom': 'Étudiant CampusFix',
          'email': 'user@campusfix.ma',
          'role': 'USER',
        },
      });

      expect(commentaire.texte, 'Commentaire test.');
      expect(commentaire.auteur.role, Role.user);
    });

    test('parse un historique de création', () {
      final historique = HistoriqueStatut.fromJson(<String, dynamic>{
        'id': 1,
        'ancienStatut': null,
        'nouveauStatut': 'NOUVELLE',
        'dateChangement': '2026-11-23T00:40:09.36576',
        'auteur': <String, dynamic>{
          'id': 4,
          'nom': 'Étudiant CampusFix',
          'email': 'user@campusfix.ma',
          'role': 'USER',
        },
      });

      expect(historique.ancienStatut, isNull);
      expect(historique.nouveauStatut, StatutTicket.nouvelle);
    });
  });
}

Map<String, dynamic> _ticketJson() {
  return <String, dynamic>{
    'id': 1,
    'reference': 'CF-2026-0001',
    'titre': 'Wifi indisponible',
    'description': 'Le wifi ne fonctionne plus dans la salle B12.',
    'dateCreation': '2026-11-23T00:40:09.3592',
    'priorite': 'HAUTE',
    'statut': 'EN_COURS',
    'categorie': <String, dynamic>{'id': 1, 'nom': 'Réseau'},
    'createur': <String, dynamic>{
      'id': 4,
      'nom': 'Étudiant CampusFix',
      'email': 'user@campusfix.ma',
      'role': 'USER',
    },
    'agentAssigne': <String, dynamic>{
      'id': 3,
      'nom': 'Agent CampusFix',
      'email': 'agent@campusfix.ma',
      'role': 'AGENT',
    },
    'anneeAcademique': <String, dynamic>{
      'id': 1,
      'libelle': '2026-2027',
    },
    'archive': false,
  };
}
