import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/rapports_providers.dart';
import '../../data/rapport.dart';
import '../../data/statut_rapport.dart';
import 'rapport_status_chip.dart';

class RapportDetailSheet extends ConsumerStatefulWidget {
  const RapportDetailSheet({super.key, required this.rapport});

  final Rapport rapport;

  @override
  ConsumerState<RapportDetailSheet> createState() =>
      _RapportDetailSheetState();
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
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Envoyer le rapport ?'),
        content: const Text(
          'Le rapport sera transmis à l’administrateur et ne pourra plus '
          'être modifié.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Envoyer'),
          ),
        ],
      ),
    );

    if (confirme != true || !mounted) {
      return;
    }

    await _executer(() async {
      await ref
          .read(rapportsRepositoryProvider)
          .envoyer(widget.rapport.id);
      ref.invalidate(rapportsProvider);
      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(
          const SnackBar(content: Text('Rapport envoyé à l’administrateur.')),
        );
      }
    });
  }

  Future<void> _marquerLu() async {
    await _executer(() async {
      await ref
          .read(rapportsRepositoryProvider)
          .marquerLu(widget.rapport.id);
      ref.invalidate(rapportsProvider);
      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(
          const SnackBar(content: Text('Rapport marqué comme lu.')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final utilisateur = ref.watch(currentUserProvider);
    final rapport = widget.rapport;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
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
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    rapport.titre,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                RapportStatusChip(statut: rapport.statut),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _Info(icone: Icons.calendar_month_outlined, texte: rapport.periode),
                _Info(
                  icone: Icons.schedule_rounded,
                  texte: DateFormatters.dateHeure(rapport.dateCreation),
                ),
              ],
            ),
            if (utilisateur?.isAdmin == true) ...[
              const SizedBox(height: 8),
              _Info(
                icone: Icons.person_outline_rounded,
                texte: rapport.auteur.nom,
              ),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.35,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: SelectableText(
                rapport.contenu,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            if (_erreur != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _erreur!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            if (utilisateur?.isAdjoint == true && rapport.estModifiable) ...[
              OutlinedButton.icon(
                onPressed: _actionEnCours
                    ? null
                    : () => Navigator.of(context).pop(true),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Modifier le brouillon'),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _actionEnCours ? null : _envoyer,
                icon: _actionEnCours
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : const Icon(Icons.send_rounded),
                label: const Text('Envoyer à l’administrateur'),
              ),
            ],
            if (utilisateur?.isAdmin == true &&
                rapport.statut == StatutRapport.envoye)
              FilledButton.icon(
                onPressed: _actionEnCours ? null : _marquerLu,
                icon: _actionEnCours
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : const Icon(Icons.mark_email_read_outlined),
                label: const Text('Marquer comme lu'),
              ),
            if (rapport.statut == StatutRapport.envoye &&
                utilisateur?.isAdjoint == true)
              Text(
                'En attente de lecture par l’administrateur.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            if (rapport.statut == StatutRapport.lu)
              Text(
                'Rapport lu par l’administration.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icone, required this.texte});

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
