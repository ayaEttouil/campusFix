import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/enums.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/strings.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_list_section.dart';
import '../../../core/widgets/app_section_header.dart';
import '../../../core/widgets/app_skeleton.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../tickets/application/tickets_providers.dart';
import '../../tickets/data/categorie.dart';
import '../application/admin_providers.dart';
import '../data/annee_academique.dart';
import '../data/archivage_result.dart';
import '../data/utilisateur_gestion.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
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
                      AppStrings.administration,
                      style: theme.textTheme.displaySmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Gérez les catégories, les comptes et les archives.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: _TabBarAdmin(),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Expanded(
                child: TabBarView(
                  children: [
                    _CategoriesAdminTab(),
                    _UtilisateursAdminTab(),
                    _ArchivageAdminTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabBarAdmin extends StatelessWidget {
  const _TabBarAdmin();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.button,
        border: Border.all(color: AppColors.border),
      ),
      child: TabBar(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: const BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: AppRadii.button,
        ),
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: theme.textTheme.labelMedium,
        unselectedLabelStyle: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        tabs: const [
          Tab(height: 42, text: 'Catégories'),
          Tab(height: 42, text: 'Utilisateurs'),
          Tab(height: 42, text: 'Archivage'),
        ],
      ),
    );
  }
}

class _CategoriesAdminTab extends ConsumerStatefulWidget {
  const _CategoriesAdminTab();

  @override
  ConsumerState<_CategoriesAdminTab> createState() =>
      _CategoriesAdminTabState();
}

class _CategoriesAdminTabState extends ConsumerState<_CategoriesAdminTab> {
  bool _enCours = false;

  Future<void> _executer(Future<void> Function() action) async {
    if (_enCours) {
      return;
    }

    setState(() => _enCours = true);
    try {
      await action();
    } on ApiException catch (erreur) {
      _message(erreur.message);
    } on Object {
      _message('Une erreur est survenue. Réessayez.');
    } finally {
      if (mounted) {
        setState(() => _enCours = false);
      }
    }
  }

  void _message(String message) {
    if (!mounted) {
      return;
    }
    AppSnackBar.error(context, message);
  }

  Future<void> _ouvrirDialogue({Categorie? categorie}) async {
    final controller = TextEditingController(text: categorie?.nom ?? '');
    final nom = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          categorie == null ? 'Nouvelle catégorie' : 'Renommer la catégorie',
        ),
        content: AppTextField(
          controller: controller,
          label: 'Nom de la catégorie',
          hint: 'Ex. Réseau',
          autofocus: true,
          maxLength: 100,
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.annuler),
          ),
          FilledButton(
            onPressed: () {
              final valeur = controller.text.trim();
              if (valeur.isEmpty) {
                return;
              }
              Navigator.of(context).pop(valeur);
            },
            child: const Text(AppStrings.enregistrer),
          ),
        ],
      ),
    );
    controller.dispose();

    if (nom == null || !mounted) {
      return;
    }

    await _executer(() async {
      final repository = ref.read(categoriesRepositoryProvider);
      if (categorie == null) {
        await repository.creer(nom);
      } else {
        await repository.modifier(categorie.id, nom);
      }
      ref.invalidate(categoriesProvider);
      if (!mounted) {
        return;
      }
      AppSnackBar.success(
        context,
        categorie == null ? 'Catégorie créée.' : 'Catégorie renommée.',
      );
    });
  }

  Future<void> _supprimer(Categorie categorie) async {
    final confirme = await AppDialog.confirmer(
      context,
      titre: 'Supprimer la catégorie ?',
      message:
          'La catégorie « ${categorie.nom} » sera supprimée. '
          'Cette action est impossible si des tickets l’utilisent.',
      confirmerLabel: AppStrings.supprimer,
      destructif: true,
    );

    if (!confirme || !mounted) {
      return;
    }

    await _executer(() async {
      await ref.read(categoriesRepositoryProvider).supprimer(categorie.id);
      ref.invalidate(categoriesProvider);
      if (!mounted) {
        return;
      }
      AppSnackBar.success(context, 'Catégorie supprimée.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Column(
      children: [
        if (_enCours) const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.sm,
          ),
          child: AppButton(
            label: 'Ajouter une catégorie',
            icon: AppIcons.ajouter,
            onPressed: _enCours ? null : () => _ouvrirDialogue(),
          ),
        ),
        Expanded(
          child: categoriesAsync.when(
            loading: () => const AppLoadingState(
              message: 'Chargement des catégories…',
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
                  : 'Impossible de charger les catégories.',
              onRetry: () => ref.invalidate(categoriesProvider),
            ),
            data: (categories) {
              if (categories.isEmpty) {
                return const AppEmptyState(
                  title: 'Aucune catégorie',
                  message: 'Créez la première catégorie de dépannage.',
                );
              }

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async => ref.invalidate(categoriesProvider),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    0,
                    AppSpacing.xl,
                    AppSpacing.xxl,
                  ),
                  children: [
                    AppGroupLabel('${categories.length} catégories'),
                    AppListSection(
                      children: [
                        for (final categorie in categories)
                          AppListTile(
                            leading: const AppIconBadge(
                              icon: Icons.category_outlined,
                            ),
                            title: categorie.nom,
                            showChevron: false,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Renommer',
                                  onPressed: _enCours
                                      ? null
                                      : () => _ouvrirDialogue(
                                          categorie: categorie,
                                        ),
                                  icon: const Icon(AppIcons.modifier),
                                ),
                                IconButton(
                                  tooltip: 'Supprimer',
                                  onPressed: _enCours
                                      ? null
                                      : () => _supprimer(categorie),
                                  icon: const Icon(AppIcons.supprimer),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _UtilisateursAdminTab extends ConsumerWidget {
  const _UtilisateursAdminTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final utilisateursAsync = ref.watch(utilisateursAdminProvider);

    return utilisateursAsync.when(
      loading: () => const AppLoadingState(
        message: 'Chargement des utilisateurs…',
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
            : 'Impossible de charger les utilisateurs.',
        onRetry: () => ref.invalidate(utilisateursAdminProvider),
      ),
      data: (utilisateurs) {
        if (utilisateurs.isEmpty) {
          return const AppEmptyState(
            title: 'Aucun utilisateur',
            message: 'Aucun compte n’est enregistré.',
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => ref.invalidate(utilisateursAdminProvider),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              AppSpacing.xxl,
            ),
            children: [
              AppGroupLabel('${utilisateurs.length} comptes'),
              AppListSection(
                children: [
                  for (final utilisateur in utilisateurs)
                    _UtilisateurTile(utilisateur: utilisateur),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _UtilisateurTile extends StatelessWidget {
  const _UtilisateurTile({required this.utilisateur});

  final UtilisateurGestion utilisateur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppListTile(
      leading: AppAvatar(name: utilisateur.nom, radius: 20),
      title: utilisateur.nom,
      subtitle: utilisateur.email,
      showChevron: false,
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _RoleChip(role: utilisateur.role),
          const SizedBox(height: 2),
          Text(
            utilisateur.actif ? 'Actif' : 'Désactivé',
            style: theme.textTheme.labelSmall?.copyWith(
              color: utilisateur.actif ? AppColors.success : AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.role});

  final Role role;

  @override
  Widget build(BuildContext context) {
    final (foreground, background, icon) = switch (role) {
      Role.admin => (
        AppColors.primary,
        AppColors.primarySoft,
        AppIcons.administration,
      ),
      Role.adjoint => (
        AppColors.info,
        AppColors.infoSoft,
        AppIcons.tableauDeBord,
      ),
      Role.agent => (AppColors.warning, AppColors.warningSoft, AppIcons.outils),
      Role.user => (AppColors.neutral, AppColors.neutralSoft, AppIcons.etudes),
    };

    return AppChip(
      label: role.label,
      icon: icon,
      foreground: foreground,
      background: background,
      compact: true,
    );
  }
}

class _ArchivageAdminTab extends ConsumerStatefulWidget {
  const _ArchivageAdminTab();

  @override
  ConsumerState<_ArchivageAdminTab> createState() => _ArchivageAdminTabState();
}

class _ArchivageAdminTabState extends ConsumerState<_ArchivageAdminTab> {
  ChoixArchivage _choix = ChoixArchivage.cloturer;
  bool _confirmation = false;
  bool _enCours = false;

  Future<void> _archiver(AnneeAcademique annee) async {
    if (!_confirmation || _enCours) {
      return;
    }

    final confirme = await AppDialog.confirmer(
      context,
      titre: 'Archiver l’année ${annee.libelle} ?',
      message:
          'Cette action est irréversible. Les tickets de l’année seront '
          'archivés et une nouvelle année active sera créée.',
      confirmerLabel: 'Archiver',
      destructif: true,
    );

    if (!confirme || !mounted) {
      return;
    }

    setState(() => _enCours = true);

    try {
      final resultat = await ref.read(adminRepositoryProvider).archiver(_choix);

      ref.invalidate(previsualisationArchivageProvider);
      ref.invalidate(anneesProvider);
      ref.invalidate(ticketsControllerProvider);

      if (!mounted) {
        return;
      }

      setState(() => _confirmation = false);
      await showDialog<void>(
        context: context,
        builder: (context) => _ResultatArchivageDialog(resultat: resultat),
      );
    } on ApiException catch (erreur) {
      _message(erreur.message);
    } on Object {
      _message('Impossible d’archiver l’année. Réessayez.');
    } finally {
      if (mounted) {
        setState(() => _enCours = false);
      }
    }
  }

  void _message(String message) {
    if (!mounted) {
      return;
    }
    AppSnackBar.error(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final previewAsync = ref.watch(previsualisationArchivageProvider);
    final anneesAsync = ref.watch(anneesProvider);
    final theme = Theme.of(context);

    return previewAsync.when(
      loading: () => const AppLoadingState(
        message: 'Préparation de l’archivage…',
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
            : 'Impossible de préparer l’archivage.',
        onRetry: () => ref.invalidate(previsualisationArchivageProvider),
      ),
      data: (preview) => RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(previsualisationArchivageProvider);
          ref.invalidate(anneesProvider);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppIconBadge(
                        icon: Icons.calendar_month_outlined,
                        background: AppColors.accentSoft,
                        foreground: AppColors.accentForeground,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Année active : ${preview.annee.libelle}',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      AppChip(
                        label: 'Active',
                        icon: AppIcons.statutCloturee,
                        foreground: AppColors.success,
                        background: AppColors.successSoft,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _LigneStatistique(
                    libelle: 'Tickets au total',
                    valeur: preview.totalTickets.toString(),
                  ),
                  _LigneStatistique(
                    libelle: 'Tickets clôturés',
                    valeur: preview.ticketsClotures.toString(),
                  ),
                  _LigneStatistique(
                    libelle: 'Tickets non clôturés',
                    valeur: preview.ticketsNonClotures.toString(),
                    couleur: AppColors.danger,
                  ),
                  const Divider(height: AppSpacing.xl),
                  Text(
                    'Nouvelle année : ${preview.nouvelleAnneeLibelle}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${DateFormatters.date(preview.nouvelleDateDebut)} → '
                    '${DateFormatters.date(preview.nouvelleDateFin)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              color: AppColors.dangerSoft,
              borderColor: AppColors.danger.withValues(alpha: 0.3),
              shadow: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    AppIcons.avertissement,
                    color: AppColors.danger,
                    size: 22,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cette action est irréversible',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Les anciens tickets resteront consultables en '
                          'lecture seule.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const AppGroupLabel('Traitement des tickets non clôturés'),
            Row(
              children: [
                Expanded(
                  child: _ChoixArchivageCard(
                    label: 'Clôturer',
                    description: 'Clôturer et archiver les tickets ouverts.',
                    icon: Icons.task_alt_rounded,
                    selected: _choix == ChoixArchivage.cloturer,
                    onTap: _enCours
                        ? null
                        : () =>
                              setState(() => _choix = ChoixArchivage.cloturer),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _ChoixArchivageCard(
                    label: 'Reporter',
                    description: 'Déplacer les tickets vers la nouvelle année.',
                    icon: Icons.redo_rounded,
                    selected: _choix == ChoixArchivage.reporter,
                    onTap: _enCours
                        ? null
                        : () =>
                              setState(() => _choix = ChoixArchivage.reporter),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            CheckboxListTile(
              value: _confirmation,
              onChanged: _enCours
                  ? null
                  : (valeur) {
                      setState(() => _confirmation = valeur ?? false);
                    },
              activeColor: AppColors.primary,
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: const Text('Je confirme vouloir archiver cette année'),
              subtitle: const Text(
                'Cette action est irréversible. Les anciens tickets resteront '
                'consultables en lecture seule.',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Archiver l’année',
              icon: AppIcons.archiver,
              variant: AppButtonVariant.danger,
              loading: _enCours,
              onPressed: _confirmation && !_enCours
                  ? () => _archiver(preview.annee)
                  : null,
            ),
            const SizedBox(height: AppSpacing.xxl),
            const AppGroupLabel('Historique des années'),
            anneesAsync.when(
              loading: () => const AppShimmer(
                child: Column(
                  children: [
                    AppSkeletonBox(height: 52, radius: AppRadii.md),
                    SizedBox(height: AppSpacing.sm),
                    AppSkeletonBox(height: 52, radius: AppRadii.md),
                  ],
                ),
              ),
              error: (erreur, stack) => Row(
                children: [
                  const Expanded(
                    child: Text('Impossible de charger les années.'),
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(anneesProvider),
                    child: const Text(AppStrings.reessayer),
                  ),
                ],
              ),
              data: (annees) => AppListSection(
                children: [
                  for (final annee in annees)
                    AppListTile(
                      leading: const AppIconBadge(
                        icon: Icons.calendar_today_outlined,
                      ),
                      title: annee.libelle,
                      subtitle:
                          '${DateFormatters.date(annee.dateDebut)} → '
                          '${DateFormatters.date(annee.dateFin)}',
                      showChevron: false,
                      trailing: _AnneeChip(annee: annee),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'L’export CSV et la consultation détaillée des années '
              'archivées restent disponibles sur le Web.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoixArchivageCard extends StatelessWidget {
  const _ChoixArchivageCard({
    required this.label,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      onTap: onTap,
      color: selected ? AppColors.primarySoft : AppColors.surface,
      borderColor: selected ? AppColors.primary : AppColors.border,
      shadow: false,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconBadge(
                icon: icon,
                size: 30,
                iconSize: 16,
                background: selected
                    ? AppColors.primary
                    : AppColors.surfaceMuted,
                foreground: selected
                    ? AppColors.textOnPrimary
                    : AppColors.textSecondary,
              ),
              const Spacer(),
              if (selected)
                const Icon(
                  AppIcons.statutCloturee,
                  size: 20,
                  color: AppColors.primary,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(label, style: theme.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            description,
            style: theme.textTheme.labelSmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _AnneeChip extends StatelessWidget {
  const _AnneeChip({required this.annee});

  final AnneeAcademique annee;

  @override
  Widget build(BuildContext context) {
    final (label, color, background) = annee.active
        ? ('Active', AppColors.success, AppColors.successSoft)
        : annee.archivee
        ? ('Archivée', AppColors.textSecondary, AppColors.surfaceMuted)
        : ('Inactive', AppColors.textTertiary, AppColors.surfaceMuted);

    return AppChip(
      label: label,
      foreground: color,
      background: background,
      compact: true,
    );
  }
}

class _LigneStatistique extends StatelessWidget {
  const _LigneStatistique({
    required this.libelle,
    required this.valeur,
    this.couleur,
  });

  final String libelle;
  final String valeur;
  final Color? couleur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(libelle, style: theme.textTheme.bodyMedium)),
          Text(
            valeur,
            style: theme.textTheme.titleMedium?.copyWith(
              color: couleur,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultatArchivageDialog extends StatelessWidget {
  const _ResultatArchivageDialog({required this.resultat});

  final ArchivageResult resultat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Row(
        children: [
          AppIconBadge(
            icon: AppIcons.statutCloturee,
            background: AppColors.successSoft,
            foreground: AppColors.success,
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(child: Text('Archivage terminé')),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Année archivée : ${resultat.anneeArchivee.libelle}',
            style: theme.textTheme.bodyMedium,
          ),
          Text(
            'Nouvelle année active : ${resultat.nouvelleAnnee.libelle}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          _LigneStatistique(
            libelle: 'Tickets archivés',
            valeur: resultat.ticketsArchives.toString(),
          ),
          _LigneStatistique(
            libelle: 'Tickets clôturés automatiquement',
            valeur: resultat.ticketsCloturesAutomatiquement.toString(),
          ),
          _LigneStatistique(
            libelle: 'Tickets reportés',
            valeur: resultat.ticketsReportes.toString(),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.fermer),
        ),
      ],
    );
  }
}
