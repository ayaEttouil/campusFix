import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';
import '../theme/app_theme.dart';

/// Badge coloré représentant la priorité d'un ticket.
class PriorityChip extends StatelessWidget {
  const PriorityChip({super.key, required this.priorite});

  final Priorite priorite;

  @override
  Widget build(BuildContext context) {
    final couleur = AppColors.priorite(priorite);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: couleur.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: couleur,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            priorite.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: couleur,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
