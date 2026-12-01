import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../tickets/application/tickets_providers.dart';
import '../../tickets/data/categorie.dart';
import '../application/admin_providers.dart';
import '../data/annee_academique.dart';
import '../data/archivage_result.dart';
import '../data/utilisateur_gestion.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Administration'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Catégories', icon: Icon(Icons.category_outlined)),
              Tab(text: 'Utilisateurs', icon: Icon(Icons.people_outline)),
              Tab(text: 'Archivage', icon: Icon(Icons.inventory_2_outlined)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _CategoriesAdminTab(),
            _UtilisateursAdminTab(),
            _ArchivageAdminTab(),
          ],
        ),
      ),
    );
  }
}

class _CategoriesAdminTab extends ConsumerStatefulWidget {
  const _CategoriesAdminTab();

  @override
  ConsumerState<_CategoriesAdminTab> createState() =>
      _CategoriesAdminTabState();
}

class _CategoriesAdminTabState extends ConsumerState<_CategoriesAdminTab> {
  bool _enCours = false;

  Future<void> _executer(Future<void> Function() action) async {
    if (_enCours) {
      return;
    }

    setState(() => _enCours = true);
    try {
      await action();
    } on ApiException catch (erreur) {
      _message(erreur.message);
    } on Object {
      _message('Une erreur est survenue. Réessayez.');
    } finally {
      if (mounted) {
        setState(() => _enCours = false);
      }
    }
  }

  void _message(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _ouvrirDialogue({Categorie? categorie}) async {
    final controller = TextEditingController(text: categorie?.nom ?? '');
    final nom = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          categorie == null ? 'Nouvelle catégorie' : 'Renommer la catégorie',
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 100,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nom de la catégorie',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              final valeur = controller.text.trim();
              if (valeur.isEmpty) {
                return;
              }
              Navigator.of(context).pop(valeur);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (nom == null || !mounted) {
      return;
    }

    await _executer(() async {
      final repository = ref.read(categoriesRepositoryProvider);
      if (categorie == null) {
        await repository.creer(nom);
      } else {
        await repository.modifier(categorie.id, nom);
      }
      ref.invalidate(categoriesProvider);
      _message(
        categorie == null ? 'Catégorie créée.' : 'Catégorie renommée.',
      );
    });
  }

  Future<void> _supprimer(Categorie categorie) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la catégorie ?'),
        content: Text(
          'La catégorie « ${categorie.nom} » sera supprimée. '
          'Cette action est impossible si des tickets l’utilisent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme != true || !mounted) {
      return;
    }

    await _executer(() async {
      await ref
          .read(categoriesRepositoryProvider)
          .supprimer(categorie.id);
      ref.invalidate(categoriesProvider);
      _message('Catégorie supprimée.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final theme = Theme.of(context);

    return Column(
      children: [
        if (_enCours) const LinearProgressIndicator(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _enCours ? null : () => _ouvrirDialogue(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ajouter une catégorie'),
            ),
          ),
        ),
        Expanded(
          child: categoriesAsync.when(
            loading: () => const LoadingView(
              message: 'Chargement des catégories…',
            ),
            error: (erreur, stack) => ErrorView(
              message: erreur is ApiException
                  ? erreur.message
                  : 'Impossible de charger les catégories.',
              onRetry: () => ref.invalidate(categoriesProvider),
            ),
            data: (categories) {
              if (categories.isEmpty) {
                return const EmptyView(
                  title: 'Aucune catégorie',
                  message: 'Créez la première catégorie de dépannage.',
                  icon: Icons.category_outlined,
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final categorie = categories[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            theme.colorScheme.primaryContainer,
                        child: Icon(
                          Icons.category_outlined,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      title: Text(categorie.nom),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Renommer',
                            onPressed: _enCours
                                ? null
                                : () => _ouvrirDialogue(
                                      categorie: categorie,
                                    ),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: 'Supprimer',
                            onPressed: _enCours
                                ? null
                                : () => _supprimer(categorie),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _UtilisateursAdminTab extends ConsumerWidget {
  const _UtilisateursAdminTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final utilisateursAsync = ref.watch(utilisateursAdminProvider);

    return utilisateursAsync.when(
      loading: () => const LoadingView(
        message: 'Chargement des utilisateurs…',
      ),
      error: (erreur, stack) => ErrorView(
        message: erreur is ApiException
            ? erreur.message
            : 'Impossible de charger les utilisateurs.',
        onRetry: () => ref.invalidate(utilisateursAdminProvider),
      ),
      data: (utilisateurs) {
        if (utilisateurs.isEmpty) {
          return const EmptyView(
            title: 'Aucun utilisateur',
            message: 'Aucun compte n’est enregistré.',
            icon: Icons.people_outline,
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(utilisateursAdminProvider),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            itemCount: utilisateurs.length,
            itemBuilder: (context, index) {
              return _UtilisateurCard(utilisateur: utilisateurs[index]);
            },
          ),
        );
      },
    );
  }
}

class _UtilisateurCard extends StatelessWidget {
  const _UtilisateurCard({required this.utilisateur});

  final UtilisateurGestion utilisateur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            _initiales(utilisateur.nom),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(utilisateur.nom),
        subtitle: Text(utilisateur.email),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Chip(
              label: Text(utilisateur.role.label),
              visualDensity: VisualDensity.compact,
            ),
            Text(
              utilisateur.actif ? 'Actif' : 'Désactivé',
              style: theme.textTheme.bodySmall?.copyWith(
                color: utilisateur.actif
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _initiales(String nom) {
    final morceaux = nom
        .trim()
        .split(RegExp(r'\s+'))
        .where((morceau) => morceau.isNotEmpty)
        .toList();
    if (morceaux.isEmpty) {
      return '?';
    }
    if (morceaux.length == 1) {
      return morceaux.first.substring(0, 1).toUpperCase();
    }
    return '${morceaux.first.substring(0, 1)}'
            '${morceaux.last.substring(0, 1)}'
        .toUpperCase();
  }
}

class _ArchivageAdminTab extends ConsumerStatefulWidget {
  const _ArchivageAdminTab();

  @override
  ConsumerState<_ArchivageAdminTab> createState() =>
      _ArchivageAdminTabState();
}

class _ArchivageAdminTabState extends ConsumerState<_ArchivageAdminTab> {
  ChoixArchivage _choix = ChoixArchivage.cloturer;
  bool _confirmation = false;
  bool _enCours = false;

  Future<void> _archiver(AnneeAcademique annee) async {
    if (!_confirmation || _enCours) {
      return;
    }

    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Archiver l’année ${annee.libelle} ?'),
        content: const Text(
          'Cette action est irréversible. Les tickets de l’année seront '
          'archivés et une nouvelle année active sera créée.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Archiver'),
          ),
        ],
      ),
    );

    if (confirme != true || !mounted) {
      return;
    }

    setState(() => _enCours = true);

    try {
      final resultat = await ref
          .read(adminRepositoryProvider)
          .archiver(_choix);

      ref.invalidate(previsualisationArchivageProvider);
      ref.invalidate(anneesProvider);
      ref.invalidate(ticketsControllerProvider);

      if (!mounted) {
        return;
      }

      setState(() => _confirmation = false);
      await showDialog<void>(
        context: context,
        builder: (context) => _ResultatArchivageDialog(resultat: resultat),
      );
    } on ApiException catch (erreur) {
      _message(erreur.message);
    } on Object {
      _message('Impossible d’archiver l’année. Réessayez.');
    } finally {
      if (mounted) {
        setState(() => _enCours = false);
      }
    }
  }

  void _message(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewAsync = ref.watch(previsualisationArchivageProvider);
    final anneesAsync = ref.watch(anneesProvider);
    final theme = Theme.of(context);

    return previewAsync.when(
      loading: () => const LoadingView(
        message: 'Préparation de l’archivage…',
      ),
      error: (erreur, stack) => ErrorView(
        message: erreur is ApiException
            ? erreur.message
            : 'Impossible de préparer l’archivage.',
        onRetry: () => ref.invalidate(previsualisationArchivageProvider),
      ),
      data: (preview) => RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(previsualisationArchivageProvider);
          ref.invalidate(anneesProvider);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Année active : ${preview.annee.libelle}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Chip(
                          label: const Text('Active'),
                          visualDensity: VisualDensity.compact,
                          backgroundColor:
                              theme.colorScheme.primaryContainer,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _LigneStatistique(
                      libelle: 'Tickets au total',
                      valeur: preview.totalTickets.toString(),
                    ),
                    _LigneStatistique(
                      libelle: 'Tickets clôturés',
                      valeur: preview.ticketsClotures.toString(),
                    ),
                    _LigneStatistique(
                      libelle: 'Tickets non clôturés',
                      valeur: preview.ticketsNonClotures.toString(),
                      couleur: theme.colorScheme.error,
                    ),
                    const Divider(height: 24),
                    Text(
                      'Nouvelle année : ${preview.nouvelleAnneeLibelle}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${DateFormatters.date(preview.nouvelleDateDebut)} → '
                      '${DateFormatters.date(preview.nouvelleDateFin)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Traitement des tickets non clôturés',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<ChoixArchivage>(
              segments: const [
                ButtonSegment<ChoixArchivage>(
                  value: ChoixArchivage.cloturer,
                  label: Text('Clôturer'),
                  icon: Icon(Icons.task_alt_rounded),
                ),
                ButtonSegment<ChoixArchivage>(
                  value: ChoixArchivage.reporter,
                  label: Text('Reporter'),
                  icon: Icon(Icons.redo_rounded),
                ),
              ],
              selected: {_choix},
              onSelectionChanged: _enCours
                  ? null
                  : (selection) {
                      setState(() => _choix = selection.first);
                    },
            ),
            const SizedBox(height: 8),
            Text(
              _choix == ChoixArchivage.cloturer
                  ? 'Les tickets non clôturés seront automatiquement '
                      'clôturés et archivés.'
                  : 'Les tickets non clôturés seront déplacés vers la '
                      'nouvelle année avec de nouvelles références.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              value: _confirmation,
              onChanged: _enCours
                  ? null
                  : (valeur) {
                      setState(() => _confirmation = valeur ?? false);
                    },
              title: const Text('Je confirme vouloir archiver cette année'),
              subtitle: const Text(
                'Cette action est irréversible. Les anciens tickets resteront '
                'consultables en lecture seule.',
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _confirmation && !_enCours
                  ? () => _archiver(preview.annee)
                  : null,
              icon: _enCours
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    )
                  : const Icon(Icons.inventory_2_outlined),
              label: Text(_enCours ? 'Archivage…' : 'Archiver l’année'),
            ),
            const SizedBox(height: 24),
            Text(
              'Historique des années',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            anneesAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (erreur, stack) => Row(
                children: [
                  const Expanded(
                    child: Text('Impossible de charger les années.'),
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(anneesProvider),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
              data: (annees) => Card(
                child: Column(
                  children: [
                    for (final annee in annees)
                      ListTile(
                        leading: const Icon(Icons.calendar_today_outlined),
                        title: Text(annee.libelle),
                        subtitle: Text(
                          '${DateFormatters.date(annee.dateDebut)} → '
                          '${DateFormatters.date(annee.dateFin)}',
                        ),
                        trailing: Chip(
                          label: Text(
                            annee.active
                                ? 'Active'
                                : annee.archivee
                                    ? 'Archivée'
                                    : 'Inactive',
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'L’export CSV et la consultation détaillée des années '
              'archivées restent disponibles sur le Web.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LigneStatistique extends StatelessWidget {
  const _LigneStatistique({
    required this.libelle,
    required this.valeur,
    this.couleur,
  });

  final String libelle;
  final String valeur;
  final Color? couleur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              libelle,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Text(
            valeur,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: couleur,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultatArchivageDialog extends StatelessWidget {
  const _ResultatArchivageDialog({required this.resultat});

  final ArchivageResult resultat;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Archivage terminé'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Année archivée : ${resultat.anneeArchivee.libelle}',
            ),
            Text(
              'Nouvelle année active : ${resultat.nouvelleAnnee.libelle}',
            ),
            const SizedBox(height: 12),
            Text('Tickets archivés : ${resultat.ticketsArchives}'),
            Text(
              'Tickets clôturés automatiquement : '
              '${resultat.ticketsCloturesAutomatiquement}',
            ),
            Text('Tickets reportés : ${resultat.ticketsReportes}'),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fermer'),
        ),
      ],
    );
  }
}
