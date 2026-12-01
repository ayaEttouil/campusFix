import 'package:material_ui/material_ui.dart';

import '../../data/statut_rapport.dart';

class RapportStatusChip extends StatelessWidget {
  const RapportStatusChip({super.key, required this.statut});

  final StatutRapport statut;

  @override
  Widget build(BuildContext context) {
    final couleur = switch (statut) {
      StatutRapport.brouillon => const Color(0xFF2563EB),
      StatutRapport.envoye => const Color(0xFFD97706),
      StatutRapport.lu => const Color(0xFF15803D),
    };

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
