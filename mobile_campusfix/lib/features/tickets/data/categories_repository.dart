import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'categorie.dart';

class CategoriesRepository {
  CategoriesRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<Categorie>> lister() async {
    final data = await _apiClient.get('/api/categories');

    try {
      if (data is! List) {
        throw const FormatException('Liste de catégories invalide.');
      }
      return data
          .map(
            (element) => Categorie.fromJson(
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

  Future<Categorie> creer(String nom) async {
    final data = await _apiClient.post(
      '/api/categories',
      data: <String, dynamic>{'nom': nom.trim()},
    );
    return _parserCategorie(data);
  }

  Future<Categorie> modifier(int id, String nom) async {
    final data = await _apiClient.put(
      '/api/categories/$id',
      data: <String, dynamic>{'nom': nom.trim()},
    );
    return _parserCategorie(data);
  }

  Future<void> supprimer(int id) async {
    await _apiClient.delete('/api/categories/$id');
  }

  Categorie _parserCategorie(dynamic data) {
    try {
      final corps = data is Map ? Map<String, dynamic>.from(data) : null;
      if (corps == null) {
        throw const FormatException('Corps de réponse invalide.');
      }
      return Categorie.fromJson(corps);
    } on FormatException {
      throw const ApiException(
        message: 'La réponse du serveur est invalide.',
      );
    }
  }
}
