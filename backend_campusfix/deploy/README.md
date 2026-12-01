# Déploiement backend CampusFix

Ce dossier contient les fichiers nécessaires au déploiement systemd.

## Fichiers

- `campusfix-backend.service` : unité systemd du backend Spring Boot.
- `campusfix.env.example` : modèle de variables d'environnement (à copier
  vers `/etc/campusfix/campusfix.env`).

## Installation rapide

```bash
# 1. Utilisateur système et répertoires
sudo useradd --system --home /opt/campusfix --shell /usr/sbin/nologin campusfix
sudo mkdir -p /opt/campusfix /etc/campusfix
sudo chown campusfix:campusfix /opt/campusfix

# 2. JAR
./mvnw clean package
sudo cp target/campusfix-backend-1.0.0.jar /opt/campusfix/campusfix-backend.jar
sudo chown campusfix:campusfix /opt/campusfix/campusfix-backend.jar
sudo chmod 640 /opt/campusfix/campusfix-backend.jar

# 3. Variables d'environnement
sudo cp deploy/campusfix.env.example /etc/campusfix/campusfix.env
sudo nano /etc/campusfix/campusfix.env
sudo chown root:root /etc/campusfix/campusfix.env
sudo chmod 600 /etc/campusfix/campusfix.env

# 4. Service
sudo cp deploy/campusfix-backend.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now campusfix-backend
sudo systemctl status campusfix-backend
```

Consulter les journaux :

```bash
sudo journalctl -u campusfix-backend -f
```

Après un nouveau déploiement :

```bash
sudo systemctl restart campusfix-backend
```

## Vérifications

- Le service tourne sous l'utilisateur `campusfix`, jamais en root.
- Adapter `After=postgresql.service` si PostgreSQL est distant ou porte un autre
  nom d'unité selon la distribution.
- Le fichier d'environnement est lisible uniquement par root (`600`).
- PostgreSQL est démarré avant le backend lorsque la base est locale.
- Le port applicatif n'est exposé publiquement qu'à travers un reverse proxy
  HTTPS.
- `JWT_SECRET` est stable et contient au moins 32 caractères.
- `app.initial-data.enabled` reste à `false` en production.
