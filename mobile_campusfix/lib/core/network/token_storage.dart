import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'token_storage_native.dart'
    if (dart.library.js_interop) 'token_storage_web.dart' as backend;

/// Stockage du jeton JWT.
///
/// - Android/iOS/desktop : stockage sécurisé natif (`flutter_secure_storage`).
/// - Web : `localStorage` (le plugin `flutter_secure_storage` exige un contexte
///   sécurisé HTTPS, incompatible avec un accès HTTP sur le réseau local).
///
/// Aucun jeton ne doit être écrit dans les logs.
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _backend = backend.creerBackend(storage: storage);

  final backend.TokenBackend _backend;

  Future<String?> lireJeton() => _backend.lireJeton();

  Future<void> enregistrerJeton(String jeton) =>
      _backend.enregistrerJeton(jeton);

  Future<void> supprimerJeton() => _backend.supprimerJeton();
}
