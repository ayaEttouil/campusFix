import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';

/// Palette CampusFix — identité universitaire, thème clair uniquement.
abstract final class AppColors {
  // Marque
  static const Color primary = Color(0xFF1B3A8A);
  static const Color primaryDark = Color(0xFF122A66);
  static const Color primaryLight = Color(0xFF3D5DAE);
  static const Color primarySoft = Color(0xFFE9EEFA);

  // Accent doré, réservé aux distinctions discrètes
  static const Color accent = Color(0xFFC9A227);
  static const Color accentSoft = Color(0xFFFBF4DC);
  static const Color accentForeground = Color(0xFF6B5208);

  // Surfaces
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF0F3F8);
  static const Color surfaceSelected = Color(0xFFE8EEFB);
  static const Color border = Color(0xFFE3E8F0);
  static const Color divider = Color(0xFFEDF0F5);
  static const Color skeletonBase = Color(0xFFE9EDF4);
  static const Color skeletonHighlight = Color(0xFFF7F9FC);

  // Texte
  static const Color textPrimary = Color(0xFF1B2433);
  static const Color textSecondary = Color(0xFF5F6B7A);
  static const Color textTertiary = Color(0xFF7C8798);
  static const Color textDisabled = Color(0xFFAAB2BF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Sémantique
  static const Color info = Color(0xFF1D4ED8);
  static const Color infoSoft = Color(0xFFE8F0FE);
  static const Color success = Color(0xFF157347);
  static const Color successSoft = Color(0xFFE3F5EA);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFEF0DB);
  static const Color danger = Color(0xFFB42318);
  static const Color dangerSoft = Color(0xFFFDE8E6);
  static const Color neutral = Color(0xFF5F6B7A);
  static const Color neutralSoft = Color(0xFFF0F3F8);

  // Statuts de ticket
  static const Color statutNouvelle = info;
  static const Color statutNouvelleFond = infoSoft;
  static const Color statutEnCours = warning;
  static const Color statutEnCoursFond = warningSoft;
  static const Color statutEnAttente = Color(0xFF6D28D9);
  static const Color statutEnAttenteFond = Color(0xFFF2EAFE);
  static const Color statutCloturee = success;
  static const Color statutClotureeFond = successSoft;

  // Priorités
  static const Color prioriteBasse = neutral;
  static const Color prioriteBasseFond = neutralSoft;
  static const Color prioriteMoyenne = warning;
  static const Color prioriteMoyenneFond = warningSoft;
  static const Color prioriteHaute = danger;
  static const Color prioriteHauteFond = dangerSoft;

  static Color statut(StatutTicket statut) => switch (statut) {
    StatutTicket.nouvelle => statutNouvelle,
    StatutTicket.enCours => statutEnCours,
    StatutTicket.enAttente => statutEnAttente,
    StatutTicket.cloturee => statutCloturee,
  };

  static Color fondStatut(StatutTicket statut) => switch (statut) {
    StatutTicket.nouvelle => statutNouvelleFond,
    StatutTicket.enCours => statutEnCoursFond,
    StatutTicket.enAttente => statutEnAttenteFond,
    StatutTicket.cloturee => statutClotureeFond,
  };

  static Color priorite(Priorite priorite) => switch (priorite) {
    Priorite.haute => prioriteHaute,
    Priorite.moyenne => prioriteMoyenne,
    Priorite.basse => prioriteBasse,
  };

  static Color fondPriorite(Priorite priorite) => switch (priorite) {
    Priorite.haute => prioriteHauteFond,
    Priorite.moyenne => prioriteMoyenneFond,
    Priorite.basse => prioriteBasseFond,
  };
}
