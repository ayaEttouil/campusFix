import '../data/utilisateur.dart';

/// États possibles de l'authentification.
enum AuthStatus {
  initializing,
  unauthenticated,
  authenticated,
}

class AuthState {
  const AuthState({
    required this.status,
    this.utilisateur,
    this.message,
  });

  final AuthStatus status;
  final Utilisateur? utilisateur;
  final String? message;

  bool get estAuthentifie =>
      status == AuthStatus.authenticated && utilisateur != null;
}
