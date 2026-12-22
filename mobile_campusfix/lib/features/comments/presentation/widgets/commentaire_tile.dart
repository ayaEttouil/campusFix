import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../data/commentaire.dart';

class CommentaireTile extends StatelessWidget {
  const CommentaireTile({super.key, required this.commentaire});

  final Commentaire commentaire;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: 'Commentaire de ${commentaire.auteur.nom}',
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppAvatar(name: commentaire.auteur.nom, radius: 16),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          commentaire.auteur.nom,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        DateFormatters.dateHeure(commentaire.date),
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(AppRadii.xs),
                        topRight: Radius.circular(AppRadii.md),
                        bottomLeft: Radius.circular(AppRadii.md),
                        bottomRight: Radius.circular(AppRadii.md),
                      ),
                    ),
                    child: Text(
                      commentaire.texte,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
