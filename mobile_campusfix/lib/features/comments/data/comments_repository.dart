import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'commentaire.dart';

class CommentsRepository {
  CommentsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<Commentaire> ajouterCommentaire(
    int ticketId,
    String texte,
  ) async {
    final data = await _apiClient.post(
      '/api/tickets/$ticketId/commentaires',
      data: <String, dynamic>{'texte': texte.trim()},
    );

    try {
      final corps = data is Map ? Map<String, dynamic>.from(data) : null;
      if (corps == null) {
        throw const FormatException('Corps de réponse invalide.');
      }
      return Commentaire.fromJson(corps);
    } on FormatException {
      throw const ApiException(
        message: 'La réponse du serveur est invalide.',
      );
    }
  }
}
