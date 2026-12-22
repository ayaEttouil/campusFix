import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/enums.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/strings.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_skeleton.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../auth/application/auth_providers.dart';
import '../application/tickets_providers.dart';
import '../data/ticket_resume.dart';
import '../data/ticket_suggestion.dart';

class TicketFormScreen extends ConsumerStatefulWidget {
  const TicketFormScreen({super.key, this.ticketId, this.ticketInitial});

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

    AppSnackBar.success(context, 'Suggestion appliquée.');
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
        AppSnackBar.success(context, 'Demande modifiée.');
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
        AppSnackBar.success(context, 'Demande créée.');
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
      return Scaffold(
        appBar: AppBar(title: const Text('Modifier la demande')),
        body: const AppLoadingState(
          message: 'Chargement de la demande…',
          itemCount: 4,
        ),
      );
    }

    if (_erreurChargement != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modifier la demande')),
        body: AppErrorState(
          message: _erreurChargement!,
          onRetry: _chargerTicket,
        ),
      );
    }

    if (!_initialise) {
      return const Scaffold(
        body: AppLoadingState(message: AppStrings.chargement, itemCount: 3),
      );
    }

    final theme = Theme.of(context);
    final categoriesAsync = ref.watch(categoriesProvider);
    final boutonLabel = widget.estModification
        ? 'Enregistrer les modifications'
        : 'Créer la demande';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.estModification ? 'Modifier la demande' : 'Nouvelle demande',
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            120,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.estModification
                    ? 'Mettez à jour les informations de votre demande.'
                    : 'Décrivez votre problème, nous vous aiderons à le résoudre.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _EnTeteSection(
                      titre: 'Informations',
                      icone: Icons.edit_note_rounded,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      fieldKey: const Key('ticket-titre'),
                      controller: _titreController,
                      label: 'Titre *',
                      hint: 'Ex. Wifi indisponible en salle B12',
                      prefixIcon: Icons.title_rounded,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: 100,
                      helper: 'Entre 5 et 100 caractères.',
                      validator: (valeur) =>
                          _erreursServeur['titre'] ??
                          Validators.titreTicket(valeur),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      fieldKey: const Key('ticket-description'),
                      controller: _descriptionController,
                      label: 'Description *',
                      hint: 'Décrivez le problème, le lieu et les symptômes…',
                      minLines: 5,
                      maxLines: 9,
                      maxLength: 4000,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: _programmerSuggestion,
                      helper:
                          'Plus la description est précise, mieux nous '
                          'pourrons vous aider.',
                      validator: (valeur) =>
                          _erreursServeur['description'] ??
                          Validators.descriptionTicket(valeur),
                    ),
                  ],
                ),
              ),
              if (_suggestionEnCours) ...[
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  shadow: false,
                  color: AppColors.surfaceMuted,
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'Analyse de la description pour une suggestion…',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_suggestion != null) ...[
                const SizedBox(height: AppSpacing.md),
                _SuggestionCard(
                  suggestion: _suggestion!,
                  onAppliquer: () => _appliquerSuggestion(_suggestion!),
                  onIgnorer: () => setState(() => _suggestion = null),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _EnTeteSection(
                      titre: 'Classement',
                      icone: Icons.tune_rounded,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    categoriesAsync.when(
                      loading: () => AppShimmer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            AppSkeletonLine(width: 100, height: 12),
                            SizedBox(height: AppSpacing.sm),
                            AppSkeletonBox(height: 52, radius: AppRadii.md),
                          ],
                        ),
                      ),
                      error: (error, stack) => Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Impossible de charger les catégories.',
                            ),
                          ),
                          TextButton(
                            onPressed: () => ref.invalidate(categoriesProvider),
                            child: const Text(AppStrings.reessayer),
                          ),
                        ],
                      ),
                      data: (categories) {
                        final valeur =
                            categories.any(
                              (categorie) => categorie.id == _categorieId,
                            )
                            ? _categorieId
                            : null;

                        return DropdownButtonFormField<int>(
                          key: ValueKey(
                            'categorie-$valeur-${categories.length}',
                          ),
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
                    const SizedBox(height: AppSpacing.lg),
                    DropdownButtonFormField<Priorite>(
                      key: ValueKey('priorite-$_priorite'),
                      initialValue: _priorite,
                      isExpanded: true,
                      validator: (valeur) =>
                          _erreursServeur['priorite'] ??
                          (valeur == null
                              ? 'La priorité est obligatoire.'
                              : null),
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
                  ],
                ),
              ),
              if (_erreurServeur != null) ...[
                const SizedBox(height: AppSpacing.md),
                _BandeauErreur(message: _erreurServeur!),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: _BarreSoumission(
        label: boutonLabel,
        loading: _envoiEnCours,
        estModification: widget.estModification,
        onPressed: _envoiEnCours ? null : _soumettre,
      ),
    );
  }
}

class _EnTeteSection extends StatelessWidget {
  const _EnTeteSection({required this.titre, required this.icone});

  final String titre;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIconBadge(icon: icone, size: 30, iconSize: 16),
        const SizedBox(width: AppSpacing.sm),
        Text(titre, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _BarreSoumission extends StatelessWidget {
  const _BarreSoumission({
    required this.label,
    required this.loading,
    required this.estModification,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final bool estModification;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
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
          child: AppButton(
            key: const Key('ticket-submit'),
            label: label,
            icon: estModification ? AppIcons.confirmation : AppIcons.envoyer,
            loading: loading,
            onPressed: onPressed,
          ),
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.suggestion,
    required this.onAppliquer,
    required this.onIgnorer,
  });

  final TicketSuggestion suggestion;
  final VoidCallback onAppliquer;
  final VoidCallback onIgnorer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      color: AppColors.accentSoft,
      borderColor: AppColors.accent.withValues(alpha: 0.35),
      shadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppIconBadge(
                icon: Icons.auto_awesome_rounded,
                background: AppColors.accent,
                foreground: Color(0xFF2B2205),
                size: 30,
                iconSize: 16,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Suggestion intelligente',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.accentForeground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Catégorie : ${suggestion.categorie} · '
            'Priorité : ${suggestion.priorite.label}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.accentForeground,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButton(
                label: AppStrings.ignorer,
                variant: AppButtonVariant.ghost,
                expand: false,
                onPressed: onIgnorer,
              ),
              const SizedBox(width: AppSpacing.sm),
              AppButton(
                label: AppStrings.appliquer,
                icon: AppIcons.confirmation,
                expand: false,
                onPressed: onAppliquer,
              ),
            ],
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(AppIcons.erreur, size: 20, color: AppColors.danger),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.danger,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
