import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_states.dart';
import '../../auth/application/auth_providers.dart';
import '../application/rapports_providers.dart';
import '../data/rapport.dart';
import 'widgets/rapport_detail_sheet.dart';
import 'widgets/rapport_status_chip.dart';

class RapportsScreen extends ConsumerWidget {
  const RapportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final utilisateur = ref.watch(currentUserProvider);
    final rapportsAsync = ref.watch(rapportsProvider);
    final estAdjoint = utilisateur?.isAdjoint == true;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    estAdjoint ? 'Mes rapports' : 'Rapports',
                    style: theme.textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    estAdjoint
                        ? 'Rédigez et transmettez vos bilans d’intervention.'
                        : 'Les bilans transmis par les adjoints.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: rapportsAsync.when(
                loading: () => const AppLoadingState(
                  message: 'Chargement des rapports…',
                  itemCount: 4,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.xxl,
                  ),
                ),
                error: (erreur, stack) => AppErrorState(
                  message: erreur is ApiException
                      ? erreur.message
                      : 'Impossible de charger les rapports.',
                  onRetry: () => ref.invalidate(rapportsProvider),
                ),
                data: (rapports) {
                  if (rapports.isEmpty) {
                    return AppEmptyState(
                      title: 'Aucun rapport',
                      message: estAdjoint
                          ? 'Créez votre premier rapport pour le transmettre à '
                                'l’administrateur.'
                          : 'Aucun rapport n’a encore été reçu.',
                      action: estAdjoint
                          ? AppButton(
                              label: 'Nouveau rapport',
                              icon: AppIcons.ajouter,
                              expand: false,
                              onPressed: () =>
                                  context.push('/rapports/nouveau'),
                            )
                          : null,
                    );
                  }

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async => ref.invalidate(rapportsProvider),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.sm,
                        AppSpacing.xl,
                        100,
                      ),
                      itemCount: rapports.length,
                      itemBuilder: (context, index) {
                        final rapport = rapports[index];
                        return _RapportCard(
                          rapport: rapport,
                          afficherAuteur: !estAdjoint,
                          onTap: () => _ouvrirDetail(context, rapport),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: estAdjoint
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/rapports/nouveau'),
              icon: const Icon(AppIcons.ajouter),
              label: const Text('Nouveau rapport'),
            )
          : null,
    );
  }

  Future<void> _ouvrirDetail(BuildContext context, Rapport rapport) async {
    final modifier = await showAppSheet<bool>(
      context,
      child: RapportDetailSheet(rapport: rapport),
    );

    if (modifier == true && context.mounted) {
      await context.push('/rapports/${rapport.id}/modifier', extra: rapport);
    }
  }
}

class _RapportCard extends StatelessWidget {
  const _RapportCard({
    required this.rapport,
    required this.afficherAuteur,
    required this.onTap,
  });

  final Rapport rapport;
  final bool afficherAuteur;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      child: AppCard(
        onTap: onTap,
        semanticLabel: 'Rapport ${rapport.titre}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    rapport.titre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                RapportStatusChip(statut: rapport.statut),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                _InfoInline(
                  icone: Icons.calendar_month_outlined,
                  texte: rapport.periode,
                ),
                _InfoInline(
                  icone: Icons.schedule_rounded,
                  texte: DateFormatters.date(rapport.dateCreation),
                ),
                if (afficherAuteur)
                  _InfoInline(
                    icone: Icons.person_outline_rounded,
                    texte: rapport.auteur.nom,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoInline extends StatelessWidget {
  const _InfoInline({required this.icone, required this.texte});

  final IconData icone;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.xs),
        Text(texte, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
