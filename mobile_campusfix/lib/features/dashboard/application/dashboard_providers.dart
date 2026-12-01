import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/application/auth_providers.dart';
import '../../tickets/application/tickets_providers.dart';
import '../data/statistiques_globales.dart';
import '../data/statistiques_repository.dart';

final statistiquesRepositoryProvider = Provider<StatistiquesRepository>(
  (ref) => StatistiquesRepository(
    ref.watch(apiClientProvider),
    ref.watch(ticketsRepositoryProvider),
  ),
);

final statistiquesDashboardProvider =
    FutureProvider<StatistiquesGlobales>((ref) {
  final utilisateur = ref.watch(currentUserProvider);
  if (utilisateur == null) {
    throw const ApiException(message: 'Session expirée.');
  }

  final repository = ref.watch(statistiquesRepositoryProvider);

  if (utilisateur.isAgent) {
    return repository.pourAgentLocal();
  }
  if (utilisateur.isAdjoint || utilisateur.isAdmin) {
    return repository.globales();
  }

  throw const ApiException(
    message: 'Vous n’avez pas accès aux statistiques.',
  );
});

final statistiquesAgentsProvider =
    FutureProvider<List<StatistiquesAgent>>((ref) {
  return ref.watch(statistiquesRepositoryProvider).parAgent();
});
