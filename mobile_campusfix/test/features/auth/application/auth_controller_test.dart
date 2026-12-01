import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:campusfix_mobile/core/network/api_exception.dart';
import 'package:campusfix_mobile/core/network/session_events.dart';
import 'package:campusfix_mobile/features/auth/application/auth_providers.dart';
import 'package:campusfix_mobile/features/auth/application/auth_state.dart';
import 'package:campusfix_mobile/features/auth/data/auth_repository.dart';
import 'package:campusfix_mobile/features/auth/data/auth_session.dart';
import 'package:campusfix_mobile/features/auth/data/utilisateur.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  const utilisateur = Utilisateur(
    id: 2,
    nom: 'Adjoint Test',
    email: 'adjoint@campusfix.ma',
    role: Role.adjoint,
    actif: true,
  );
  const session = AuthSession(token: 'jeton-test', utilisateur: utilisateur);

  late _MockAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = _MockAuthRepository();
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
  });

  test('restaure une session existante', () async {
    when(() => repository.restaurerSession())
        .thenAnswer((_) async => session);

    await container.read(authControllerProvider.notifier).demarrer();

    final state = container.read(authControllerProvider);
    expect(state.status, AuthStatus.authenticated);
    expect(state.utilisateur?.email, 'adjoint@campusfix.ma');
    expect(container.read(isAdjointProvider), isTrue);
  });

  test('passe en non authentifié sans session', () async {
    when(() => repository.restaurerSession()).thenAnswer((_) async => null);

    await container.read(authControllerProvider.notifier).demarrer();

    final state = container.read(authControllerProvider);
    expect(state.status, AuthStatus.unauthenticated);
    expect(state.utilisateur, isNull);
  });

  test('connecte un utilisateur', () async {
    when(
      () => repository.connecter(
        email: 'adjoint@campusfix.ma',
        motDePasse: 'Secret123!',
      ),
    ).thenAnswer((_) async => session);

    await container.read(authControllerProvider.notifier).connecter(
          email: 'adjoint@campusfix.ma',
          motDePasse: 'Secret123!',
        );

    final state = container.read(authControllerProvider);
    expect(state.status, AuthStatus.authenticated);
    expect(state.utilisateur?.role, Role.adjoint);
  });

  test('propage une erreur de connexion', () async {
    when(
      () => repository.connecter(
        email: 'adjoint@campusfix.ma',
        motDePasse: 'incorrect',
      ),
    ).thenThrow(
      const ApiException(message: 'Email ou mot de passe incorrect.'),
    );

    await expectLater(
      container.read(authControllerProvider.notifier).connecter(
            email: 'adjoint@campusfix.ma',
            motDePasse: 'incorrect',
          ),
      throwsA(
        isA<ApiException>().having(
          (erreur) => erreur.message,
          'message',
          'Email ou mot de passe incorrect.',
        ),
      ),
    );
  });

  test('déconnecte un utilisateur', () async {
    when(() => repository.restaurerSession())
        .thenAnswer((_) async => session);
    when(() => repository.deconnecter()).thenAnswer((_) async {});

    final controller = container.read(authControllerProvider.notifier);
    await controller.demarrer();
    await controller.deconnecter();

    final state = container.read(authControllerProvider);
    expect(state.status, AuthStatus.unauthenticated);
    expect(state.utilisateur, isNull);
    verify(() => repository.deconnecter()).called(1);
  });

  test('réagit à une session expirée', () async {
    when(() => repository.deconnecter()).thenAnswer((_) async {});

    container.read(authControllerProvider);
    container.read(sessionEventsProvider).signalerSessionExpiree();
    await pumpEventQueue();

    final state = container.read(authControllerProvider);
    expect(state.status, AuthStatus.unauthenticated);
    expect(state.message, contains('Session expirée'));
    verify(() => repository.deconnecter()).called(1);
  });

  test('efface le message de session expirée', () async {
    when(() => repository.deconnecter()).thenAnswer((_) async {});

    container.read(authControllerProvider);
    container.read(sessionEventsProvider).signalerSessionExpiree();
    await pumpEventQueue();

    container.read(authControllerProvider.notifier).effacerMessage();

    expect(container.read(authControllerProvider).message, isNull);
  });
}
