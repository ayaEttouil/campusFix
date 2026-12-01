import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/enums.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/application/auth_providers.dart';
import '../data/ticket_resume.dart';
import '../data/tickets_filtre.dart';
import 'tickets_mode.dart';
import 'tickets_providers.dart';
import 'tickets_state.dart';

class TicketsController extends Notifier<TicketsState> {
  static const int _taillePage = 10;
  static const int _maxPagesSupplementaires = 6;

  TicketsMode? _mode;
  bool _charge = false;
  bool _actif = true;
  int _generation = 0;

  @override
  TicketsState build() {
    // Reconstruit le contrôleur si l'utilisateur connecté change.
    ref.watch(currentUserProvider);

    _actif = true;
    _charge = false;
    _mode = null;
    _generation++;
    ref.onDispose(() => _actif = false);

    return const TicketsState();
  }

  Future<void> initialiser({
    required TicketsMode mode,
    bool force = false,
  }) async {
    if (!force && _mode == mode && _charge) {
      return;
    }

    _mode = mode;
    _charge = true;
    state = const TicketsState();
    await _charger(remplacer: true, afficherChargementInitial: true);
  }

  Future<void> appliquerFiltres(TicketsFiltre filtre) async {
    if (state.filtre == filtre && _charge) {
      return;
    }

    state = TicketsState(filtre: filtre);
    await _charger(remplacer: true, afficherChargementInitial: true);
  }

  Future<void> rafraichir() async {
    if (state.chargementInitial || state.chargementPlus) {
      return;
    }
    await _charger(remplacer: true);
  }

  Future<void> reessayer() async {
    _charge = true;
    await _charger(remplacer: true, afficherChargementInitial: true);
  }

  Future<void> chargerPlus() async {
    if (!_charge ||
        state.chargementInitial ||
        state.chargementPlus ||
        state.dernierePage ||
        state.erreur != null) {
      return;
    }
    await _charger(remplacer: false);
  }

  Future<void> _charger({
    required bool remplacer,
    bool afficherChargementInitial = false,
  }) async {
    final generation = ++_generation;

    if (remplacer) {
      state = state.copyWith(
        tickets: afficherChargementInitial
            ? const <TicketResume>[]
            : state.tickets,
        page: 0,
        dernierePage: false,
        chargementInitial: afficherChargementInitial,
        chargementPlus: false,
        totalElements: afficherChargementInitial ? 0 : state.totalElements,
        effacerErreur: true,
      );
    } else {
      state = state.copyWith(
        chargementPlus: true,
        effacerErreur: true,
      );
    }

    final repository = ref.read(ticketsRepositoryProvider);
    final role = ref.read(currentUserProvider)?.role;
    final utilisateur = ref.read(currentUserProvider);

    var page = remplacer ? 0 : state.page + 1;
    var derniere = false;
    var totalBackend = remplacer ? 0 : state.totalElements;
    var tentatives = 0;
    final accumules = remplacer
        ? <TicketResume>[]
        : <TicketResume>[...state.tickets];

    try {
      while (tentatives <= _maxPagesSupplementaires) {
        final resultat = await repository.lister(
          page: page,
          taille: _taillePage,
          filtre: state.filtre,
        );

        if (!_actif || generation != _generation) {
          return;
        }

        final filtres = _filtrerSelonMode(
          resultat.contenu,
          role,
          utilisateur?.id,
        );
        accumules.addAll(filtres);
        derniere = resultat.derniere;
        totalBackend = resultat.totalElements;

        if (filtres.isNotEmpty ||
            derniere ||
            resultat.contenu.isEmpty) {
          break;
        }

        if (resultat.totalPages > 0 &&
            page + 1 >= resultat.totalPages) {
          derniere = true;
          break;
        }

        page++;
        tentatives++;
      }

      if (!_actif || generation != _generation) {
        return;
      }

      final totalAffiche =
          _mode == TicketsMode.toutes || role == Role.user
              ? totalBackend
              : accumules.length;

      state = state.copyWith(
        tickets: accumules,
        page: page,
        dernierePage: derniere,
        chargementInitial: false,
        chargementPlus: false,
        totalElements: totalAffiche,
        effacerErreur: true,
      );
    } on ApiException catch (erreur) {
      _enregistrerErreur(erreur.message, generation);
    } on Object {
      _enregistrerErreur(
        'Impossible de charger les demandes. Vérifiez votre connexion.',
        generation,
      );
    }
  }

  void _enregistrerErreur(String message, int generation) {
    if (!_actif || generation != _generation) {
      return;
    }
    state = state.copyWith(
      chargementInitial: false,
      chargementPlus: false,
      erreur: message,
    );
  }

  List<TicketResume> _filtrerSelonMode(
    List<TicketResume> tickets,
    Role? role,
    int? utilisateurId,
  ) {
    if (role == null || utilisateurId == null) {
      return tickets;
    }

    return switch (_mode) {
      TicketsMode.attribuees => tickets
          .where((ticket) => ticket.agentAssigne?.id == utilisateurId)
          .toList(growable: false),
      TicketsMode.mesDemandes when role == Role.agent => tickets
          .where((ticket) => ticket.createur.id == utilisateurId)
          .toList(growable: false),
      _ => tickets,
    };
  }
}
