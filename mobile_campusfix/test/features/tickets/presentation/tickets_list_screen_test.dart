import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:campusfix_mobile/core/network/api_exception.dart';
import 'package:campusfix_mobile/core/theme/app_theme.dart';
import 'package:campusfix_mobile/features/auth/application/auth_providers.dart';
import 'package:campusfix_mobile/features/auth/data/utilisateur.dart';
import 'package:campusfix_mobile/features/tickets/application/tickets_mode.dart';
import 'package:campusfix_mobile/features/tickets/application/tickets_providers.dart';
import 'package:campusfix_mobile/features/tickets/data/page_tickets.dart';
import 'package:campusfix_mobile/features/tickets/data/tickets_filtre.dart';
import 'package:campusfix_mobile/features/tickets/data/tickets_repository.dart';
import 'package:campusfix_mobile/features/tickets/presentation/tickets_list_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockTicketsRepository extends Mock implements TicketsRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const TicketsFiltre());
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
        home: const TicketsListScreen(
          mode: TicketsMode.toutes,
          titre: 'Demandes',
        ),
      ),
    );
  }

  testWidgets('affiche l’état vide', (tester) async {
    final repository = _MockTicketsRepository();
    when(
      () => repository.lister(
        page: 0,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).thenAnswer((_) async => PageTickets.empty());

    await tester.pumpWidget(application(repository));
    await tester.pumpAndSettle();

    expect(find.text('Aucune demande'), findsOneWidget);
    expect(find.text('Aucune demande pour le moment.'), findsOneWidget);
  });

  testWidgets('affiche l’état d’erreur et permet de réessayer',
      (tester) async {
    final repository = _MockTicketsRepository();
    when(
      () => repository.lister(
        page: 0,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).thenThrow(
      const ApiException(message: 'Impossible de joindre le serveur.'),
    );

    await tester.pumpWidget(application(repository));
    await tester.pumpAndSettle();

    expect(find.text('Une erreur est survenue'), findsOneWidget);
    expect(
      find.text('Impossible de joindre le serveur.'),
      findsOneWidget,
    );
    expect(find.text('Réessayer'), findsOneWidget);
  });
}
