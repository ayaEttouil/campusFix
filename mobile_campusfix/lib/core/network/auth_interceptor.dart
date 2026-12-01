import 'package:dio/dio.dart';

import 'token_storage.dart';

typedef SessionExpireeCallback = Future<void> Function();

/// Ajoute le jeton JWT aux requêtes protégées et réagit aux réponses 401.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage, {this.onSessionExpiree});

  final TokenStorage _tokenStorage;
  final SessionExpireeCallback? onSessionExpiree;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_estRoutePublique(options.path)) {
      try {
        final jeton = await _tokenStorage.lireJeton();
        if (jeton != null && jeton.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $jeton';
        }
      } on Exception {
        // Un stockage indisponible ne doit pas bloquer la requête.
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final estNonAutorise = err.response?.statusCode == 401;

    if (estNonAutorise && !_estRoutePublique(err.requestOptions.path)) {
      await _tokenStorage.supprimerJeton();

      final callback = onSessionExpiree;
      if (callback != null) {
        await callback();
      }
    }

    handler.next(err);
  }

  bool _estRoutePublique(String path) => path.contains('/api/auth/login');
}
