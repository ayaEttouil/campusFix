import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/enums.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/strings.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_list_section.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_states.dart';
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
  ConsumerState<TicketDetailScreen> createState() => _TicketDetailScreenState();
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
      await ref
          .read(commentsRepositoryProvider)
          .ajouterCommentaire(widget.ticketId, _commentaireController.text);

      if (!mounted) {
        return;
      }

      _commentaireController.clear();
      ref.invalidate(ticketDetailProvider(widget.ticketId));
      AppSnackBar.success(context, 'Commentaire ajouté.');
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
        _afficherMessage(erreur.message, erreur: true);
      }
    } on Object {
      if (mounted) {
        _afficherMessage('Une erreur est survenue. Réessayez.', erreur: true);
      }
    } finally {
      if (mounted) {
        setState(() => _actionEnCours = false);
      }
    }
  }

  void _afficherMessage(String message, {bool erreur = false}) {
    if (erreur) {
      AppSnackBar.error(context, message);
    } else {
      AppSnackBar.info(context, message);
    }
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
    return utilisateur.isAgent && ticket.agentAssigne?.id == utilisateur.id;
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

    final choix = await showAppSheet<StatutTicket>(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSheetHeader(
            title: 'Changer le statut',
            subtitle: 'Statut actuel : ${ticket.statut.label}',
            onClose: () => Navigator.of(context).pop(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.sm,
            ),
            child: AppListSection(
              children: [
                for (final statut in suivants)
                  AppListTile(
                    leading: AppIconBadge(
                      icon: AppIcons.statut(statut),
                      background: AppColors.fondStatut(statut),
                      foreground: AppColors.statut(statut),
                    ),
                    title: statut.label,
                    subtitle: _descriptionTransition(statut),
                    onTap: () => Navigator.of(context).pop(statut),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );

    if (choix == null || !mounted) {
      return;
    }

    if (choix == StatutTicket.cloturee) {
      final confirme = await AppDialog.confirmer(
        context,
        titre: 'Clôturer la demande ?',
        message:
            'Cette action est définitive. Le ticket ne pourra plus être '
            'modifié ni recevoir de commentaires.',
        confirmerLabel: 'Clôturer',
        destructif: true,
      );

      if (!confirme || !mounted) {
        return;
      }
    }

    await _executerAction(() async {
      await ref.read(ticketsRepositoryProvider).changerStatut(ticket.id, choix);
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
    final agent = await showAppSheet<UtilisateurResume>(
      context,
      child: Consumer(
        builder: (context, ref, _) {
          final agentsAsync = ref.watch(agentsProvider);

          return SafeArea(
            top: false,
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.62,
              child: agentsAsync.when(
                loading: () => const AppLoadingState(
                  message: 'Chargement des agents…',
                  itemCount: 3,
                ),
                error: (erreur, stack) => AppErrorState(
                  message: _messageErreur(erreur),
                  onRetry: () => ref.invalidate(agentsProvider),
                  compact: true,
                ),
                data: (agents) {
                  if (agents.isEmpty) {
                    return const AppEmptyState(
                      title: 'Aucun agent actif',
                      message: 'Aucun agent actif n’est disponible.',
                      compact: true,
                    );
                  }

                  return Column(
                    children: [
                      AppSheetHeader(
                        title: ticket.agentAssigne == null
                            ? 'Assigner un agent'
                            : 'Réassigner la demande',
                        subtitle: ticket.titre,
                        onClose: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            0,
                            AppSpacing.xl,
                            AppSpacing.xl,
                          ),
                          child: AppListSection(
                            children: [
                              for (final agent in agents)
                                AppListTile(
                                  leading: AppAvatar(
                                    name: agent.nom,
                                    radius: 18,
                                  ),
                                  title: agent.nom,
                                  subtitle: agent.email,
                                  showChevron: false,
                                  trailing: ticket.agentAssigne?.id == agent.id
                                      ? const Icon(
                                          AppIcons.statutCloturee,
                                          color: AppColors.success,
                                        )
                                      : null,
                                  onTap: () => Navigator.of(context).pop(agent),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );

    if (agent == null || !mounted) {
      return;
    }

    if (ticket.agentAssigne?.id == agent.id) {
      _afficherMessage('Cette demande est déjà assignée à cet agent.');
      return;
    }

    await _executerAction(() async {
      await ref.read(ticketsRepositoryProvider).assigner(ticket.id, agent.id);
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
    final detail = detailAsync.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.detailDemande),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _rafraichir,
            icon: const Icon(AppIcons.reessayer),
          ),
        ],
      ),
      body: detailAsync.when(
        loading: () => const AppLoadingState(
          message: 'Chargement de la demande…',
          itemCount: 4,
        ),
        error: (erreur, stack) => AppErrorState(
          message: _messageErreur(erreur),
          onRetry: _rafraichir,
        ),
        data: (detail) => _construireDetail(detail),
      ),
      bottomNavigationBar: detail == null || detail.ticket.estLectureSeule
          ? null
          : _FormulaireCommentaire(
              controller: _commentaireController,
              envoiEnCours: _envoiEnCours,
              erreur: _erreurCommentaire,
              onEnvoyer: _envoyerCommentaire,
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
      color: AppColors.primary,
      onRefresh: _rafraichir,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        children: [
          _EnteteTicket(ticket: ticket),
          const SizedBox(height: AppSpacing.md),
          _ProgressionTicket(statut: ticket.statut),
          if (ticket.estLectureSeule) ...[
            const SizedBox(height: AppSpacing.md),
            _BandeauLectureSeule(ticket: ticket),
          ],
          if (peutModifier || peutChangerStatut || peutAssigner) ...[
            const SizedBox(height: AppSpacing.md),
            _SectionCarte(
              titre: 'Actions',
              icone: AppIcons.outils,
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
          const SizedBox(height: AppSpacing.md),
          _SectionCarte(
            titre: 'Description',
            icone: Icons.notes_rounded,
            child: Text(
              ticket.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _SectionPersonnes(ticket: ticket),
          const SizedBox(height: AppSpacing.md),
          _SectionCarte(
            titre: 'Historique',
            icone: Icons.timeline_rounded,
            child: detail.historique.isEmpty
                ? const _TexteSecondaire('Aucun historique.')
                : Column(
                    children: [
                      for (
                        var index = 0;
                        index < detail.historique.length;
                        index++
                      )
                        _HistoriqueItem(
                          historique: detail.historique[index],
                          dernier: index == detail.historique.length - 1,
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: AppSpacing.md),
          _SectionCarte(
            titre: 'Commentaires',
            icone: Icons.chat_bubble_outline_rounded,
            child: detail.commentaires.isEmpty
                ? const _TexteSecondaire('Aucun commentaire pour le moment.')
                : Column(
                    children: [
                      for (final commentaire in detail.commentaires)
                        CommentaireTile(commentaire: commentaire),
                    ],
                  ),
          ),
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

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ticket.reference,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.primary,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(ticket.titre, style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusChip(statut: ticket.statut, compact: false),
              PriorityChip(priorite: ticket.priorite, compact: false),
              AppChip(
                label: ticket.categorie.nom,
                icon: AppIcons.autre,
                compact: false,
              ),
              AppChip(
                label: ticket.anneeAcademique.libelle,
                icon: Icons.calendar_month_outlined,
                compact: false,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 15,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                DateFormatters.dateHeure(ticket.dateCreation),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressionTicket extends StatelessWidget {
  const _ProgressionTicket({required this.statut});

  final StatutTicket statut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final indexActuel = StatutTicket.values.indexOf(statut);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      shadow: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < StatutTicket.values.length; index++)
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      if (index > 0)
                        Expanded(
                          child: Container(
                            height: 2,
                            color: index <= indexActuel
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: index <= indexActuel
                              ? AppColors.primary
                              : AppColors.surfaceMuted,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: index <= indexActuel
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Icon(
                          AppIcons.statut(StatutTicket.values[index]),
                          size: 14,
                          color: index <= indexActuel
                              ? AppColors.textOnPrimary
                              : AppColors.textTertiary,
                        ),
                      ),
                      if (index < StatutTicket.values.length - 1)
                        Expanded(
                          child: Container(
                            height: 2,
                            color: index < indexActuel
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    StatutTicket.values[index].label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: index <= indexActuel
                          ? AppColors.primary
                          : AppColors.textTertiary,
                      fontWeight: index == indexActuel
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BandeauLectureSeule extends StatelessWidget {
  const _BandeauLectureSeule({required this.ticket});

  final TicketResume ticket;

  @override
  Widget build(BuildContext context) {
    final message = ticket.archive
        ? 'Lecture seule — cette demande est archivée.'
        : 'Lecture seule — cette demande est clôturée.';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            color: AppColors.textSecondary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.textSecondary),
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

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconBadge(icon: icone, size: 30, iconSize: 16),
              const SizedBox(width: AppSpacing.sm),
              Text(titre, style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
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
          _LignePersonne(libelle: 'Créateur', personne: ticket.createur),
          const Divider(height: AppSpacing.xl),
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
  const _LignePersonne({required this.libelle, required this.personne});

  final String libelle;
  final UtilisateurResume? personne;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nom = personne?.nom ?? 'Non assigné';

    return Row(
      children: [
        if (personne != null)
          AppAvatar(name: personne!.nom, radius: 18)
        else
          AppAvatar(name: '—', radius: 18),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(libelle, style: theme.textTheme.bodySmall),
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
  const _HistoriqueItem({required this.historique, required this.dernier});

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
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: couleur.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                border: Border.all(color: couleur.withValues(alpha: 0.3)),
              ),
              alignment: Alignment.center,
              child: Icon(
                AppIcons.statut(historique.nouveauStatut),
                size: 12,
                color: couleur,
              ),
            ),
            if (!dernier)
              Container(width: 2, height: 38, color: AppColors.border),
          ],
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: dernier ? 0 : AppSpacing.md),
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
                  style: theme.textTheme.bodySmall,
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

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Ajouter un commentaire',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 2000,
                      textInputAction: TextInputAction.newline,
                      decoration: const InputDecoration(
                        hintText: 'Votre message…',
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppButton(
                    label: 'Envoyer',
                    icon: AppIcons.envoyer,
                    expand: false,
                    loading: envoiEnCours,
                    onPressed: envoiEnCours ? null : onEnvoyer,
                  ),
                ],
              ),
              if (erreur != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  erreur!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.danger,
                  ),
                ),
              ],
            ],
          ),
        ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (peutChangerStatut)
          AppButton(
            label: 'Changer le statut',
            icon: Icons.swap_horiz_rounded,
            onPressed: enCours ? null : onStatut,
          ),
        if (peutModifier) ...[
          if (peutChangerStatut) const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: AppStrings.modifier,
            icon: AppIcons.modifier,
            variant: AppButtonVariant.secondary,
            onPressed: enCours ? null : onModifier,
          ),
        ],
        if (peutAssigner) ...[
          if (peutChangerStatut || peutModifier)
            const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Assigner',
            icon: Icons.person_add_alt_1_rounded,
            variant: AppButtonVariant.secondary,
            onPressed: enCours ? null : onAssigner,
          ),
        ],
      ],
    );
  }
}

class _TexteSecondaire extends StatelessWidget {
  const _TexteSecondaire(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Text(
      texte,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: AppColors.textSecondary),
    );
  }
}
