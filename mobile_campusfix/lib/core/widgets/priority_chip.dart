import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import 'app_chip.dart';

/// Badge de priorité : icône + libellé, jamais la couleur seule.
class PriorityChip extends StatelessWidget {
  const PriorityChip({super.key, required this.priorite, this.compact = true});

  final Priorite priorite;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final couleur = AppColors.priorite(priorite);

    return AppChip(
      label: priorite.label,
      icon: AppIcons.priorite(priorite),
      foreground: couleur,
      background: AppColors.fondPriorite(priorite),
      borderColor: couleur.withValues(alpha: 0.22),
      compact: compact,
      semanticLabel: 'Priorité : ${priorite.label}',
    );
  }
}
