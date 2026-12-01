import '../../../core/models/enums.dart';
import '../../tickets/data/categorie.dart';
import '../../tickets/data/ticket_resume.dart';

class RepartitionStatut {
  const RepartitionStatut({required this.statut, required this.nombre});

  final StatutTicket statut;
  final int nombre;

  factory RepartitionStatut.fromJson(Map<String, dynamic> json) {
    final statut = json['statut'] as String?;
    final nombre = json['nombre'];
    if (statut == null || nombre is! num) {
      throw const FormatException('Répartition par statut invalide.');
    }
    return RepartitionStatut(
      statut: StatutTicket.fromApi(statut),
      nombre: nombre.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'statut': statut.apiValue,
        'nombre': nombre,
      };
}

class RepartitionPriorite {
  const RepartitionPriorite({
    required this.priorite,
    required this.nombre,
  });

  final Priorite priorite;
  final int nombre;

  factory RepartitionPriorite.fromJson(Map<String, dynamic> json) {
    final priorite = json['priorite'] as String?;
    final nombre = json['nombre'];
    if (priorite == null || nombre is! num) {
      throw const FormatException('Répartition par priorité invalide.');
    }
    return RepartitionPriorite(
      priorite: Priorite.fromApi(priorite),
      nombre: nombre.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'priorite': priorite.apiValue,
        'nombre': nombre,
      };
}

class RepartitionCategorie {
  const RepartitionCategorie({
    required this.categorieId,
    required this.categorieNom,
    required this.nombre,
  });

  final int categorieId;
  final String categorieNom;
  final int nombre;

  factory RepartitionCategorie.fromJson(Map<String, dynamic> json) {
    final id = json['categorieId'];
    final nom = json['categorieNom'] as String?;
    final nombre = json['nombre'];
    if (id is! num || nom == null || nombre is! num) {
      throw const FormatException('Répartition par catégorie invalide.');
    }
    return RepartitionCategorie(
      categorieId: id.toInt(),
      categorieNom: nom,
      nombre: nombre.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'categorieId': categorieId,
        'categorieNom': categorieNom,
        'nombre': nombre,
      };
}

class EvolutionMensuelle {
  const EvolutionMensuelle({
    required this.annee,
    required this.mois,
    required this.nombre,
  });

  final int annee;
  final int mois;
  final int nombre;

  factory EvolutionMensuelle.fromJson(Map<String, dynamic> json) {
    final annee = json['annee'];
    final mois = json['mois'];
    final nombre = json['nombre'];
    if (annee is! num || mois is! num || nombre is! num) {
      throw const FormatException('Évolution mensuelle invalide.');
    }
    return EvolutionMensuelle(
      annee: annee.toInt(),
      mois: mois.toInt(),
      nombre: nombre.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'annee': annee,
        'mois': mois,
        'nombre': nombre,
      };
}

class StatistiquesGlobales {
  const StatistiquesGlobales({
    required this.totalTickets,
    required this.ticketsNonClotures,
    required this.ticketsClotures,
    required this.ticketsArchives,
    required this.delaiMoyenResolutionHeures,
    required this.parStatut,
    required this.parPriorite,
    required this.parCategorie,
    required this.evolutionMensuelle,
  });

  final int totalTickets;
  final int ticketsNonClotures;
  final int ticketsClotures;
  final int ticketsArchives;
  final double delaiMoyenResolutionHeures;
  final List<RepartitionStatut> parStatut;
  final List<RepartitionPriorite> parPriorite;
  final List<RepartitionCategorie> parCategorie;
  final List<EvolutionMensuelle> evolutionMensuelle;

  factory StatistiquesGlobales.fromJson(Map<String, dynamic> json) {
    final total = json['totalTickets'];
    final nonClotures = json['ticketsNonClotures'];
    final clotures = json['ticketsClotures'];
    final archives = json['ticketsArchives'];
    final delai = json['delaiMoyenResolutionHeures'];
    final parStatutBrut = json['parStatut'];
    final parPrioriteBrut = json['parPriorite'];
    final parCategorieBrut = json['parCategorie'];
    final evolutionBrute = json['evolutionMensuelle'];

    if (total is! num ||
        nonClotures is! num ||
        clotures is! num ||
        archives is! num ||
        delai is! num ||
        parStatutBrut is! List ||
        parPrioriteBrut is! List ||
        parCategorieBrut is! List ||
        evolutionBrute is! List) {
      throw const FormatException('Statistiques invalides.');
    }

    return StatistiquesGlobales(
      totalTickets: total.toInt(),
      ticketsNonClotures: nonClotures.toInt(),
      ticketsClotures: clotures.toInt(),
      ticketsArchives: archives.toInt(),
      delaiMoyenResolutionHeures: delai.toDouble(),
      parStatut: parStatutBrut
          .map(
            (e) => RepartitionStatut.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(growable: false),
      parPriorite: parPrioriteBrut
          .map(
            (e) => RepartitionPriorite.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(growable: false),
      parCategorie: parCategorieBrut
          .map(
            (e) => RepartitionCategorie.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(growable: false),
      evolutionMensuelle: evolutionBrute
          .map(
            (e) => EvolutionMensuelle.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(growable: false),
    );
  }

  factory StatistiquesGlobales.depuisTickets(List<TicketResume> tickets) {
    final parCategorie = <int, Categorie>{};
    final compteursCategorie = <int, int>{};
    final evolution = <String, ({int annee, int mois, int nombre})>{};

    for (final ticket in tickets) {
      parCategorie[ticket.categorie.id] = ticket.categorie;
      compteursCategorie.update(
        ticket.categorie.id,
        (valeur) => valeur + 1,
        ifAbsent: () => 1,
      );

      final cle = '${ticket.dateCreation.year}-${ticket.dateCreation.month}';
      final existant = evolution[cle];
      evolution[cle] = (
        annee: ticket.dateCreation.year,
        mois: ticket.dateCreation.month,
        nombre: (existant?.nombre ?? 0) + 1,
      );
    }

    final evolutionListe = evolution.values.toList()
      ..sort((a, b) {
        final comparaisonAnnee = a.annee.compareTo(b.annee);
        if (comparaisonAnnee != 0) {
          return comparaisonAnnee;
        }
        return a.mois.compareTo(b.mois);
      });

    return StatistiquesGlobales(
      totalTickets: tickets.length,
      ticketsNonClotures:
          tickets.where((ticket) => !ticket.statut.estCloture).length,
      ticketsClotures:
          tickets.where((ticket) => ticket.statut.estCloture).length,
      ticketsArchives: tickets.where((ticket) => ticket.archive).length,
      delaiMoyenResolutionHeures: 0,
      parStatut: [
        for (final statut in StatutTicket.values)
          RepartitionStatut(
            statut: statut,
            nombre:
                tickets.where((ticket) => ticket.statut == statut).length,
          ),
      ],
      parPriorite: [
        for (final priorite in Priorite.values)
          RepartitionPriorite(
            priorite: priorite,
            nombre:
                tickets.where((ticket) => ticket.priorite == priorite).length,
          ),
      ],
      parCategorie: [
        for (final entree in compteursCategorie.entries)
          RepartitionCategorie(
            categorieId: entree.key,
            categorieNom: parCategorie[entree.key]!.nom,
            nombre: entree.value,
          ),
      ],
      evolutionMensuelle: [
        for (final entree in evolutionListe)
          EvolutionMensuelle(
            annee: entree.annee,
            mois: entree.mois,
            nombre: entree.nombre,
          ),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'totalTickets': totalTickets,
        'ticketsNonClotures': ticketsNonClotures,
        'ticketsClotures': ticketsClotures,
        'ticketsArchives': ticketsArchives,
        'delaiMoyenResolutionHeures': delaiMoyenResolutionHeures,
        'parStatut': parStatut.map((e) => e.toJson()).toList(),
        'parPriorite': parPriorite.map((e) => e.toJson()).toList(),
        'parCategorie': parCategorie.map((e) => e.toJson()).toList(),
        'evolutionMensuelle':
            evolutionMensuelle.map((e) => e.toJson()).toList(),
      };
}

class StatistiquesAgent {
  const StatistiquesAgent({
    required this.agentId,
    required this.agentNom,
    required this.totalTickets,
    required this.ticketsActifs,
    required this.ticketsClotures,
  });

  final int agentId;
  final String agentNom;
  final int totalTickets;
  final int ticketsActifs;
  final int ticketsClotures;

  factory StatistiquesAgent.fromJson(Map<String, dynamic> json) {
    final agentId = json['agentId'];
    final agentNom = json['agentNom'] as String?;
    final total = json['totalTickets'];
    final actifs = json['ticketsActifs'];
    final clotures = json['ticketsClotures'];
    if (agentId is! num ||
        agentNom == null ||
        total is! num ||
        actifs is! num ||
        clotures is! num) {
      throw const FormatException('Statistiques agent invalides.');
    }
    return StatistiquesAgent(
      agentId: agentId.toInt(),
      agentNom: agentNom,
      totalTickets: total.toInt(),
      ticketsActifs: actifs.toInt(),
      ticketsClotures: clotures.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'agentId': agentId,
        'agentNom': agentNom,
        'totalTickets': totalTickets,
        'ticketsActifs': ticketsActifs,
        'ticketsClotures': ticketsClotures,
      };
}
