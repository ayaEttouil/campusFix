import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:campusfix_mobile/core/theme/app_theme.dart';
import 'package:campusfix_mobile/features/auth/application/auth_providers.dart';
import 'package:campusfix_mobile/features/auth/data/utilisateur.dart';
import 'package:campusfix_mobile/features/tickets/application/tickets_providers.dart';
import 'package:campusfix_mobile/features/tickets/data/categorie.dart';
import 'package:campusfix_mobile/features/tickets/data/ticket_suggestion.dart';
import 'package:campusfix_mobile/features/tickets/data/tickets_repository.dart';
import 'package:campusfix_mobile/features/tickets/presentation/ticket_form_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockTicketsRepository extends Mock implements TicketsRepository {}

void main() {
  const utilisateur = Utilisateur(
    id: 4,
    nom: 'Étudiant Test',
    email: 'user@campusfix.ma',
    role: Role.user,
    actif: true,
  );

  late _MockTicketsRepository repository;

  setUp(() {
    repository = _MockTicketsRepository();
  });

  Widget application() {
    return ProviderScope(
      overrides: [
        currentUserProvider.overrideWithValue(utilisateur),
        ticketsRepositoryProvider.overrideWithValue(repository),
        categoriesProvider.overrideWith(
          (ref) async => <Categorie>[
            const Categorie(id: 1, nom: 'Réseau'),
            const Categorie(id: 2, nom: 'Matériel'),
          ],
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const TicketFormScreen(),
      ),
    );
  }

  testWidgets('valide les champs obligatoires', (tester) async {
    await tester.pumpWidget(application());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('ticket-submit')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ticket-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Le titre est obligatoire.'), findsOneWidget);
    expect(find.text('La description est obligatoire.'), findsOneWidget);
    expect(find.text('La catégorie est obligatoire.'), findsOneWidget);
  });

  testWidgets('affiche et applique une suggestion', (tester) async {
    when(() => repository.suggerer(any())).thenAnswer(
      (_) async => const TicketSuggestion(
        categorieId: 1,
        categorie: 'Réseau',
        priorite: Priorite.haute,
      ),
    );

    await tester.pumpWidget(application());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('ticket-description')),
      'Le projecteur de la salle A1 ne fonctionne plus.',
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();

    expect(find.text('Suggestion intelligente'), findsOneWidget);
    expect(find.text('Appliquer'), findsOneWidget);

    await tester.tap(find.text('Appliquer'));
    await tester.pump();

    expect(find.text('Suggestion appliquée.'), findsOneWidget);
  });
}
