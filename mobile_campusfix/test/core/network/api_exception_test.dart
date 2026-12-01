import 'package:campusfix_mobile/core/network/api_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiException.fromDioException', () {
    test('normalise une erreur 400 et ses détails', () {
      final exception = ApiException.fromDioException(
        _erreurReponse(400, {
          'timestamp': '2026-11-22T15:00:00Z',
          'status': 400,
          'erreur': 'Validation',
          'message': 'Les données fournies sont invalides.',
          'chemin': '/api/tickets',
          'details': [
            'titre : Le titre doit contenir entre 5 et 100 caractères',
            'categorieId : La catégorie est obligatoire',
          ],
        }),
      );

      expect(exception.statusCode, 400);
      expect(exception.erreur, 'Validation');
      expect(exception.message, 'Les données fournies sont invalides.');
      expect(exception.chemin, '/api/tickets');
      expect(exception.details, hasLength(2));
      expect(
        exception.fieldErrors['titre'],
        'Le titre doit contenir entre 5 et 100 caractères',
      );
      expect(
        exception.fieldErrors['categorieId'],
        'La catégorie est obligatoire',
      );
    });

    test('conserve le message du backend pour un 401 de connexion', () {
      final exception = ApiException.fromDioException(
        _erreurReponse(401, {
          'status': 401,
          'erreur': 'Authentification',
          'message': 'Email ou mot de passe incorrect.',
          'chemin': '/api/auth/login',
          'details': <String>[],
        }),
      );

      expect(exception.isUnauthorized, isTrue);
      expect(exception.message, 'Email ou mot de passe incorrect.');
    });

    test('retourne le message de session expirée sans corps', () {
      final exception = ApiException.fromDioException(
        _erreurReponse(401, const <String, dynamic>{}),
      );

      expect(
        exception.message,
        'Session expirée, veuillez vous reconnecter.',
      );
    });

    test('retourne le message générique pour un 403 sans corps', () {
      final exception = ApiException.fromDioException(
        _erreurReponse(403, const <String, dynamic>{}),
      );

      expect(exception.isForbidden, isTrue);
      expect(
        exception.message,
        "Vous n'avez pas les droits pour cette action.",
      );
    });

    test('retourne le message générique pour un 404 sans corps', () {
      final exception = ApiException.fromDioException(
        _erreurReponse(404, const <String, dynamic>{}),
      );

      expect(exception.isNotFound, isTrue);
      expect(exception.message, 'Ressource introuvable.');
    });

    test('conserve le message métier pour un 409', () {
      final exception = ApiException.fromDioException(
        _erreurReponse(409, {
          'status': 409,
          'erreur': 'Règle métier',
          'message': 'Un ticket clôturé ne peut plus changer de statut.',
          'chemin': '/api/tickets/1/statut',
          'details': <String>[],
        }),
      );

      expect(exception.isConflict, isTrue);
      expect(
        exception.message,
        'Un ticket clôturé ne peut plus changer de statut.',
      );
    });

    test('masque le détail backend pour un 500', () {
      final exception = ApiException.fromDioException(
        _erreurReponse(500, {
          'status': 500,
          'erreur': 'Erreur interne',
          'message': 'Stack trace confidentielle',
          'chemin': '/api/tickets',
          'details': <String>[],
        }),
      );

      expect(exception.statusCode, 500);
      expect(exception.message, 'Erreur serveur, réessayez plus tard.');
    });

    test('normalise un timeout', () {
      final exception = ApiException.fromDioException(
        _erreurReseau(DioExceptionType.connectionTimeout),
      );

      expect(
        exception.message,
        'Impossible de joindre le serveur. Vérifiez votre connexion.',
      );
    });

    test('normalise une absence de réseau', () {
      final exception = ApiException.fromDioException(
        _erreurReseau(DioExceptionType.connectionError),
      );

      expect(
        exception.message,
        'Impossible de joindre le serveur. Vérifiez votre connexion.',
      );
    });

    test('normalise une erreur inconnue', () {
      final exception = ApiException.fromDioException(
        _erreurReseau(DioExceptionType.unknown),
      );

      expect(exception.message, 'Une erreur inattendue est survenue.');
    });
  });
}

DioException _erreurReponse(int statusCode, Map<String, dynamic> data) {
  final options = RequestOptions(path: '/api/test');

  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: statusCode,
      data: data,
    ),
  );
}

DioException _erreurReseau(DioExceptionType type) {
  return DioException(
    requestOptions: RequestOptions(path: '/api/test'),
    type: type,
  );
}
