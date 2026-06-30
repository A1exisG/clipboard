#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

APP_NAME="Clipboard"

if [ ! -d "build/$APP_NAME.app" ]; then
    echo "→ Aucun build trouvé, lancement de build_app.sh..."
    ./scripts/build_app.sh
fi

DMG_DIR="$ROOT_DIR/build/dmg-staging"
DMG_PATH="$ROOT_DIR/build/$APP_NAME.dmg"

rm -rf "$DMG_DIR"
rm -f "$DMG_PATH"
mkdir -p "$DMG_DIR"

cp -R "build/$APP_NAME.app" "$DMG_DIR/$APP_NAME.app"
ln -s /Applications "$DMG_DIR/Applications"

echo "→ Création du DMG..."
hdiutil create -volname "$APP_NAME" \
    -srcfolder "$DMG_DIR" \
    -ov -format UDZO \
    "$DMG_PATH"

rm -rf "$DMG_DIR"

echo ""
echo "Terminé : build/$APP_NAME.dmg"
