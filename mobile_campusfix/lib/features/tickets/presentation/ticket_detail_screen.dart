import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/enums.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/priority_chip.dart';
import '../../../core/widgets/status_chip.dart';
import '../../admin/application/admin_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/utilisateur.dart';
import '../../comments/application/comments_providers.dart';
import '../../comments/presentation/widgets/commentaire_tile.dart';
import '../application/tickets_providers.dart';
import '../data/historique_statut.dart';
import '../data/ticket_detail.dart';
import '../data/ticket_resume.dart';
import '../data/transitions_ticket.dart';
import '../data/utilisateur_resume.dart';

class TicketDetailScreen extends ConsumerStatefulWidget {
  const TicketDetailScreen({super.key, required this.ticketId});

  final int ticketId;

  @override
  ConsumerState<TicketDetailScreen> createState() =>
      _TicketDetailScreenState();
}

class _TicketDetailScreenState extends ConsumerState<TicketDetailScreen> {
  final TextEditingController _commentaireController = TextEditingController();

  bool _envoiEnCours = false;
  String? _erreurCommentaire;
  bool _actionEnCours = false;

  @override
  void dispose() {
    _commentaireController.dispose();
    super.dispose();
  }

  Future<void> _rafraichir() async {
    ref.invalidate(ticketDetailProvider(widget.ticketId));
    try {
      await ref.read(ticketDetailProvider(widget.ticketId).future);
    } on Object {
      // L'erreur est rendue par le provider.
    }
  }

  Future<void> _envoyerCommentaire() async {
    final erreur = Validators.commentaire(_commentaireController.text);
    if (erreur != null) {
      setState(() => _erreurCommentaire = erreur);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _envoiEnCours = true;
      _erreurCommentaire = null;
    });

    try {
      await ref.read(commentsRepositoryProvider).ajouterCommentaire(
            widget.ticketId,
            _commentaireController.text,
          );

      if (!mounted) {
        return;
      }

      _commentaireController.clear();
      ref.invalidate(ticketDetailProvider(widget.ticketId));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Commentaire ajouté.')),
      );
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _erreurCommentaire = exception.message);
      }
    } on Object {
      if (mounted) {
        setState(
          () => _erreurCommentaire = 'Impossible d’ajouter le commentaire.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _envoiEnCours = false);
      }
    }
  }

  Future<void> _executerAction(Future<void> Function() action) async {
    if (_actionEnCours) {
      return;
    }

    setState(() => _actionEnCours = true);
    try {
      await action();
    } on ApiException catch (erreur) {
      if (mounted) {
        _afficherMessage(erreur.message);
      }
    } on Object {
      if (mounted) {
        _afficherMessage('Une erreur est survenue. Réessayez.');
      }
    } finally {
      if (mounted) {
        setState(() => _actionEnCours = false);
      }
    }
  }

  void _afficherMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool _peutModifier(TicketResume ticket, Utilisateur utilisateur) {
    if (ticket.archive || ticket.statut.estCloture) {
      return false;
    }
    if (utilisateur.isAdmin) {
      return true;
    }
    return ticket.createur.id == utilisateur.id &&
        ticket.statut == StatutTicket.nouvelle;
  }

  bool _peutChangerStatut(TicketResume ticket, Utilisateur utilisateur) {
    if (ticket.estLectureSeule) {
      return false;
    }
    if (utilisateur.isAdmin) {
      return true;
    }
    return utilisateur.isAgent &&
        ticket.agentAssigne?.id == utilisateur.id;
  }

  bool _peutAssigner(TicketResume ticket, Utilisateur utilisateur) {
    return utilisateur.isAdmin && !ticket.estLectureSeule;
  }

  Future<void> _ouvrirChangementStatut(TicketResume ticket) async {
    final suivants = TransitionsTicket.statutsSuivants(ticket.statut);
    if (suivants.isEmpty) {
      _afficherMessage('Aucune transition de statut n’est disponible.');
      return;
    }

    final choix = await showModalBottomSheet<StatutTicket>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Changer le statut',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text('Statut actuel : ${ticket.statut.label}'),
                  ],
                ),
              ),
              for (final statut in suivants)
                ListTile(
                  leading: const Icon(Icons.arrow_forward_rounded),
                  title: Text(statut.label),
                  subtitle: Text(_descriptionTransition(statut)),
                  onTap: () => Navigator.of(context).pop(statut),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (choix == null || !mounted) {
      return;
    }

    if (choix == StatutTicket.cloturee) {
      final confirme = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Clôturer la demande ?'),
          content: const Text(
            'Cette action est définitive. Le ticket ne pourra plus être '
            'modifié ni recevoir de commentaires.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Clôturer'),
            ),
          ],
        ),
      );

      if (confirme != true || !mounted) {
        return;
      }
    }

    await _executerAction(() async {
      await ref
          .read(ticketsRepositoryProvider)
          .changerStatut(ticket.id, choix);
      ref.invalidate(ticketDetailProvider(ticket.id));
      ref.read(ticketsControllerProvider.notifier).rafraichir();
      if (mounted) {
        _afficherMessage('Statut mis à jour : ${choix.label}.');
      }
    });
  }

  String _descriptionTransition(StatutTicket statut) {
    return switch (statut) {
      StatutTicket.enCours => 'Le traitement de la demande commence.',
      StatutTicket.enAttente => 'Une information ou une pièce est attendue.',
      StatutTicket.cloturee => 'La demande est terminée.',
      StatutTicket.nouvelle => 'Remettre la demande en attente de traitement.',
    };
  }

  Future<void> _ouvrirAssignation(TicketResume ticket) async {
    final agent = await showModalBottomSheet<UtilisateurResume>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final agentsAsync = ref.watch(agentsProvider);

            return SafeArea(
              child: agentsAsync.when(
                loading: () => const SizedBox(
                  height: 260,
                  child: LoadingView(
                    message: 'Chargement des agents…',
                  ),
                ),
                error: (erreur, stack) => SizedBox(
                  height: 260,
                  child: ErrorView(
                    message: _messageErreur(erreur),
                    onRetry: () => ref.invalidate(agentsProvider),
                  ),
                ),
                data: (agents) {
                  if (agents.isEmpty) {
                    return const SizedBox(
                      height: 220,
                      child: Center(
                        child: Text('Aucun agent actif disponible.'),
                      ),
                    );
                  }

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                        child: Text(
                          ticket.agentAssigne == null
                              ? 'Assigner un agent'
                              : 'Réassigner la demande',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Flexible(
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            for (final agent in agents)
                              ListTile(
                                leading: CircleAvatar(
                                  child: Text(agent.initiales),
                                ),
                                title: Text(agent.nom),
                                subtitle: Text(agent.email),
                                trailing: ticket.agentAssigne?.id == agent.id
                                    ? const Icon(Icons.check_circle_rounded)
                                    : null,
                                onTap: () =>
                                    Navigator.of(context).pop(agent),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );

    if (agent == null || !mounted) {
      return;
    }

    if (ticket.agentAssigne?.id == agent.id) {
      _afficherMessage('Cette demande est déjà assignée à cet agent.');
      return;
    }

    await _executerAction(() async {
      await ref
          .read(ticketsRepositoryProvider)
          .assigner(ticket.id, agent.id);
      ref.invalidate(ticketDetailProvider(ticket.id));
      ref.read(ticketsControllerProvider.notifier).rafraichir();
      if (mounted) {
        _afficherMessage('Demande assignée à ${agent.nom}.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(ticketDetailProvider(widget.ticketId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de la demande'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _rafraichir,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: detailAsync.when(
        loading: () => const LoadingView(
          message: 'Chargement de la demande…',
        ),
        error: (erreur, stack) => ErrorView(
          message: _messageErreur(erreur),
          onRetry: _rafraichir,
        ),
        data: (detail) => _construireDetail(detail),
      ),
    );
  }

  Widget _construireDetail(TicketDetail detail) {
    final ticket = detail.ticket;
    final utilisateur = ref.watch(currentUserProvider);
    final peutModifier =
        utilisateur != null && _peutModifier(ticket, utilisateur);
    final peutChangerStatut =
        utilisateur != null && _peutChangerStatut(ticket, utilisateur);
    final peutAssigner =
        utilisateur != null && _peutAssigner(ticket, utilisateur);

    return RefreshIndicator(
      onRefresh: _rafraichir,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _EnteteTicket(ticket: ticket),
          if (ticket.estLectureSeule) ...[
            const SizedBox(height: 12),
            _BandeauLectureSeule(ticket: ticket),
          ],
          if (peutModifier || peutChangerStatut || peutAssigner) ...[
            const SizedBox(height: 16),
            _SectionCarte(
              titre: 'Actions',
              icone: Icons.play_circle_outline_rounded,
              child: _ActionsTicket(
                peutModifier: peutModifier,
                peutChangerStatut: peutChangerStatut,
                peutAssigner: peutAssigner,
                enCours: _actionEnCours,
                onModifier: () => context.push(
                  '/tickets/${ticket.id}/modifier',
                  extra: ticket,
                ),
                onStatut: () => _ouvrirChangementStatut(ticket),
                onAssigner: () => _ouvrirAssignation(ticket),
              ),
            ),
          ],
          const SizedBox(height: 16),
          _SectionCarte(
            titre: 'Description',
            icone: Icons.notes_rounded,
            child: Text(
              ticket.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 16),
          _SectionPersonnes(ticket: ticket),
          const SizedBox(height: 16),
          _SectionCarte(
            titre: 'Historique',
            icone: Icons.timeline_rounded,
            child: detail.historique.isEmpty
                ? const _TexteSecondaire('Aucun historique.')
                : Column(
                    children: [
                      for (var index = 0;
                          index < detail.historique.length;
                          index++)
                        _HistoriqueItem(
                          historique: detail.historique[index],
                          dernier: index == detail.historique.length - 1,
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          _SectionCarte(
            titre: 'Commentaires',
            icone: Icons.chat_bubble_outline_rounded,
            child: detail.commentaires.isEmpty
                ? const _TexteSecondaire(
                    'Aucun commentaire pour le moment.',
                  )
                : Column(
                    children: [
                      for (final commentaire in detail.commentaires)
                        CommentaireTile(commentaire: commentaire),
                    ],
                  ),
          ),
          if (!ticket.estLectureSeule) ...[
            const SizedBox(height: 16),
            _FormulaireCommentaire(
              controller: _commentaireController,
              envoiEnCours: _envoiEnCours,
              erreur: _erreurCommentaire,
              onEnvoyer: _envoyerCommentaire,
            ),
          ],
        ],
      ),
    );
  }

  String _messageErreur(Object erreur) {
    if (erreur is ApiException) {
      return erreur.message;
    }
    return 'Impossible de charger cette demande.';
  }
}

class _EnteteTicket extends StatelessWidget {
  const _EnteteTicket({required this.ticket});

  final TicketResume ticket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ticket.reference,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              ticket.titre,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusChip(statut: ticket.statut),
                PriorityChip(priorite: ticket.priorite),
                Chip(
                  label: Text(ticket.categorie.nom),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  label: Text(ticket.anneeAcademique.libelle),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  DateFormatters.dateHeure(ticket.dateCreation),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BandeauLectureSeule extends StatelessWidget {
  const _BandeauLectureSeule({required this.ticket});

  final TicketResume ticket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = ticket.archive
        ? 'Lecture seule — cette demande est archivée.'
        : 'Lecture seule — cette demande est clôturée.';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lock_outline_rounded,
            color: theme.colorScheme.onTertiaryContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCarte extends StatelessWidget {
  const _SectionCarte({
    required this.titre,
    required this.icone,
    required this.child,
  });

  final String titre;
  final IconData icone;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icone, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  titre,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _SectionPersonnes extends StatelessWidget {
  const _SectionPersonnes({required this.ticket});

  final TicketResume ticket;

  @override
  Widget build(BuildContext context) {
    return _SectionCarte(
      titre: 'Personnes',
      icone: Icons.people_outline_rounded,
      child: Column(
        children: [
          _LignePersonne(
            libelle: 'Créateur',
            personne: ticket.createur,
          ),
          const Divider(height: 20),
          _LignePersonne(
            libelle: 'Agent assigné',
            personne: ticket.agentAssigne,
          ),
        ],
      ),
    );
  }
}

class _LignePersonne extends StatelessWidget {
  const _LignePersonne({
    required this.libelle,
    required this.personne,
  });

  final String libelle;
  final UtilisateurResume? personne;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nom = personne?.nom ?? 'Non assigné';
    final initiales = personne?.initiales ?? '—';

    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          child: Text(
            initiales,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                libelle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                nom,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HistoriqueItem extends StatelessWidget {
  const _HistoriqueItem({
    required this.historique,
    required this.dernier,
  });

  final HistoriqueStatut historique;
  final bool dernier;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleur = AppColors.statut(historique.nouveauStatut);
    final libelle = historique.ancienStatut == null
        ? 'Création — ${historique.nouveauStatut.label}'
        : '${historique.ancienStatut!.label} → '
            '${historique.nouveauStatut.label}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: couleur,
                shape: BoxShape.circle,
              ),
            ),
            if (!dernier)
              Container(
                width: 2,
                height: 44,
                color: theme.colorScheme.outlineVariant,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: dernier ? 0 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  libelle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${DateFormatters.dateHeure(historique.dateChangement)} · '
                  '${historique.auteur.nom}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FormulaireCommentaire extends StatelessWidget {
  const _FormulaireCommentaire({
    required this.controller,
    required this.envoiEnCours,
    required this.erreur,
    required this.onEnvoyer,
  });

  final TextEditingController controller;
  final bool envoiEnCours;
  final String? erreur;
  final Future<void> Function() onEnvoyer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _SectionCarte(
      titre: 'Ajouter un commentaire',
      icone: Icons.edit_note_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: controller,
            minLines: 1,
            maxLines: 4,
            maxLength: 2000,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              hintText: 'Votre message…',
            ),
          ),
          if (erreur != null) ...[
            Text(
              erreur!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
          ],
          FilledButton.icon(
            onPressed: envoiEnCours ? null : onEnvoyer,
            icon: envoiEnCours
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : const Icon(Icons.send_rounded),
            label: Text(envoiEnCours ? 'Envoi…' : 'Envoyer'),
          ),
        ],
      ),
    );
  }
}

class _ActionsTicket extends StatelessWidget {
  const _ActionsTicket({
    required this.peutModifier,
    required this.peutChangerStatut,
    required this.peutAssigner,
    required this.enCours,
    required this.onModifier,
    required this.onStatut,
    required this.onAssigner,
  });

  final bool peutModifier;
  final bool peutChangerStatut;
  final bool peutAssigner;
  final bool enCours;
  final VoidCallback onModifier;
  final VoidCallback onStatut;
  final VoidCallback onAssigner;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (peutModifier)
          OutlinedButton.icon(
            onPressed: enCours ? null : onModifier,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Modifier'),
          ),
        if (peutChangerStatut)
          FilledButton.tonalIcon(
            onPressed: enCours ? null : onStatut,
            icon: const Icon(Icons.swap_horiz_rounded),
            label: const Text('Changer le statut'),
          ),
        if (peutAssigner)
          FilledButton.tonalIcon(
            onPressed: enCours ? null : onAssigner,
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('Assigner'),
          ),
      ],
    );
  }
}

class _TexteSecondaire extends StatelessWidget {
  const _TexteSecondaire(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      texte,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
