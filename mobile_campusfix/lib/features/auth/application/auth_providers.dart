import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/enums.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/session_events.dart';
import '../data/auth_repository.dart';
import '../data/utilisateur.dart';
import 'auth_state.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(tokenStorageProvider),
  );
});

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

final currentUserProvider = Provider<Utilisateur?>((ref) {
  return ref.watch(authControllerProvider).utilisateur;
});

final currentRoleProvider = Provider<Role?>((ref) {
  return ref.watch(currentUserProvider)?.role;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authControllerProvider).estAuthentifie;
});

final isAgentProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider)?.isAgent ?? false;
});

final isAdjointProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider)?.isAdjoint ?? false;
});

final isAdminProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider)?.isAdmin ?? false;
});

class AuthController extends Notifier<AuthState> {
  bool _actif = true;

  @override
  AuthState build() {
    _actif = true;

    final events = ref.watch(sessionEventsProvider);
    final subscription = events.onSessionExpiree.listen((_) {
      unawaited(_expirerSession());
    });

    ref.onDispose(() {
      _actif = false;
      subscription.cancel();
    });

    return const AuthState(status: AuthStatus.initializing);
  }

  Future<void> demarrer() async {
    try {
      final session = await ref.read(authRepositoryProvider).restaurerSession();

      if (!_actif) {
        return;
      }

      if (session == null) {
        state = const AuthState(status: AuthStatus.unauthenticated);
      } else {
        state = AuthState(
          status: AuthStatus.authenticated,
          utilisateur: session.utilisateur,
        );
      }
    } on Object {
      if (_actif) {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    }
  }

  Future<void> connecter({
    required String email,
    required String motDePasse,
  }) async {
    final session = await ref.read(authRepositoryProvider).connecter(
          email: email,
          motDePasse: motDePasse,
        );

    if (_actif) {
      state = AuthState(
        status: AuthStatus.authenticated,
        utilisateur: session.utilisateur,
      );
    }
  }

  Future<void> deconnecter() async {
    try {
      await ref.read(authRepositoryProvider).deconnecter();
    } on Object {
      // L'état local doit être vidé même si le stockage échoue.
    }

    if (_actif) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  void effacerMessage() {
    if (!_actif || state.message == null) {
      return;
    }
    state = AuthState(
      status: state.status,
      utilisateur: state.utilisateur,
    );
  }

  Future<void> _expirerSession() async {
    try {
      await ref.read(authRepositoryProvider).deconnecter();
    } on Object {
      // La session est invalidée localement dans tous les cas.
    }

    if (!_actif) {
      return;
    }

    state = const AuthState(
      status: AuthStatus.unauthenticated,
      message: 'Session expirée, veuillez vous reconnecter.',
    );
  }
}
