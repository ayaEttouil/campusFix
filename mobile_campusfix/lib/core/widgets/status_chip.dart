import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';
import '../theme/app_theme.dart';

/// Badge coloré représentant le statut d'un ticket.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.statut});

  final StatutTicket statut;

  @override
  Widget build(BuildContext context) {
    final couleur = AppColors.statut(statut);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: couleur.withValues(alpha: 0.28)),
      ),
      child: Text(
        statut.label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: couleur,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
