import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../auth/application/auth_providers.dart';
import '../data/categories_repository.dart';
import '../data/categorie.dart';
import '../data/ticket_detail.dart';
import '../data/tickets_repository.dart';
import 'tickets_controller.dart';
import 'tickets_state.dart';

final ticketsRepositoryProvider = Provider<TicketsRepository>((ref) {
  return TicketsRepository(ref.watch(apiClientProvider));
});

final categoriesRepositoryProvider = Provider<CategoriesRepository>((ref) {
  return CategoriesRepository(ref.watch(apiClientProvider));
});

final ticketsControllerProvider =
    NotifierProvider<TicketsController, TicketsState>(
  TicketsController.new,
);

final categoriesProvider = FutureProvider<List<Categorie>>((ref) {
  return ref.watch(categoriesRepositoryProvider).lister();
});

final ticketDetailProvider = FutureProvider.family<TicketDetail, int>(
  (ref, ticketId) {
    ref.watch(currentUserProvider);
    return ref.watch(ticketsRepositoryProvider).detail(ticketId);
  },
);
