import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/models/enums.dart';
import 'page_tickets.dart';
import 'ticket_detail.dart';
import 'ticket_resume.dart';
import 'ticket_suggestion.dart';
import 'tickets_filtre.dart';

class TicketsRepository {
  TicketsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<PageTickets> lister({
    required int page,
    required int taille,
    required TicketsFiltre filtre,
  }) async {
    final data = await _apiClient.get(
      '/api/tickets',
      queryParameters: filtre.versParametres(page: page, taille: taille),
    );

    try {
      final corps = data is Map ? Map<String, dynamic>.from(data) : null;
      if (corps == null) {
        throw const FormatException('Corps de réponse invalide.');
      }
      return PageTickets.fromJson(corps);
    } on FormatException {
      throw const ApiException(
        message: 'La réponse du serveur est invalide.',
      );
    }
  }

  Future<TicketDetail> detail(int ticketId) async {
    final data = await _apiClient.get('/api/tickets/$ticketId');

    try {
      final corps = data is Map ? Map<String, dynamic>.from(data) : null;
      if (corps == null) {
        throw const FormatException('Corps de réponse invalide.');
      }
      return TicketDetail.fromJson(corps);
    } on FormatException {
      throw const ApiException(
        message: 'La réponse du serveur est invalide.',
      );
    }
  }

  Future<TicketResume> creer({
    required String titre,
    required String description,
    required Priorite priorite,
    required int categorieId,
  }) async {
    final data = await _apiClient.post(
      '/api/tickets',
      data: <String, dynamic>{
        'titre': titre.trim(),
        'description': description.trim(),
        'priorite': priorite.apiValue,
        'categorieId': categorieId,
      },
    );
    return _parserTicket(data);
  }

  Future<TicketResume> modifier(
    int ticketId, {
    required String titre,
    required String description,
    required Priorite priorite,
    required int categorieId,
  }) async {
    final data = await _apiClient.put(
      '/api/tickets/$ticketId',
      data: <String, dynamic>{
        'titre': titre.trim(),
        'description': description.trim(),
        'priorite': priorite.apiValue,
        'categorieId': categorieId,
      },
    );
    return _parserTicket(data);
  }

  Future<TicketSuggestion> suggerer(String description) async {
    final data = await _apiClient.post(
      '/api/tickets/suggestion',
      data: <String, dynamic>{'description': description.trim()},
    );

    try {
      final corps = data is Map ? Map<String, dynamic>.from(data) : null;
      if (corps == null) {
        throw const FormatException('Corps de réponse invalide.');
      }
      return TicketSuggestion.fromJson(corps);
    } on FormatException {
      throw const ApiException(
        message: 'La suggestion du serveur est invalide.',
      );
    }
  }

  Future<TicketResume> changerStatut(
    int ticketId,
    StatutTicket statut,
  ) async {
    final data = await _apiClient.patch(
      '/api/tickets/$ticketId/statut',
      data: <String, dynamic>{'statut': statut.apiValue},
    );
    return _parserTicket(data);
  }

  Future<TicketResume> assigner(int ticketId, int agentId) async {
    final data = await _apiClient.patch(
      '/api/tickets/$ticketId/assignation',
      data: <String, dynamic>{'agentId': agentId},
    );
    return _parserTicket(data);
  }

  TicketResume _parserTicket(dynamic data) {
    try {
      final corps = data is Map ? Map<String, dynamic>.from(data) : null;
      if (corps == null) {
        throw const FormatException('Corps de réponse invalide.');
      }
      return TicketResume.fromJson(corps);
    } on FormatException {
      throw const ApiException(
        message: 'La réponse du serveur est invalide.',
      );
    }
  }
}
