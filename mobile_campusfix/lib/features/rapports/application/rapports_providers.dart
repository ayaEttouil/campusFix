import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../auth/application/auth_providers.dart';
import '../data/rapport.dart';
import '../data/rapports_repository.dart';

final rapportsRepositoryProvider = Provider<RapportsRepository>((ref) {
  return RapportsRepository(ref.watch(apiClientProvider));
});

final rapportsProvider = FutureProvider<List<Rapport>>((ref) {
  ref.watch(currentUserProvider);
  return ref.watch(rapportsRepositoryProvider).lister();
});

final rapportDetailProvider = FutureProvider.family<Rapport, int>(
  (ref, id) {
    ref.watch(currentUserProvider);
    return ref.watch(rapportsRepositoryProvider).detail(id);
  },
);
