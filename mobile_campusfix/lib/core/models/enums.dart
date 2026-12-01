/// Rôles applicatifs renvoyés par le backend.
enum Role {
  user('USER', 'Utilisateur'),
  agent('AGENT', 'Agent'),
  adjoint('ADJOINT', 'Adjoint'),
  admin('ADMIN', 'Administrateur');

  const Role(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static Role fromApi(String? value) {
    final role = value?.trim().toUpperCase();
    for (final element in values) {
      if (element.apiValue == role) {
        return element;
      }
    }
    throw FormatException('Rôle inconnu : $value');
  }

  bool get isUser => this == Role.user;

  bool get isAgent => this == Role.agent;

  bool get isAdjoint => this == Role.adjoint;

  bool get isAdmin => this == Role.admin;

  bool get isStaff => isAgent || isAdjoint || isAdmin;
}

/// Statuts d'un ticket.
enum StatutTicket {
  nouvelle('NOUVELLE', 'Nouvelle'),
  enCours('EN_COURS', 'En cours'),
  enAttente('EN_ATTENTE', 'En attente'),
  cloturee('CLOTUREE', 'Clôturée');

  const StatutTicket(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static StatutTicket fromApi(String? value) {
    final statut = value?.trim().toUpperCase();
    for (final element in values) {
      if (element.apiValue == statut) {
        return element;
      }
    }
    throw FormatException('Statut de ticket inconnu : $value');
  }

  bool get estCloture => this == StatutTicket.cloturee;

  bool get estActive => !estCloture;
}

/// Priorités d'un ticket.
enum Priorite {
  haute('HAUTE', 'Haute'),
  moyenne('MOYENNE', 'Moyenne'),
  basse('BASSE', 'Basse');

  const Priorite(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static Priorite fromApi(String? value) {
    final priorite = value?.trim().toUpperCase();
    for (final element in values) {
      if (element.apiValue == priorite) {
        return element;
      }
    }
    throw FormatException('Priorité inconnue : $value');
  }
}
