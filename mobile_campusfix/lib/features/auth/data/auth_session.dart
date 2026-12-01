import 'utilisateur.dart';

/// Session authentifiée : jeton JWT et profil utilisateur.
class AuthSession {
  const AuthSession({
    required this.token,
    required this.utilisateur,
  });

  final String token;
  final Utilisateur utilisateur;

  factory AuthSession.fromLoginJson(Map<String, dynamic> json) {
    final token = json['token'];
    final utilisateurBrut = json['utilisateur'];

    if (token is! String || token.isEmpty || utilisateurBrut is! Map) {
      throw const FormatException('Réponse de connexion invalide.');
    }

    return AuthSession(
      token: token,
      utilisateur: Utilisateur.fromJson(
        Map<String, dynamic>.from(utilisateurBrut),
      ),
    );
  }
}
