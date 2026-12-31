# CampusFix — Backend

API REST de gestion des demandes de dépannage du campus. Elle couvre
l'authentification JWT, les tickets, les commentaires, les catégories, les
utilisateurs, les statistiques, les rapports des adjoints et l'archivage annuel.

## Sommaire

- [Stack et versions](#stack-et-versions)
- [Architecture](#architecture)
- [Prérequis](#prérequis)
- [Configuration](#configuration)
- [Base de données](#base-de-données)
- [Lancement](#lancement)
- [Documentation OpenAPI](#documentation-openapi)
- [API](#api)
- [Tests](#tests)
- [Déploiement production avec systemd](#déploiement-production-avec-systemd)
- [Sécurité](#sécurité)
- [Dépannage](#dépannage)

## Stack et versions

| Composant | Version |
|---|---|
| Java | 17 |
| Spring Boot | 3.5.9 |
| Maven | Wrapper Maven inclus (`mvnw`) |
| PostgreSQL | 14 ou supérieur |
| H2 | Tests uniquement |
| Flyway | Migrations `V1__schema_initial.sql` |
| JWT (jjwt) | 0.12.6 |
| Springdoc OpenAPI | 2.8.17 |
| JUnit / Mockito / MockMvc | Spring Boot Test |

## Architecture

```text
src/main/java/com/campusfix/
  config/        configuration OpenAPI et données initiales
  controller/    endpoints REST
  dto/           objets d'entrée/sortie
  exception/     exceptions métier et gestionnaire global
  model/         entités JPA et enums
  repository/    repositories Spring Data JPA
  security/      JWT, filtre, configuration Spring Security
  service/       règles métier
src/main/resources/
  db/migration/  migrations Flyway
  application*.yml
src/test/java/com/campusfix/
  tests d'intégration MockMvc et tests unitaires
deploy/
  campusfix-backend.service
  campusfix.env.example
```

L'héritage des utilisateurs utilise une table unique `users` avec un
discriminateur `role` (`USER`, `AGENT`, `ADJOINT`, `ADMIN`). Les rôles élevés
conservent les droits de base d'un utilisateur.

## Prérequis

- JDK 17 ou supérieur (`java -version`).
- PostgreSQL 14+ en local ou distant.
- Aucun Maven global nécessaire : le wrapper `./mvnw` est fourni.
- Pour les tests, aucune instance PostgreSQL n'est nécessaire : le profil
  `test` utilise H2 en mémoire.

## Configuration

Les secrets et paramètres sensibles sont lus depuis l'environnement. Aucun
secret réel ne doit être commité.

| Variable | Obligatoire | Description | Exemple |
|---|---|---|---|
| `DB_URL` | Oui en prod | URL JDBC PostgreSQL | `jdbc:postgresql://localhost:5432/campusfix` |
| `DB_USER` | Oui en prod | Utilisateur PostgreSQL | `campusfix` |
| `DB_PASSWORD` | Oui en prod | Mot de passe PostgreSQL | valeur forte |
| `JWT_SECRET` | Oui | Secret brut de signature JWT, **32 caractères minimum** | sortie de `openssl rand -base64 48` |
| `JWT_EXPIRATION_MS` | Non | Durée du jeton en ms | `86400000` (24 h) |
| `SERVER_PORT` | Non | Port HTTP | `8080` |
| `CORS_ALLOWED_ORIGINS` | Oui en prod | Origines autorisées, séparées par des virgules | `https://campusfix.example.com` |
| `INIT_DEMO_PASSWORD` | Non | Mot de passe des comptes de démonstration en dev | valeur de développement |

### Profils

| Profil | Usage | Base | Flyway | `ddl-auto` |
|---|---|---|---|---|
| `dev` (défaut) | Développement local | PostgreSQL | Activé | `validate` |
| `test` | Tests automatisés | H2 mémoire | Désactivé | `create-drop` |
| `prod` | Production | PostgreSQL | Activé | `validate` |

En développement, `app.initial-data.enabled=true` crée de façon idempotente :

- `admin@campusfix.ma` — rôle `ADMIN`
- `adjoint@campusfix.ma` — rôle `ADJOINT`
- `agent@campusfix.ma` — rôle `AGENT`
- `user@campusfix.ma` — rôle `USER`
- catégories Réseau, Matériel, Compte, Salle, Autre
- année académique `2026-2027` active

Le mot de passe par défaut de ces comptes est `CampusFix2026!` et peut être
remplacé par `INIT_DEMO_PASSWORD`. **Ne jamais activer ces données en production.**

### Jeu de données enrichi

Avec `app.initial-data.seed-sample-data=true` (activé par `run-demo.bat` et
`application-dev.yml`), le backend ajoute :

- 7 comptes supplémentaires : `adjoint2@campusfix.ma`,
  `agent.reseau@campusfix.ma`, `agent.materiel@campusfix.ma`,
  `agent.salle@campusfix.ma`, `etudiant2@campusfix.ma`,
  `etudiant3@campusfix.ma`, `etudiant4@campusfix.ma` ;
- **40 tickets** répartis sur les statuts, priorités et catégories, avec des
  dates étalées sur l'année académique ;
- des historiques de statut et des commentaires réalistes ;
- **6 rapports** couvrant les statuts `BROUILLON`, `ENVOYE` et `LU`.

Le seed est idempotent : si des tickets existent déjà, il ne les duplique pas.
Pour repartir d'une base H2 propre, il suffit de redémarrer `run-demo.bat`.

### Nouveau jeu de données (après archivage)

Pour une démonstration sur une nouvelle année académique active, alors que les
tickets des années précédentes sont archivés, activer :

```bash
APP_INITIAL_DATA_ENABLED=true
APP_INITIAL_DATA_SEED_NEW_DATASET=true
APP_INITIAL_DATA_MOT_DE_PASSE_DEMO=CampusFix2026!
```

Le composant `NouveauJeuDonneesInitializer` ajoute **30 demandes** dans
l'année active uniquement : **20 clôturées**, 5 en cours, 3 en attente et
2 nouvelles, avec historiques, commentaires et dates cohérentes. Il ne touche
jamais aux tickets archivés. Le seed est idempotent : si l'année active contient
déjà des tickets, il ne fait rien. Laisser `app.initial-data.seed-sample-data`
à `false` pour ne pas créer les 40 tickets du jeu de démonstration classique.

## Base de données

Créer l'utilisateur et la base PostgreSQL :

```sql
CREATE USER campusfix WITH PASSWORD 'mot-de-passe-fort';
CREATE DATABASE campusfix OWNER campusfix;
```

Au démarrage avec le profil `dev` ou `prod`, Flyway applique automatiquement
les migrations. Hibernate valide ensuite le schéma (`ddl-auto=validate`) : il
ne modifie jamais la structure.

## Lancement

### Développement

```bash
# Linux / macOS
export DB_URL='jdbc:postgresql://localhost:5432/campusfix'
export DB_USER='campusfix'
export DB_PASSWORD='mot-de-passe-fort'
export JWT_SECRET='remplacer-par-un-secret-de-32-caracteres-minimum'
./mvnw spring-boot:run
```

```powershell
# Windows PowerShell
$env:DB_URL = 'jdbc:postgresql://localhost:5432/campusfix'
$env:DB_USER = 'campusfix'
$env:DB_PASSWORD = 'mot-de-passe-fort'
$env:JWT_SECRET = 'remplacer-par-un-secret-de-32-caracteres-minimum'
.\mvnw.cmd spring-boot:run
```

L'API écoute par défaut sur `http://localhost:8080`.

### Paquet exécutable

```bash
./mvnw clean package
java -jar target/campusfix-backend-1.0.0.jar --spring.profiles.active=prod
```

### Tests

```bash
./mvnw test
```

Le profil `test` est activé automatiquement par les tests (`@ActiveProfiles("test")`).
Aucune base PostgreSQL n'est requise.

## Documentation OpenAPI

| URL | Description |
|---|---|
| `http://localhost:8080/swagger-ui.html` | Interface Swagger UI |
| `http://localhost:8080/v3/api-docs` | Document OpenAPI JSON |

Dans Swagger UI, cliquer sur **Authorize** et saisir uniquement le jeton JWT
retourné par `POST /api/auth/login` (sans le préfixe `Bearer `).

## API

Toutes les routes sauf `POST /api/auth/login` exigent l'en-tête
`Authorization: Bearer <jeton>`.

### Authentification

| Méthode | Route | Rôles | Usage |
|---|---|---|---|
| POST | `/api/auth/login` | Public | Connexion, retourne le JWT et le profil |

### Tickets

| Méthode | Route | Rôles | Usage |
|---|---|---|---|
| POST | `/api/tickets` | Connecté | Créer une demande |
| GET | `/api/tickets` | Connecté | Lister avec filtres et pagination |
| GET | `/api/tickets/{id}` | Connecté selon visibilité | Détail, historique, commentaires |
| PUT | `/api/tickets/{id}` | Créateur ou gestionnaire | Modifier |
| DELETE | `/api/tickets/{id}` | Créateur (`NOUVELLE`) ou admin | Supprimer |
| PATCH | `/api/tickets/{id}/statut` | Agent assigné, adjoint, admin | Changer le statut |
| PATCH | `/api/tickets/{id}/agent` | Adjoint, admin | Assigner un agent |
| POST | `/api/tickets/{id}/comments` | Connecté selon visibilité | Ajouter un commentaire |
| POST | `/api/tickets/suggestion` | Connecté | Suggérer catégorie et priorité |

Filtres de liste : `statut`, `priorite`, `categorieId`, `archive`, `recherche`,
`page`, `taille`, `tri`, `direction`.

### Catégories et agents

| Méthode | Route | Rôles |
|---|---|---|
| GET | `/api/categories` | Connecté |
| GET | `/api/categories/{id}` | Connecté |
| POST / PUT / DELETE | `/api/categories[/{id}]` | Admin |
| GET | `/api/agents` | Adjoint, admin |

### Utilisateurs

| Méthode | Route | Rôles |
|---|---|---|
| GET | `/api/utilisateurs` | Admin |
| GET | `/api/utilisateurs/{id}` | Admin |
| POST | `/api/utilisateurs` | Admin |
| PUT | `/api/utilisateurs/{id}` | Admin |
| PATCH | `/api/utilisateurs/{id}/statut` | Admin |
| PATCH | `/api/utilisateurs/{id}/mot-de-passe` | Admin |

### Statistiques

| Méthode | Route | Rôles |
|---|---|---|
| GET | `/api/statistiques` ou `/api/statistiques/globales` | Adjoint, admin |
| GET | `/api/statistiques/agents` | Adjoint, admin |

### Rapports

| Méthode | Route | Rôles |
|---|---|---|
| GET | `/api/rapports` | Adjoint (les siens), admin (tous) |
| GET | `/api/rapports/{id}` | Auteur ou admin |
| POST | `/api/rapports` | Adjoint (crée un brouillon) |
| PUT | `/api/rapports/{id}` | Auteur, brouillon uniquement |
| DELETE | `/api/rapports/{id}` | Auteur, brouillon uniquement |
| PATCH | `/api/rapports/{id}/envoyer` | Auteur, brouillon uniquement |
| PATCH | `/api/rapports/{id}/lu` | Admin |

### Années académiques et archivage

| Méthode | Route | Rôles |
|---|---|---|
| GET | `/api/annees` | Admin |
| GET | `/api/annees/archivage/previsualisation` | Admin |
| POST | `/api/annees/archiver` | Admin |
| GET | `/api/annees/{id}/tickets` | Admin |
| GET | `/api/annees/{id}/export` | Admin (CSV) |

L'archivage exige `confirmation=true` et `choix=CLOTURER|REPORTER`. Il archive
l'année active, crée la nouvelle année active et applique le choix aux tickets
non clôturés, dans une seule transaction.

## Tests

La suite couvre l'authentification, les tickets, les catégories, les
utilisateurs, les statistiques, les rapports, l'archivage, les erreurs et les
données initiales.

```bash
./mvnw test
```

Résultat attendu : **64 tests, 0 échec** (H2, sans PostgreSQL).

## Déploiement production avec systemd

Les fichiers de déploiement se trouvent dans `deploy/`.

### 1. Préparer le serveur

```bash
sudo useradd --system --home /opt/campusfix --shell /usr/sbin/nologin campusfix
sudo mkdir -p /opt/campusfix /etc/campusfix
sudo chown campusfix:campusfix /opt/campusfix
```

Installer PostgreSQL et JDK 17+, puis créer la base (voir
[Base de données](#base-de-données)).

### 2. Construire et copier le JAR

```bash
./mvnw clean package
sudo cp target/campusfix-backend-1.0.0.jar /opt/campusfix/campusfix-backend.jar
sudo chown campusfix:campusfix /opt/campusfix/campusfix-backend.jar
sudo chmod 640 /opt/campusfix/campusfix-backend.jar
```

### 3. Configurer les secrets

```bash
sudo cp deploy/campusfix.env.example /etc/campusfix/campusfix.env
sudo nano /etc/campusfix/campusfix.env
sudo chown root:root /etc/campusfix/campusfix.env
sudo chmod 600 /etc/campusfix/campusfix.env
```

Renseigner au minimum `DB_URL`, `DB_USER`, `DB_PASSWORD`, `JWT_SECRET` et
`CORS_ALLOWED_ORIGINS`. Le secret JWT peut être généré avec :

```bash
openssl rand -base64 48
```

### 4. Installer le service

```bash
sudo cp deploy/campusfix-backend.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now campusfix-backend
sudo systemctl status campusfix-backend
```

Journaux :

```bash
sudo journalctl -u campusfix-backend -f
```

Redémarrage après déploiement :

```bash
sudo systemctl restart campusfix-backend
```

### 5. Reverse proxy et HTTPS

Placer l'API derrière Nginx (ou un autre reverse proxy) et terminer le TLS sur
le proxy. Exemple Nginx :

```nginx
server {
    listen 80;
    server_name api.example.com;

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Utiliser Certbot ou le certificat de l'organisation pour activer HTTPS, puis
mettre à jour `CORS_ALLOWED_ORIGINS` avec l'origine exacte du frontend.

## Sécurité

- Ne jamais commiter `/etc/campusfix/campusfix.env`, un fichier `.env`, un
  keystore ou un mot de passe.
- `JWT_SECRET` doit contenir au moins 32 caractères et rester stable entre les
  redémarrages, sinon les jetons existants deviennent invalides.
- En production, `app.initial-data.enabled=false` et `ddl-auto=validate`.
- Restreindre `CORS_ALLOWED_ORIGINS` aux domaines réellement utilisés.
- Protéger Swagger UI derrière le reverse proxy si l'API est publique.
- Sauvegarder PostgreSQL régulièrement (`pg_dump`) et tester les restaurations.
- Servir l'API uniquement en HTTPS en production.

## Dépannage

| Symptôme | Piste |
|---|---|
| `Connection refused` PostgreSQL | Vérifier `DB_URL`, le service PostgreSQL et les droits |
| `Flyway validate failed` | Ne pas modifier une migration déjà appliquée ; créer une nouvelle migration |
| `401` sur toutes les routes | Jeton absent/expiré ou `JWT_SECRET` différent depuis l'émission |
| `403` | Rôle insuffisant ou ressource non visible par l'utilisateur |
| Erreur CORS | Vérifier `CORS_ALLOWED_ORIGINS` et l'origine exacte du frontend |
| Le service systemd ne démarre pas | `sudo journalctl -u campusfix-backend -n 100 --no-pager` |
| Les accents sont mal affichés | Vérifier l'encodage UTF-8 du client et de la base |

## Licence

Projet académique CampusFix.
