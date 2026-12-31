#!/usr/bin/env bash
# Deploie le frontend Flutter Web et l'APK sur prod-vm.
# Usage : bash deploy/deploy-prod.sh [alias_ssh]   (alias par defaut : prod)
# Prérequis : mobile_campusfix/build/web et l'APK release générés localement,
#             script /usr/local/bin/deploy-campusfix-web.sh présent sur prod-vm.
set -euo pipefail

SSH_HOST="${1:-prod}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WEB_DIR="${CAMPUSFIX_WEB_DIR:-$ROOT_DIR/mobile_campusfix/build/web}"
APK_FILE="${CAMPUSFIX_APK_FILE:-$ROOT_DIR/mobile_campusfix/build/app/outputs/flutter-apk/app-release.apk}"

if [[ ! -f "$WEB_DIR/index.html" ]]; then
  echo "Build web introuvable : $WEB_DIR (lancer flutter build web --release)." >&2
  exit 1
fi
if [[ ! -f "$APK_FILE" ]]; then
  echo "APK introuvable : $APK_FILE" >&2
  exit 1
fi

echo "== Envoi du build web vers $SSH_HOST =="
tar -C "$WEB_DIR" -cf - . | ssh "$SSH_HOST" 'cat > /tmp/campusfix-web.tar'

echo "== Envoi de l'APK =="
scp "$APK_FILE" "$SSH_HOST:/tmp/campusfix.apk"

echo "== Installation sur prod-vm =="
ssh -t "$SSH_HOST" 'sudo /usr/local/bin/deploy-campusfix-web.sh'
