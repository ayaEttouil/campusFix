import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_illustration.dart';
import '../../../core/widgets/app_states.dart';
import '../../auth/application/auth_providers.dart';
import '../application/dashboard_providers.dart';
import '../data/statistiques_globales.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final utilisateur = ref.watch(currentUserProvider);
    final statistiquesAsync = ref.watch(statistiquesDashboardProvider);
    final estAgent = utilisateur?.isAgent ?? false;
    final titre = estAgent ? 'Mon tableau de bord' : 'Tableau de bord';

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titre, style: Theme.of(context).textTheme.displaySmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    estAgent
                        ? 'Indicateurs calculés à partir de vos demandes visibles.'
                        : 'Vue d’ensemble du dépannage sur le campus.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: statistiquesAsync.when(
                loading: () => const AppLoadingState(
                  message: 'Chargement des statistiques…',
                  itemCount: 4,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppSpacing.xxl,
                  ),
                ),
                error: (erreur, stack) => AppErrorState(
                  message: erreur is ApiException
                      ? erreur.message
                      : 'Impossible de charger les statistiques.',
                  onRetry: () => ref.invalidate(statistiquesDashboardProvider),
                ),
                data: (statistiques) => RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    ref.invalidate(statistiquesDashboardProvider);
                  },
                  child: _ContenuDashboard(
                    statistiques: statistiques,
                    estAgent: estAgent,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContenuDashboard extends StatelessWidget {
  const _ContenuDashboard({required this.statistiques, required this.estAgent});

  final StatistiquesGlobales statistiques;
  final bool estAgent;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.65,
            children: [
              _CarteMetrique(
                libelle: 'Total',
                valeur: statistiques.totalTickets.toString(),
                icone: Icons.confirmation_number_outlined,
                couleur: AppColors.primary,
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
                icone: AppIcons.statutCloturee,
                couleur: AppColors.statutCloturee,
              ),
              _CarteMetrique(
                libelle: 'Archivés',
                valeur: statistiques.ticketsArchives.toString(),
                icone: Icons.inventory_2_outlined,
                couleur: AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Row(
              children: [
                const AppIconBadge(
                  icon: Icons.timer_outlined,
                  background: AppColors.primarySoft,
                  foreground: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Délai moyen de résolution',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Text(
                  '${statistiques.delaiMoyenResolutionHeures.toStringAsFixed(1)} h',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
          if (statistiques.totalTickets == 0) ...[
            const SizedBox(height: AppSpacing.xxl),
            const AppEmptyState(
              title: 'Aucune donnée',
              message: 'Les statistiques apparaîtront dès la première demande.',
              illustration: AppIllustrationType.empty,
              compact: true,
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.lg),
            _CarteGraphique(
              titre: 'Demandes par statut',
              sousTitre: 'Répartition actuelle des demandes.',
              child: SizedBox(
                height: 230,
                child: _GraphiqueStatuts(statistiques: statistiques),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _CarteGraphique(
              titre: 'Demandes par priorité',
              sousTitre: 'Niveau d’urgence des demandes.',
              child: _GraphiquePriorites(statistiques: statistiques),
            ),
            const SizedBox(height: AppSpacing.md),
            _CarteGraphique(
              titre: 'Demandes par catégorie',
              sousTitre: 'Répartition par type de dépannage.',
              child: _RepartitionCategories(statistiques: statistiques),
            ),
          ],
        ],
      ),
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

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              AppIconBadge(
                icon: icone,
                size: 30,
                iconSize: 16,
                background: couleur.withValues(alpha: 0.12),
                foreground: couleur,
              ),
              const Spacer(),
              Text(
                valeur,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: couleur,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Text(libelle, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _CarteGraphique extends StatelessWidget {
  const _CarteGraphique({
    required this.titre,
    required this.sousTitre,
    required this.child,
  });

  final String titre;
  final String sousTitre;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titre, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(sousTitre, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.lg),
          child,
        ],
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
                  width: 22,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            ),
        ],
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppColors.border,
            strokeWidth: 1,
            dashArray: const [4, 4],
          ),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.textPrimary,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final statut = valeurs[group.x].statut.label;
              return BarTooltipItem(
                '$statut\n${rod.toY.toInt()}',
                const TextStyle(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              );
            },
          ),
        ),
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
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                if (value != value.roundToDouble()) {
                  return const SizedBox.shrink();
                }
                return Text(
                  value.toInt().toString(),
                  style: theme.textTheme.labelSmall,
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= valeurs.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    valeurs[index].statut.label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
      ),
      duration: AppDurations.slow,
      curve: Curves.easeOutCubic,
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
        style: theme.textTheme.bodySmall,
      );
    }

    return Row(
      children: [
        SizedBox(
          width: 148,
          height: 148,
          child: PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 36,
              sections: [
                for (final element in nonNulles)
                  PieChartSectionData(
                    value: element.nombre.toDouble(),
                    color: AppColors.priorite(element.priorite),
                    radius: 44,
                    title: element.nombre.toString(),
                    titleStyle: const TextStyle(
                      color: AppColors.surface,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
            duration: AppDurations.slow,
            curve: Curves.easeOutCubic,
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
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
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: AppColors.priorite(element.priorite),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          element.priorite.label,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      Text(
                        element.nombre.toString(),
                        style: theme.textTheme.labelMedium,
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
        style: theme.textTheme.bodySmall,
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
                      style: theme.textTheme.labelMedium,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : element.nombre / total,
                    minHeight: 6,
                    backgroundColor: AppColors.surfaceMuted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
