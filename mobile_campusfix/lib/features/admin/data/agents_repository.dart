import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../tickets/data/utilisateur_resume.dart';

class AgentsRepository {
  AgentsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<UtilisateurResume>> lister() async {
    final data = await _apiClient.get('/api/agents');

    try {
      if (data is! List) {
        throw const FormatException('Liste d’agents invalide.');
      }
      return data
          .map(
            (element) => UtilisateurResume.fromJson(
              Map<String, dynamic>.from(element as Map),
            ),
          )
          .toList(growable: false);
    } on FormatException {
      throw const ApiException(
        message: 'La réponse du serveur est invalide.',
      );
    }
  }
}
