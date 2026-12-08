#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(tr -d '[:space:]' < "$ROOT_DIR/VERSION")"
OPENUU_MAC_ARCH="${OPENUU_MAC_ARCH:-arm64}"

case "$OPENUU_MAC_ARCH" in
  arm64)
    APP_NAME="OpenUU.app"
    ;;
  x86_64)
    APP_NAME="OpenUU-x86_64.app"
    ;;
  *)
    echo "ERROR: OPENUU_MAC_ARCH must be arm64 or x86_64 (got: $OPENUU_MAC_ARCH)" >&2
    exit 2
    ;;
esac

echo "==> 1/2 Building the $OPENUU_MAC_ARCH macOS app..."
"$ROOT_DIR/scripts/build-macos.sh"

APP_PATH="$ROOT_DIR/build/$APP_NAME"
if [ ! -d "$APP_PATH" ]; then
  echo "ERROR: Missing app bundle: $APP_PATH" >&2
  exit 1
fi

REL_DIR="$ROOT_DIR/build/release-v$VERSION"
mkdir -p "$REL_DIR"
DMG_PATH="$REL_DIR/OpenUU-v${VERSION}-macOS-${OPENUU_MAC_ARCH}.dmg"

echo "==> 2/2 Packaging $DMG_PATH ..."
DMG_STAGE="$(mktemp -d "/tmp/openuu-dmg-${OPENUU_MAC_ARCH}.XXXXXX")"
trap 'rm -rf "$DMG_STAGE"' EXIT
ditto "$APP_PATH" "$DMG_STAGE/OpenUU.app"
ln -s /Applications "$DMG_STAGE/Applications"
hdiutil create \
  -volname "OpenUU v${VERSION}" \
  -srcfolder "$DMG_STAGE" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

echo "==> Done: $DMG_PATH"
shasum -a 256 "$DMG_PATH"
