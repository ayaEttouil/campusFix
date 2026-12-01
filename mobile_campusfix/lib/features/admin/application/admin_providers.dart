import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../tickets/data/utilisateur_resume.dart';
import '../data/admin_repository.dart';
import '../data/annee_academique.dart';
import '../data/agents_repository.dart';
import '../data/previsualisation_archivage.dart';
import '../data/utilisateur_gestion.dart';

final agentsRepositoryProvider = Provider<AgentsRepository>((ref) {
  return AgentsRepository(ref.watch(apiClientProvider));
});

final agentsProvider = FutureProvider<List<UtilisateurResume>>((ref) {
  return ref.watch(agentsRepositoryProvider).lister();
});

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(ref.watch(apiClientProvider));
});

final utilisateursAdminProvider =
    FutureProvider<List<UtilisateurGestion>>((ref) {
  return ref.watch(adminRepositoryProvider).listerUtilisateurs();
});

final anneesProvider = FutureProvider<List<AnneeAcademique>>((ref) {
  return ref.watch(adminRepositoryProvider).listerAnnees();
});

final previsualisationArchivageProvider =
    FutureProvider<PrevisualisationArchivage>((ref) {
  return ref.watch(adminRepositoryProvider).previsualiserArchivage();
});
