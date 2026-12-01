import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/application/auth_providers.dart';
import '../application/tickets_mode.dart';
import '../application/tickets_providers.dart';
import '../application/tickets_state.dart';
import '../data/tickets_filtre.dart';
import 'widgets/ticket_card.dart';
import 'widgets/tickets_filter_sheet.dart';

class TicketsListScreen extends ConsumerStatefulWidget {
  const TicketsListScreen({
    super.key,
    required this.mode,
    required this.titre,
  });

  final TicketsMode mode;
  final String titre;

  @override
  ConsumerState<TicketsListScreen> createState() => _TicketsListScreenState();
}

class _TicketsListScreenState extends ConsumerState<TicketsListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _rechercheController = TextEditingController();

  Timer? _debounceRecherche;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_surDefilement);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(ticketsControllerProvider.notifier).initialiser(
            mode: widget.mode,
          );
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

  Future<void> _ouvrirFiltres() async {
    final filtreActuel = ref.read(ticketsControllerProvider).filtre;
    final resultat = await showModalBottomSheet<TicketsFiltre>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TicketsFilterSheet(
        filtreInitial: filtreActuel,
      ),
    );

    if (resultat == null || !mounted) {
      return;
    }

    if (resultat.rechercheNettoyee == null) {
      _rechercheController.clear();
    }

    await ref.read(ticketsControllerProvider.notifier).appliquerFiltres(
          resultat,
        );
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
      appBar: AppBar(title: Text(widget.titre)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _rechercheController,
                    builder: (context, valeur, _) {
                      return TextField(
                        controller: _rechercheController,
                        onChanged: _rechercher,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Rechercher une demande…',
                          prefixIcon: const Icon(Icons.search_rounded),
                          isDense: true,
                          suffixIcon: valeur.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Effacer la recherche',
                                  onPressed: () {
                                    _rechercheController.clear();
                                    _rechercher('');
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Badge(
                  isLabelVisible: filtresActifs > 0,
                  label: Text('$filtresActifs'),
                  child: IconButton.filledTonal(
                    tooltip: 'Filtres',
                    onPressed: _ouvrirFiltres,
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          if (state.erreur != null && state.tickets.isNotEmpty)
            _BandeauErreur(
              message: state.erreur!,
              onRetry: _rafraichir,
            ),
          Expanded(child: _construireContenu(state)),
        ],
      ),
      floatingActionButton: utilisateur == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push('/tickets/nouveau'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nouvelle demande'),
            ),
    );
  }

  Widget _construireContenu(TicketsState state) {
    if (state.chargementInitial) {
      return const LoadingView(message: 'Chargement des demandes…');
    }

    if (state.erreur != null && state.tickets.isEmpty) {
      return ErrorView(
        message: state.erreur!,
        onRetry: () {
          ref.read(ticketsControllerProvider.notifier).reessayer();
        },
      );
    }

    if (state.tickets.isEmpty) {
      final aDesCriteres = state.filtre.aDesFiltresActifs ||
          state.filtre.rechercheNettoyee != null;

      return EmptyView(
        title: 'Aucune demande',
        message: aDesCriteres
            ? 'Aucune demande ne correspond à vos critères.'
            : 'Aucune demande pour le moment.',
        icon: Icons.inbox_outlined,
        action: aDesCriteres
            ? FilledButton.tonalIcon(
                onPressed: _reinitialiserFiltres,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Réinitialiser les filtres'),
              )
            : null,
      );
    }

    final nombreElements =
        state.tickets.length + (state.chargementPlus ? 1 : 0);

    return RefreshIndicator(
      onRefresh: _rafraichir,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: nombreElements,
        itemBuilder: (context, index) {
          if (index >= state.tickets.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(strokeWidth: 2.6),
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
  const _BandeauErreur({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }
}
