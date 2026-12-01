import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:campusfix_mobile/core/theme/app_theme.dart';
import 'package:campusfix_mobile/features/auth/application/auth_providers.dart';
import 'package:campusfix_mobile/features/auth/data/utilisateur.dart';
import 'package:campusfix_mobile/features/dashboard/application/dashboard_providers.dart';
import 'package:campusfix_mobile/features/dashboard/data/statistiques_globales.dart';
import 'package:campusfix_mobile/features/dashboard/presentation/dashboard_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const utilisateur = Utilisateur(
    id: 1,
    nom: 'Admin Test',
    email: 'admin@campusfix.ma',
    role: Role.admin,
    actif: true,
  );

  const statistiques = StatistiquesGlobales(
    totalTickets: 5,
    ticketsNonClotures: 3,
    ticketsClotures: 2,
    ticketsArchives: 1,
    delaiMoyenResolutionHeures: 12.5,
    parStatut: [
      RepartitionStatut(statut: StatutTicket.nouvelle, nombre: 1),
      RepartitionStatut(statut: StatutTicket.enCours, nombre: 2),
      RepartitionStatut(statut: StatutTicket.enAttente, nombre: 0),
      RepartitionStatut(statut: StatutTicket.cloturee, nombre: 2),
    ],
    parPriorite: [
      RepartitionPriorite(priorite: Priorite.haute, nombre: 2),
      RepartitionPriorite(priorite: Priorite.moyenne, nombre: 3),
      RepartitionPriorite(priorite: Priorite.basse, nombre: 0),
    ],
    parCategorie: [
      RepartitionCategorie(
        categorieId: 1,
        categorieNom: 'Réseau',
        nombre: 3,
      ),
      RepartitionCategorie(
        categorieId: 2,
        categorieNom: 'Matériel',
        nombre: 2,
      ),
    ],
    evolutionMensuelle: [
      EvolutionMensuelle(annee: 2026, mois: 11, nombre: 5),
    ],
  );

  Widget application() {
    return ProviderScope(
      overrides: [
        currentUserProvider.overrideWithValue(utilisateur),
        statistiquesDashboardProvider.overrideWith(
          (ref) async => statistiques,
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const DashboardScreen(),
      ),
    );
  }

  testWidgets('affiche les indicateurs et les graphiques', (tester) async {
    await tester.pumpWidget(application());
    await tester.pumpAndSettle();

    expect(find.text('Tableau de bord'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Non clôturés'), findsOneWidget);
    expect(find.text('Clôturés'), findsOneWidget);
    expect(find.text('Archivés'), findsOneWidget);
    expect(find.text('Demandes par statut'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Demandes par priorité'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Demandes par priorité'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Demandes par catégorie'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Demandes par catégorie'), findsOneWidget);
    expect(find.text('Réseau'), findsOneWidget);
  });
}
