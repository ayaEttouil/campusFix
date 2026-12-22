import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/priority_chip.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../data/ticket_resume.dart';

class TicketCard extends StatelessWidget {
  const TicketCard({super.key, required this.ticket, required this.onTap});

  final TicketResume ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      child: AppCard(
        onTap: onTap,
        semanticLabel: 'Demande ${ticket.reference} : ${ticket.titre}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  ticket.reference,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 0.3,
                  ),
                ),
                const Spacer(),
                StatusChip(statut: ticket.statut),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              ticket.titre,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PriorityChip(priorite: ticket.priorite),
                AppChip(
                  label: ticket.categorie.nom,
                  icon: AppIcons.autre,
                  compact: true,
                ),
                _InfoInline(
                  icon: Icons.schedule_rounded,
                  texte: DateFormatters.relative(ticket.dateCreation),
                ),
              ],
            ),
            if (ticket.agentAssigne != null) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  AppAvatar(
                    name: ticket.agentAssigne!.nom,
                    radius: 12,
                    backgroundColor: AppColors.primarySoft,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Agent · ${ticket.agentAssigne!.nom}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
            if (ticket.archive) ...[
              const SizedBox(height: AppSpacing.sm),
              AppChip(
                label: 'Archivée',
                icon: Icons.lock_outline_rounded,
                foreground: AppColors.textSecondary,
                background: AppColors.surfaceMuted,
                compact: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoInline extends StatelessWidget {
  const _InfoInline({required this.icon, required this.texte});

  final IconData icon;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.xs),
        Text(
          texte,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
