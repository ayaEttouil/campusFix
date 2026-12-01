import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'rapport.dart';

class RapportsRepository {
  RapportsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<Rapport>> lister() async {
    final data = await _apiClient.get('/api/rapports');

    try {
      if (data is! List) {
        throw const FormatException('Liste de rapports invalide.');
      }
      return data
          .map(
            (element) => Rapport.fromJson(
              Map<String, dynamic>.from(element as Map),
            ),
          )
          .toList(growable: false);
    } on FormatException {
      throw const ApiException(
        message: 'La réponse des rapports est invalide.',
      );
    }
  }

  Future<Rapport> detail(int id) async {
    final data = await _apiClient.get('/api/rapports/$id');
    return _parserRapport(data);
  }

  Future<Rapport> creer({
    required String titre,
    required String periode,
    required String contenu,
  }) async {
    final data = await _apiClient.post(
      '/api/rapports',
      data: <String, dynamic>{
        'titre': titre.trim(),
        'periode': periode.trim(),
        'contenu': contenu.trim(),
      },
    );
    return _parserRapport(data);
  }

  Future<Rapport> modifier(
    int id, {
    required String titre,
    required String periode,
    required String contenu,
  }) async {
    final data = await _apiClient.put(
      '/api/rapports/$id',
      data: <String, dynamic>{
        'titre': titre.trim(),
        'periode': periode.trim(),
        'contenu': contenu.trim(),
      },
    );
    return _parserRapport(data);
  }

  Future<Rapport> envoyer(int id) async {
    final data = await _apiClient.patch('/api/rapports/$id/envoyer');
    return _parserRapport(data);
  }

  Future<Rapport> marquerLu(int id) async {
    final data = await _apiClient.patch('/api/rapports/$id/lu');
    return _parserRapport(data);
  }

  Rapport _parserRapport(dynamic data) {
    try {
      final corps = data is Map ? Map<String, dynamic>.from(data) : null;
      if (corps == null) {
        throw const FormatException('Corps de réponse invalide.');
      }
      return Rapport.fromJson(corps);
    } on FormatException {
      throw const ApiException(
        message: 'La réponse du serveur est invalide.',
      );
    }
  }
}
