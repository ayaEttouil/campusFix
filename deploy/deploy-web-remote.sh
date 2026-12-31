#!/usr/bin/env bash
# Script execute en root sur prod-vm pour installer un build Flutter Web et l'APK.
# Fichiers attendus :
#   /tmp/campusfix-web.tar  (contenu de build/web)
#   /tmp/campusfix.apk      (APK release)
set -euo pipefail

WEB_ROOT=/var/www/campusfix/web
APK_DIR=/var/www/campusfix/apk

if [[ ! -f /tmp/campusfix-web.tar ]]; then
  echo "Archive web absente : /tmp/campusfix-web.tar" >&2
  exit 1
fi
if [[ ! -f /tmp/campusfix.apk ]]; then
  echo "APK absent : /tmp/campusfix.apk" >&2
  exit 1
fi

install -d -o root -g root -m 755 "$WEB_ROOT" "$APK_DIR"
find "$WEB_ROOT" -mindepth 1 -delete
tar -xf /tmp/campusfix-web.tar -C "$WEB_ROOT"
chown -R root:root "$WEB_ROOT"
find "$WEB_ROOT" -type d -exec chmod 755 {} +
find "$WEB_ROOT" -type f -exec chmod 644 {} +
install -o root -g root -m 644 /tmp/campusfix.apk "$APK_DIR/campusfix.apk"
rm -f /tmp/campusfix-web.tar /tmp/campusfix.apk

nginx -t
systemctl reload nginx
curl -fsS http://127.0.0.1/health
echo
echo "DEPLOY_WEB_OK"
