import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:web/web.dart' as web;

/// Contrat interne du stockage du jeton, partagé entre les implémentations
/// native et web (import conditionnel dans `token_storage.dart`).
abstract interface class TokenBackend {
  Future<String?> lireJeton();

  Future<void> enregistrerJeton(String jeton);

  Future<void> supprimerJeton();
}

/// Implémentation Web : `localStorage`, compatible HTTP sur le réseau local.
/// (Le stockage natif sécurisé reste utilisé sur Android/iOS/desktop.)
class _WebTokenBackend implements TokenBackend {
  static const String _cleJeton = 'campusfix.jwt';

  @override
  Future<String?> lireJeton() async {
    return web.window.localStorage.getItem(_cleJeton);
  }

  @override
  Future<void> enregistrerJeton(String jeton) async {
    web.window.localStorage.setItem(_cleJeton, jeton);
  }

  @override
  Future<void> supprimerJeton() async {
    web.window.localStorage.removeItem(_cleJeton);
  }
}

TokenBackend creerBackend({FlutterSecureStorage? storage}) {
  return _WebTokenBackend();
}
