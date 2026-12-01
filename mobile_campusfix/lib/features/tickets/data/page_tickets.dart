import 'ticket_resume.dart';

class PageTickets {
  const PageTickets({
    required this.contenu,
    required this.page,
    required this.taille,
    required this.totalElements,
    required this.totalPages,
    required this.premiere,
    required this.derniere,
  });

  final List<TicketResume> contenu;
  final int page;
  final int taille;
  final int totalElements;
  final int totalPages;
  final bool premiere;
  final bool derniere;

  factory PageTickets.empty() {
    return const PageTickets(
      contenu: <TicketResume>[],
      page: 0,
      taille: 10,
      totalElements: 0,
      totalPages: 0,
      premiere: true,
      derniere: true,
    );
  }

  factory PageTickets.fromJson(Map<String, dynamic> json) {
    final contenuBrut = json['contenu'];
    final pageBrut = json['page'];
    final tailleBrute = json['taille'];
    final totalElementsBrut = json['totalElements'];
    final totalPagesBrut = json['totalPages'];

    if (contenuBrut is! List ||
        pageBrut is! num ||
        tailleBrute is! num ||
        totalElementsBrut is! num ||
        totalPagesBrut is! num) {
      throw const FormatException('Page de tickets invalide.');
    }

    return PageTickets(
      contenu: contenuBrut
          .map(
            (element) => TicketResume.fromJson(
              Map<String, dynamic>.from(element as Map),
            ),
          )
          .toList(growable: false),
      page: pageBrut.toInt(),
      taille: tailleBrute.toInt(),
      totalElements: totalElementsBrut.toInt(),
      totalPages: totalPagesBrut.toInt(),
      premiere: json['premiere'] as bool? ?? pageBrut == 0,
      derniere:
          json['derniere'] as bool? ?? pageBrut.toInt() + 1 >= totalPagesBrut,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'contenu': contenu.map((ticket) => ticket.toJson()).toList(),
        'page': page,
        'taille': taille,
        'totalElements': totalElements,
        'totalPages': totalPages,
        'premiere': premiere,
        'derniere': derniere,
      };
}
