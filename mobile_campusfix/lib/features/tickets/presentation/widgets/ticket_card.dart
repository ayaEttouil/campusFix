import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/priority_chip.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../data/ticket_resume.dart';

class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.ticket,
    required this.onTap,
  });

  final TicketResume ticket;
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
                      ticket.reference,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  StatusChip(statut: ticket.statut),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                ticket.titre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  PriorityChip(priorite: ticket.priorite),
                  _InfoInline(
                    icon: Icons.category_outlined,
                    texte: ticket.categorie.nom,
                  ),
                  _InfoInline(
                    icon: Icons.calendar_today_outlined,
                    texte: DateFormatters.date(ticket.dateCreation),
                  ),
                ],
              ),
              if (ticket.agentAssigne != null) ...[
                const SizedBox(height: 10),
                _InfoInline(
                  icon: Icons.person_outline_rounded,
                  texte: 'Agent : ${ticket.agentAssigne!.nom}',
                ),
              ],
              if (ticket.archive) ...[
                const SizedBox(height: 8),
                _InfoInline(
                  icon: Icons.lock_outline_rounded,
                  texte: 'Ticket archivé',
                  couleur: theme.colorScheme.outline,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoInline extends StatelessWidget {
  const _InfoInline({
    required this.icon,
    required this.texte,
    this.couleur,
  });

  final IconData icon;
  final String texte;
  final Color? couleur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurEffective = couleur ?? theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: couleurEffective),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            texte,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: couleurEffective,
            ),
          ),
        ),
      ],
    );
  }
}
