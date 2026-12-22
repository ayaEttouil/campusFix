# CampusFix Mobile

Application mobile Android de gestion des demandes de dépannage du campus.
Elle consomme l'API REST Spring Boot CampusFix.

## État du projet

**Les étapes 1 à 9 sont terminées.**

- socle Flutter, thème Material 3 et architecture feature-first ;
- authentification JWT, stockage sécurisé et router avec gardes de rôle ;
- liste des demandes avec recherche, filtres et pagination infinie ;
- détail, historique et commentaires ;
- création et modification avec suggestion intelligente ;
- changement de statut et attribution d'agent ;
- tableau de bord avec graphiques `fl_chart` ;
- rapports adjoint/admin ;
- administration mobile : catégories, utilisateurs et archivage annuel ;
- tests, CI GitLab, signature et génération de l'APK.

## Versions

| Composant | Version |
|---|---|
| Flutter | 3.50.1 (channel stable) |
| Dart | 3.14.0 |
| Java (build Android) | JDK 17 ou supérieur |
| Android SDK | API compatible avec la configuration Flutter |
| versionName | `1.0.0` |
| versionCode | `1` |
| applicationId | `com.campusfix.mobile` |
| Nom affiché | `CampusFix` |

### Dépendances

| Package | Version | Usage |
|---|---|---|
| `material_ui` | 1.11.1 | Widgets Material 3 officiels Flutter |
| `cupertino_icons` | 2.0.0 | Icônes Cupertino disponibles pour les composants iOS |
| `flutter_riverpod` | 3.5.0 | Gestion d'état |
| `go_router` | 18.1.4 | Navigation et gardes de rôle |
| `dio` | 5.11.1 | Client HTTP et intercepteurs |
| `flutter_secure_storage` | 11.2.0 | Stockage sécurisé du JWT |
| `fl_chart` | 1.3.1 | Graphiques du tableau de bord |
| `jwt_decoder` | 2.0.1 | Lecture du rôle et de l'expiration JWT |
| `intl` | 0.20.3 | Dates et locale française |
| `mocktail` | 1.0.5 | Mocks des tests |

> Flutter 3.50 déprécie `package:flutter/material.dart` au profit du package
> officiel `material_ui`. Le projet utilise donc `material_ui` partout.

## Design system — étape 1

La refonte visuelle suit une identité universitaire contemporaine, en **thème
clair uniquement** :

- bleu universitaire `#1B3A8A`, accent doré `#C9A227`, fond `#F5F7FA` ;
- police **Inter** embarquée (`assets/fonts`, licence OFL incluse) ;
- jetons centralisés dans `lib/core/theme/` : couleurs, typographie, espacements,
  rayons, ombres, durées, icônes et transitions ;
- thème Material 3 sans ombres dures, cartes blanches à 16 px, champs et boutons
  arrondis, navigation translucide ;
- composants de base dans `lib/core/widgets/` : cartes, boutons, champs,
  pastilles de statut/priorité, avatars, listes groupées, squelettes shimmer,
  états vide/erreur, illustrations dessinées, dialogues, feuilles et snackbars ;
- aperçu visuel : `docs/screenshots/design-system-01.png` à
  `design-system-06.png`.

Tous les écrans métier — connexion, listes, détail, formulaires, tableaux de
bord, rapports, administration et profil — utilisent désormais ce socle. Les
captures complètes sont dans `docs/screenshots/refonte/`.

## Fonctionnalités

### Authentification

- connexion via `POST /api/auth/login` ;
- JWT conservé dans `flutter_secure_storage` ;
- profil restauré depuis les claims `uid`, `sub`, `nom`, `role` ;
- vérification de l'expiration au démarrage ;
- redirections par rôle et déconnexion ;
- suppression du jeton sur `401` et message « Session expirée ».

### Demandes

- navigation par rôle avec `NavigationBar` Material 3 ;
- liste, recherche avec debounce, filtres statut/priorité/catégorie ;
- pagination backend et chargement infini ;
- pull-to-refresh, états chargement/erreur/vide ;
- détail complet, créateur, agent, année académique, historique, commentaires ;
- ajout de commentaire et lecture seule pour un ticket clôturé ou archivé ;
- création et modification avec validation locale et erreurs serveur ;
- suggestion de catégorie/priorité après 600 ms, applicable en un clic ;
- changement de statut selon les transitions autorisées ;
- attribution/réattribution à un agent actif pour l'admin.

### Tableau de bord

- cartes total, non clôturés, clôturés, archivés et délai moyen ;
- graphique en barres par statut ;
- camembert par priorité ;
- répartition par catégorie ;
- statistiques globales pour ADJOINT/ADMIN ;
- statistiques locales calculées à partir des demandes visibles pour AGENT.

### Rapports

- ADJOINT : liste de ses rapports, création d'un brouillon pré-rempli avec les
  statistiques, modification, envoi avec confirmation ;
- ADMIN : liste de tous les rapports, consultation et marquage comme lu ;
- statuts `BROUILLON`, `ENVOYE`, `LU`.

### Administration

- catégories : ajout, renommage et suppression avec confirmation ;
- utilisateurs en lecture seule ;
- prévisualisation de l'archivage annuel ;
- choix `CLOTURER` ou `REPORTER` ;
- double confirmation et action irréversible ;
- résultat de l'archivage et historique des années.

L'export CSV et la consultation détaillée des années archivées restent
prioritairement disponibles sur le Web Angular.

## Architecture

```text
lib/
  main.dart
  app.dart
  core/
    config/       env.dart
    models/       enums partagés (rôles, statuts, priorités)
    network/      dio_client.dart, auth_interceptor.dart, api_client.dart,
                  api_exception.dart, token_storage.dart, session_events.dart
    router/       app_router.dart, role_shell.dart
    theme/        app_theme.dart
    utils/        validateurs, formateurs de dates
    widgets/      StatusChip, PriorityChip, ErrorView, LoadingView, EmptyView,
                  SectionPlaceholderScreen
  features/
    auth/
      data/         utilisateur.dart, auth_session.dart, auth_repository.dart
      application/  auth_state.dart, auth_providers.dart
      presentation/ splash_screen.dart, login_screen.dart
    tickets/
      data/         categorie.dart, ticket_resume.dart, ticket_detail.dart,
                    page_tickets.dart, historique_statut.dart,
                    ticket_suggestion.dart, transitions_ticket.dart,
                    tickets_repository.dart, categories_repository.dart
      application/  tickets_mode.dart, tickets_state.dart,
                    tickets_controller.dart, tickets_providers.dart
      presentation/ tickets_list_screen.dart, ticket_detail_screen.dart,
                    ticket_form_screen.dart, widgets/...
    comments/
      data/         commentaire.dart, comments_repository.dart
      application/  comments_providers.dart
      presentation/ widgets/commentaire_tile.dart
    dashboard/
      data/         statistiques_globales.dart, statistiques_repository.dart
      application/  dashboard_providers.dart
      presentation/ dashboard_screen.dart
    rapports/
      data/         rapport.dart, statut_rapport.dart, rapports_repository.dart
      application/  rapports_providers.dart
      presentation/ rapports_screen.dart, rapport_form_screen.dart,
                    widgets/...
    admin/
      data/         agents_repository.dart, admin_repository.dart,
                    utilisateur_gestion.dart, annee_academique.dart,
                    previsualisation_archivage.dart, archivage_result.dart
      application/  admin_providers.dart
      presentation/ admin_screen.dart
    profile/
      presentation/ profile_screen.dart
test/
  core/
  features/auth/
  features/tickets/
  features/dashboard/
  features/rapports/
  features/admin/
  widget_test.dart
docs/
  api-samples/      réponses JSON réelles du backend
  screenshots/      liste des captures à produire
```

## Prérequis

- Flutter 3.50.1 stable et Dart 3.14.0.
- Android SDK installé et licences acceptées.
- JDK 17+ pour les builds Android.
- Un émulateur Android ou un téléphone en mode développeur.
- L'API CampusFix démarrée et accessible.

## Configuration de l'API

L'URL par défaut cible l'émulateur Android :

```text
http://10.0.2.2:8080
```

Surcharge au build :

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080
```

Aucune adresse de production ni aucun secret n'est stocké dans le dépôt.
Le HTTP en clair est autorisé uniquement dans le manifeste Android de debug.
Le build release n'autorise pas le trafic en clair.

## Démarrage rapide

### Backend de démonstration

```cmd
cd C:\Users\ayaet\campusFix\backend_campusfix
run-demo.bat
```

Attendre `Started CampusFixApplication`.

### Application Android

```cmd
cd C:\Users\ayaet\campusFix\mobile_campusfix
run-android.bat
```

Le script lance l'émulateur à froid si nécessaire, attend Android, vérifie le
backend et exécute `flutter run`.

Variantes :

```cmd
run-android.bat -EmulatorId Pixel_9_2
run-android.bat -WipeData
run-android.bat -NoLaunch -AdbReverse
run-android.bat -NoLaunch -ApiBaseUrl http://192.168.1.10:8080
```

### Aperçu web sans émulateur

```cmd
cd C:\Users\ayaet\campusFix\mobile_campusfix
run-web.bat
```

- URL : `http://localhost:4200`
- API : `http://localhost:8080`
- Le port 4200 correspond à l'origine CORS autorisée par le backend.

Arrêt du serveur web :

```cmd
stop-web.bat
```

### Comptes de démonstration

| Email | Rôle | Mot de passe |
|---|---|---|
| `admin@campusfix.ma` | ADMIN | `CampusFix2026!` |
| `adjoint@campusfix.ma` | ADJOINT | `CampusFix2026!` |
| `adjoint2@campusfix.ma` | ADJOINT | `CampusFix2026!` |
| `agent@campusfix.ma` | AGENT | `CampusFix2026!` |
| `agent.reseau@campusfix.ma` | AGENT | `CampusFix2026!` |
| `agent.materiel@campusfix.ma` | AGENT | `CampusFix2026!` |
| `agent.salle@campusfix.ma` | AGENT | `CampusFix2026!` |
| `user@campusfix.ma` | USER | `CampusFix2026!` |
| `etudiant2@campusfix.ma` | USER | `CampusFix2026!` |
| `etudiant3@campusfix.ma` | USER | `CampusFix2026!` |
| `etudiant4@campusfix.ma` | USER | `CampusFix2026!` |

`run-demo.bat` active aussi le jeu de données enrichi : **40 tickets** répartis
sur toutes les catégories, statuts et priorités, avec historiques, commentaires
et **6 rapports**. Les captures web de démonstration sont dans
`docs/screenshots/`.

Le mot de passe est remplaçable par `INIT_DEMO_PASSWORD` côté backend.

## Contrat API réel

Les échantillons JSON sont dans `docs/api-samples/`.

| Méthode | Route | Usage |
|---|---|---|
| POST | `/api/auth/login` | Connexion |
| GET | `/api/tickets` | Liste filtrée/paginée |
| POST | `/api/tickets` | Création |
| GET | `/api/tickets/{id}` | Détail + historique + commentaires |
| PUT | `/api/tickets/{id}` | Modification |
| PATCH | `/api/tickets/{id}/statut` | Changement de statut |
| PATCH | `/api/tickets/{id}/assignation` | Attribution agent |
| POST | `/api/tickets/{id}/commentaires` | Commentaire |
| POST | `/api/tickets/suggestion` | Suggestion catégorie/priorité |
| GET | `/api/categories` | Catégories |
| POST/PUT/DELETE | `/api/categories...` | Gestion admin |
| GET | `/api/agents` | Agents actifs |
| GET | `/api/utilisateurs` | Utilisateurs (admin) |
| GET | `/api/statistiques/globales` | Statistiques globales |
| GET | `/api/statistiques/agents` | Statistiques agents |
| GET/POST/PUT | `/api/rapports...` | Rapports |
| PATCH | `/api/rapports/{id}/envoyer` | Envoi brouillon |
| PATCH | `/api/rapports/{id}/lu` | Marquer lu |
| GET | `/api/annees` | Années |
| GET | `/api/annees/archivage/previsualisation` | Prévisualisation |
| POST | `/api/annees/archiver` | Archivage |
| GET | `/api/annees/{id}/export` | CSV (Web) |

La liste paginée utilise `contenu`, `page`, `taille`, `totalElements`,
`totalPages`, `premiere`, `derniere`.

## Qualité et tests

```bash
flutter analyze
flutter test
```

**93 tests passent actuellement.** Ils couvrent les modèles JSON, les erreurs
API, les validateurs, les dates, l'authentification, les transitions, la
pagination, les formulaires, le tableau de bord et les écrans principaux.

## Génération de l'APK

### Debug

```bash
flutter build apk --debug
```

```text
build/app/outputs/flutter-apk/app-debug.apk
```

### Release

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=https://api.example.com
```

```text
build/app/outputs/flutter-apk/app-release.apk
```

Sans `android/key.properties`, le build release utilise temporairement la clé
debug pour permettre la vérification locale. **Ne pas publier cet APK.**

### Signature de production

Le keystore et les mots de passe restent hors du dépôt.

```bash
keytool -genkeypair -v \
  -keystore android/app/campusfix-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias campusfix
```

Créer `android/key.properties` à partir de
`android/key.properties.example` :

```properties
storePassword=...
keyPassword=...
keyAlias=campusfix
storeFile=campusfix-release.jks
```

`android/key.properties`, `*.jks` et `*.keystore` sont ignorés par Git.

### CI GitLab

Le fichier `.gitlab-ci.yml` :

- `flutter pub get` ;
- `flutter analyze` ;
- `flutter test` ;
- décodage du keystore depuis `KEYSTORE_BASE64` ;
- `flutter build apk --release` avec `API_BASE_URL` ;
- APK en artefact.

Variables CI/CD à définir :

| Variable | Description |
|---|---|
| `API_BASE_URL` | URL HTTPS de l'API |
| `KEYSTORE_BASE64` | keystore `.jks` encodé en base64 |
| `KEYSTORE_PASSWORD` | mot de passe du keystore |
| `KEY_PASSWORD` | mot de passe de la clé |
| `KEY_ALIAS` | alias de la clé |

Encodage PowerShell :

```powershell
[Convert]::ToBase64String(
  [IO.File]::ReadAllBytes('android/app/campusfix-release.jks')
)
```

Si le dépôt GitLab contient le backend et le mobile, ajouter
`cd mobile_campusfix` dans les scripts et préfixer le chemin de l'artefact.

## Captures d'écran à produire

La liste détaillée est dans `docs/screenshots/README.md`.

Résumé :

- authentification : splash, connexion, erreur, session expirée ;
- USER : liste, filtres, vide, détail, commentaires, création, suggestion,
  modification, profil ;
- AGENT : mes demandes, attribuées, tableau de bord, changement de statut ;
- ADJOINT : tableau de bord, rapports, formulaire pré-rempli, envoi, profil ;
- ADMIN : demandes, tableau de bord, rapports, lecture, catégories,
  utilisateurs, prévisualisation d'archivage, confirmation, succès, profil ;
- une capture par rôle et par écran, en 1080 × 2400 ou ratio équivalent.

## Sécurité

- JWT dans `flutter_secure_storage`, jamais dans `SharedPreferences`.
- Aucun jeton ni mot de passe journalisé.
- HTTP en clair uniquement en debug.
- Release avec HTTPS obligatoire.
- Keystore et secrets uniquement en local ou dans les variables CI/CD.
- Le backend reste l'autorité sur les droits et les transitions.

## Limites connues

- Le backend ne permet pas de rouvrir un ticket clôturé : `CLOTUREE` est
  terminal.
- L'export CSV et la consultation détaillée des années archivées restent
  prioritaires sur le Web.
- Le tableau de bord AGENT est calculé localement à partir des demandes
  visibles, le backend n'exposant pas de statistiques agent à ce rôle.

## Dépannage

| Problème | Solution |
|---|---|
| `flutter` non reconnu | Utiliser `C:\Users\ayaet\flutter\bin\flutter.bat` ou ajouter Flutter au PATH |
| Émulateur lent/bloqué | Utiliser `run-web.bat` ou un téléphone physique |
| Ancienne application affichée | `run-android.bat -WipeData` |
| Backend non joignable | Lancer `backend_campusfix\run-demo.bat` |
| CORS en web | Utiliser `http://localhost:4200` |
| Session expirée | Se reconnecter ; le jeton de test dure 1 h |
| `Cannot load driver class: org.h2.Driver` | Utiliser `run-demo.bat` (profil test + H2) |
