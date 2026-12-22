# Captures d’écran — CampusFix Mobile

Cette liste sert de preuve de réalisation. Capturer chaque écran sur un
émulateur ou un téléphone Android, en 1080 × 2400 environ, puis déposer les
fichiers dans ce dossier.

## Convention de nommage

```text
<role>-<ecran>-<numero>.png
```

Exemples : `user-liste-01.png`, `admin-archivage-03.png`.

## Authentification

- [ ] `auth-splash-01.png` — écran de démarrage.
- [ ] `auth-login-01.png` — formulaire de connexion vide.
- [ ] `auth-login-02.png` — erreur de validation locale.
- [ ] `auth-login-03.png` — identifiants incorrects.
- [ ] `auth-session-expiree-01.png` — bandeau de session expirée.

## USER

- [ ] `user-liste-01.png` — liste des demandes.
- [ ] `user-liste-02.png` — état vide.
- [ ] `user-filtres-01.png` — bottom sheet des filtres.
- [ ] `user-detail-01.png` — en-tête et description.
- [ ] `user-detail-02.png` — historique et commentaires.
- [ ] `user-creation-01.png` — formulaire vierge.
- [ ] `user-suggestion-01.png` — suggestion intelligente affichée.
- [ ] `user-modification-01.png` — formulaire de modification.
- [ ] `user-profil-01.png` — profil et déconnexion.

## AGENT

- [ ] `agent-liste-01.png` — Mes demandes.
- [ ] `agent-attribuees-01.png` — Demandes attribuées.
- [ ] `agent-dashboard-01.png` — tableau de bord et graphiques.
- [ ] `agent-statut-01.png` — choix des transitions de statut.
- [ ] `agent-detail-01.png` — détail d’un ticket assigné.
- [ ] `agent-profil-01.png` — profil.

## ADJOINT

- [ ] `adjoint-dashboard-01.png` — statistiques globales.
- [ ] `adjoint-rapports-01.png` — liste des rapports.
- [ ] `adjoint-rapport-creation-01.png` — formulaire pré-rempli.
- [ ] `adjoint-rapport-envoi-01.png` — confirmation d’envoi.
- [ ] `adjoint-rapport-envoye-01.png` — rapport au statut ENVOYE.
- [ ] `adjoint-profil-01.png` — profil.

## ADMIN

- [ ] `admin-demandes-01.png` — toutes les demandes.
- [ ] `admin-dashboard-01.png` — tableau de bord.
- [ ] `admin-rapports-01.png` — tous les rapports.
- [ ] `admin-rapport-detail-01.png` — lecture d’un rapport.
- [ ] `admin-rapport-lu-01.png` — rapport marqué LU.
- [ ] `admin-categories-01.png` — liste des catégories.
- [ ] `admin-categorie-dialogue-01.png` — ajout/renommage.
- [ ] `admin-utilisateurs-01.png` — utilisateurs en lecture seule.
- [ ] `admin-archivage-01.png` — prévisualisation.
- [ ] `admin-archivage-02.png` — choix CLOTURER/REPORTER et confirmation.
- [ ] `admin-archivage-03.png` — dialogue irréversible.
- [ ] `admin-archivage-04.png` — résultat de l’archivage.
- [ ] `admin-annees-01.png` — historique des années.
- [ ] `admin-profil-01.png` — profil.

## Preuves complémentaires

- [x] `web-login-01.png` — aperçu web de la connexion.
- [ ] `apk-installation-01.png` — APK installé sur l’émulateur.
- [ ] `apk-version-01.png` — version `1.0.0` et applicationId
      `com.campusfix.mobile`.

## Refonte UI — tous les écrans

Captures générées avec la base H2 de `run-demo.bat` (40 tickets, 11 comptes,
6 rapports) après application du design system à l’ensemble de l’application.

| Fichier | Écran |
|---|---|
| `refonte/01-login.png` | Connexion |
| `refonte/02-admin-demandes.png` | Toutes les demandes (ADMIN) |
| `refonte/03-admin-dashboard.png` | Tableau de bord admin |
| `refonte/04-admin-ticket-detail.png` | Détail d’une demande |
| `refonte/05-admin-rapports.png` | Tous les rapports |
| `refonte/06-admin-categories.png` | Administration — catégories |
| `refonte/07-admin-utilisateurs.png` | Administration — utilisateurs |
| `refonte/08-admin-archivage.png` | Administration — archivage |
| `refonte/09-admin-profil.png` | Profil admin |
| `refonte/10-ticket-form.png` | Formulaire de demande |
| `refonte/11-agent-attribuees.png` | Demandes attribuées (AGENT) |
| `refonte/12-agent-dashboard.png` | Tableau de bord agent |
| `refonte/13-adjoint-dashboard.png` | Tableau de bord adjoint |
| `refonte/14-adjoint-rapports.png` | Rapports de l’adjoint |
| `refonte/15-adjoint-rapport-detail.png` | Détail d’un rapport |
| `refonte/16-rapport-form.png` | Formulaire de rapport |
| `refonte/17-adjoint-profil.png` | Profil adjoint |
| `refonte/18-user-demandes.png` | Mes demandes (USER) |
| `refonte/19-user-form.png` | Formulaire USER |

## Aperçu web antérieur (avant refonte)

Captures conservées pour l’historique.

| Fichier | Écran |
|---|---|
| `web-login-02.png` | Connexion |
| `web-user-demandes-01.png` | Mes demandes (USER) |
| `web-agent-attribuees-01.png` | Demandes attribuées (AGENT) |
| `web-agent-dashboard-01.png` | Tableau de bord agent |
| `web-adjoint-dashboard-01.png` | Tableau de bord adjoint |
| `web-adjoint-rapports-01.png` | Rapports de l’adjoint |
| `web-admin-demandes-01.png` | Toutes les demandes (ADMIN) |
| `web-admin-dashboard-01.png` | Tableau de bord admin |
| `web-admin-ticket-detail-01.png` | Détail d’un ticket avec historique |
| `web-admin-rapports-01.png` | Tous les rapports |
| `web-admin-administration-01.png` | Catégories, utilisateurs, archivage |

## Design system — étape 1

Aperçu généré depuis `lib/design_preview.dart` avec les jetons et composants
définitifs de l'étape 1.

- [x] `design-system-01.png` — marque, couleurs, typographie, boutons.
- [x] `design-system-02.png` — champs, statuts, priorités, carte de demande.
- [x] `design-system-03.png` — liste groupée, illustrations.
- [x] `design-system-04.png` — état vide et état d'erreur.
- [x] `design-system-05.png` — squelettes de chargement.
- [x] `design-system-06.png` — bas de l'aperçu.
