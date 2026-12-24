#!/usr/bin/env bash
# TurquoiseMind — assemblage de l'installateur Linux universel .sh.
#
# Réunit les paquets x86_64 et ARM 64 (dont l'archive portable pour le
# dossier utilisateur), l'archive du code source et l'icône dans un seul
# fichier auto-extractible :
#   TurquoiseMind-<v>-linux-installer.sh
#
# Usage :
#   packaging/linux/make-installer.sh --version <x.y.z> \
#       --x64 <dist-x64> --arm64 <dist-arm64> --source <source.tar.gz> \
#       --out <dist> [--flutter-version <v>]

set -euo pipefail

VERSION=""
FLUTTER_VERSION="${FLUTTER_VERSION:-3.50.4}"
X64_DIR=""
ARM64_DIR=""
SOURCE_TGZ=""
OUT=""
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

usage() {
  echo "Usage : $0 --version <x.y.z> --x64 <dist-x64> --arm64 <dist-arm64> --source <source.tar.gz> --out <dist> [--flutter-version <v>]"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --version)         VERSION="${2:-}"; shift 2 ;;
    --flutter-version) FLUTTER_VERSION="${2:-}"; shift 2 ;;
    --x64)             X64_DIR="${2:-}"; shift 2 ;;
    --arm64)           ARM64_DIR="${2:-}"; shift 2 ;;
    --source)          SOURCE_TGZ="${2:-}"; shift 2 ;;
    --out)             OUT="${2:-}"; shift 2 ;;
    -h|--help)         usage; exit 0 ;;
    *) echo "Option inconnue : $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [ -z "$VERSION" ] || [ -z "$X64_DIR" ] || [ -z "$ARM64_DIR" ] || [ -z "$SOURCE_TGZ" ] || [ -z "$OUT" ]; then
  usage >&2
  exit 2
fi

APP_NAME="TurquoiseMind"
ICON="$REPO_ROOT/assets/images/icons/app_icon.png"
TEMPLATE="$REPO_ROOT/packaging/linux/installer.sh"
for f in "$ICON" "$TEMPLATE" "$SOURCE_TGZ"; do
  if [ ! -f "$f" ]; then
    echo "Fichier introuvable : $f" >&2
    exit 1
  fi
done

echo "==> Installateur Linux universel (x86_64 + ARM 64)"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

PAYLOAD="$WORK/payload"
mkdir -p "$PAYLOAD/x64" "$PAYLOAD/arm64" "$PAYLOAD/source"

copy_required() {
  if [ ! -f "$1" ]; then
    echo "Fichier manquant : $1" >&2
    exit 1
  fi
  cp "$1" "$2/"
}

for arch in x64 arm64; do
  dir="$X64_DIR"
  [ "$arch" = "arm64" ] && dir="$ARM64_DIR"
  base="$APP_NAME-$VERSION-linux-$arch"
  dest="$PAYLOAD/$arch"
  copy_required "$dir/$base.deb" "$dest"
  if [ -f "$dir/$base.rpm" ]; then
    cp "$dir/$base.rpm" "$dest/"
  else
    echo "AVERTISSEMENT : pas de .rpm pour $arch, il ne sera pas proposé." >&2
  fi
  copy_required "$dir/$base.AppImage" "$dest"
  # Archive pour l'installation dans le dossier utilisateur (mises à jour
  # automatiques) et pour la mise à jour des installations en dossier.
  copy_required "$dir/$base-portable.tar.gz" "$dest"
done

cp "$SOURCE_TGZ" "$PAYLOAD/source/$APP_NAME-$VERSION-source.tar.gz"
cp "$ICON" "$PAYLOAD/icon.png"

PAYLOAD_TGZ="$WORK/payload.tar.gz"
tar -czf "$PAYLOAD_TGZ" -C "$PAYLOAD" .

# En-tête du script avec la version et la version de Flutter inscrites en dur.
HEADER="$WORK/installer-header.sh"
sed -e "s/@VERSION@/$VERSION/g" \
    -e "s/@FLUTTER_VERSION@/$FLUTTER_VERSION/g" \
    "$TEMPLATE" > "$HEADER"

mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
INSTALLER="$OUT/$APP_NAME-$VERSION-linux-installer.sh"
cat "$HEADER" "$PAYLOAD_TGZ" > "$INSTALLER"
chmod +x "$INSTALLER"
ls -lh "$INSTALLER"
