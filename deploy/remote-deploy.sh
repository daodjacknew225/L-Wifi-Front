#!/usr/bin/env bash
# Exécuté sur le VPS par GitHub Actions : installe une release du front et
# bascule atomiquement le lien `current` servi par Nginx.
#
# Usage : remote-deploy.sh <release-id> <archive.tar.gz>
set -euo pipefail

RELEASE_ID="$1"
ARCHIVE="$2"
APP_DIR="${APP_DIR:-/var/www/lwifi/web}"
KEEP_RELEASES="${KEEP_RELEASES:-5}"
RELEASE_DIR="$APP_DIR/releases/$RELEASE_ID"

echo "==> Extraction de la release $RELEASE_ID"
rm -rf "$RELEASE_DIR"
mkdir -p "$RELEASE_DIR"
tar -xzf "$ARCHIVE" -C "$RELEASE_DIR"
rm -f "$ARCHIVE"

if [[ ! -f "$RELEASE_DIR/browser/index.html" ]]; then
  echo "ERREUR : browser/index.html absent de l'archive." >&2
  exit 1
fi

ln -sfn "$RELEASE_DIR" "$APP_DIR/current.tmp"
mv -Tf "$APP_DIR/current.tmp" "$APP_DIR/current"

echo "==> Nettoyage (conservation des $KEEP_RELEASES dernières releases)"
ls -1dt "$APP_DIR"/releases/* | tail -n +"$((KEEP_RELEASES + 1))" | xargs -r rm -rf

echo "==> Release $RELEASE_ID en ligne"
