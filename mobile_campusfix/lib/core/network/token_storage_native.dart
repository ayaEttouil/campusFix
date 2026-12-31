import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Contrat interne du stockage du jeton, partagé entre les implémentations
/// native et web (import conditionnel dans `token_storage.dart`).
abstract interface class TokenBackend {
  Future<String?> lireJeton();

  Future<void> enregistrerJeton(String jeton);

  Future<void> supprimerJeton();
}

class _NativeTokenBackend implements TokenBackend {
  _NativeTokenBackend(this._storage);

  static const String _cleJeton = 'campusfix.jwt';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> lireJeton() => _storage.read(key: _cleJeton);

  @override
  Future<void> enregistrerJeton(String jeton) {
    return _storage.write(key: _cleJeton, value: jeton);
  }

  @override
  Future<void> supprimerJeton() => _storage.delete(key: _cleJeton);
}

TokenBackend creerBackend({FlutterSecureStorage? storage}) {
  return _NativeTokenBackend(storage ?? FlutterSecureStorage());
}
