import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/application/auth_providers.dart';
import '../application/dashboard_providers.dart';
import '../data/statistiques_globales.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final utilisateur = ref.watch(currentUserProvider);
    final statistiquesAsync = ref.watch(statistiquesDashboardProvider);
    final titre = utilisateur?.isAgent == true
        ? 'Mon tableau de bord'
        : 'Tableau de bord';

    return Scaffold(
      appBar: AppBar(title: Text(titre)),
      body: statistiquesAsync.when(
        loading: () => const LoadingView(
          message: 'Chargement des statistiques…',
        ),
        error: (erreur, stack) => ErrorView(
          message: erreur is ApiException
              ? erreur.message
              : 'Impossible de charger les statistiques.',
          onRetry: () => ref.invalidate(statistiquesDashboardProvider),
        ),
        data: (statistiques) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(statistiquesDashboardProvider);
          },
          child: _ContenuDashboard(
            statistiques: statistiques,
            estAgent: utilisateur?.isAgent ?? false,
          ),
        ),
      ),
    );
  }
}

class _ContenuDashboard extends StatelessWidget {
  const _ContenuDashboard({
    required this.statistiques,
    required this.estAgent,
  });

  final StatistiquesGlobales statistiques;
  final bool estAgent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        if (estAgent)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Indicateurs calculés à partir de vos demandes visibles.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.75,
          children: [
            _CarteMetrique(
              libelle: 'Total',
              valeur: statistiques.totalTickets.toString(),
              icone: Icons.confirmation_number_outlined,
              couleur: theme.colorScheme.primary,
            ),
            _CarteMetrique(
              libelle: 'Non clôturés',
              valeur: statistiques.ticketsNonClotures.toString(),
              icone: Icons.pending_actions_outlined,
              couleur: AppColors.statutEnCours,
            ),
            _CarteMetrique(
              libelle: 'Clôturés',
              valeur: statistiques.ticketsClotures.toString(),
              icone: Icons.task_alt_rounded,
              couleur: AppColors.statutCloturee,
            ),
            _CarteMetrique(
              libelle: 'Archivés',
              valeur: statistiques.ticketsArchives.toString(),
              icone: Icons.inventory_2_outlined,
              couleur: theme.colorScheme.outline,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.timer_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Délai moyen de résolution',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                Text(
                  '${statistiques.delaiMoyenResolutionHeures.toStringAsFixed(1)} h',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _CarteGraphique(
          titre: 'Demandes par statut',
          child: SizedBox(
            height: 230,
            child: _GraphiqueStatuts(statistiques: statistiques),
          ),
        ),
        const SizedBox(height: 16),
        _CarteGraphique(
          titre: 'Demandes par priorité',
          child: _GraphiquePriorites(statistiques: statistiques),
        ),
        const SizedBox(height: 16),
        _CarteGraphique(
          titre: 'Demandes par catégorie',
          child: _RepartitionCategories(statistiques: statistiques),
        ),
      ],
    );
  }
}

class _CarteMetrique extends StatelessWidget {
  const _CarteMetrique({
    required this.libelle,
    required this.valeur,
    required this.icone,
    required this.couleur,
  });

  final String libelle;
  final String valeur;
  final IconData icone;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icone, size: 20, color: couleur),
                const Spacer(),
                Text(
                  valeur,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: couleur,
                  ),
                ),
              ],
            ),
            Text(
              libelle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarteGraphique extends StatelessWidget {
  const _CarteGraphique({required this.titre, required this.child});

  final String titre;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titre,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _GraphiqueStatuts extends StatelessWidget {
  const _GraphiqueStatuts({required this.statistiques});

  final StatistiquesGlobales statistiques;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valeurs = statistiques.parStatut;
    final maxNombre = valeurs.fold<int>(
      0,
      (max, element) => element.nombre > max ? element.nombre : max,
    );
    final maxY = (maxNombre == 0 ? 4 : maxNombre * 1.25).toDouble();

    return BarChart(
      BarChartData(
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        barGroups: [
          for (var index = 0; index < valeurs.length; index++)
            BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: valeurs[index].nombre.toDouble(),
                  color: AppColors.statut(valeurs[index].statut),
                  width: 24,
                  borderRadius: BorderRadius.circular(5),
                ),
              ],
            ),
        ],
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                if (value != value.roundToDouble()) {
                  return const SizedBox.shrink();
                }
                return Text(
                  value.toInt().toString(),
                  style: theme.textTheme.bodySmall,
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= valeurs.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    valeurs[index].statut.label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _GraphiquePriorites extends StatelessWidget {
  const _GraphiquePriorites({required this.statistiques});

  final StatistiquesGlobales statistiques;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nonNulles = statistiques.parPriorite
        .where((element) => element.nombre > 0)
        .toList(growable: false);

    if (nonNulles.isEmpty) {
      return Text(
        'Aucune donnée de priorité.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Row(
      children: [
        SizedBox(
          width: 150,
          height: 150,
          child: PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 36,
              sections: [
                for (final element in nonNulles)
                  PieChartSectionData(
                    value: element.nombre.toDouble(),
                    color: AppColors.priorite(element.priorite),
                    radius: 46,
                    title: element.nombre.toString(),
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final element in statistiques.parPriorite)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.priorite(element.priorite),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          element.priorite.label,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      Text(
                        element.nombre.toString(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RepartitionCategories extends StatelessWidget {
  const _RepartitionCategories({required this.statistiques});

  final StatistiquesGlobales statistiques;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = statistiques.parCategorie.fold<int>(
      0,
      (somme, element) => somme + element.nombre,
    );

    if (statistiques.parCategorie.isEmpty) {
      return Text(
        'Aucune donnée de catégorie.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Column(
      children: [
        for (final element in statistiques.parCategorie)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        element.categorieNom,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      element.nombre.toString(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : element.nombre / total,
                    minHeight: 6,
                    backgroundColor:
                        theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
