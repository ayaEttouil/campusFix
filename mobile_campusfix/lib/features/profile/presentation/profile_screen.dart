import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/enums.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/application/auth_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _deconnexionEnCours = false;

  Future<void> _seDeconnecter() async {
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
        body: LoadingView(message: 'Chargement du profil…'),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                utilisateur.initiales,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            utilisateur.nom,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            utilisateur.email,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Chip(
              avatar: Icon(_iconePourRole(utilisateur.role), size: 18),
              label: Text(utilisateur.role.label),
              visualDensity: VisualDensity.compact,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Rôle'),
                  trailing: Text(utilisateur.role.label),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: const Text('Statut du compte'),
                  trailing: Text(utilisateur.actif ? 'Actif' : 'Désactivé'),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.lock_outline_rounded),
                  title: Text('Session'),
                  subtitle: Text('Jeton JWT conservé dans le stockage sécurisé'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            key: const Key('logout-button'),
            onPressed: _deconnexionEnCours ? null : _seDeconnecter,
            icon: _deconnexionEnCours
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : const Icon(Icons.logout_rounded),
            label: Text(
              _deconnexionEnCours ? 'Déconnexion…' : 'Se déconnecter',
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconePourRole(Role role) {
    if (role.isAdmin) {
      return Icons.admin_panel_settings_outlined;
    }
    if (role.isAdjoint) {
      return Icons.insights_rounded;
    }
    if (role.isAgent) {
      return Icons.handyman_outlined;
    }
    return Icons.person_outline_rounded;
  }
}
