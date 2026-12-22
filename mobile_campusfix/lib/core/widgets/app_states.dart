import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../utils/strings.dart';
import 'app_avatar.dart';
import 'app_button.dart';
import 'app_illustration.dart';
import 'app_skeleton.dart';

/// État vide avec illustration et action facultative.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.illustration = AppIllustrationType.empty,
    this.action,
    this.compact = false,
  });

  final String title;
  final String message;
  final IconData? icon;
  final AppIllustrationType illustration;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              AppIconBadge(
                icon: icon!,
                size: compact ? 64 : 72,
                iconSize: compact ? 28 : 32,
                background: AppColors.primarySoft,
              )
            else
              AppIllustration(type: illustration, size: compact ? 96 : 124),
            SizedBox(height: compact ? AppSpacing.md : AppSpacing.xl),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.xl),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// État d'erreur avec action « Réessayer ».
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.title = AppStrings.erreurSurvenue,
    this.compact = false,
  });

  final String message;
  final VoidCallback? onRetry;
  final String title;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      title: title,
      message: message,
      illustration: AppIllustrationType.error,
      compact: compact,
      action: onRetry == null
          ? null
          : AppButton(
              label: AppStrings.reessayer,
              icon: AppIcons.reessayer,
              variant: AppButtonVariant.secondary,
              expand: false,
              onPressed: onRetry,
            ),
    );
  }
}

/// Chargement sous forme de squelettes, sans spinner plein écran.
class AppLoadingState extends StatelessWidget {
  const AppLoadingState({
    super.key,
    this.message = AppStrings.chargement,
    this.itemCount = 4,
    this.showSearch = false,
    this.padding = AppSpacing.page,
  });

  final String message;
  final int itemCount;
  final bool showSearch;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: message,
      liveRegion: true,
      child: ExcludeSemantics(
        child: AppListSkeleton(
          itemCount: itemCount,
          showSearch: showSearch,
          padding: padding,
        ),
      ),
    );
  }
}
