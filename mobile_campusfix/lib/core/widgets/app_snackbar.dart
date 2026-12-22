import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_typography.dart';

enum AppSnackBarType { success, error, info }

/// Messages éphémères stylés, avec icône et couleur sémantique.
abstract final class AppSnackBar {
  static void success(BuildContext context, String message) {
    _afficher(context, message, AppSnackBarType.success);
  }

  static void error(BuildContext context, String message) {
    _afficher(context, message, AppSnackBarType.error);
  }

  static void info(BuildContext context, String message) {
    _afficher(context, message, AppSnackBarType.info);
  }

  static void _afficher(
    BuildContext context,
    String message,
    AppSnackBarType type,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    final (fond, icone) = switch (type) {
      AppSnackBarType.success => (AppColors.success, AppIcons.confirmation),
      AppSnackBarType.error => (AppColors.danger, AppIcons.erreur),
      AppSnackBarType.info => (AppColors.textPrimary, AppIcons.information),
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: fond,
          duration: const Duration(seconds: 3),
          content: Semantics(
            liveRegion: true,
            label: message,
            child: Row(
              children: [
                Icon(icone, color: AppColors.surface, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: AppTypography.textTheme(
                      primary: AppColors.surface,
                      secondary: AppColors.primarySoft,
                    ).bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }
}
