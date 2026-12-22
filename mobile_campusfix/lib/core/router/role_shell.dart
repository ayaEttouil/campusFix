import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/application/auth_providers.dart';
import '../models/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';

class RoleShell extends ConsumerWidget {
  const RoleShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);

    if (role == null) {
      return child;
    }

    final destinations = _destinationsPourRole(role);
    final index = _indexSelectionne(destinations, location);

    return Scaffold(
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (nouvelIndex) {
            final destination = destinations[nouvelIndex];
            if (destination.path != location) {
              HapticFeedback.selectionClick();
              context.go(destination.path);
            }
          },
          destinations: [
            for (final destination in destinations)
              NavigationDestination(
                icon: Icon(destination.icone),
                selectedIcon: Icon(destination.iconeSelectionnee),
                label: destination.libelle,
              ),
          ],
        ),
      ),
    );
  }

  int _indexSelectionne(List<_DestinationRole> destinations, String chemin) {
    final index = destinations.indexWhere(
      (destination) =>
          chemin == destination.path ||
          chemin.startsWith('${destination.path}/'),
    );
    return index < 0 ? 0 : index;
  }

  List<_DestinationRole> _destinationsPourRole(Role role) {
    return switch (role) {
      Role.user => const [
        _DestinationRole(
          path: '/user/demandes',
          libelle: 'Mes demandes',
          icone: AppIcons.demandes,
          iconeSelectionnee: AppIcons.demandesActif,
        ),
        _DestinationRole(
          path: '/user/nouvelle',
          libelle: 'Nouvelle demande',
          icone: AppIcons.nouvelleDemande,
          iconeSelectionnee: AppIcons.nouvelleDemandeActive,
        ),
        _DestinationRole(
          path: '/user/profil',
          libelle: 'Profil',
          icone: AppIcons.profil,
          iconeSelectionnee: AppIcons.profilActif,
        ),
      ],
      Role.agent => const [
        _DestinationRole(
          path: '/agent/demandes',
          libelle: 'Mes demandes',
          icone: AppIcons.demandes,
          iconeSelectionnee: AppIcons.demandesActif,
        ),
        _DestinationRole(
          path: '/agent/attribuees',
          libelle: 'Attribuées',
          icone: AppIcons.attribuees,
          iconeSelectionnee: AppIcons.attribueesActif,
        ),
        _DestinationRole(
          path: '/agent/tableau-de-bord',
          libelle: 'Tableau',
          icone: AppIcons.tableauDeBord,
          iconeSelectionnee: AppIcons.tableauDeBordActif,
        ),
        _DestinationRole(
          path: '/agent/profil',
          libelle: 'Profil',
          icone: AppIcons.profil,
          iconeSelectionnee: AppIcons.profilActif,
        ),
      ],
      Role.adjoint => const [
        _DestinationRole(
          path: '/adjoint/tableau-de-bord',
          libelle: 'Tableau',
          icone: AppIcons.tableauDeBord,
          iconeSelectionnee: AppIcons.tableauDeBordActif,
        ),
        _DestinationRole(
          path: '/adjoint/rapports',
          libelle: 'Rapports',
          icone: AppIcons.rapports,
          iconeSelectionnee: AppIcons.rapportsActifs,
        ),
        _DestinationRole(
          path: '/adjoint/profil',
          libelle: 'Profil',
          icone: AppIcons.profil,
          iconeSelectionnee: AppIcons.profilActif,
        ),
      ],
      Role.admin => const [
        _DestinationRole(
          path: '/admin/demandes',
          libelle: 'Demandes',
          icone: AppIcons.demandes,
          iconeSelectionnee: AppIcons.demandesActif,
        ),
        _DestinationRole(
          path: '/admin/tableau-de-bord',
          libelle: 'Tableau',
          icone: AppIcons.tableauDeBord,
          iconeSelectionnee: AppIcons.tableauDeBordActif,
        ),
        _DestinationRole(
          path: '/admin/rapports',
          libelle: 'Rapports',
          icone: AppIcons.rapports,
          iconeSelectionnee: AppIcons.rapportsActifs,
        ),
        _DestinationRole(
          path: '/admin/administration',
          libelle: 'Administration',
          icone: AppIcons.administration,
          iconeSelectionnee: AppIcons.administrationActive,
        ),
        _DestinationRole(
          path: '/admin/profil',
          libelle: 'Profil',
          icone: AppIcons.profil,
          iconeSelectionnee: AppIcons.profilActif,
        ),
      ],
    };
  }
}

class _DestinationRole {
  const _DestinationRole({
    required this.path,
    required this.libelle,
    required this.icone,
    required this.iconeSelectionnee,
  });

  final String path;
  final String libelle;
  final IconData icone;
  final IconData iconeSelectionnee;
}
