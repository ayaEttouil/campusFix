import '../data/ticket_resume.dart';
import '../data/tickets_filtre.dart';

class TicketsState {
  const TicketsState({
    this.tickets = const <TicketResume>[],
    this.filtre = const TicketsFiltre(),
    this.page = 0,
    this.dernierePage = false,
    this.chargementInitial = true,
    this.chargementPlus = false,
    this.erreur,
    this.totalElements = 0,
  });

  final List<TicketResume> tickets;
  final TicketsFiltre filtre;
  final int page;
  final bool dernierePage;
  final bool chargementInitial;
  final bool chargementPlus;
  final String? erreur;
  final int totalElements;

  bool get estVide =>
      !chargementInitial && erreur == null && tickets.isEmpty;

  TicketsState copyWith({
    List<TicketResume>? tickets,
    TicketsFiltre? filtre,
    int? page,
    bool? dernierePage,
    bool? chargementInitial,
    bool? chargementPlus,
    String? erreur,
    bool effacerErreur = false,
    int? totalElements,
  }) {
    return TicketsState(
      tickets: tickets ?? this.tickets,
      filtre: filtre ?? this.filtre,
      page: page ?? this.page,
      dernierePage: dernierePage ?? this.dernierePage,
      chargementInitial: chargementInitial ?? this.chargementInitial,
      chargementPlus: chargementPlus ?? this.chargementPlus,
      erreur: effacerErreur ? null : (erreur ?? this.erreur),
      totalElements: totalElements ?? this.totalElements,
    );
  }
}
