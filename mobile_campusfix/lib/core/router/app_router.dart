import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/admin/presentation/admin_screen.dart';
import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/application/auth_state.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/rapports/data/rapport.dart';
import '../../features/rapports/presentation/rapport_form_screen.dart';
import '../../features/rapports/presentation/rapports_screen.dart';
import '../../features/tickets/application/tickets_mode.dart';
import '../../features/tickets/data/ticket_resume.dart';
import '../../features/tickets/presentation/ticket_detail_screen.dart';
import '../../features/tickets/presentation/ticket_form_screen.dart';
import '../../features/tickets/presentation/tickets_list_screen.dart';
import '../models/enums.dart';
import '../widgets/section_placeholder_screen.dart';
import 'role_shell.dart';

final routerRefreshProvider = Provider<Listenable>((ref) {
  final notifier = _AuthRefreshNotifier();
  ref.listen(authControllerProvider, (_, _) => notifier.rafraichir());
  ref.onDispose(notifier.dispose);
  return notifier;
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final rafraichissement = ref.watch(routerRefreshProvider);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: rafraichissement,
    redirect: (context, state) => _rediriger(ref, state),
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => RoleShell(
          location: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/user/demandes',
            builder: (context, state) => const TicketsListScreen(
              mode: TicketsMode.mesDemandes,
              titre: 'Mes demandes',
            ),
          ),
          GoRoute(
            path: '/user/nouvelle',
            builder: (context, state) => const TicketFormScreen(),
          ),
          GoRoute(
            path: '/user/profil',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/agent/demandes',
            builder: (context, state) => const TicketsListScreen(
              mode: TicketsMode.mesDemandes,
              titre: 'Mes demandes',
            ),
          ),
          GoRoute(
            path: '/agent/attribuees',
            builder: (context, state) => const TicketsListScreen(
              mode: TicketsMode.attribuees,
              titre: 'Demandes attribuées',
            ),
          ),
          GoRoute(
            path: '/agent/tableau-de-bord',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/agent/profil',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/adjoint/tableau-de-bord',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/adjoint/rapports',
            builder: (context, state) => const RapportsScreen(),
          ),
          GoRoute(
            path: '/adjoint/profil',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/admin/demandes',
            builder: (context, state) => const TicketsListScreen(
              mode: TicketsMode.toutes,
              titre: 'Toutes les demandes',
            ),
          ),
          GoRoute(
            path: '/admin/tableau-de-bord',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/admin/rapports',
            builder: (context, state) => const RapportsScreen(),
          ),
          GoRoute(
            path: '/admin/administration',
            builder: (context, state) => const AdminScreen(),
          ),
          GoRoute(
            path: '/admin/profil',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/rapports/nouveau',
        builder: (context, state) => const RapportFormScreen(),
      ),
      GoRoute(
        path: '/rapports/:id/modifier',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) {
            return const SectionPlaceholderScreen(
              titre: 'Rapport introuvable',
              message: 'L’identifiant du rapport est invalide.',
              icone: Icons.error_outline_rounded,
            );
          }
          final initial = state.extra;
          return RapportFormScreen(
            rapportId: id,
            rapportInitial: initial is Rapport ? initial : null,
          );
        },
      ),
      GoRoute(
        path: '/tickets/nouveau',
        builder: (context, state) => const TicketFormScreen(),
      ),
      GoRoute(
        path: '/tickets/:id/modifier',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) {
            return const SectionPlaceholderScreen(
              titre: 'Demande introuvable',
              message: 'L’identifiant de la demande est invalide.',
              icone: Icons.error_outline_rounded,
            );
          }
          final initial = state.extra;
          return TicketFormScreen(
            ticketId: id,
            ticketInitial: initial is TicketResume ? initial : null,
          );
        },
      ),
      GoRoute(
        path: '/tickets/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) {
            return const SectionPlaceholderScreen(
              titre: 'Demande introuvable',
              message: 'L’identifiant de la demande est invalide.',
              icone: Icons.error_outline_rounded,
            );
          }
          return TicketDetailScreen(ticketId: id);
        },
      ),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});

String? _rediriger(Ref ref, GoRouterState state) {
  final auth = ref.read(authControllerProvider);
  final chemin = state.matchedLocation;
  final surSplash = chemin == '/splash';
  final surLogin = chemin == '/login';

  if (auth.status == AuthStatus.initializing) {
    return surSplash ? null : '/splash';
  }

  if (auth.status == AuthStatus.unauthenticated || auth.utilisateur == null) {
    return surLogin ? null : '/login';
  }

  final utilisateur = auth.utilisateur!;
  final accueil = _accueilPourRole(utilisateur.role);

  if (surSplash || surLogin) {
    return accueil;
  }

  if (!_cheminAutorise(utilisateur.role, chemin)) {
    return accueil;
  }

  return null;
}

String _accueilPourRole(Role role) {
  return switch (role) {
    Role.user => '/user/demandes',
    Role.agent => '/agent/demandes',
    Role.adjoint => '/adjoint/tableau-de-bord',
    Role.admin => '/admin/demandes',
  };
}

bool _cheminAutorise(Role role, String chemin) {
  final estCheminTicket =
      chemin == '/tickets/nouveau' || chemin.startsWith('/tickets/');

  if (estCheminTicket) {
    return role.isUser || role.isAgent || role.isAdmin;
  }

  if (chemin.startsWith('/rapports/')) {
    return role.isAdjoint;
  }

  return switch (role) {
    Role.user => chemin.startsWith('/user/'),
    Role.agent => chemin.startsWith('/agent/'),
    Role.adjoint => chemin.startsWith('/adjoint/'),
    Role.admin => chemin.startsWith('/admin/'),
  };
}

class _AuthRefreshNotifier extends ChangeNotifier {
  void rafraichir() => notifyListeners();
}
