import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import 'app_card.dart';

/// Groupe de lignes dans une carte unique, style « Réglages ».
class AppListSection extends StatelessWidget {
  const AppListSection({
    super.key,
    required this.children,
    this.title,
    this.footer,
  });

  final List<Widget> children;
  final String? title;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lignes = <Widget>[];

    for (var index = 0; index < children.length; index++) {
      if (index > 0) {
        lignes.add(const Divider(height: 1, indent: AppSpacing.lg));
      }
      lignes.add(children[index]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.xs,
              bottom: AppSpacing.sm,
            ),
            child: Text(
              title!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
          ),
        AppCard(
          padding: EdgeInsets.zero,
          shadow: false,
          child: Column(children: lignes),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.xs,
              right: AppSpacing.xs,
              top: AppSpacing.sm,
            ),
            child: Text(
              footer!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
      ],
    );
  }
}

/// Ligne de liste groupée, avec chevron automatique.
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.showChevron = true,
    this.semanticLabel,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;
  final bool showChevron;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurTitre = destructive ? AppColors.danger : AppColors.textPrimary;

    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        minVerticalPadding: AppSpacing.md,
        leading: leading,
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(color: couleurTitre),
        ),
        subtitle: subtitle == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
        trailing:
            trailing ??
            (onTap != null && showChevron
                ? const Icon(
                    AppIcons.suivant,
                    size: 20,
                    color: AppColors.textTertiary,
                  )
                : null),
        onTap: onTap,
        iconColor: destructive ? AppColors.danger : AppColors.textSecondary,
      ),
    );
  }
}
