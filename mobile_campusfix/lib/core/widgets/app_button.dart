import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum AppButtonVariant { primary, secondary, ghost, danger }

/// Bouton principal de l'application, pleine largeur et arrondi.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.variant = AppButtonVariant.primary,
    this.expand = true,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final AppButtonVariant variant;
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final actif = onPressed != null && !loading;

    void presser() {
      HapticFeedback.selectionClick();
      onPressed?.call();
    }

    final contenu = AnimatedSwitcher(
      duration: AppDurations.fast,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: loading
          ? SizedBox(
              key: const ValueKey('chargement'),
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color:
                    variant == AppButtonVariant.primary ||
                        variant == AppButtonVariant.danger
                    ? AppColors.textOnPrimary
                    : AppColors.primary,
              ),
            )
          : Row(
              key: const ValueKey('libelle'),
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 19),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
    );

    final minimumSize = expand
        ? const Size.fromHeight(AppSpacing.buttonHeight)
        : const Size(0, AppSpacing.buttonHeight);

    final styleChargement = loading
        ? FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.textOnPrimary,
            disabledBackgroundColor: AppColors.primary,
            disabledForegroundColor: AppColors.textOnPrimary,
            minimumSize: minimumSize,
            elevation: 0,
            shape: const RoundedRectangleBorder(borderRadius: AppRadii.button),
          )
        : FilledButton.styleFrom(minimumSize: minimumSize);

    final bouton = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: actif ? presser : null,
        style: styleChargement,
        child: contenu,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: actif ? presser : null,
        style: OutlinedButton.styleFrom(minimumSize: minimumSize),
        child: contenu,
      ),
      AppButtonVariant.ghost => TextButton(
        onPressed: actif ? presser : null,
        style: TextButton.styleFrom(minimumSize: minimumSize),
        child: contenu,
      ),
      AppButtonVariant.danger => FilledButton(
        onPressed: actif ? presser : null,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.danger,
          foregroundColor: AppColors.textOnPrimary,
          disabledBackgroundColor: loading
              ? AppColors.danger
              : AppColors.dangerSoft,
          disabledForegroundColor: loading
              ? AppColors.textOnPrimary
              : AppColors.danger,
          minimumSize: minimumSize,
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.button),
        ),
        child: contenu,
      ),
    };

    return Semantics(
      button: true,
      enabled: actif,
      label: semanticLabel ?? label,
      child: SizedBox(
        height: AppSpacing.buttonHeight,
        width: expand ? double.infinity : null,
        child: bouton,
      ),
    );
  }
}
