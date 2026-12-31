# CampusFix — Gestion des demandes de dépannage du campus

**CampusFix** est une plateforme de gestion des demandes de dépannage destinée à un campus universitaire : les étudiants et le personnel signalent une panne depuis une application **Flutter** (Android / Web), les agents techniques suivent et traitent les demandes, et les responsables pilotent l’activité depuis des tableaux de bord.

Le projet comprend une **API REST Spring Boot** sécurisée par JWT, une base **PostgreSQL** versionnée par Flyway, une application **Flutter** Material 3, une **console web Angular** (maquette / architecture cible) et une chaîne **DevOps** autour de trois machines virtuelles (GitLab, build, production).

> Projet académique réalisé par **Aya Et-touil** et **Zineb BENNANI GABSI** — Université Euromed de Fès / EIDIA.
> Modules : *Advanced Mobile Development* (encadrant : OUANAN Mohammed) et *Web and Mobile DevOps* (encadrant : EL ABDERRAHMANI Abdellatif).

---

## Aperçu de l’application

### Connexion, création et suivi des demandes

| Connexion | Nouvelle demande | Mes demandes |
|---|---|---|
| <img src="mobile_campusfix/docs/screenshots/refonte/01-login.png" width="220" alt="Écran de connexion CampusFix"> | <img src="mobile_campusfix/docs/screenshots/refonte/10-ticket-form.png" width="220" alt="Formulaire de nouvelle demande"> | <img src="mobile_campusfix/docs/screenshots/refonte/18-user-demandes.png" width="220" alt="Liste mes demandes"> |
| Authentification JWT | Création d’une demande avec suggestion de catégorie et priorité | Suivi du statut des demandes de l’utilisateur |

### Détail, traitement agent et pilotage

| Détail & actions | Demandes attribuées (agent) | Tableau de bord |
|---|---|---|
| <img src="mobile_campusfix/docs/screenshots/refonte/04-admin-ticket-detail.png" width="220" alt="Détail d’une demande"> | <img src="mobile_campusfix/docs/screenshots/refonte/11-agent-attribuees.png" width="220" alt="Demandes attribuées à un agent"> | <img src="mobile_campusfix/docs/screenshots/refonte/03-admin-dashboard.png" width="220" alt="Tableau de bord CampusFix"> |
| Statut, historique, commentaires et actions selon le rôle | Demandes confiées à l’agent et changement de statut | Indicateurs, répartition par statut et priorité |

### Rapports, archivage et tableau de bord agent

| Rapports | Archivage annuel | Tableau de bord agent |
|---|---|---|
| <img src="mobile_campusfix/docs/screenshots/refonte/05-admin-rapports.png" width="220" alt="Écran des rapports"> | <img src="mobile_campusfix/docs/screenshots/refonte/08-admin-archivage.png" width="220" alt="Écran archivage annuel"> | <img src="mobile_campusfix/docs/screenshots/refonte/12-agent-dashboard.png" width="220" alt="Tableau de bord agent"> |
| Bilans rédigés et envoyés par les adjoints | Prévisualisation et archivage de l’année académique | Indicateurs du périmètre de l’agent |

📸 **Toutes les captures (19 écrans)** : [`mobile_campusfix/docs/screenshots/refonte/`](mobile_campusfix/docs/screenshots/refonte/)

### Console web Angular — maquette / architecture cible

<img src="docs/presentation/assets/img/angular-admin.png" width="760" alt="Maquette de la console d’administration Angular CampusFix">

---

## Fonctionnalités principales

- **Authentification & rôles** : JWT, BCrypt, comptes `USER`, `AGENT`, `ADJOINT`, `ADMIN`.
- **Demandes de dépannage** : création avec référence unique `CF-AAAA-0001`, catégorie, priorité, suggestion automatique, filtres, recherche, pagination.
- **Cycle de vie** : `NOUVELLE → EN_COURS → EN_ATTENTE → CLOTUREE`, historique horodaté et commentaires.
- **Agent** : demandes attribuées, traitement et changement de statut, tableau de bord.
- **Adjoint** : statistiques globales et par agent, rédaction et envoi de rapports.
- **Administrateur** : utilisateurs, catégories, tickets, rapports, archivage annuel transactionnel et export CSV.
- **Console Angular (maquette / cible)** : tableau de bord consolidé, CRUD complet, archivage, export CSV, JWT + guards.

## Stack technique

| Couche | Technologies |
|---|---|
| Mobile / Web | Flutter 3.50, Dart 3.14, Riverpod, go_router, Dio, Material 3 |
| Backend | Java 17, Spring Boot 3.5.9, Spring Web, Spring Security + JWT, Spring Data JPA, Bean Validation, Springdoc OpenAPI |
| Base de données | PostgreSQL 16, Flyway (`V1__schema_initial.sql`), H2 pour les tests |
| Console web | Angular 19, TypeScript, RxJS, Angular Material 3 — **maquette / architecture cible** |
| Tests | JUnit 5, MockMvc, H2 — **65 tests backend** ; Flutter — **93 tests** |
| DevOps | GitLab CI/CD, GitLab Runner `shell`, 3 VM Ubuntu 24.04.5, Nginx, systemd, UFW, SSH par clé |

## Architecture DevOps (3 VM)

| VM | Rôle |
|---|---|
| `gitlab-vm` | Dépôt Git, pipelines, variables CI/CD protégées |
| `build-vm` | Runner shell : build et tests JAR, Flutter Web/APK, console Angular (cible) |
| `prod-vm` | Nginx, Spring Boot en systemd, PostgreSQL local, UFW |

Le pipeline suit les étapes **push → build → test → artefacts → déploiement manuel** vers `prod-vm`. L’application Flutter Web est servie à la racine, l’API sous `/api`, l’APK sous `/apk/campusfix.apk` et la console Angular sous `/admin` (cible).

## Structure du dépôt

```text
campusFix/
├── backend_campusfix/          API Spring Boot, tests, déploiement systemd
├── mobile_campusfix/           Application Flutter + captures (docs/screenshots)
├── deploy/                     Scripts et configuration Nginx de déploiement
└── docs/
    ├── presentation/           Présentation HTML et assets
    ├── presentations_livrees/  Présentations PPTX + versions HTML complètes
    ├── rapport/                Rapport LaTeX et PDF (71 pages)
    ├── rapport_word/           Rapport Word et PDF (45 pages)
    └── Guide_Oral_CampusFix_DevOps.pdf
```

## Démarrage rapide

### 1. Backend en mode démonstration (H2)

```cmd
cd backend_campusfix
run-demo.bat
```

- API : `http://localhost:8080`
- Swagger UI : `http://localhost:8080/swagger-ui.html`

### 2. Application Flutter

```cmd
cd mobile_campusfix
run-web.bat       :: aperçu web sur http://localhost:4200
run-android.bat   :: émulateur ou téléphone Android
```

### Comptes de démonstration

Mot de passe commun : `CampusFix2026!`

| Email | Rôle |
|---|---|
| `admin@campusfix.ma` | ADMIN |
| `adjoint@campusfix.ma` | ADJOINT |
| `agent@campusfix.ma` | AGENT |
| `user@campusfix.ma` | USER |

Comptes supplémentaires : `adjoint2@campusfix.ma`, `agent.reseau@campusfix.ma`, `agent.materiel@campusfix.ma`, `agent.salle@campusfix.ma`, `etudiant2@campusfix.ma` à `etudiant4@campusfix.ma`.

## Nouveau jeu de données après archivage

En complément du jeu classique (`app.initial-data.seed-sample-data=true`), un second seeder permet d’alimenter une nouvelle année académique active alors que les anciens tickets sont archivés :

```bash
APP_INITIAL_DATA_ENABLED=true
APP_INITIAL_DATA_SEED_NEW_DATASET=true
APP_INITIAL_DATA_MOT_DE_PASSE_DEMO=CampusFix2026!
```

`NouveauJeuDonneesInitializer` ajoute **30 demandes** dans l’année active : **20 clôturées**, 5 en cours, 3 en attente et 2 nouvelles, avec historiques, commentaires et dates cohérents. Il est idempotent et ne modifie jamais les années archivées.

## Tests

```cmd
cd backend_campusfix
mvnw.cmd test                 :: 65 tests backend

cd ..\mobile_campusfix
flutter test                  :: 93 tests Flutter
flutter analyze
```

## Livrables et documentation

- **Présentation « Mobile et backend »** — [PPTX](docs/presentations_livrees/CampusFix_presentation_mobile_backend.pptx) · [HTML complet](docs/presentations_livrees/CampusFix_presentation_mobile_backend.html)
- **Présentation « Vue complète »** — [PPTX](docs/presentations_livrees/CampusFix_presentation_complete.pptx) · [HTML complet](docs/presentations_livrees/CampusFix_presentation_complete.html)
- **Rapport LaTeX (version complète)** — [PDF](docs/rapport/rapport_campusfix.pdf) · [README](docs/rapport/README.md)
- **Rapport Word** — [DOCX](docs/rapport_word/Rapport_CampusFix_Aya_Et-touil.docx) · [PDF](docs/rapport_word/Rapport_CampusFix_Aya_Et-touil.pdf)
- **Guide oral DevOps** — [PDF](docs/Guide_Oral_CampusFix_DevOps.pdf)
- **Documentation backend** — [backend_campusfix/README.md](backend_campusfix/README.md)
- **Documentation mobile** — [mobile_campusfix/README.md](mobile_campusfix/README.md)
- **Captures d’écran** — [mobile_campusfix/docs/screenshots/refonte/](mobile_campusfix/docs/screenshots/refonte/)

Les présentations HTML sont autonomes (images et polices intégrées) : ouvrir le fichier dans un navigateur, naviguer avec `←` / `→`, afficher les notes avec `N` et passer en plein écran avec `F`.
