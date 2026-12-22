import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Pastille générique, toujours lisible avec un libellé et une icône.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.icon,
    this.foreground = AppColors.textSecondary,
    this.background = AppColors.surfaceMuted,
    this.borderColor,
    this.onTap,
    this.selected = false,
    this.compact = false,
    this.semanticLabel,
  });

  final String label;
  final IconData? icon;
  final Color foreground;
  final Color background;
  final Color? borderColor;
  final VoidCallback? onTap;
  final bool selected;
  final bool compact;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AppRadii.pill);

    final contenu = AnimatedContainer(
      duration: AppDurations.fast,
      curve: Curves.easeOut,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm : AppSpacing.md,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? Colors.transparent),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 13 : 15, color: foreground),
            SizedBox(width: compact ? 4 : 6),
          ],
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return Semantics(label: semanticLabel ?? label, child: contenu);
    }

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ?? label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(onTap: onTap, borderRadius: radius, child: contenu),
      ),
    );
  }
}
