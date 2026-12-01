import 'utilisateur_gestion.dart';

class PageUtilisateurs {
  const PageUtilisateurs({
    required this.contenu,
    required this.page,
    required this.taille,
    required this.totalElements,
    required this.totalPages,
  });

  final List<UtilisateurGestion> contenu;
  final int page;
  final int taille;
  final int totalElements;
  final int totalPages;

  factory PageUtilisateurs.fromJson(Map<String, dynamic> json) {
    final contenu = json['contenu'];
    final page = json['page'];
    final taille = json['taille'];
    final totalElements = json['totalElements'];
    final totalPages = json['totalPages'];
    if (contenu is! List ||
        page is! num ||
        taille is! num ||
        totalElements is! num ||
        totalPages is! num) {
      throw const FormatException('Page d’utilisateurs invalide.');
    }
    return PageUtilisateurs(
      contenu: contenu
          .map(
            (element) => UtilisateurGestion.fromJson(
              Map<String, dynamic>.from(element as Map),
            ),
          )
          .toList(growable: false),
      page: page.toInt(),
      taille: taille.toInt(),
      totalElements: totalElements.toInt(),
      totalPages: totalPages.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'contenu': contenu.map((e) => e.toJson()).toList(),
        'page': page,
        'taille': taille,
        'totalElements': totalElements,
        'totalPages': totalPages,
      };
}
