import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/enums.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/strings.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/app_states.dart';
import '../../auth/application/auth_providers.dart';
import '../application/tickets_mode.dart';
import '../application/tickets_providers.dart';
import '../application/tickets_state.dart';
import '../data/tickets_filtre.dart';
import 'widgets/ticket_card.dart';
import 'widgets/tickets_filter_sheet.dart';

class TicketsListScreen extends ConsumerStatefulWidget {
  const TicketsListScreen({super.key, required this.mode, required this.titre});

  final TicketsMode mode;
  final String titre;

  @override
  ConsumerState<TicketsListScreen> createState() => _TicketsListScreenState();
}

class _TicketsListScreenState extends ConsumerState<TicketsListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _rechercheController = TextEditingController();

  Timer? _debounceRecherche;
  bool _fabReduit = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_surDefilement);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(ticketsControllerProvider.notifier)
          .initialiser(mode: widget.mode);
    });
  }

  @override
  void dispose() {
    _debounceRecherche?.cancel();
    _scrollController.dispose();
    _rechercheController.dispose();
    super.dispose();
  }

  void _surDefilement() {
    if (!_scrollController.hasClients) {
      return;
    }

    final reduit = _scrollController.offset > 48;
    if (reduit != _fabReduit) {
      setState(() => _fabReduit = reduit);
    }

    if (_scrollController.position.extentAfter < 320) {
      ref.read(ticketsControllerProvider.notifier).chargerPlus();
    }
  }

  void _rechercher(String valeur) {
    _debounceRecherche?.cancel();
    _debounceRecherche = Timer(const Duration(milliseconds: 450), () {
      final filtre = ref
          .read(ticketsControllerProvider)
          .filtre
          .avecRecherche(valeur.trim().isEmpty ? null : valeur);
      ref.read(ticketsControllerProvider.notifier).appliquerFiltres(filtre);
    });
  }

  Future<void> _rafraichir() {
    return ref.read(ticketsControllerProvider.notifier).rafraichir();
  }

  Future<void> _appliquerStatut(StatutTicket? statut) async {
    final actuel = ref.read(ticketsControllerProvider).filtre;
    await ref
        .read(ticketsControllerProvider.notifier)
        .appliquerFiltres(
          TicketsFiltre(
            statut: statut,
            priorite: actuel.priorite,
            categorieId: actuel.categorieId,
            recherche: actuel.recherche,
          ),
        );
  }

  Future<void> _ouvrirFiltres() async {
    final filtreActuel = ref.read(ticketsControllerProvider).filtre;
    final resultat = await showAppSheet<TicketsFiltre>(
      context,
      child: TicketsFilterSheet(filtreInitial: filtreActuel),
    );

    if (resultat == null || !mounted) {
      return;
    }

    if (resultat.rechercheNettoyee == null) {
      _rechercheController.clear();
    }

    await ref
        .read(ticketsControllerProvider.notifier)
        .appliquerFiltres(resultat);
  }

  Future<void> _reinitialiserFiltres() async {
    _rechercheController.clear();
    await ref
        .read(ticketsControllerProvider.notifier)
        .appliquerFiltres(const TicketsFiltre());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ticketsControllerProvider);
    final utilisateur = ref.watch(currentUserProvider);
    final filtresActifs = state.filtre.nombreFiltresActifs;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.titre,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _sousTitre(),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: AppSearchField(
                          controller: _rechercheController,
                          onChanged: _rechercher,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Badge(
                        isLabelVisible: filtresActifs > 0,
                        label: Text('$filtresActifs'),
                        child: IconButton.filledTonal(
                          tooltip: AppStrings.filtres,
                          onPressed: _ouvrirFiltres,
                          icon: const Icon(AppIcons.filtre, size: 21),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _filtreStatut(state, null, 'Toutes'),
                        for (final statut in StatutTicket.values)
                          _filtreStatut(state, statut, statut.label),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (state.erreur != null && state.tickets.isNotEmpty)
              _BandeauErreur(message: state.erreur!, onRetry: _rafraichir),
            Expanded(child: _construireContenu(state)),
          ],
        ),
      ),
      floatingActionButton: utilisateur == null
          ? null
          : AnimatedSwitcher(
              duration: AppDurations.fast,
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: _fabReduit
                  ? FloatingActionButton(
                      key: const ValueKey('fab-reduit'),
                      onPressed: () => context.push('/tickets/nouveau'),
                      tooltip: AppStrings.nouvelleDemande,
                      child: const Icon(AppIcons.nouvelleDemande),
                    )
                  : FloatingActionButton.extended(
                      key: const ValueKey('fab-etendu'),
                      onPressed: () => context.push('/tickets/nouveau'),
                      icon: const Icon(AppIcons.nouvelleDemande),
                      label: const Text(AppStrings.nouvelleDemande),
                    ),
            ),
    );
  }

  String _sousTitre() {
    return switch (widget.mode) {
      TicketsMode.mesDemandes => 'Suivez l’avancement de vos signalements.',
      TicketsMode.attribuees => 'Les demandes qui vous ont été confiées.',
      TicketsMode.toutes => 'Toutes les demandes de dépannage du campus.',
    };
  }

  Widget _filtreStatut(TicketsState state, StatutTicket? statut, String label) {
    final selectionne = state.filtre.statut == statut;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: AppChip(
        label: label,
        icon: statut == null ? AppIcons.demandes : AppIcons.statut(statut),
        selected: selectionne,
        background: selectionne ? AppColors.primarySoft : AppColors.surface,
        foreground: selectionne ? AppColors.primary : AppColors.textSecondary,
        borderColor: selectionne ? AppColors.primary : AppColors.border,
        onTap: () => _appliquerStatut(statut),
      ),
    );
  }

  Widget _construireContenu(TicketsState state) {
    if (state.chargementInitial) {
      return const AppLoadingState(
        message: 'Chargement des demandes…',
        itemCount: 4,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
      );
    }

    if (state.erreur != null && state.tickets.isEmpty) {
      return AppErrorState(
        message: state.erreur!,
        onRetry: () {
          ref.read(ticketsControllerProvider.notifier).reessayer();
        },
      );
    }

    if (state.tickets.isEmpty) {
      final aDesCriteres =
          state.filtre.aDesFiltresActifs ||
          state.filtre.rechercheNettoyee != null;

      return AppEmptyState(
        title: AppStrings.aucuneDemande,
        message: aDesCriteres
            ? AppStrings.aucuneDemandeCorrespondante
            : AppStrings.aucuneDemandePourMoment,
        action: aDesCriteres
            ? AppButton(
                label: AppStrings.reinitialiserFiltres,
                icon: Icons.filter_alt_off_outlined,
                variant: AppButtonVariant.secondary,
                expand: false,
                onPressed: _reinitialiserFiltres,
              )
            : null,
      );
    }

    final nombreElements =
        state.tickets.length + (state.chargementPlus ? 1 : 0);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _rafraichir,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          100,
        ),
        itemCount: nombreElements,
        itemBuilder: (context, index) {
          if (index >= state.tickets.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              ),
            );
          }

          final ticket = state.tickets[index];
          return TicketCard(
            ticket: ticket,
            onTap: () => context.push('/tickets/${ticket.id}'),
          );
        },
      ),
    );
  }
}

class _BandeauErreur extends StatelessWidget {
  const _BandeauErreur({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.sm,
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(AppIcons.erreur, size: 19, color: AppColors.danger),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.danger),
            ),
          ),
          TextButton(
            onPressed: () => onRetry(),
            child: const Text(AppStrings.reessayer),
          ),
        ],
      ),
    );
  }
}
