import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Text(estAdjoint ? 'Mes rapports' : 'Rapports'),
      ),
      body: rapportsAsync.when(
        loading: () => const LoadingView(
          message: 'Chargement des rapports…',
        ),
        error: (erreur, stack) => ErrorView(
          message: erreur is ApiException
              ? erreur.message
              : 'Impossible de charger les rapports.',
          onRetry: () => ref.invalidate(rapportsProvider),
        ),
        data: (rapports) {
          if (rapports.isEmpty) {
            return EmptyView(
              title: 'Aucun rapport',
              message: estAdjoint
                  ? 'Créez votre premier rapport pour le transmettre à '
                      'l’administrateur.'
                  : 'Aucun rapport n’a encore été reçu.',
              icon: Icons.description_outlined,
              action: estAdjoint
                  ? FilledButton.tonalIcon(
                      onPressed: () => context.push('/rapports/nouveau'),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Nouveau rapport'),
                    )
                  : null,
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(rapportsProvider),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
      floatingActionButton: estAdjoint
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/rapports/nouveau'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nouveau rapport'),
            )
          : null,
    );
  }

  Future<void> _ouvrirDetail(BuildContext context, Rapport rapport) async {
    final modifier = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      builder: (context) => RapportDetailSheet(rapport: rapport),
    );

    if (modifier == true && context.mounted) {
      await context.push(
        '/rapports/${rapport.id}/modifier',
        extra: rapport,
      );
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

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      rapport.titre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  RapportStatusChip(statut: rapport.statut),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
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
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 14, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          texte,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
