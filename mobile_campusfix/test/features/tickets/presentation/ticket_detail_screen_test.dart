import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:campusfix_mobile/core/theme/app_theme.dart';
import 'package:campusfix_mobile/features/auth/application/auth_providers.dart';
import 'package:campusfix_mobile/features/auth/data/utilisateur.dart';
import 'package:campusfix_mobile/features/tickets/application/tickets_providers.dart';
import 'package:campusfix_mobile/features/tickets/data/ticket_detail.dart';
import 'package:campusfix_mobile/features/tickets/data/tickets_repository.dart';
import 'package:campusfix_mobile/features/tickets/presentation/ticket_detail_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockTicketsRepository extends Mock implements TicketsRepository {}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
  });

  const utilisateur = Utilisateur(
    id: 1,
    nom: 'Admin Test',
    email: 'admin@campusfix.ma',
    role: Role.admin,
    actif: true,
  );

  Widget application(_MockTicketsRepository repository) {
    return ProviderScope(
      overrides: [
        ticketsRepositoryProvider.overrideWithValue(repository),
        currentUserProvider.overrideWithValue(utilisateur),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const TicketDetailScreen(ticketId: 1),
      ),
    );
  }

  testWidgets('affiche le détail, l’historique et les commentaires',
      (tester) async {
    final repository = _MockTicketsRepository();
    when(() => repository.detail(1)).thenAnswer(
      (_) async => TicketDetail.fromJson(_detailJson()),
    );

    await tester.pumpWidget(application(repository));
    await tester.pumpAndSettle();

    expect(find.text('Wifi indisponible'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Créateur'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Créateur'), findsOneWidget);
    expect(find.text('Agent assigné'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Historique'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Historique'), findsOneWidget);
    expect(find.text('Création — Nouvelle'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Commentaires'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Intervention planifiée avec l agent.'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Ajouter un commentaire'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Ajouter un commentaire'), findsOneWidget);
    expect(find.text('Envoyer'), findsOneWidget);
  });

  testWidgets('masque le formulaire pour un ticket clôturé', (tester) async {
    final repository = _MockTicketsRepository();
    when(() => repository.detail(1)).thenAnswer(
      (_) async => TicketDetail.fromJson(
        _detailJson(statut: 'CLOTUREE'),
      ),
    );

    await tester.pumpWidget(application(repository));
    await tester.pumpAndSettle();

    expect(
      find.text('Lecture seule — cette demande est clôturée.'),
      findsOneWidget,
    );
    expect(find.text('Ajouter un commentaire'), findsNothing);
    expect(find.text('Envoyer'), findsNothing);
  });
}

Map<String, dynamic> _detailJson({String statut = 'EN_COURS'}) {
  return <String, dynamic>{
    'ticket': <String, dynamic>{
      'id': 1,
      'reference': 'CF-2026-0001',
      'titre': 'Wifi indisponible',
      'description': 'Le wifi ne fonctionne plus dans la salle B12.',
      'dateCreation': '2026-11-23T00:40:09.3592',
      'priorite': 'HAUTE',
      'statut': statut,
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
    },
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
        'nouveauStatut': statut,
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
  };
}
