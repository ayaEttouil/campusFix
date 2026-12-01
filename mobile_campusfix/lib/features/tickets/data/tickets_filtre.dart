import '../../../core/models/enums.dart';

class TicketsFiltre {
  const TicketsFiltre({
    this.statut,
    this.priorite,
    this.categorieId,
    this.recherche,
  });

  final StatutTicket? statut;
  final Priorite? priorite;
  final int? categorieId;
  final String? recherche;

  String? get rechercheNettoyee {
    final valeur = recherche?.trim();
    if (valeur == null || valeur.isEmpty) {
      return null;
    }
    return valeur;
  }

  bool get aDesFiltresActifs =>
      statut != null || priorite != null || categorieId != null;

  int get nombreFiltresActifs {
    var nombre = 0;
    if (statut != null) {
      nombre++;
    }
    if (priorite != null) {
      nombre++;
    }
    if (categorieId != null) {
      nombre++;
    }
    return nombre;
  }

  TicketsFiltre avecRecherche(String? recherche) {
    return TicketsFiltre(
      statut: statut,
      priorite: priorite,
      categorieId: categorieId,
      recherche: recherche,
    );
  }

  Map<String, dynamic> versParametres({
    required int page,
    required int taille,
  }) {
    final parametres = <String, dynamic>{
      'page': page,
      'taille': taille,
      'tri': 'dateCreation',
      'direction': 'desc',
    };

    if (statut != null) {
      parametres['statut'] = statut!.apiValue;
    }
    if (priorite != null) {
      parametres['priorite'] = priorite!.apiValue;
    }
    if (categorieId != null) {
      parametres['categorieId'] = categorieId;
    }

    final recherche = rechercheNettoyee;
    if (recherche != null) {
      parametres['recherche'] = recherche;
    }

    return parametres;
  }

  @override
  bool operator ==(Object other) {
    return other is TicketsFiltre &&
        other.statut == statut &&
        other.priorite == priorite &&
        other.categorieId == categorieId &&
        other.rechercheNettoyee == rechercheNettoyee;
  }

  @override
  int get hashCode => Object.hash(
        statut,
        priorite,
        categorieId,
        rechercheNettoyee,
      );
}
