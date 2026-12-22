import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/utils/strings.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/rapports_providers.dart';
import '../../data/rapport.dart';
import '../../data/statut_rapport.dart';
import 'rapport_status_chip.dart';

class RapportDetailSheet extends ConsumerStatefulWidget {
  const RapportDetailSheet({super.key, required this.rapport});

  final Rapport rapport;

  @override
  ConsumerState<RapportDetailSheet> createState() => _RapportDetailSheetState();
}

class _RapportDetailSheetState extends ConsumerState<RapportDetailSheet> {
  bool _actionEnCours = false;
  String? _erreur;

  Future<void> _executer(Future<void> Function() action) async {
    if (_actionEnCours) {
      return;
    }

    setState(() {
      _actionEnCours = true;
      _erreur = null;
    });

    try {
      await action();
    } on ApiException catch (erreur) {
      if (mounted) {
        setState(() => _erreur = erreur.message);
      }
    } on Object {
      if (mounted) {
        setState(() => _erreur = 'Une erreur est survenue. Réessayez.');
      }
    } finally {
      if (mounted) {
        setState(() => _actionEnCours = false);
      }
    }
  }

  Future<void> _envoyer() async {
    final confirme = await AppDialog.confirmer(
      context,
      titre: 'Envoyer le rapport ?',
      message:
          'Le rapport sera transmis à l’administrateur et ne pourra plus '
          'être modifié.',
      confirmerLabel: AppStrings.envoyer,
    );

    if (!confirme || !mounted) {
      return;
    }

    await _executer(() async {
      await ref.read(rapportsRepositoryProvider).envoyer(widget.rapport.id);
      ref.invalidate(rapportsProvider);
      if (mounted) {
        AppSnackBar.success(context, 'Rapport envoyé à l’administrateur.');
        Navigator.of(context).pop();
      }
    });
  }

  Future<void> _marquerLu() async {
    await _executer(() async {
      await ref.read(rapportsRepositoryProvider).marquerLu(widget.rapport.id);
      ref.invalidate(rapportsProvider);
      if (mounted) {
        AppSnackBar.success(context, 'Rapport marqué comme lu.');
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final utilisateur = ref.watch(currentUserProvider);
    final rapport = widget.rapport;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSheetHeader(
            title: 'Rapport',
            subtitle: rapport.periode,
            onClose: () => Navigator.of(context).pop(),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              child: Column(
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                rapport.titre,
                                style: theme.textTheme.headlineSmall,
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
                            _Info(
                              icone: Icons.calendar_month_outlined,
                              texte: rapport.periode,
                            ),
                            _Info(
                              icone: Icons.schedule_rounded,
                              texte: DateFormatters.dateHeure(
                                rapport.dateCreation,
                              ),
                            ),
                            if (utilisateur?.isAdmin == true)
                              _Info(
                                icone: Icons.person_outline_rounded,
                                texte: rapport.auteur.nom,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    color: AppColors.surfaceMuted,
                    shadow: false,
                    child: SelectableText(
                      rapport.contenu,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  if (_erreur != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.dangerSoft,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      child: Text(
                        _erreur!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  if (utilisateur?.isAdjoint == true &&
                      rapport.estModifiable) ...[
                    AppButton(
                      label: 'Modifier le brouillon',
                      icon: AppIcons.modifier,
                      variant: AppButtonVariant.secondary,
                      onPressed: _actionEnCours
                          ? null
                          : () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      label: 'Envoyer à l’administrateur',
                      icon: AppIcons.envoyer,
                      loading: _actionEnCours,
                      onPressed: _actionEnCours ? null : _envoyer,
                    ),
                  ],
                  if (utilisateur?.isAdmin == true &&
                      rapport.statut == StatutRapport.envoye)
                    AppButton(
                      label: 'Marquer comme lu',
                      icon: AppIcons.rapportLu,
                      loading: _actionEnCours,
                      onPressed: _actionEnCours ? null : _marquerLu,
                    ),
                  if (_actionEnCours) ...[
                    const SizedBox(height: AppSpacing.md),
                    const LinearProgressIndicator(),
                  ],
                  if (rapport.statut == StatutRapport.envoye &&
                      utilisateur?.isAdjoint == true) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'En attente de lecture par l’administrateur.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (rapport.statut == StatutRapport.lu) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Rapport lu par l’administration.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icone, required this.texte});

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
