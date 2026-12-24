#!/usr/bin/env bash
# TurquoiseMind — construction des paquets Linux à partir du bundle Flutter.
#
# Usage :
#   packaging/linux/package.sh --arch <x64|arm64> --version <x.y.z> \
#       --bundle <build/linux/<arch>/release/bundle> --out <dist>
#
# Produit dans --out :
#   TurquoiseMind-<v>-linux-<arch>.deb
#   TurquoiseMind-<v>-linux-<arch>.rpm
#   TurquoiseMind-<v>-linux-<arch>.AppImage
#   TurquoiseMind-<v>-linux-<arch>-installer.sh   (auto-extractible : contient
#       le .deb, le .rpm, l'AppImage, le code source et l'icône ; menu selon
#       la famille de distribution, choix du dossier et de la langue)
#   TurquoiseMind-<v>-linux-<arch>-portable.tar.gz
#
# Avec --with-source, copie aussi l'archive du code source dans --out.
#
# Outils requis : dpkg-deb, rpmbuild, curl, tar, gzip, git et les outils Flutter
# Linux (clang, cmake, ninja, GTK 3) pour le build en amont.

set -euo pipefail

ARCH=""
VERSION=""
BUNDLE=""
OUT=""
FLUTTER_VERSION="${FLUTTER_VERSION:-3.50.4}"
WITH_SOURCE=0
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

usage() {
  echo "Usage : $0 --arch <x64|arm64> --version <x.y.z> --bundle <dossier> --out <dist> [--flutter-version <v>] [--with-source]"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --arch)            ARCH="${2:-}"; shift 2 ;;
    --version)         VERSION="${2:-}"; shift 2 ;;
    --bundle)          BUNDLE="${2:-}"; shift 2 ;;
    --out)             OUT="${2:-}"; shift 2 ;;
    --flutter-version) FLUTTER_VERSION="${2:-}"; shift 2 ;;
    --with-source)     WITH_SOURCE=1; shift ;;
    -h|--help)         usage; exit 0 ;;
    *) echo "Option inconnue : $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [ -z "$ARCH" ] || [ -z "$VERSION" ] || [ -z "$BUNDLE" ] || [ -z "$OUT" ]; then
  usage >&2
  exit 2
fi

case "$ARCH" in
  x64)
    DEB_ARCH="amd64"
    RPM_ARCH="x86_64"
    APPIMAGE_ARCH="x86_64"
    ;;
  arm64)
    DEB_ARCH="arm64"
    RPM_ARCH="aarch64"
    APPIMAGE_ARCH="aarch64"
    ;;
  *) echo "Architecture inconnue : $ARCH (attendu : x64 ou arm64)" >&2; exit 2 ;;
esac

if [ ! -x "$BUNDLE/turquoise_mind" ] || [ ! -d "$BUNDLE/data" ] || [ ! -d "$BUNDLE/lib" ]; then
  echo "Bundle Flutter introuvable ou incomplet dans : $BUNDLE" >&2
  exit 1
fi

ICON="$REPO_ROOT/assets/images/icons/app_icon.png"
if [ ! -f "$ICON" ]; then
  echo "Icône introuvable : $ICON" >&2
  exit 1
fi

APP_NAME="TurquoiseMind"
PKG_NAME="turquoisemind"
BIN_NAME="turquoise_mind"
INSTALL_DIR="/opt/turquoisemind"
BASE_NAME="$APP_NAME-$VERSION-linux-$ARCH"

mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
WORK="$(mktemp -d)"
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT

echo "==> Paquetage de $APP_NAME $VERSION ($ARCH)"

# Fichier .desktop commun (installations système .deb / .rpm).
write_desktop_file() {
  local dest="$1" exec_path="$2"
  cat > "$dest" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=$APP_NAME
Comment=Jeu de puzzle aux couleurs de l'héritage turcique
Comment[en]=Puzzle game inspired by Turkic heritage
Comment[tr]=Türk mirasından esinlenen bulmaca oyunu
Comment[es]=Juego de ingenio inspirado en la herencia túrquica
Comment[pt]=Jogo de raciocínio inspirado na herança turcomana
Comment[it]=Gioco di logica ispirato all'eredità turcica
Comment[ar]=لعبة ألغاز مستوحاة من التراث التركي
Exec=$exec_path
Icon=$PKG_NAME
Terminal=false
Categories=Game;LogicGame;
StartupNotify=true
EOF
}

# Racine d'installation système, partagée par le .deb et le .rpm.
SYSROOT="$WORK/sysroot"
mkdir -p "$SYSROOT$INSTALL_DIR" \
         "$SYSROOT/usr/bin" \
         "$SYSROOT/usr/share/applications" \
         "$SYSROOT/usr/share/icons/hicolor/512x512/apps"
cp -a "$BUNDLE/." "$SYSROOT$INSTALL_DIR/"
chmod 755 "$SYSROOT$INSTALL_DIR/$BIN_NAME"
ln -s "$INSTALL_DIR/$BIN_NAME" "$SYSROOT/usr/bin/$PKG_NAME"
cp "$ICON" "$SYSROOT/usr/share/icons/hicolor/512x512/apps/$PKG_NAME.png"
write_desktop_file "$SYSROOT/usr/share/applications/$PKG_NAME.desktop" "$INSTALL_DIR/$BIN_NAME"

# ------------------------------- Archive portable -------------------------------

echo "==> Archive portable (.tar.gz)"
PORTABLE_ROOT="$WORK/portable"
mkdir -p "$PORTABLE_ROOT/$BASE_NAME"
cp -a "$BUNDLE/." "$PORTABLE_ROOT/$BASE_NAME/"
tar -czf "$OUT/$BASE_NAME-portable.tar.gz" -C "$PORTABLE_ROOT" "$BASE_NAME"

# ------------------------------------- .deb -------------------------------------

echo "==> Paquet .deb"
DEB_ROOT="$WORK/deb"
mkdir -p "$DEB_ROOT/DEBIAN"
cp -a "$SYSROOT/." "$DEB_ROOT/"
INSTALLED_KB="$(du -sk "$DEB_ROOT$INSTALL_DIR" | cut -f1)"
cat > "$DEB_ROOT/DEBIAN/control" <<EOF
Package: $PKG_NAME
Version: $VERSION
Section: games
Priority: optional
Architecture: $DEB_ARCH
Installed-Size: $INSTALLED_KB
Depends: libgtk-3-0, libblkid1, liblzma5, libstdc++6
Maintainer: David HARPUTOGLU <kasparof57@gmail.com>
Homepage: https://github.com/davidharputoglu/turquoise-mind
Description: Jeu de puzzle aux couleurs de l'heritage turcique
 TurquoiseMind est un recueil de jeux de reflexion (Sudoku, Mots Croises,
 Taquin, Memory, 4 en ligne, Pendu, Mahjong a venir) inspire de l'heritage
 turcique : runes des Gokturks, 16 themes de runes, 7 langues.
EOF
cat > "$DEB_ROOT/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q /usr/share/applications >/dev/null 2>&1 || true
fi
exit 0
EOF
cat > "$DEB_ROOT/DEBIAN/postrm" <<'EOF'
#!/bin/sh
set -e
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q /usr/share/applications >/dev/null 2>&1 || true
fi
exit 0
EOF
chmod 644 "$DEB_ROOT/DEBIAN/control"
chmod 755 "$DEB_ROOT/DEBIAN/postinst" "$DEB_ROOT/DEBIAN/postrm"
dpkg-deb --build --root-owner-group "$DEB_ROOT" "$OUT/$BASE_NAME.deb" >/dev/null

# ------------------------------------- .rpm -------------------------------------

if command -v rpmbuild >/dev/null 2>&1; then
  echo "==> Paquet .rpm"
  RPMBUILD="$WORK/rpmbuild"
  mkdir -p "$RPMBUILD/SPECS" "$RPMBUILD/BUILD" "$RPMBUILD/RPMS" "$RPMBUILD/SOURCES" "$RPMBUILD/SRPMS"
  SPEC="$RPMBUILD/SPECS/$PKG_NAME.spec"
  cat > "$SPEC" <<EOF
Name: $PKG_NAME
Version: $VERSION
Release: 1
Summary: Jeu de puzzle aux couleurs de l'heritage turcique
License: Proprietary
URL: https://github.com/davidharputoglu/turquoise-mind
Requires: gtk3
AutoReqProv: no
BuildArch: $RPM_ARCH

%description
TurquoiseMind est un recueil de jeux de reflexion (Sudoku, Mots Croises,
Taquin, Memory, 4 en ligne, Pendu, Mahjong a venir) inspire de l'heritage
turcique : runes des Gokturks, 16 themes de runes, 7 langues.

%install
mkdir -p %{buildroot}
cp -a %{sysroot}/. %{buildroot}/

%files
$INSTALL_DIR
/usr/bin/$PKG_NAME
/usr/share/applications/$PKG_NAME.desktop
/usr/share/icons/hicolor/512x512/apps/$PKG_NAME.png

%post
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q /usr/share/applications >/dev/null 2>&1 || true
fi

%postun
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q /usr/share/applications >/dev/null 2>&1 || true
fi
EOF
  rpmbuild -bb \
    --define "_topdir $RPMBUILD" \
    --define "sysroot $SYSROOT" \
    --define "__os_install_post %{nil}" \
    --define "debug_package %{nil}" \
    --define "_build_id_links none" \
    --target "$RPM_ARCH" \
    "$SPEC" >/dev/null
  RPM_FILE="$(find "$RPMBUILD/RPMS" -name '*.rpm' | head -n 1)"
  if [ -z "$RPM_FILE" ]; then
    echo "Échec de la construction du .rpm" >&2
    exit 1
  fi
  cp "$RPM_FILE" "$OUT/$BASE_NAME.rpm"
else
  echo "AVERTISSEMENT : rpmbuild introuvable, le paquet .rpm est ignoré." >&2
fi

# ----------------------------------- AppImage -----------------------------------

echo "==> AppImage"
TOOL="$WORK/appimagetool.AppImage"
RUNTIME="$WORK/runtime"
curl -fsSL -o "$TOOL" \
  "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-$APPIMAGE_ARCH.AppImage"
curl -fsSL -o "$RUNTIME" \
  "https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-$APPIMAGE_ARCH"
chmod +x "$TOOL" "$RUNTIME"

APPDIR="$WORK/AppDir"
mkdir -p "$APPDIR"
cp -a "$BUNDLE/." "$APPDIR/"
chmod 755 "$APPDIR/$BIN_NAME"
cat > "$APPDIR/AppRun" <<'EOF'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/turquoise_mind" "$@"
EOF
chmod 755 "$APPDIR/AppRun"
cp "$ICON" "$APPDIR/$PKG_NAME.png"
cat > "$APPDIR/$PKG_NAME.desktop" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=$APP_NAME
Comment=Jeu de puzzle aux couleurs de l'héritage turcique
Comment[en]=Puzzle game inspired by Turkic heritage
Comment[tr]=Türk mirasından esinlenen bulmaca oyunu
Comment[es]=Juego de ingenio inspirado en la herencia túrquica
Comment[pt]=Jogo de raciocínio inspirado na herança turcomana
Comment[it]=Gioco di logica ispirato all'eredità turcica
Comment[ar]=لعبة ألغاز مستوحاة من التراث التركي
Exec=$BIN_NAME
Icon=$PKG_NAME
Terminal=false
Categories=Game;LogicGame;
StartupNotify=true
EOF
ARCH="$APPIMAGE_ARCH" APPIMAGE_EXTRACT_AND_RUN=1 "$TOOL" \
  --no-appstream \
  --runtime-file "$RUNTIME" \
  "$APPDIR" "$OUT/$BASE_NAME.AppImage" >/dev/null
chmod +x "$OUT/$BASE_NAME.AppImage"

# ------------------------- Installateur interactif .sh -------------------------

echo "==> Archive du code source"
SOURCE_DIR="$WORK/source"
mkdir -p "$SOURCE_DIR"
SOURCE_NAME="$APP_NAME-$VERSION-source.tar.gz"
git -C "$REPO_ROOT" archive --format=tar.gz \
  --prefix="$APP_NAME-$VERSION/" -o "$SOURCE_DIR/$SOURCE_NAME" HEAD
if [ "$WITH_SOURCE" -eq 1 ]; then
  cp "$SOURCE_DIR/$SOURCE_NAME" "$OUT/$SOURCE_NAME"
fi

echo "==> Installateur .sh (auto-extractible : .deb, .rpm, AppImage, code source)"
PAYLOAD_DIR="$WORK/payload"
mkdir -p "$PAYLOAD_DIR"
cp "$OUT/$BASE_NAME.deb" "$PAYLOAD_DIR/$BASE_NAME.deb"
if [ -f "$OUT/$BASE_NAME.rpm" ]; then
  cp "$OUT/$BASE_NAME.rpm" "$PAYLOAD_DIR/$BASE_NAME.rpm"
fi
cp "$OUT/$BASE_NAME.AppImage" "$PAYLOAD_DIR/$BASE_NAME.AppImage"
cp "$SOURCE_DIR/$SOURCE_NAME" "$PAYLOAD_DIR/$SOURCE_NAME"
cp "$ICON" "$PAYLOAD_DIR/icon.png"
PAYLOAD_TGZ="$WORK/payload.tar.gz"
tar -czf "$PAYLOAD_TGZ" -C "$PAYLOAD_DIR" .

# En-tête du script avec la version, l'architecture et la version de Flutter
# inscrites en dur (utilisées pour les noms de fichiers et le téléchargement
# éventuel de Flutter).
HEADER="$WORK/installer-header.sh"
sed -e "s/@VERSION@/$VERSION/g" \
    -e "s/@ARCH@/$ARCH/g" \
    -e "s/@FLUTTER_VERSION@/$FLUTTER_VERSION/g" \
    "$REPO_ROOT/packaging/linux/installer.sh" > "$HEADER"

cat "$HEADER" "$PAYLOAD_TGZ" > "$OUT/$BASE_NAME-installer.sh"
chmod +x "$OUT/$BASE_NAME-installer.sh"

echo
echo "Fichiers générés dans $OUT :"
ls -lh "$OUT" | sed 's/^/  /'
