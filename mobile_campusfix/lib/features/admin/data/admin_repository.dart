import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'annee_academique.dart';
import 'archivage_result.dart';
import 'page_utilisateurs.dart';
import 'previsualisation_archivage.dart';
import 'utilisateur_gestion.dart';

class AdminRepository {
  AdminRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<UtilisateurGestion>> listerUtilisateurs() async {
    final data = await _apiClient.get(
      '/api/utilisateurs',
      queryParameters: <String, dynamic>{
        'page': 0,
        'taille': 100,
        'tri': 'nom',
        'direction': 'asc',
      },
    );

    try {
      final corps = data is Map ? Map<String, dynamic>.from(data) : null;
      if (corps == null) {
        throw const FormatException('Corps de réponse invalide.');
      }
      return PageUtilisateurs.fromJson(corps).contenu;
    } on FormatException {
      throw const ApiException(
        message: 'La réponse des utilisateurs est invalide.',
      );
    }
  }

  Future<List<AnneeAcademique>> listerAnnees() async {
    final data = await _apiClient.get('/api/annees');

    try {
      if (data is! List) {
        throw const FormatException('Liste d’années invalide.');
      }
      return data
          .map(
            (element) => AnneeAcademique.fromJson(
              Map<String, dynamic>.from(element as Map),
            ),
          )
          .toList(growable: false);
    } on FormatException {
      throw const ApiException(
        message: 'La réponse des années est invalide.',
      );
    }
  }

  Future<PrevisualisationArchivage> previsualiserArchivage() async {
    final data = await _apiClient.get(
      '/api/annees/archivage/previsualisation',
    );

    try {
      final corps = data is Map ? Map<String, dynamic>.from(data) : null;
      if (corps == null) {
        throw const FormatException('Corps de réponse invalide.');
      }
      return PrevisualisationArchivage.fromJson(corps);
    } on FormatException {
      throw const ApiException(
        message: 'La prévisualisation d’archivage est invalide.',
      );
    }
  }

  Future<ArchivageResult> archiver(ChoixArchivage choix) async {
    final data = await _apiClient.post(
      '/api/annees/archiver',
      queryParameters: <String, dynamic>{
        'confirmation': true,
        'choix': choix.apiValue,
      },
    );

    try {
      final corps = data is Map ? Map<String, dynamic>.from(data) : null;
      if (corps == null) {
        throw const FormatException('Corps de réponse invalide.');
      }
      return ArchivageResult.fromJson(corps);
    } on FormatException {
      throw const ApiException(
        message: 'Le résultat de l’archivage est invalide.',
      );
    }
  }
}
