import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/enums.dart';
import '../../application/tickets_providers.dart';
import '../../data/categorie.dart';
import '../../data/tickets_filtre.dart';

class TicketsFilterSheet extends ConsumerStatefulWidget {
  const TicketsFilterSheet({super.key, required this.filtreInitial});

  final TicketsFiltre filtreInitial;

  @override
  ConsumerState<TicketsFilterSheet> createState() =>
      _TicketsFilterSheetState();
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
    final theme = Theme.of(context);
    final categoriesAsync = ref.watch(categoriesProvider);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filtres',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fermer',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _TitreSection(texte: 'Statut'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Tous'),
                    selected: _statut == null,
                    onSelected: (_) => setState(() => _statut = null),
                  ),
                  for (final statut in StatutTicket.values)
                    ChoiceChip(
                      label: Text(statut.label),
                      selected: _statut == statut,
                      onSelected: (_) => setState(() => _statut = statut),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              _TitreSection(texte: 'Priorité'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Toutes'),
                    selected: _priorite == null,
                    onSelected: (_) => setState(() => _priorite = null),
                  ),
                  for (final priorite in Priorite.values)
                    ChoiceChip(
                      label: Text(priorite.label),
                      selected: _priorite == priorite,
                      onSelected: (_) => setState(() => _priorite = priorite),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              _TitreSection(texte: 'Catégorie'),
              categoriesAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: LinearProgressIndicator(),
                ),
                error: (error, stack) => Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Impossible de charger les catégories.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(categoriesProvider),
                      child: const Text('Réessayer'),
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
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _reinitialiser,
                      child: const Text('Réinitialiser'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _appliquer,
                      child: const Text('Appliquer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TitreSection extends StatelessWidget {
  const _TitreSection({required this.texte});

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        texte,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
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
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Toutes'),
          selected: categorieId == null,
          onSelected: (_) => onChanged(null),
        ),
        for (final categorie in categories)
          ChoiceChip(
            label: Text(categorie.nom),
            selected: categorieId == categorie.id,
            onSelected: (_) => onChanged(categorie.id),
          ),
      ],
    );
  }
}
