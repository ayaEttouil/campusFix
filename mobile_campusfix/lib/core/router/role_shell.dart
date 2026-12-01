import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/application/auth_providers.dart';
import '../models/enums.dart';

class RoleShell extends ConsumerWidget {
  const RoleShell({
    super.key,
    required this.location,
    required this.child,
  });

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
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        onDestinationSelected: (nouvelIndex) {
          final destination = destinations[nouvelIndex];
          if (destination.path != location) {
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
    );
  }

  int _indexSelectionne(
    List<_DestinationRole> destinations,
    String chemin,
  ) {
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
            icone: Icons.list_alt_outlined,
            iconeSelectionnee: Icons.list_alt_rounded,
          ),
          _DestinationRole(
            path: '/user/nouvelle',
            libelle: 'Nouvelle demande',
            icone: Icons.add_circle_outline_rounded,
            iconeSelectionnee: Icons.add_circle_rounded,
          ),
          _DestinationRole(
            path: '/user/profil',
            libelle: 'Profil',
            icone: Icons.person_outline_rounded,
            iconeSelectionnee: Icons.person_rounded,
          ),
        ],
      Role.agent => const [
          _DestinationRole(
            path: '/agent/demandes',
            libelle: 'Mes demandes',
            icone: Icons.list_alt_outlined,
            iconeSelectionnee: Icons.list_alt_rounded,
          ),
          _DestinationRole(
            path: '/agent/attribuees',
            libelle: 'Attribuées',
            icone: Icons.assignment_ind_outlined,
            iconeSelectionnee: Icons.assignment_ind_rounded,
          ),
          _DestinationRole(
            path: '/agent/tableau-de-bord',
            libelle: 'Tableau de bord',
            icone: Icons.insights_outlined,
            iconeSelectionnee: Icons.insights_rounded,
          ),
          _DestinationRole(
            path: '/agent/profil',
            libelle: 'Profil',
            icone: Icons.person_outline_rounded,
            iconeSelectionnee: Icons.person_rounded,
          ),
        ],
      Role.adjoint => const [
          _DestinationRole(
            path: '/adjoint/tableau-de-bord',
            libelle: 'Tableau de bord',
            icone: Icons.insights_outlined,
            iconeSelectionnee: Icons.insights_rounded,
          ),
          _DestinationRole(
            path: '/adjoint/rapports',
            libelle: 'Rapports',
            icone: Icons.description_outlined,
            iconeSelectionnee: Icons.description_rounded,
          ),
          _DestinationRole(
            path: '/adjoint/profil',
            libelle: 'Profil',
            icone: Icons.person_outline_rounded,
            iconeSelectionnee: Icons.person_rounded,
          ),
        ],
      Role.admin => const [
          _DestinationRole(
            path: '/admin/demandes',
            libelle: 'Demandes',
            icone: Icons.list_alt_outlined,
            iconeSelectionnee: Icons.list_alt_rounded,
          ),
          _DestinationRole(
            path: '/admin/tableau-de-bord',
            libelle: 'Tableau de bord',
            icone: Icons.insights_outlined,
            iconeSelectionnee: Icons.insights_rounded,
          ),
          _DestinationRole(
            path: '/admin/rapports',
            libelle: 'Rapports',
            icone: Icons.description_outlined,
            iconeSelectionnee: Icons.description_rounded,
          ),
          _DestinationRole(
            path: '/admin/administration',
            libelle: 'Administration',
            icone: Icons.admin_panel_settings_outlined,
            iconeSelectionnee: Icons.admin_panel_settings_rounded,
          ),
          _DestinationRole(
            path: '/admin/profil',
            libelle: 'Profil',
            icone: Icons.person_outline_rounded,
            iconeSelectionnee: Icons.person_rounded,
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
