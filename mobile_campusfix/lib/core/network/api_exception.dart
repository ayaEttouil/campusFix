import 'dart:convert';

import 'package:dio/dio.dart';

/// Exception normalisée de la couche réseau.
///
/// Elle reprend le format d'erreur du backend :
/// `timestamp`, `status`, `erreur`, `message`, `chemin`, `details`.
final class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.erreur,
    this.details = const <String>[],
    this.chemin,
  });

  factory ApiException.fromDioException(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout =>
        const ApiException(
          message: 'Impossible de joindre le serveur. Vérifiez votre connexion.',
        ),
      DioExceptionType.connectionError => const ApiException(
          message: 'Impossible de joindre le serveur. Vérifiez votre connexion.',
        ),
      DioExceptionType.badCertificate => const ApiException(
          message: 'Connexion sécurisée impossible.',
        ),
      DioExceptionType.cancel => const ApiException(
          message: 'Requête annulée.',
        ),
      DioExceptionType.badResponse => _depuisReponse(error.response),
      DioExceptionType.unknown => const ApiException(
          message: 'Une erreur inattendue est survenue.',
        ),
    };
  }

  final int? statusCode;
  final String message;
  final String? erreur;
  final List<String> details;
  final String? chemin;

  bool get isUnauthorized => statusCode == 401;

  bool get isForbidden => statusCode == 403;

  bool get isNotFound => statusCode == 404;

  bool get isConflict => statusCode == 409;

  /// Transforme les détails `champ : message` en erreurs exploitables
  /// directement par les formulaires.
  Map<String, String> get fieldErrors {
    final erreurs = <String, String>{};

    for (final detail in details) {
      final separateur = detail.indexOf(' : ');
      if (separateur <= 0) {
        continue;
      }

      final champ = detail.substring(0, separateur).trim();
      final texte = detail.substring(separateur + 3).trim();

      if (champ.isNotEmpty && texte.isNotEmpty) {
        erreurs[champ] = texte;
      }
    }

    return erreurs;
  }

  static ApiException _depuisReponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final corps = _commeMap(response?.data);
    final messageBackend = corps?['message'] as String?;
    final erreur = corps?['erreur'] as String?;
    final chemin = corps?['chemin'] as String?;
    final detailsBruts = corps?['details'];

    final details = detailsBruts is List
        ? detailsBruts
            .map((element) => element.toString())
            .toList(growable: false)
        : const <String>[];

    final message = switch (statusCode) {
      400 => messageBackend ?? 'Les données fournies sont invalides.',
      401 => messageBackend ?? 'Session expirée, veuillez vous reconnecter.',
      403 => messageBackend ?? "Vous n'avez pas les droits pour cette action.",
      404 => messageBackend ?? 'Ressource introuvable.',
      409 =>
        messageBackend ?? "L'action n'est pas autorisée dans l'état actuel.",
      500 => 'Erreur serveur, réessayez plus tard.',
      _ => messageBackend ?? 'Une erreur est survenue (code $statusCode).',
    };

    return ApiException(
      statusCode: statusCode,
      message: message,
      erreur: erreur,
      details: details,
      chemin: chemin,
    );
  }

  static Map<String, dynamic>? _commeMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }

    if (data is Map) {
      return data.map(
        (cle, valeur) => MapEntry(cle.toString(), valeur),
      );
    }

    if (data is String && data.isNotEmpty) {
      try {
        final decode = jsonDecode(data);
        if (decode is Map) {
          return decode.map(
            (cle, valeur) => MapEntry(cle.toString(), valeur),
          );
        }
      } on FormatException {
        return null;
      }
    }

    return null;
  }

  @override
  String toString() => message;
}
