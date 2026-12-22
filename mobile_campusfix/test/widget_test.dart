import 'package:campusfix_mobile/app.dart';
import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:campusfix_mobile/features/auth/application/auth_providers.dart';
import 'package:campusfix_mobile/features/auth/data/auth_repository.dart';
import 'package:campusfix_mobile/features/auth/data/auth_session.dart';
import 'package:campusfix_mobile/features/auth/data/utilisateur.dart';
import 'package:campusfix_mobile/features/tickets/application/tickets_providers.dart';
import 'package:campusfix_mobile/features/tickets/data/page_tickets.dart';
import 'package:campusfix_mobile/features/tickets/data/tickets_filtre.dart';
import 'package:campusfix_mobile/features/tickets/data/tickets_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockTicketsRepository extends Mock implements TicketsRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const TicketsFiltre());
  });

  testWidgets('redirige vers la connexion sans session', (tester) async {
    final repository = _MockAuthRepository();
    when(() => repository.restaurerSession()).thenAnswer((_) async => null);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
        child: const CampusFixApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });

  testWidgets('redirige un administrateur vers la liste des demandes', (
    tester,
  ) async {
    final authRepository = _MockAuthRepository();
    final ticketsRepository = _MockTicketsRepository();

    when(() => authRepository.restaurerSession()).thenAnswer(
      (_) async => const AuthSession(
        token: 'jeton-test',
        utilisateur: Utilisateur(
          id: 1,
          nom: 'Admin Test',
          email: 'admin@campusfix.ma',
          role: Role.admin,
          actif: true,
        ),
      ),
    );
    when(
      () => ticketsRepository.lister(
        page: 0,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).thenAnswer((_) async => PageTickets.empty());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          ticketsRepositoryProvider.overrideWithValue(ticketsRepository),
        ],
        child: const CampusFixApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Toutes les demandes'), findsOneWidget);
    expect(find.text('Aucune demande'), findsOneWidget);
    expect(find.text('Administration'), findsOneWidget);
  });

  testWidgets('connecte un utilisateur et ouvre ses demandes', (tester) async {
    final authRepository = _MockAuthRepository();
    final ticketsRepository = _MockTicketsRepository();

    when(() => authRepository.restaurerSession()).thenAnswer((_) async => null);
    when(
      () => authRepository.connecter(
        email: 'user@campusfix.ma',
        motDePasse: 'Secret123!',
      ),
    ).thenAnswer(
      (_) async => const AuthSession(
        token: 'jeton-test',
        utilisateur: Utilisateur(
          id: 4,
          nom: 'Étudiant Test',
          email: 'user@campusfix.ma',
          role: Role.user,
          actif: true,
        ),
      ),
    );
    when(
      () => ticketsRepository.lister(
        page: 0,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).thenAnswer((_) async => PageTickets.empty());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepository),
          ticketsRepositoryProvider.overrideWithValue(ticketsRepository),
        ],
        child: const CampusFixApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login-email')),
      'user@campusfix.ma',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'Secret123!',
    );
    await tester.ensureVisible(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Mes demandes'), findsWidgets);
    expect(find.text('Aucune demande'), findsOneWidget);
  });
}
