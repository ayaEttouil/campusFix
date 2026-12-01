import 'package:campusfix_mobile/core/models/enums.dart';
import 'package:campusfix_mobile/core/network/api_exception.dart';
import 'package:campusfix_mobile/features/auth/application/auth_providers.dart';
import 'package:campusfix_mobile/features/auth/data/utilisateur.dart';
import 'package:campusfix_mobile/features/tickets/application/tickets_mode.dart';
import 'package:campusfix_mobile/features/tickets/application/tickets_providers.dart';
import 'package:campusfix_mobile/features/tickets/data/page_tickets.dart';
import 'package:campusfix_mobile/features/tickets/data/ticket_resume.dart';
import 'package:campusfix_mobile/features/tickets/data/tickets_filtre.dart';
import 'package:campusfix_mobile/features/tickets/data/tickets_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTicketsRepository extends Mock implements TicketsRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const TicketsFiltre());
  });

  const utilisateur = Utilisateur(
    id: 3,
    nom: 'Agent Test',
    email: 'agent@campusfix.ma',
    role: Role.agent,
    actif: true,
  );

  late _MockTicketsRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = _MockTicketsRepository();
    container = ProviderContainer(
      overrides: [
        ticketsRepositoryProvider.overrideWithValue(repository),
        currentUserProvider.overrideWithValue(utilisateur),
      ],
    );
    addTearDown(container.dispose);
  });

  test('charge la première page', () async {
    when(
      () => repository.lister(
        page: 0,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).thenAnswer(
      (_) async => PageTickets(
        contenu: [_ticket(id: 1, createurId: 4)],
        page: 0,
        taille: 10,
        totalElements: 1,
        totalPages: 1,
        premiere: true,
        derniere: true,
      ),
    );

    await container
        .read(ticketsControllerProvider.notifier)
        .initialiser(mode: TicketsMode.toutes);

    final state = container.read(ticketsControllerProvider);
    expect(state.chargementInitial, isFalse);
    expect(state.tickets, hasLength(1));
    expect(state.tickets.first.id, 1);
    expect(state.dernierePage, isTrue);
  });

  test('charge la page suivante', () async {
    when(
      () => repository.lister(
        page: 0,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).thenAnswer(
      (_) async => PageTickets(
        contenu: [_ticket(id: 1, createurId: 4)],
        page: 0,
        taille: 10,
        totalElements: 2,
        totalPages: 2,
        premiere: true,
        derniere: false,
      ),
    );
    when(
      () => repository.lister(
        page: 1,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).thenAnswer(
      (_) async => PageTickets(
        contenu: [_ticket(id: 2, createurId: 4)],
        page: 1,
        taille: 10,
        totalElements: 2,
        totalPages: 2,
        premiere: false,
        derniere: true,
      ),
    );

    final controller = container.read(ticketsControllerProvider.notifier);
    await controller.initialiser(mode: TicketsMode.toutes);
    await controller.chargerPlus();

    final state = container.read(ticketsControllerProvider);
    expect(state.tickets, hasLength(2));
    expect(state.page, 1);
    expect(state.dernierePage, isTrue);
    verify(
      () => repository.lister(
        page: 1,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).called(1);
  });

  test('applique un filtre et recharge la liste', () async {
    const filtre = TicketsFiltre(statut: StatutTicket.enCours);
    when(
      () => repository.lister(
        page: 0,
        taille: 10,
        filtre: filtre,
      ),
    ).thenAnswer(
      (_) async => PageTickets(
        contenu: [_ticket(id: 1, createurId: 4, statut: 'EN_COURS')],
        page: 0,
        taille: 10,
        totalElements: 1,
        totalPages: 1,
        premiere: true,
        derniere: true,
      ),
    );

    final controller = container.read(ticketsControllerProvider.notifier);
    await controller.appliquerFiltres(filtre);

    final state = container.read(ticketsControllerProvider);
    expect(state.filtre, filtre);
    expect(state.tickets, hasLength(1));
    expect(state.tickets.first.statut, StatutTicket.enCours);
  });

  test('expose une erreur de chargement', () async {
    when(
      () => repository.lister(
        page: 0,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).thenThrow(
      const ApiException(message: 'Impossible de joindre le serveur.'),
    );

    await container
        .read(ticketsControllerProvider.notifier)
        .initialiser(mode: TicketsMode.toutes);

    final state = container.read(ticketsControllerProvider);
    expect(state.erreur, 'Impossible de joindre le serveur.');
    expect(state.tickets, isEmpty);
    expect(state.chargementInitial, isFalse);
  });

  test('filtre les demandes créées par un agent', () async {
    when(
      () => repository.lister(
        page: 0,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).thenAnswer(
      (_) async => PageTickets(
        contenu: [
          _ticket(id: 1, createurId: 3),
          _ticket(id: 2, createurId: 4, agentId: 3),
        ],
        page: 0,
        taille: 10,
        totalElements: 2,
        totalPages: 1,
        premiere: true,
        derniere: true,
      ),
    );

    await container
        .read(ticketsControllerProvider.notifier)
        .initialiser(mode: TicketsMode.mesDemandes);

    final state = container.read(ticketsControllerProvider);
    expect(state.tickets, hasLength(1));
    expect(state.tickets.first.id, 1);
  });

  test('filtre les demandes attribuées à un agent', () async {
    when(
      () => repository.lister(
        page: 0,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).thenAnswer(
      (_) async => PageTickets(
        contenu: [
          _ticket(id: 1, createurId: 3),
          _ticket(id: 2, createurId: 4, agentId: 3),
        ],
        page: 0,
        taille: 10,
        totalElements: 2,
        totalPages: 1,
        premiere: true,
        derniere: true,
      ),
    );

    await container
        .read(ticketsControllerProvider.notifier)
        .initialiser(mode: TicketsMode.attribuees);

    final state = container.read(ticketsControllerProvider);
    expect(state.tickets, hasLength(1));
    expect(state.tickets.first.id, 2);
  });

  test('poursuit la pagination quand la page filtrée est vide', () async {
    when(
      () => repository.lister(
        page: 0,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).thenAnswer(
      (_) async => PageTickets(
        contenu: [_ticket(id: 1, createurId: 4)],
        page: 0,
        taille: 10,
        totalElements: 2,
        totalPages: 2,
        premiere: true,
        derniere: false,
      ),
    );
    when(
      () => repository.lister(
        page: 1,
        taille: 10,
        filtre: const TicketsFiltre(),
      ),
    ).thenAnswer(
      (_) async => PageTickets(
        contenu: [_ticket(id: 2, createurId: 3)],
        page: 1,
        taille: 10,
        totalElements: 2,
        totalPages: 2,
        premiere: false,
        derniere: true,
      ),
    );

    await container
        .read(ticketsControllerProvider.notifier)
        .initialiser(mode: TicketsMode.mesDemandes);

    final state = container.read(ticketsControllerProvider);
    expect(state.tickets, hasLength(1));
    expect(state.tickets.first.id, 2);
    expect(state.page, 1);
    expect(state.dernierePage, isTrue);
  });
}

TicketResume _ticket({
  required int id,
  required int createurId,
  int? agentId,
  String statut = 'NOUVELLE',
}) {
  return TicketResume.fromJson(<String, dynamic>{
    'id': id,
    'reference': 'CF-2026-${id.toString().padLeft(4, '0')}',
    'titre': 'Ticket $id',
    'description': 'Description du ticket $id.',
    'dateCreation': '2026-11-23T00:40:09.3592',
    'priorite': 'MOYENNE',
    'statut': statut,
    'categorie': <String, dynamic>{'id': 1, 'nom': 'Réseau'},
    'createur': <String, dynamic>{
      'id': createurId,
      'nom': 'Créateur $createurId',
      'email': 'createur$createurId@campusfix.ma',
      'role': 'USER',
    },
    'agentAssigne': agentId == null
        ? null
        : <String, dynamic>{
            'id': agentId,
            'nom': 'Agent $agentId',
            'email': 'agent$agentId@campusfix.ma',
            'role': 'AGENT',
          },
    'anneeAcademique': <String, dynamic>{
      'id': 1,
      'libelle': '2026-2027',
    },
    'archive': false,
  });
}
