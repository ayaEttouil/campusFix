import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../data/statut_rapport.dart';

class RapportStatusChip extends StatelessWidget {
  const RapportStatusChip({
    super.key,
    required this.statut,
    this.compact = true,
  });

  final StatutRapport statut;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (foreground, background, icon) = switch (statut) {
      StatutRapport.brouillon => (
        AppColors.info,
        AppColors.infoSoft,
        AppIcons.rapportBrouillon,
      ),
      StatutRapport.envoye => (
        AppColors.warning,
        AppColors.warningSoft,
        AppIcons.rapportEnvoye,
      ),
      StatutRapport.lu => (
        AppColors.success,
        AppColors.successSoft,
        AppIcons.rapportLu,
      ),
    };

    return AppChip(
      label: statut.label,
      icon: icon,
      foreground: foreground,
      background: background,
      borderColor: foreground.withValues(alpha: 0.2),
      compact: compact,
      semanticLabel: 'Statut du rapport : ${statut.label}',
    );
  }
}
