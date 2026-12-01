import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';

/// Couleurs sémantiques des statuts et des priorités.
abstract final class AppColors {
  static const Color seed = Color(0xFF0F6B5C);

  static const Color statutNouvelle = Color(0xFF2563EB);
  static const Color statutEnCours = Color(0xFFD97706);
  static const Color statutEnAttente = Color(0xFF7C3AED);
  static const Color statutCloturee = Color(0xFF15803D);

  static const Color prioriteHaute = Color(0xFFDC2626);
  static const Color prioriteMoyenne = Color(0xFFEA580C);
  static const Color prioriteBasse = Color(0xFF0F766E);

  static Color statut(StatutTicket statut) => switch (statut) {
        StatutTicket.nouvelle => statutNouvelle,
        StatutTicket.enCours => statutEnCours,
        StatutTicket.enAttente => statutEnAttente,
        StatutTicket.cloturee => statutCloturee,
      };

  static Color priorite(Priorite priorite) => switch (priorite) {
        Priorite.haute => prioriteHaute,
        Priorite.moyenne => prioriteMoyenne,
        Priorite.basse => prioriteBasse,
      };
}

/// Thème Material 3 de CampusFix.
abstract final class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: _bordure(),
        enabledBorder: _bordure(),
        focusedBorder: _bordure(couleur: scheme.primary, epaisseur: 1.5),
        errorBorder: _bordure(couleur: scheme.error, epaisseur: 1.2),
        focusedErrorBorder: _bordure(
          couleur: scheme.error,
          epaisseur: 1.5,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        space: 1,
      ),
    );
  }

  static OutlineInputBorder _bordure({
    Color? couleur,
    double epaisseur = 0,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: couleur ?? Colors.transparent,
        width: epaisseur,
      ),
    );
  }
}
