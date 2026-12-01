import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../tickets/data/page_tickets.dart';
import '../../tickets/data/ticket_resume.dart';
import '../../tickets/data/tickets_filtre.dart';
import '../../tickets/data/tickets_repository.dart';
import 'statistiques_globales.dart';

class StatistiquesRepository {
  StatistiquesRepository(
    this._apiClient,
    this._ticketsRepository,
  );

  final ApiClient _apiClient;
  final TicketsRepository _ticketsRepository;

  Future<StatistiquesGlobales> globales() async {
    final data = await _apiClient.get('/api/statistiques/globales');

    try {
      final corps = data is Map ? Map<String, dynamic>.from(data) : null;
      if (corps == null) {
        throw const FormatException('Corps de réponse invalide.');
      }
      return StatistiquesGlobales.fromJson(corps);
    } on FormatException {
      throw const ApiException(
        message: 'La réponse des statistiques est invalide.',
      );
    }
  }

  Future<List<StatistiquesAgent>> parAgent() async {
    final data = await _apiClient.get('/api/statistiques/agents');

    try {
      if (data is! List) {
        throw const FormatException('Liste de statistiques invalide.');
      }
      return data
          .map(
            (element) => StatistiquesAgent.fromJson(
              Map<String, dynamic>.from(element as Map),
            ),
          )
          .toList(growable: false);
    } on FormatException {
      throw const ApiException(
        message: 'La réponse des statistiques est invalide.',
      );
    }
  }

  Future<StatistiquesGlobales> pourAgentLocal() async {
    final tickets = <TicketResume>[];
    var page = 0;

    for (var tentative = 0; tentative < 20; tentative++) {
      final PageTickets resultat = await _ticketsRepository.lister(
        page: page,
        taille: 100,
        filtre: const TicketsFiltre(),
      );
      tickets.addAll(resultat.contenu);
      if (resultat.derniere || resultat.contenu.isEmpty) {
        break;
      }
      page++;
    }

    return StatistiquesGlobales.depuisTickets(tickets);
  }
}
