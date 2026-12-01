import 'package:jwt_decoder/jwt_decoder.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/token_storage.dart';
import 'auth_session.dart';
import 'utilisateur.dart';

/// Accès à l'authentification : connexion, restauration et déconnexion.
class AuthRepository {
  AuthRepository(this._apiClient, this._tokenStorage);

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  Future<AuthSession> connecter({
    required String email,
    required String motDePasse,
  }) async {
    final data = await _apiClient.post(
      '/api/auth/login',
      data: <String, dynamic>{
        'email': email.trim(),
        'motDePasse': motDePasse,
      },
    );

    final AuthSession session;

    try {
      final corps = data is Map ? Map<String, dynamic>.from(data) : null;
      if (corps == null) {
        throw const FormatException('Corps de réponse invalide.');
      }
      session = AuthSession.fromLoginJson(corps);
    } on FormatException {
      throw const ApiException(
        message: 'La réponse du serveur est invalide.',
      );
    }

    try {
      await _tokenStorage.enregistrerJeton(session.token);
    } on Exception {
      throw const ApiException(
        message: 'Impossible de sécuriser la session sur cet appareil.',
      );
    }

    return session;
  }

  Future<AuthSession?> restaurerSession() async {
    String? token;

    try {
      token = await _tokenStorage.lireJeton();
    } on Exception {
      return null;
    }

    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      if (JwtDecoder.isExpired(token)) {
        await _supprimerJeton();
        return null;
      }

      final claims = JwtDecoder.decode(token);
      return AuthSession(
        token: token,
        utilisateur: Utilisateur.fromJwtClaims(claims),
      );
    } on Object {
      await _supprimerJeton();
      return null;
    }
  }

  Future<void> deconnecter() => _supprimerJeton();

  Future<void> _supprimerJeton() async {
    try {
      await _tokenStorage.supprimerJeton();
    } on Exception {
      // La déconnexion locale doit rester possible même si le stockage échoue.
    }
  }
}
