import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import 'app_chip.dart';

/// Badge de statut : icône + libellé, jamais la couleur seule.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.statut, this.compact = true});

  final StatutTicket statut;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final couleur = AppColors.statut(statut);

    return AppChip(
      label: statut.label,
      icon: AppIcons.statut(statut),
      foreground: couleur,
      background: AppColors.fondStatut(statut),
      borderColor: couleur.withValues(alpha: 0.22),
      compact: compact,
      semanticLabel: 'Statut : ${statut.label}',
    );
  }
}
