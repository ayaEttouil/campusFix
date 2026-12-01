/// Configuration de l'application.
///
/// L'URL de l'API est surchargée au build avec :
/// `--dart-define=API_BASE_URL=http://192.168.1.10:8080`
abstract final class Env {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);
}
