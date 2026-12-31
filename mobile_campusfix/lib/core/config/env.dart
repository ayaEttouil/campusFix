import 'package:flutter/foundation.dart' show kIsWeb;

/// Configuration de l'application.
///
/// Sur mobile, l'URL de l'API est surchargée au build avec :
/// `--dart-define=API_BASE_URL=http://192.168.1.10:8080`.
///
/// Sur le Web, l'API est servie par le même Nginx que le frontend :
/// l'origine courante (`Uri.base.origin`) est utilisée à l'exécution, ce qui
/// évite toute recompilation lorsque l'IP du PC change.
abstract final class Env {
  static const String _apiBaseUrlConfiguree = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

  static String get apiBaseUrl =>
      kIsWeb ? Uri.base.origin : _apiBaseUrlConfiguree;

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);
}
