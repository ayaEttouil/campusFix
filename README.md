# CampusFix

Application de gestion des demandes de dépannage d'un campus.

- **Backend** : Spring Boot 3.5, Java 17, PostgreSQL / H2, Flyway, JWT,
  documentation OpenAPI.
- **Application mobile** : Flutter 3.50, Riverpod, go_router, Dio,
  Material 3, cible Android et aperçu web.
- **Données de démonstration** : 40 tickets, 11 comptes, 6 rapports,
  commentaires et historiques.

## Structure

```text
campusFix/
├── backend_campusfix/   API REST, base de données, tests, déploiement
└── mobile_campusfix/    application Flutter Android / web
```

## Démarrage rapide

### 1. Backend de démonstration (H2)

```cmd
cd backend_campusfix
run-demo.bat
```

API : `http://localhost:8080` — Swagger : `http://localhost:8080/swagger-ui.html`

### 2. Application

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

Des comptes supplémentaires (`adjoint2@`, `agent.reseau@`, `agent.materiel@`,
`agent.salle@`, `etudiant2@` à `etudiant4@campusfix.ma`) et 40 tickets sont
créés automatiquement par `run-demo.bat`.

## Tests

```cmd
cd backend_campusfix
mvnw.cmd test          :: 64 tests

cd ..\mobile_campusfix
flutter test           :: 91 tests
flutter analyze
```

## Documentation

- [Backend](backend_campusfix/README.md)
- [Application mobile](mobile_campusfix/README.md)
- [Captures d'écran](mobile_campusfix/docs/screenshots/README.md)
