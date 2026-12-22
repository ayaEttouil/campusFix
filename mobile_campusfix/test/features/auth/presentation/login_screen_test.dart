import 'package:campusfix_mobile/core/network/api_exception.dart';
import 'package:campusfix_mobile/core/network/session_events.dart';
import 'package:campusfix_mobile/core/theme/app_theme.dart';
import 'package:campusfix_mobile/features/auth/application/auth_providers.dart';
import 'package:campusfix_mobile/features/auth/data/auth_repository.dart';
import 'package:campusfix_mobile/features/auth/presentation/login_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;

  setUp(() {
    repository = _MockAuthRepository();
  });

  Widget application() {
    return ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(theme: AppTheme.light(), home: const LoginScreen()),
    );
  }

  testWidgets('valide les champs obligatoires', (tester) async {
    await tester.pumpWidget(application());

    await tester.ensureVisible(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();

    expect(find.text("L'email est obligatoire."), findsOneWidget);
    expect(find.text('Le mot de passe est obligatoire.'), findsOneWidget);
  });

  testWidgets('refuse un email invalide', (tester) async {
    await tester.pumpWidget(application());

    await tester.enterText(
      find.byKey(const Key('login-email')),
      'email-invalide',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'Secret123!',
    );
    await tester.ensureVisible(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();

    expect(find.text("L'email n'est pas valide."), findsOneWidget);
  });

  testWidgets('affiche l’erreur renvoyée par le serveur', (tester) async {
    when(
      () => repository.connecter(
        email: 'adjoint@campusfix.ma',
        motDePasse: 'Secret123!',
      ),
    ).thenThrow(
      const ApiException(message: 'Email ou mot de passe incorrect.'),
    );

    await tester.pumpWidget(application());

    await tester.enterText(
      find.byKey(const Key('login-email')),
      'adjoint@campusfix.ma',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'Secret123!',
    );
    await tester.ensureVisible(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Email ou mot de passe incorrect.'), findsOneWidget);
  });

  testWidgets('affiche le message de session expirée', (tester) async {
    when(() => repository.deconnecter()).thenAnswer((_) async {});

    await tester.pumpWidget(application());

    final container = ProviderScope.containerOf(
      tester.element(find.byType(LoginScreen)),
    );
    container.read(sessionEventsProvider).signalerSessionExpiree();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.text('Session expirée, veuillez vous reconnecter.'),
      findsOneWidget,
    );
  });
}
