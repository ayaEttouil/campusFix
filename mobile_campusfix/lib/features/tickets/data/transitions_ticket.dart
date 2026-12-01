import '../../../core/models/enums.dart';

/// Transitions autorisées par le backend CampusFix.
abstract final class TransitionsTicket {
  static const Map<StatutTicket, Set<StatutTicket>> _transitions = {
    StatutTicket.nouvelle: {
      StatutTicket.enCours,
      StatutTicket.cloturee,
    },
    StatutTicket.enCours: {
      StatutTicket.enAttente,
      StatutTicket.cloturee,
    },
    StatutTicket.enAttente: {
      StatutTicket.enCours,
      StatutTicket.cloturee,
    },
    StatutTicket.cloturee: <StatutTicket>{},
  };

  static List<StatutTicket> statutsSuivants(StatutTicket statut) {
    final suivants = _transitions[statut] ?? const <StatutTicket>{};
    return StatutTicket.values
        .where(suivants.contains)
        .toList(growable: false);
  }

  static bool estAutorisee(
    StatutTicket ancien,
    StatutTicket nouveau,
  ) {
    if (ancien == nouveau) {
      return false;
    }
    return (_transitions[ancien] ?? const <StatutTicket>{}).contains(nouveau);
  }
}
