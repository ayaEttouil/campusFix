import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/strings.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../dashboard/application/dashboard_providers.dart';
import '../../dashboard/data/statistiques_globales.dart';
import '../application/rapports_providers.dart';
import '../data/rapport.dart';

class RapportFormScreen extends ConsumerStatefulWidget {
  const RapportFormScreen({super.key, this.rapportId, this.rapportInitial});

  final int? rapportId;
  final Rapport? rapportInitial;

  bool get estModification => rapportId != null;

  @override
  ConsumerState<RapportFormScreen> createState() => _RapportFormScreenState();
}

class _RapportFormScreenState extends ConsumerState<RapportFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titreController = TextEditingController();
  final TextEditingController _periodeController = TextEditingController();
  final TextEditingController _contenuController = TextEditingController();

  Map<String, String> _erreursServeur = <String, String>{};
  String? _erreurServeur;
  bool _envoiEnCours = false;

  bool _initialise = false;
  bool _chargementInitial = false;
  String? _erreurChargement;
  bool _contenuModifie = false;

  @override
  void initState() {
    super.initState();

    _periodeController.text = _periodeAcademiqueCourante();

    if (widget.rapportInitial != null) {
      _initialiserDepuis(widget.rapportInitial!);
      _initialise = true;
    } else if (widget.rapportId != null) {
      _chargerRapport();
    } else {
      _initialise = true;
      _chargerResumeStatistiques();
    }
  }

  @override
  void dispose() {
    _titreController.dispose();
    _periodeController.dispose();
    _contenuController.dispose();
    super.dispose();
  }

  void _initialiserDepuis(Rapport rapport) {
    _titreController.text = rapport.titre;
    _periodeController.text = rapport.periode;
    _contenuController.text = rapport.contenu;
    _contenuModifie = true;
  }

  Future<void> _chargerRapport() async {
    final id = widget.rapportId;
    if (id == null) {
      return;
    }

    setState(() {
      _chargementInitial = true;
      _erreurChargement = null;
    });

    try {
      final rapport = await ref.read(rapportsRepositoryProvider).detail(id);
      if (!mounted) {
        return;
      }
      _initialiserDepuis(rapport);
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
          _erreurChargement = 'Impossible de charger ce rapport.';
          _chargementInitial = false;
        });
      }
    }
  }

  Future<void> _chargerResumeStatistiques() async {
    try {
      final statistiques = await ref.read(statistiquesDashboardProvider.future);
      if (!mounted || _contenuModifie || _contenuController.text.isNotEmpty) {
        return;
      }
      setState(() {
        _contenuController.text = _construireResume(
          statistiques,
          _periodeController.text,
        );
      });
    } on Object {
      // Le contenu reste vide si les statistiques sont indisponibles.
    }
  }

  String _construireResume(StatistiquesGlobales statistiques, String periode) {
    final buffer = StringBuffer()
      ..writeln('Bilan CampusFix — $periode')
      ..writeln()
      ..writeln('Total des demandes : ${statistiques.totalTickets}')
      ..writeln('Demandes non clôturées : ${statistiques.ticketsNonClotures}')
      ..writeln('Demandes clôturées : ${statistiques.ticketsClotures}')
      ..writeln()
      ..writeln('Répartition par statut :');

    for (final element in statistiques.parStatut) {
      buffer.writeln('- ${element.statut.label} : ${element.nombre}');
    }

    buffer
      ..writeln()
      ..writeln('Répartition par priorité :');

    for (final element in statistiques.parPriorite) {
      buffer.writeln('- ${element.priorite.label} : ${element.nombre}');
    }

    return buffer.toString().trim();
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

    setState(() => _envoiEnCours = true);

    try {
      final repository = ref.read(rapportsRepositoryProvider);

      if (widget.estModification) {
        await repository.modifier(
          widget.rapportId!,
          titre: _titreController.text,
          periode: _periodeController.text,
          contenu: _contenuController.text,
        );
        if (!mounted) {
          return;
        }
        ref.invalidate(rapportsProvider);
        AppSnackBar.success(context, 'Rapport modifié.');
        context.pop();
      } else {
        await repository.creer(
          titre: _titreController.text,
          periode: _periodeController.text,
          contenu: _contenuController.text,
        );
        if (!mounted) {
          return;
        }
        ref.invalidate(rapportsProvider);
        AppSnackBar.success(context, 'Rapport créé en brouillon.');
        context.pop();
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
              'Impossible d’enregistrer le rapport. Réessayez.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _envoiEnCours = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_chargementInitial) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modifier le rapport')),
        body: const AppLoadingState(
          message: 'Chargement du rapport…',
          itemCount: 4,
        ),
      );
    }

    if (_erreurChargement != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modifier le rapport')),
        body: AppErrorState(
          message: _erreurChargement!,
          onRetry: _chargerRapport,
        ),
      );
    }

    if (!_initialise) {
      return const Scaffold(
        body: AppLoadingState(message: AppStrings.chargement, itemCount: 3),
      );
    }

    final theme = Theme.of(context);
    final boutonLabel = widget.estModification
        ? 'Enregistrer le brouillon'
        : 'Créer le brouillon';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.estModification ? 'Modifier le rapport' : 'Nouveau rapport',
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
                    ? 'Seul un brouillon peut être modifié.'
                    : 'Le contenu est pré-rempli avec les statistiques actuelles. '
                          'Vous pouvez le modifier librement.',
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
                      icone: Icons.description_outlined,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      fieldKey: const Key('rapport-titre'),
                      controller: _titreController,
                      label: 'Titre *',
                      hint: 'Ex. Bilan des interventions réseau',
                      prefixIcon: Icons.title_rounded,
                      maxLength: 150,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (valeur) =>
                          _erreursServeur['titre'] ??
                          Validators.titreRapport(valeur),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      fieldKey: const Key('rapport-periode'),
                      controller: _periodeController,
                      label: 'Période *',
                      hint: '2026-2027',
                      prefixIcon: Icons.calendar_month_outlined,
                      maxLength: 30,
                      textInputAction: TextInputAction.next,
                      validator: (valeur) =>
                          _erreursServeur['periode'] ??
                          Validators.periodeRapport(valeur),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _EnTeteSection(
                      titre: 'Contenu du bilan',
                      icone: Icons.notes_rounded,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      fieldKey: const Key('rapport-contenu'),
                      controller: _contenuController,
                      label: 'Contenu *',
                      hint: 'Rédigez votre bilan…',
                      minLines: 10,
                      maxLines: 20,
                      maxLength: 20000,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => _contenuModifie = true,
                      helper: 'Le brouillon reste modifiable avant son envoi.',
                      validator: (valeur) =>
                          _erreursServeur['contenu'] ??
                          Validators.contenuRapport(valeur),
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
        onPressed: _envoiEnCours ? null : _soumettre,
      ),
    );
  }

  String _periodeAcademiqueCourante() {
    final maintenant = DateTime.now();
    final debut = maintenant.month >= 9 ? maintenant.year : maintenant.year - 1;
    return '$debut-${debut + 1}';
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
    required this.onPressed,
  });

  final String label;
  final bool loading;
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
            key: const Key('rapport-submit'),
            label: label,
            icon: Icons.note_add_outlined,
            loading: loading,
            onPressed: onPressed,
          ),
        ),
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
