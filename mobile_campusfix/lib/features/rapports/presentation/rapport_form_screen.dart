import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../dashboard/application/dashboard_providers.dart';
import '../../dashboard/data/statistiques_globales.dart';
import '../application/rapports_providers.dart';
import '../data/rapport.dart';

class RapportFormScreen extends ConsumerStatefulWidget {
  const RapportFormScreen({
    super.key,
    this.rapportId,
    this.rapportInitial,
  });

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
      final statistiques =
          await ref.read(statistiquesDashboardProvider.future);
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

  String _construireResume(
    StatistiquesGlobales statistiques,
    String periode,
  ) {
    final buffer = StringBuffer()
      ..writeln('Bilan CampusFix — $periode')
      ..writeln()
      ..writeln('Total des demandes : ${statistiques.totalTickets}')
      ..writeln(
        'Demandes non clôturées : ${statistiques.ticketsNonClotures}',
      )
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rapport modifié.')),
        );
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rapport créé en brouillon.')),
        );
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
      return const Scaffold(
        body: LoadingView(message: 'Chargement du rapport…'),
      );
    }

    if (_erreurChargement != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modifier le rapport')),
        body: ErrorView(
          message: _erreurChargement!,
          onRetry: _chargerRapport,
        ),
      );
    }

    if (!_initialise) {
      return const Scaffold(
        body: LoadingView(message: 'Chargement…'),
      );
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.estModification ? 'Modifier le rapport' : 'Nouveau rapport',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Text(
              widget.estModification
                  ? 'Seul un brouillon peut être modifié.'
                  : 'Le contenu est pré-rempli avec les statistiques actuelles. '
                      'Vous pouvez le modifier librement.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              key: const Key('rapport-titre'),
              controller: _titreController,
              maxLength: 150,
              textInputAction: TextInputAction.next,
              validator: (valeur) =>
                  _erreursServeur['titre'] ?? Validators.titreRapport(valeur),
              decoration: const InputDecoration(
                labelText: 'Titre *',
                hintText: 'Ex. Bilan des interventions réseau',
                prefixIcon: Icon(Icons.title_rounded),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('rapport-periode'),
              controller: _periodeController,
              maxLength: 30,
              textInputAction: TextInputAction.next,
              validator: (valeur) =>
                  _erreursServeur['periode'] ??
                  Validators.periodeRapport(valeur),
              decoration: const InputDecoration(
                labelText: 'Période *',
                hintText: '2026-2027',
                prefixIcon: Icon(Icons.calendar_month_outlined),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('rapport-contenu'),
              controller: _contenuController,
              minLines: 10,
              maxLines: 20,
              maxLength: 20000,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              onChanged: (_) => _contenuModifie = true,
              validator: (valeur) =>
                  _erreursServeur['contenu'] ??
                  Validators.contenuRapport(valeur),
              decoration: const InputDecoration(
                labelText: 'Contenu *',
                alignLabelWithHint: true,
              ),
            ),
            if (_erreurServeur != null) ...[
              const SizedBox(height: 12),
              _BandeauErreur(message: _erreurServeur!),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('rapport-submit'),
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
                          : Icons.note_add_outlined,
                    ),
              label: Text(
                _envoiEnCours
                    ? 'Enregistrement…'
                    : widget.estModification
                        ? 'Enregistrer le brouillon'
                        : 'Créer le brouillon',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _periodeAcademiqueCourante() {
    final maintenant = DateTime.now();
    final debut = maintenant.month >= 9 ? maintenant.year : maintenant.year - 1;
    return '$debut-${debut + 1}';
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
