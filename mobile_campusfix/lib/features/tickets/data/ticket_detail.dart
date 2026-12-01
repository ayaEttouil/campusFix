import '../../comments/data/commentaire.dart';
import 'historique_statut.dart';
import 'ticket_resume.dart';

class TicketDetail {
  const TicketDetail({
    required this.ticket,
    required this.historique,
    required this.commentaires,
  });

  final TicketResume ticket;
  final List<HistoriqueStatut> historique;
  final List<Commentaire> commentaires;

  factory TicketDetail.fromJson(Map<String, dynamic> json) {
    final ticketBrut = json['ticket'];
    if (ticketBrut is! Map) {
      throw const FormatException('Ticket absent du détail.');
    }

    final historiqueBrut = json['historique'];
    final commentairesBrut = json['commentaires'];

    return TicketDetail(
      ticket: TicketResume.fromJson(
        Map<String, dynamic>.from(ticketBrut),
      ),
      historique: historiqueBrut is List
          ? historiqueBrut
              .map(
                (element) => HistoriqueStatut.fromJson(
                  Map<String, dynamic>.from(element as Map),
                ),
              )
              .toList(growable: false)
          : const <HistoriqueStatut>[],
      commentaires: commentairesBrut is List
          ? commentairesBrut
              .map(
                (element) => Commentaire.fromJson(
                  Map<String, dynamic>.from(element as Map),
                ),
              )
              .toList(growable: false)
          : const <Commentaire>[],
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'ticket': ticket.toJson(),
        'historique': historique.map((element) => element.toJson()).toList(),
        'commentaires':
            commentaires.map((element) => element.toJson()).toList(),
      };
}
