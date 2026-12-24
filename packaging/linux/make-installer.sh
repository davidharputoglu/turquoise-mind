#!/usr/bin/env bash
# TurquoiseMind — assemblage de l'installateur Linux universel .sh.
#
# Réunit les paquets x86_64 et ARM 64, l'archive du code source et l'icône
# dans un seul fichier auto-extractible :
#   TurquoiseMind-<v>-linux-installer.sh
#
# Le script détecte l'architecture de la machine, la distribution et les
# bibliothèques système, puis propose .deb / .rpm / AppImage / code source.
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
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT

PAYLOAD="$WORK/payload"
mkdir -p "$PAYLOAD/x64" "$PAYLOAD/arm64" "$PAYLOAD/source"

chercher() {
  local dir="$1" nom="$2" obligatoire="$3" fichier
  fichier="$dir/$nom"
  if [ -f "$fichier" ]; then
    return 0
  fi
  if [ "$obligatoire" = "1" ]; then
    echo "Fichier manquant : $fichier" >&2
    exit 1
  fi
  return 1
}

for arch in x64 arm64; do
  if [ "$arch" = "x64" ]; then dir="$X64_DIR"; else dir="$ARM64_DIR"; fi
  base="$APP_NAME-$VERSION-linux-$arch"
  chercher "$dir" "$base.deb" 1
  cp "$dir/$base.deb" "$PAYLOAD/$arch/"
  if chercher "$dir" "$base.rpm" 1; then
    cp "$dir/$base.rpm" "$PAYLOAD/$arch/"
  else
    echo "AVERTISSEMENT : pas de .rpm pour $arch, il ne sera pas proposé." >&2
  fi
  chercher "$dir" "$base.AppImage" 1
  cp "$dir/$base.AppImage" "$PAYLOAD/$arch/"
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
