import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/enums.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/strings.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_list_section.dart';
import '../../../core/widgets/app_section_header.dart';
import '../../../core/widgets/app_states.dart';
import '../../auth/application/auth_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _deconnexionEnCours = false;

  Future<void> _seDeconnecter() async {
    final confirme = await AppDialog.confirmer(
      context,
      titre: 'Se déconnecter ?',
      message:
          'Vous devrez saisir vos identifiants pour revenir sur CampusFix.',
      confirmerLabel: AppStrings.deconnexion,
      destructif: true,
    );

    if (!confirme || !mounted) {
      return;
    }

    setState(() => _deconnexionEnCours = true);

    try {
      await ref.read(authControllerProvider.notifier).deconnecter();
    } finally {
      if (mounted) {
        setState(() => _deconnexionEnCours = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final utilisateur = ref.watch(currentUserProvider);

    if (utilisateur == null) {
      return const Scaffold(
        body: AppLoadingState(message: 'Chargement du profil…', itemCount: 2),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.page,
          children: [
            Text('Profil', style: theme.textTheme.displaySmall),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  AppAvatar(
                    name: utilisateur.nom,
                    radius: 38,
                    semanticLabel: 'Avatar de ${utilisateur.nom}',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    utilisateur.nom,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    utilisateur.email,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      AppChip(
                        label: utilisateur.role.label,
                        icon: _iconePourRole(utilisateur.role),
                        foreground: AppColors.primary,
                        background: AppColors.primarySoft,
                        semanticLabel: 'Rôle : ${utilisateur.role.label}',
                      ),
                      AppChip(
                        label: utilisateur.actif
                            ? 'Compte actif'
                            : 'Compte désactivé',
                        icon: utilisateur.actif
                            ? AppIcons.statutCloturee
                            : AppIcons.erreur,
                        foreground: utilisateur.actif
                            ? AppColors.success
                            : AppColors.danger,
                        background: utilisateur.actif
                            ? AppColors.successSoft
                            : AppColors.dangerSoft,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const AppGroupLabel('Compte'),
            AppListSection(
              children: [
                AppListTile(
                  leading: AppIconBadge(icon: _iconePourRole(utilisateur.role)),
                  title: 'Rôle',
                  subtitle: utilisateur.role.label,
                  showChevron: false,
                ),
                AppListTile(
                  leading: AppIconBadge(
                    icon: Icons.verified_user_outlined,
                    background: utilisateur.actif
                        ? AppColors.successSoft
                        : AppColors.dangerSoft,
                    foreground: utilisateur.actif
                        ? AppColors.success
                        : AppColors.danger,
                  ),
                  title: 'Statut du compte',
                  subtitle: utilisateur.actif ? 'Actif' : 'Désactivé',
                  showChevron: false,
                ),
                const AppListTile(
                  leading: AppIconBadge(icon: Icons.lock_outline_rounded),
                  title: 'Session sécurisée',
                  subtitle: 'Jeton JWT conservé dans le stockage sécurisé',
                  showChevron: false,
                ),
              ],
            ),
            const AppGroupLabel('Application'),
            AppListSection(
              children: [
                AppListTile(
                  leading: const AppIconBadge(
                    icon: AppIcons.universite,
                    background: AppColors.accentSoft,
                    foreground: AppColors.accentForeground,
                  ),
                  title: AppStrings.etablissement,
                  subtitle: 'Établissement',
                  showChevron: false,
                ),
                AppListTile(
                  leading: const AppIconBadge(icon: Icons.info_outline_rounded),
                  title: 'Version de CampusFix',
                  subtitle: AppStrings.appVersion,
                  showChevron: false,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              key: const Key('logout-button'),
              label: 'Se déconnecter',
              icon: AppIcons.deconnexion,
              variant: AppButtonVariant.danger,
              loading: _deconnexionEnCours,
              onPressed: _deconnexionEnCours ? null : _seDeconnecter,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'CampusFix · ${AppStrings.etablissement}',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  static IconData _iconePourRole(Role role) {
    if (role.isAdmin) {
      return AppIcons.administration;
    }
    if (role.isAdjoint) {
      return AppIcons.tableauDeBord;
    }
    if (role.isAgent) {
      return AppIcons.outils;
    }
    return AppIcons.etudes;
  }
}
