import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';

/// Jeu d'icônes cohérent : Material arrondi uniquement.
abstract final class AppIcons {
  // Navigation
  static const IconData demandes = Icons.list_alt_outlined;
  static const IconData demandesActif = Icons.list_alt_rounded;
  static const IconData nouvelleDemande = Icons.add_circle_outline_rounded;
  static const IconData nouvelleDemandeActive = Icons.add_circle_rounded;
  static const IconData attribuees = Icons.assignment_ind_outlined;
  static const IconData attribueesActif = Icons.assignment_ind_rounded;
  static const IconData tableauDeBord = Icons.insights_outlined;
  static const IconData tableauDeBordActif = Icons.insights_rounded;
  static const IconData rapports = Icons.description_outlined;
  static const IconData rapportsActifs = Icons.description_rounded;
  static const IconData administration = Icons.admin_panel_settings_outlined;
  static const IconData administrationActive =
      Icons.admin_panel_settings_rounded;
  static const IconData profil = Icons.person_outline_rounded;
  static const IconData profilActif = Icons.person_rounded;

  // Statuts
  static const IconData statutNouvelle = Icons.fiber_new_rounded;
  static const IconData statutEnCours = Icons.sync_rounded;
  static const IconData statutEnAttente = Icons.hourglass_top_rounded;
  static const IconData statutCloturee = Icons.check_circle_rounded;

  // Priorités
  static const IconData prioriteHaute = Icons.keyboard_double_arrow_up_rounded;
  static const IconData prioriteMoyenne = Icons.remove_rounded;
  static const IconData prioriteBasse = Icons.keyboard_arrow_down_rounded;

  // Rapports
  static const IconData rapportBrouillon = Icons.edit_note_rounded;
  static const IconData rapportEnvoye = Icons.send_rounded;
  static const IconData rapportLu = Icons.mark_email_read_rounded;

  // Actions et navigation
  static const IconData retour = Icons.arrow_back_ios_new_rounded;
  static const IconData suivant = Icons.chevron_right_rounded;
  static const IconData fermer = Icons.close_rounded;
  static const IconData recherche = Icons.search_rounded;
  static const IconData filtre = Icons.tune_rounded;
  static const IconData reessayer = Icons.refresh_rounded;
  static const IconData ajouter = Icons.add_rounded;
  static const IconData modifier = Icons.edit_outlined;
  static const IconData supprimer = Icons.delete_outline_rounded;
  static const IconData envoyer = Icons.send_rounded;
  static const IconData archiver = Icons.inventory_2_outlined;
  static const IconData deconnexion = Icons.logout_rounded;
  static const IconData confirmation = Icons.check_rounded;
  static const IconData avertissement = Icons.warning_amber_rounded;
  static const IconData information = Icons.info_outline_rounded;
  static const IconData erreur = Icons.error_outline_rounded;
  static const IconData visibility = Icons.visibility_outlined;
  static const IconData visibilityOff = Icons.visibility_off_outlined;

  // Universitaire / métier
  static const IconData universite = Icons.account_balance_outlined;
  static const IconData etudes = Icons.menu_book_outlined;
  static const IconData outils = Icons.build_outlined;
  static const IconData reseau = Icons.wifi_rounded;
  static const IconData materiel = Icons.computer_rounded;
  static const IconData compte = Icons.badge_outlined;
  static const IconData salle = Icons.meeting_room_outlined;
  static const IconData autre = Icons.category_outlined;

  static IconData statut(StatutTicket statut) => switch (statut) {
    StatutTicket.nouvelle => statutNouvelle,
    StatutTicket.enCours => statutEnCours,
    StatutTicket.enAttente => statutEnAttente,
    StatutTicket.cloturee => statutCloturee,
  };

  static IconData priorite(Priorite priorite) => switch (priorite) {
    Priorite.haute => prioriteHaute,
    Priorite.moyenne => prioriteMoyenne,
    Priorite.basse => prioriteBasse,
  };
}
