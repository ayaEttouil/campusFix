import 'package:material_ui/material_ui.dart';

import 'core/models/enums.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_avatar.dart';
import 'core/widgets/app_button.dart';
import 'core/widgets/app_card.dart';
import 'core/widgets/app_chip.dart';
import 'core/widgets/app_illustration.dart';
import 'core/widgets/app_list_section.dart';
import 'core/widgets/app_section_header.dart';
import 'core/widgets/app_skeleton.dart';
import 'core/widgets/app_states.dart';
import 'core/widgets/app_text_field.dart';
import 'core/widgets/priority_chip.dart';
import 'core/widgets/status_chip.dart';

void main() {
  runApp(const DesignPreviewApp());
}

class DesignPreviewApp extends StatelessWidget {
  const DesignPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusFix — Design system',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      scrollBehavior: const AppScrollBehavior(),
      home: const DesignPreviewPage(),
    );
  }
}

class DesignPreviewPage extends StatelessWidget {
  const DesignPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Design system')),
      body: ListView(
        padding: AppSpacing.page,
        children: [
          _CarteMarque(),
          const SizedBox(height: AppSpacing.sectionGap),
          const AppGroupLabel('COULEURS'),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: const [
              _PastilleCouleur('Bleu université', AppColors.primary),
              _PastilleCouleur('Bleu clair', AppColors.primarySoft),
              _PastilleCouleur('Doré', AppColors.accent),
              _PastilleCouleur('Fond', AppColors.background),
              _PastilleCouleur('Succès', AppColors.success),
              _PastilleCouleur('Alerte', AppColors.warning),
              _PastilleCouleur('Erreur', AppColors.danger),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          const AppGroupLabel('TYPOGRAPHIE'),
          Text('Titre d’écran', style: theme.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.sm),
          Text('Titre de section', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Texte courant : une demande de dépannage claire, suivie et traitée '
            'par le service technique du campus.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Métadonnée secondaire · 24 novembre 2026',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          const AppGroupLabel('BOUTONS'),
          AppButton(
            label: 'Signaler un problème',
            icon: Icons.add_rounded,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Suivre ma demande',
            variant: AppButtonVariant.secondary,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Chargement',
                  loading: true,
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  label: 'Déconnexion',
                  variant: AppButtonVariant.danger,
                  onPressed: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Action discrète',
            variant: AppButtonVariant.ghost,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          const AppGroupLabel('CHAMPS'),
          const AppTextField(
            label: 'Adresse e-mail',
            hint: 'prenom.nom@universite.ma',
            prefixIcon: Icons.mail_outline_rounded,
          ),
          const SizedBox(height: AppSpacing.lg),
          const AppTextField(
            label: 'Mot de passe',
            hint: 'Votre mot de passe',
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: true,
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          const AppGroupLabel('STATUTS ET PRIORITÉS'),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final statut in StatutTicket.values)
                StatusChip(statut: statut),
              for (final priorite in Priorite.values)
                PriorityChip(priorite: priorite),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          const AppGroupLabel('CARTE DE DEMANDE'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'CF-2026-0040',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    const StatusChip(statut: StatutTicket.enCours),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Projecteur sans son en amphithéâtre',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: const [
                    PriorityChip(priorite: Priorite.haute),
                    AppChip(label: 'Salle', icon: Icons.meeting_room_outlined),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    const AppAvatar(name: 'Sara Benali', radius: 15),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Agent Salle · 24/11/2026',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          const AppGroupLabel('LISTE GROUPÉE'),
          AppListSection(
            title: 'Compte',
            children: [
              AppListTile(
                leading: const AppIconBadge(icon: Icons.person_outline_rounded),
                title: 'Profil',
                subtitle: 'Étudiant CampusFix',
                onTap: () {},
              ),
              AppListTile(
                leading: const AppIconBadge(icon: Icons.school_outlined),
                title: 'Établissement',
                subtitle: 'Université Euromed de Fès',
                onTap: () {},
              ),
              AppListTile(
                leading: const AppIconBadge(
                  icon: Icons.logout_rounded,
                  background: AppColors.dangerSoft,
                  foreground: AppColors.danger,
                ),
                title: 'Déconnexion',
                destructive: true,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          const AppGroupLabel('ILLUSTRATIONS'),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              AppIllustration(
                type: AppIllustrationType.university,
                size: 92,
                semanticLabel: 'Université',
              ),
              AppIllustration(
                type: AppIllustrationType.empty,
                size: 92,
                semanticLabel: 'Aucune demande',
              ),
              AppIllustration(
                type: AppIllustrationType.error,
                size: 92,
                semanticLabel: 'Erreur',
              ),
              AppIllustration(
                type: AppIllustrationType.tools,
                size: 92,
                semanticLabel: 'Outils',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          const AppGroupLabel('ÉTAT VIDE'),
          SizedBox(
            height: 320,
            child: AppEmptyState(
              title: 'Aucune demande',
              message: 'Vos demandes de dépannage apparaîtront ici.',
              compact: true,
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          const AppGroupLabel('ÉTAT D’ERREUR'),
          SizedBox(
            height: 320,
            child: AppErrorState(
              message:
                  'Impossible de joindre le serveur. '
                  'Vérifiez votre connexion.',
              onRetry: _rien,
              compact: true,
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          const AppGroupLabel('CHARGEMENT (SQUELETTES)'),
          SizedBox(
            height: 300,
            child: AppListSkeleton(
              itemCount: 2,
              showSearch: false,
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          Center(
            child: Text(
              'Étape 1 · Design system CampusFix',
              style: theme.textTheme.labelSmall,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  static void _rien() {}
}

class _CarteMarque extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        children: [
          const AppIllustration(type: AppIllustrationType.university, size: 96),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('CampusFix', style: theme.textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Université Euromed de Fès',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Signalez un problème, suivez sa résolution.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PastilleCouleur extends StatelessWidget {
  const _PastilleCouleur(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 96,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: AppColors.border),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: theme.textTheme.labelSmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
