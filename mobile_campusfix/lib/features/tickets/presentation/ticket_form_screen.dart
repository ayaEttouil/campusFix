import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/enums.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../auth/application/auth_providers.dart';
import '../application/tickets_providers.dart';
import '../data/ticket_resume.dart';
import '../data/ticket_suggestion.dart';

class TicketFormScreen extends ConsumerStatefulWidget {
  const TicketFormScreen({
    super.key,
    this.ticketId,
    this.ticketInitial,
  });

  final int? ticketId;
  final TicketResume? ticketInitial;

  bool get estModification => ticketId != null;

  @override
  ConsumerState<TicketFormScreen> createState() => _TicketFormScreenState();
}

class _TicketFormScreenState extends ConsumerState<TicketFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titreController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  int? _categorieId;
  Priorite _priorite = Priorite.moyenne;
  Map<String, String> _erreursServeur = <String, String>{};
  String? _erreurServeur;
  bool _envoiEnCours = false;

  Timer? _debounceSuggestion;
  TicketSuggestion? _suggestion;
  bool _suggestionEnCours = false;

  bool _initialise = false;
  bool _chargementInitial = false;
  String? _erreurChargement;

  @override
  void initState() {
    super.initState();

    if (widget.ticketInitial != null) {
      _initialiserDepuis(widget.ticketInitial!);
      _initialise = true;
    } else if (widget.ticketId != null) {
      _chargerTicket();
    } else {
      _initialise = true;
    }
  }

  @override
  void dispose() {
    _debounceSuggestion?.cancel();
    _titreController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _initialiserDepuis(TicketResume ticket) {
    _titreController.text = ticket.titre;
    _descriptionController.text = ticket.description;
    _categorieId = ticket.categorie.id;
    _priorite = ticket.priorite;
  }

  Future<void> _chargerTicket() async {
    final ticketId = widget.ticketId;
    if (ticketId == null) {
      return;
    }

    setState(() {
      _chargementInitial = true;
      _erreurChargement = null;
    });

    try {
      final detail = await ref.read(ticketsRepositoryProvider).detail(ticketId);
      if (!mounted) {
        return;
      }
      _initialiserDepuis(detail.ticket);
      setState(() {
        _initialise = true;
        _chargementInitial = false;
      });
    } on ApiException catch (erreur) {
      if (mounted) {
        setState(() {
          _erreurChargement = erreur.message;
          _chargementInitial = false;
        });
      }
    } on Object {
      if (mounted) {
        setState(() {
          _erreurChargement = 'Impossible de charger cette demande.';
          _chargementInitial = false;
        });
      }
    }
  }

  void _programmerSuggestion(String valeur) {
    _debounceSuggestion?.cancel();

    final texte = valeur.trim();
    final nombreMots = texte.isEmpty
        ? 0
        : texte.split(RegExp(r'\s+')).where((mot) => mot.isNotEmpty).length;

    if (nombreMots < 4 || texte.length < 20) {
      if (_suggestion != null || _suggestionEnCours) {
        setState(() {
          _suggestion = null;
          _suggestionEnCours = false;
        });
      }
      return;
    }

    _debounceSuggestion = Timer(const Duration(milliseconds: 600), () async {
      if (!mounted || _descriptionController.text.trim() != texte) {
        return;
      }

      setState(() => _suggestionEnCours = true);
      try {
        final suggestion = await ref
            .read(ticketsRepositoryProvider)
            .suggerer(texte);

        if (!mounted || _descriptionController.text.trim() != texte) {
          return;
        }
        setState(() => _suggestion = suggestion);
      } on Object {
        // La suggestion est facultative : on ignore les erreurs.
      } finally {
        if (mounted) {
          setState(() => _suggestionEnCours = false);
        }
      }
    });
  }

  void _appliquerSuggestion(TicketSuggestion suggestion) {
    setState(() {
      _categorieId = suggestion.categorieId;
      _priorite = suggestion.priorite;
      _suggestion = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Suggestion appliquée.')),
    );
  }

  Future<void> _soumettre() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _erreursServeur = <String, String>{};
      _erreurServeur = null;
    });

    final formulaire = _formKey.currentState;
    if (formulaire == null || !formulaire.validate()) {
      return;
    }

    final categorieId = _categorieId;
    if (categorieId == null) {
      return;
    }

    setState(() => _envoiEnCours = true);

    try {
      final repository = ref.read(ticketsRepositoryProvider);

      if (widget.estModification) {
        final ticketId = widget.ticketId!;
        await repository.modifier(
          ticketId,
          titre: _titreController.text,
          description: _descriptionController.text,
          priorite: _priorite,
          categorieId: categorieId,
        );

        ref.invalidate(ticketDetailProvider(ticketId));
        ref.read(ticketsControllerProvider.notifier).rafraichir();

        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demande modifiée.')),
        );
        context.pop();
      } else {
        await repository.creer(
          titre: _titreController.text,
          description: _descriptionController.text,
          priorite: _priorite,
          categorieId: categorieId,
        );

        ref.read(ticketsControllerProvider.notifier).rafraichir();

        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demande créée.')),
        );
        context.go(_listePath());
      }
    } on ApiException catch (erreur) {
      if (mounted) {
        setState(() {
          _erreursServeur = erreur.fieldErrors;
          _erreurServeur = erreur.message;
        });
        _formKey.currentState?.validate();
      }
    } on Object {
      if (mounted) {
        setState(
          () => _erreurServeur =
              'Impossible d’enregistrer la demande. Réessayez.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _envoiEnCours = false);
      }
    }
  }

  String _listePath() {
    final role = ref.read(currentUserProvider)?.role;
    return switch (role) {
      Role.agent => '/agent/demandes',
      Role.admin => '/admin/demandes',
      Role.adjoint => '/adjoint/tableau-de-bord',
      _ => '/user/demandes',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_chargementInitial) {
      return const Scaffold(
        body: LoadingView(message: 'Chargement de la demande…'),
      );
    }

    if (_erreurChargement != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modifier la demande')),
        body: ErrorView(
          message: _erreurChargement!,
          onRetry: _chargerTicket,
        ),
      );
    }

    if (!_initialise) {
      return const Scaffold(
        body: LoadingView(message: 'Chargement…'),
      );
    }

    final theme = Theme.of(context);
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.estModification ? 'Modifier la demande' : 'Nouvelle demande',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Text(
              widget.estModification
                  ? 'Mettez à jour les informations de votre demande.'
                  : 'Décrivez votre problème, nous vous aiderons à le résoudre.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              key: const Key('ticket-titre'),
              controller: _titreController,
              textInputAction: TextInputAction.next,
              maxLength: 100,
              validator: (valeur) =>
                  _erreursServeur['titre'] ?? Validators.titreTicket(valeur),
              decoration: const InputDecoration(
                labelText: 'Titre *',
                hintText: 'Ex. Wifi indisponible en salle B12',
                prefixIcon: Icon(Icons.title_rounded),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('ticket-description'),
              controller: _descriptionController,
              minLines: 5,
              maxLines: 9,
              maxLength: 4000,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              onChanged: _programmerSuggestion,
              validator: (valeur) =>
                  _erreursServeur['description'] ??
                  Validators.descriptionTicket(valeur),
              decoration: const InputDecoration(
                labelText: 'Description *',
                hintText: 'Décrivez le problème, le lieu et les symptômes…',
                alignLabelWithHint: true,
              ),
            ),
            if (_suggestionEnCours) ...[
              const SizedBox(height: 4),
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              Text(
                'Analyse de la description pour une suggestion…',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (_suggestion != null) ...[
              const SizedBox(height: 12),
              _SuggestionCard(
                suggestion: _suggestion!,
                onAppliquer: () => _appliquerSuggestion(_suggestion!),
              ),
            ],
            const SizedBox(height: 20),
            categoriesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              ),
              error: (error, stack) => Row(
                children: [
                  Expanded(
                    child: Text(
                      'Impossible de charger les catégories.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(categoriesProvider),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
              data: (categories) {
                final valeur = categories.any(
                  (categorie) => categorie.id == _categorieId,
                )
                    ? _categorieId
                    : null;

                return DropdownButtonFormField<int>(
                  key: ValueKey('categorie-$valeur-${categories.length}'),
                  initialValue: valeur,
                  isExpanded: true,
                  validator: (selection) {
                    final serveur = _erreursServeur['categorieId'];
                    if (serveur != null) {
                      return serveur;
                    }
                    if (selection == null) {
                      return 'La catégorie est obligatoire.';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'Catégorie *',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: [
                    for (final categorie in categories)
                      DropdownMenuItem<int>(
                        value: categorie.id,
                        child: Text(categorie.nom),
                      ),
                  ],
                  onChanged: (valeur) {
                    setState(() => _categorieId = valeur);
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Priorite>(
              key: ValueKey('priorite-$_priorite'),
              initialValue: _priorite,
              isExpanded: true,
              validator: (valeur) =>
                  _erreursServeur['priorite'] ??
                  (valeur == null ? 'La priorité est obligatoire.' : null),
              decoration: const InputDecoration(
                labelText: 'Priorité *',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              items: [
                for (final priorite in Priorite.values)
                  DropdownMenuItem<Priorite>(
                    value: priorite,
                    child: Text(priorite.label),
                  ),
              ],
              onChanged: (valeur) {
                if (valeur != null) {
                  setState(() => _priorite = valeur);
                }
              },
            ),
            if (_erreurServeur != null) ...[
              const SizedBox(height: 16),
              _BandeauErreur(message: _erreurServeur!),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('ticket-submit'),
              onPressed: _envoiEnCours ? null : _soumettre,
              icon: _envoiEnCours
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    )
                  : Icon(
                      widget.estModification
                          ? Icons.save_outlined
                          : Icons.send_rounded,
                    ),
              label: Text(
                _envoiEnCours
                    ? 'Enregistrement…'
                    : widget.estModification
                        ? 'Enregistrer les modifications'
                        : 'Créer la demande',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.suggestion,
    required this.onAppliquer,
  });

  final TicketSuggestion suggestion;
  final VoidCallback onAppliquer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: theme.colorScheme.onSecondaryContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Suggestion intelligente',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Catégorie : ${suggestion.categorie} · '
            'Priorité : ${suggestion.priorite.label}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: onAppliquer,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Appliquer'),
            ),
          ),
        ],
      ),
    );
  }
}

class _BandeauErreur extends StatelessWidget {
  const _BandeauErreur({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
