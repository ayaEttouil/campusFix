import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stockage sécurisé du jeton JWT.
///
/// Aucun jeton ne doit être écrit dans SharedPreferences ni dans les logs.
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? FlutterSecureStorage();

  static const String _cleJeton = 'campusfix.jwt';

  final FlutterSecureStorage _storage;

  Future<String?> lireJeton() => _storage.read(key: _cleJeton);

  Future<void> enregistrerJeton(String jeton) {
    return _storage.write(key: _cleJeton, value: jeton);
  }

  Future<void> supprimerJeton() => _storage.delete(key: _cleJeton);
}
