import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/enums.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/strings.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../application/tickets_providers.dart';
import '../../data/categorie.dart';
import '../../data/tickets_filtre.dart';

class TicketsFilterSheet extends ConsumerStatefulWidget {
  const TicketsFilterSheet({super.key, required this.filtreInitial});

  final TicketsFiltre filtreInitial;

  @override
  ConsumerState<TicketsFilterSheet> createState() => _TicketsFilterSheetState();
}

class _TicketsFilterSheetState extends ConsumerState<TicketsFilterSheet> {
  StatutTicket? _statut;
  Priorite? _priorite;
  int? _categorieId;

  @override
  void initState() {
    super.initState();
    _statut = widget.filtreInitial.statut;
    _priorite = widget.filtreInitial.priorite;
    _categorieId = widget.filtreInitial.categorieId;
  }

  void _appliquer() {
    Navigator.of(context).pop(
      TicketsFiltre(
        statut: _statut,
        priorite: _priorite,
        categorieId: _categorieId,
        recherche: widget.filtreInitial.recherche,
      ),
    );
  }

  void _reinitialiser() {
    Navigator.of(context).pop(const TicketsFiltre());
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSheetHeader(
            title: AppStrings.filtres,
            subtitle: 'Affinez la liste des demandes.',
            onClose: () => Navigator.of(context).pop(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppGroupLabel('STATUT'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _choixStatut(null, 'Tous', AppIcons.demandes),
                    for (final statut in StatutTicket.values)
                      _choixStatut(
                        statut,
                        statut.label,
                        AppIcons.statut(statut),
                      ),
                  ],
                ),
                const AppGroupLabel('PRIORITÉ'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _choixPriorite(null, 'Toutes', AppIcons.prioriteMoyenne),
                    for (final priorite in Priorite.values)
                      _choixPriorite(
                        priorite,
                        priorite.label,
                        AppIcons.priorite(priorite),
                      ),
                  ],
                ),
                const AppGroupLabel('CATÉGORIE'),
                categoriesAsync.when(
                  loading: () => AppShimmer(
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: const [
                        AppSkeletonBox(
                          width: 80,
                          height: 32,
                          radius: AppRadii.pill,
                        ),
                        AppSkeletonBox(
                          width: 96,
                          height: 32,
                          radius: AppRadii.pill,
                        ),
                        AppSkeletonBox(
                          width: 74,
                          height: 32,
                          radius: AppRadii.pill,
                        ),
                      ],
                    ),
                  ),
                  error: (error, stack) => Row(
                    children: [
                      const Expanded(
                        child: Text('Impossible de charger les catégories.'),
                      ),
                      TextButton(
                        onPressed: () => ref.invalidate(categoriesProvider),
                        child: const Text(AppStrings.reessayer),
                      ),
                    ],
                  ),
                  data: (categories) => _CategoriesChoix(
                    categories: categories,
                    categorieId: _categorieId,
                    onChanged: (categorieId) {
                      setState(() => _categorieId = categorieId);
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Réinitialiser',
                        variant: AppButtonVariant.secondary,
                        onPressed: _reinitialiser,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppButton(
                        label: AppStrings.appliquer,
                        onPressed: _appliquer,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _choixStatut(StatutTicket? statut, String label, IconData icon) {
    final selectionne = _statut == statut;
    return AppChip(
      label: label,
      icon: icon,
      selected: selectionne,
      background: selectionne ? AppColors.primarySoft : AppColors.surfaceMuted,
      foreground: selectionne ? AppColors.primary : AppColors.textSecondary,
      borderColor: selectionne ? AppColors.primary : AppColors.border,
      onTap: () => setState(() => _statut = statut),
    );
  }

  Widget _choixPriorite(Priorite? priorite, String label, IconData icon) {
    final selectionne = _priorite == priorite;
    final couleur = priorite == null
        ? AppColors.primary
        : AppColors.priorite(priorite);
    return AppChip(
      label: label,
      icon: icon,
      selected: selectionne,
      background: selectionne
          ? (priorite == null
                ? AppColors.primarySoft
                : AppColors.fondPriorite(priorite))
          : AppColors.surfaceMuted,
      foreground: selectionne ? couleur : AppColors.textSecondary,
      borderColor: selectionne ? couleur : AppColors.border,
      onTap: () => setState(() => _priorite = priorite),
    );
  }
}

class _CategoriesChoix extends StatelessWidget {
  const _CategoriesChoix({
    required this.categories,
    required this.categorieId,
    required this.onChanged,
  });

  final List<Categorie> categories;
  final int? categorieId;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        AppChip(
          label: 'Toutes',
          icon: AppIcons.autre,
          selected: categorieId == null,
          background: categorieId == null
              ? AppColors.primarySoft
              : AppColors.surfaceMuted,
          foreground: categorieId == null
              ? AppColors.primary
              : AppColors.textSecondary,
          borderColor: categorieId == null
              ? AppColors.primary
              : AppColors.border,
          onTap: () => onChanged(null),
        ),
        for (final categorie in categories)
          AppChip(
            label: categorie.nom,
            icon: AppIcons.autre,
            selected: categorieId == categorie.id,
            background: categorieId == categorie.id
                ? AppColors.primarySoft
                : AppColors.surfaceMuted,
            foreground: categorieId == categorie.id
                ? AppColors.primary
                : AppColors.textSecondary,
            borderColor: categorieId == categorie.id
                ? AppColors.primary
                : AppColors.border,
            onTap: () => onChanged(categorie.id),
          ),
      ],
    );
  }
}
