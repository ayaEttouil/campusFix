# Échantillons JSON de l'API CampusFix

Ces fichiers ont été capturés le **23 novembre 2026** depuis le backend réel
lancé en profil `test` (H2) avec les données initiales de démonstration.
Les jetons JWT ont été remplacés par `JWT_REDACTED` ; aucun secret n'est stocké.

## Fichiers

| Fichier | Endpoint |
|---|---|
| `openapi.json` | `GET /v3/api-docs` |
| `auth-login-admin.json` | `POST /api/auth/login` (admin) |
| `auth-login-adjoint.json` | `POST /api/auth/login` (adjoint) |
| `auth-login-agent.json` | `POST /api/auth/login` (agent) |
| `auth-login-user.json` | `POST /api/auth/login` (utilisateur) |
| `categories-list.json` | `GET /api/categories` |
| `agents-list.json` | `GET /api/agents` |
| `utilisateurs-page.json` | `GET /api/utilisateurs?page=0&taille=10` |
| `statistiques-globales.json` | `GET /api/statistiques/globales` |
| `ticket-creation.json` | `POST /api/tickets` |
| `ticket-creation-2.json` | `POST /api/tickets` (deuxième ticket) |
| `tickets-page-utilisateur.json` | `GET /api/tickets?page=0&taille=10` (user) |
| `tickets-page-admin.json` | `GET /api/tickets?page=0&taille=10` (admin) |
| `ticket-assignation.json` | `PATCH /api/tickets/{id}/assignation` |
| `ticket-changement-statut.json` | `PATCH /api/tickets/{id}/statut` |
| `ticket-commentaire.json` | `POST /api/tickets/{id}/commentaires` |
| `ticket-detail.json` | `GET /api/tickets/{id}` |
| `ticket-suggestion.json` | `POST /api/tickets/suggestion` |
| `rapport-creation.json` | `POST /api/rapports` |
| `rapports-adjoint.json` | `GET /api/rapports` (adjoint) |
| `rapport-envoye.json` | `PATCH /api/rapports/{id}/envoyer` |
| `rapports-admin.json` | `GET /api/rapports` (admin) |
| `rapport-lu.json` | `PATCH /api/rapports/{id}/lu` |
| `annees-list.json` | `GET /api/annees` |
| `annee-previsualisation-archivage.json` | `GET /api/annees/archivage/previsualisation` |
| `annee-tickets.json` | `GET /api/annees/{id}/tickets` |
| `annee-export.csv` | `GET /api/annees/{id}/export` |
| `erreur-404.json` | Exemple de réponse d'erreur 404 |

## Points d'attention pour l'application Flutter

- Les chemins réels diffèrent de certains libellés du cahier des charges :
  - assignation : `PATCH /api/tickets/{id}/assignation` ;
  - commentaires : `POST /api/tickets/{id}/commentaires` ;
  - utilisateurs : `GET /api/utilisateurs` ;
  - statistiques : `GET /api/statistiques` ou `/api/statistiques/globales`.
- La liste paginée utilise les champs :
  `contenu`, `page`, `taille`, `totalElements`, `totalPages`, `premiere`,
  `derniere`.
- Les dates sont des `LocalDateTime` ISO sans fuseau, par exemple
  `2026-11-23T00:40:09.3592`.
- Les statuts sont `NOUVELLE`, `EN_COURS`, `EN_ATTENTE`, `CLOTUREE`.
- Les priorités sont `HAUTE`, `MOYENNE`, `BASSE`.
- Les rôles sont `USER`, `AGENT`, `ADJOINT`, `ADMIN`.
- Le détail d'un ticket est enveloppé :
  `{ "ticket": ..., "historique": [...], "commentaires": [...] }`.
- Les erreurs respectent :
  `timestamp`, `status`, `erreur`, `message`, `chemin`, `details`.

## Régénération

Le script de capture n'est pas versionné. Pour régénérer les échantillons,
lancer le backend avec le profil `test`, les données initiales activées et
`--server.port=8081`, puis appeler les mêmes endpoints. Ne jamais commiter un
jeton JWT réel.
