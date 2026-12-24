#!/usr/bin/env bash
# TurquoiseMind — installateur Linux autonome (x86_64 et arm64).
#
# Le script d'installation est suivi, après la ligne
# __TURQUOISEMIND_PAYLOAD_BELOW__, de l'application compressée (tar.gz)
# ajoutée par packaging/linux/package.sh. Ce fichier est donc le
# « .sh » d'installation publié dans la release GitHub.
#
# Options :
#   --dir <dossier>   dossier d'installation
#   --lang <code>     langue du raccourci bureau : fr en tr es pt it ar
#   --no-desktop      ne pas créer de raccourci dans le menu applications
#   --yes             accepter les valeurs par défaut
#   --uninstall       désinstaller
#   -h, --help        aide

set -euo pipefail

APP_NAME="TurquoiseMind"
BIN_NAME="turquoise_mind"
DESKTOP_ID="turquoisemind"
SUPPORTED_LANGS="fr en tr es pt it ar"

INSTALL_DIR=""
LANG_CHOICE=""
NO_DESKTOP=0
UNINSTALL=0
ASSUME_YES=0

usage() {
  cat <<'EOF'
TurquoiseMind — installateur Linux

Usage : TurquoiseMind-<version>-linux-<arch>-installer.sh [options]

  --dir <dossier>   Dossier d'installation.
                    Défaut : /opt/turquoisemind en administrateur (root),
                    ~/.local/share/turquoisemind sinon.
  --lang <code>     Langue du raccourci bureau : fr, en, tr, es, pt, it, ar.
  --no-desktop      Ne pas créer de raccourci dans le menu applications.
  --yes             Répondre oui par défaut à toutes les questions.
  --uninstall       Désinstaller TurquoiseMind.
  -h, --help        Afficher cette aide.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dir)        INSTALL_DIR="${2:-}"; shift 2 ;;
    --lang)       LANG_CHOICE="${2:-}"; shift 2 ;;
    --no-desktop) NO_DESKTOP=1; shift ;;
    --yes|-y)     ASSUME_YES=1; shift ;;
    --uninstall)  UNINSTALL=1; shift ;;
    -h|--help)    usage; exit 0 ;;
    *) echo "Option inconnue : $1" >&2; usage >&2; exit 2 ;;
  esac
done

# ------------------------------ Langue ------------------------------------

detect_lang() {
  case "${LANG:-}${LC_ALL:-}${LC_MESSAGES:-}" in
    tr*) echo tr ;;
    es*) echo es ;;
    pt*) echo pt ;;
    it*) echo it ;;
    ar*) echo ar ;;
    *)   echo fr ;;
  esac
}

is_supported_lang() {
  case " $SUPPORTED_LANGS " in *" $1 "*) return 0 ;; *) return 1 ;; esac
}

# Messages de l'installateur dans les 7 langues de l'application.
msg() {
  local key="$1" arg="${2:-}"
  case "$key:$LANG_CHOICE" in
    *:fr)
      case "$key" in
        title)           echo "Installation de TurquoiseMind" ;;
        lang_prompt)     echo "Choisissez la langue / Choose language [1-7] : " ;;
        dir_prompt)      printf "Dossier d'installation [%s] : " "$arg" ;;
        desktop_prompt)  printf "Créer un raccourci dans le menu applications ? [O/n] : " ;;
        uninstall_ask)   printf "Désinstaller TurquoiseMind de %s ? [o/N] : " "$arg" ;;
        installing)      echo "Installation en cours..." ;;
        done)            echo "TurquoiseMind est installé." ;;
        path_label)      echo "Dossier :" ;;
        launcher_label)  echo "Commande :" ;;
        desktop_label)   echo "Raccourci menu applications :" ;;
        none)            echo "aucun" ;;
        run_hint)        echo "Lancez TurquoiseMind depuis le menu applications, ou avec la commande :" ;;
        path_hint)       echo "Ajoutez ~/.local/bin à votre PATH si la commande n'est pas trouvée." ;;
        uninstalling)    echo "Désinstallation..." ;;
        uninstalled)     echo "TurquoiseMind a été désinstallé." ;;
        not_installed)   echo "Aucune installation de TurquoiseMind enregistrée pour cet utilisateur." ;;
        bad_lang)        echo "Langue inconnue (fr, en, tr, es, pt, it, ar). Langue par défaut : fr." ;;
        cancelled)       echo "Installation annulée." ;;
      esac ;;
    *:en)
      case "$key" in
        title)           echo "Installing TurquoiseMind" ;;
        lang_prompt)     echo "Choose language / Choisissez la langue [1-7] : " ;;
        dir_prompt)      printf "Installation folder [%s] : " "$arg" ;;
        desktop_prompt)  printf "Create an application menu shortcut? [Y/n] : " ;;
        uninstall_ask)   printf "Uninstall TurquoiseMind from %s? [y/N] : " "$arg" ;;
        installing)      echo "Installing..." ;;
        done)            echo "TurquoiseMind is installed." ;;
        path_label)      echo "Folder:" ;;
        launcher_label)  echo "Command:" ;;
        desktop_label)   echo "Application menu shortcut:" ;;
        none)            echo "none" ;;
        run_hint)        echo "Start TurquoiseMind from the application menu, or with the command:" ;;
        path_hint)       echo "Add ~/.local/bin to your PATH if the command is not found." ;;
        uninstalling)    echo "Uninstalling..." ;;
        uninstalled)     echo "TurquoiseMind has been uninstalled." ;;
        not_installed)   echo "No TurquoiseMind installation recorded for this user." ;;
        bad_lang)        echo "Unknown language (fr, en, tr, es, pt, it, ar). Default: fr." ;;
        cancelled)       echo "Installation cancelled." ;;
      esac ;;
    *:tr)
      case "$key" in
        title)           echo "TurquoiseMind kurulumu" ;;
        lang_prompt)     echo "Dil seçin / Choose language [1-7] : " ;;
        dir_prompt)      printf "Kurulum klasörü [%s] : " "$arg" ;;
        desktop_prompt)  printf "Uygulama menüsünde kısayol oluşturulsun mu? [E/h] : " ;;
        uninstall_ask)   printf "TurquoiseMind %s klasöründen kaldırılsın mı? [e/H] : " "$arg" ;;
        installing)      echo "Kuruluyor..." ;;
        done)            echo "TurquoiseMind kuruldu." ;;
        path_label)      echo "Klasör:" ;;
        launcher_label)  echo "Komut:" ;;
        desktop_label)   echo "Uygulama menüsü kısayolu:" ;;
        none)            echo "yok" ;;
        run_hint)        echo "TurquoiseMind'ı uygulama menüsünden veya şu komutla başlatın:" ;;
        path_hint)       echo "Komut bulunamazsa ~/.local/bin klasörünü PATH değişkeninize ekleyin." ;;
        uninstalling)    echo "Kaldırılıyor..." ;;
        uninstalled)     echo "TurquoiseMind kaldırıldı." ;;
        not_installed)   echo "Bu kullanıcı için kayıtlı TurquoiseMind kurulumu yok." ;;
        bad_lang)        echo "Bilinmeyen dil (fr, en, tr, es, pt, it, ar). Varsayılan: fr." ;;
        cancelled)       echo "Kurulum iptal edildi." ;;
      esac ;;
    *:es)
      case "$key" in
        title)           echo "Instalación de TurquoiseMind" ;;
        lang_prompt)     echo "Elija el idioma / Choose language [1-7] : " ;;
        dir_prompt)      printf "Carpeta de instalación [%s] : " "$arg" ;;
        desktop_prompt)  printf "¿Crear un acceso directo en el menú de aplicaciones? [S/n] : " ;;
        uninstall_ask)   printf "¿Desinstalar TurquoiseMind de %s? [s/N] : " "$arg" ;;
        installing)      echo "Instalando..." ;;
        done)            echo "TurquoiseMind está instalado." ;;
        path_label)      echo "Carpeta:" ;;
        launcher_label)  echo "Comando:" ;;
        desktop_label)   echo "Acceso directo en el menú:" ;;
        none)            echo "ninguno" ;;
        run_hint)        echo "Inicie TurquoiseMind desde el menú de aplicaciones o con el comando:" ;;
        path_hint)       echo "Añada ~/.local/bin a su PATH si no se encuentra el comando." ;;
        uninstalling)    echo "Desinstalando..." ;;
        uninstalled)     echo "TurquoiseMind se ha desinstalado." ;;
        not_installed)   echo "No hay ninguna instalación de TurquoiseMind registrada para este usuario." ;;
        bad_lang)        echo "Idioma desconocido (fr, en, tr, es, pt, it, ar). Por defecto: fr." ;;
        cancelled)       echo "Instalación cancelada." ;;
      esac ;;
    *:pt)
      case "$key" in
        title)           echo "Instalação do TurquoiseMind" ;;
        lang_prompt)     echo "Escolha o idioma / Choose language [1-7] : " ;;
        dir_prompt)      printf "Pasta de instalação [%s] : " "$arg" ;;
        desktop_prompt)  printf "Criar um atalho no menu de aplicativos? [S/n] : " ;;
        uninstall_ask)   printf "Desinstalar o TurquoiseMind de %s? [s/N] : " "$arg" ;;
        installing)      echo "Instalando..." ;;
        done)            echo "TurquoiseMind está instalado." ;;
        path_label)      echo "Pasta:" ;;
        launcher_label)  echo "Comando:" ;;
        desktop_label)   echo "Atalho no menu:" ;;
        none)            echo "nenhum" ;;
        run_hint)        echo "Inicie o TurquoiseMind pelo menu de aplicativos ou com o comando:" ;;
        path_hint)       echo "Adicione ~/.local/bin ao seu PATH se o comando não for encontrado." ;;
        uninstalling)    echo "Desinstalando..." ;;
        uninstalled)     echo "O TurquoiseMind foi desinstalado." ;;
        not_installed)   echo "Nenhuma instalação do TurquoiseMind registrada para este usuário." ;;
        bad_lang)        echo "Idioma desconhecido (fr, en, tr, es, pt, it, ar). Padrão: fr." ;;
        cancelled)       echo "Instalação cancelada." ;;
      esac ;;
    *:it)
      case "$key" in
        title)           echo "Installazione di TurquoiseMind" ;;
        lang_prompt)     echo "Scegli la lingua / Choose language [1-7] : " ;;
        dir_prompt)      printf "Cartella di installazione [%s] : " "$arg" ;;
        desktop_prompt)  printf "Creare un collegamento nel menu applicazioni? [S/n] : " ;;
        uninstall_ask)   printf "Disinstallare TurquoiseMind da %s? [s/N] : " "$arg" ;;
        installing)      echo "Installazione in corso..." ;;
        done)            echo "TurquoiseMind è installato." ;;
        path_label)      echo "Cartella:" ;;
        launcher_label)  echo "Comando:" ;;
        desktop_label)   echo "Collegamento nel menu:" ;;
        none)            echo "nessuno" ;;
        run_hint)        echo "Avvia TurquoiseMind dal menu applicazioni o con il comando:" ;;
        path_hint)       echo "Aggiungi ~/.local/bin al PATH se il comando non viene trovato." ;;
        uninstalling)    echo "Disinstallazione..." ;;
        uninstalled)     echo "TurquoiseMind è stato disinstallato." ;;
        not_installed)   echo "Nessuna installazione di TurquoiseMind registrata per questo utente." ;;
        bad_lang)        echo "Lingua sconosciuta (fr, en, tr, es, pt, it, ar). Predefinita: fr." ;;
        cancelled)       echo "Installazione annullata." ;;
      esac ;;
    *:ar)
      case "$key" in
        title)           echo "تثبيت TurquoiseMind" ;;
        lang_prompt)     echo "اختر اللغة / Choose language [1-7] : " ;;
        dir_prompt)      printf "مجلد التثبيت [%s] : " "$arg" ;;
        desktop_prompt)  printf "إنشاء اختصار في قائمة التطبيقات؟ [ن/ي] : " ;;
        uninstall_ask)   printf "إزالة TurquoiseMind من %s؟ [ن/ي] : " "$arg" ;;
        installing)      echo "جارٍ التثبيت..." ;;
        done)            echo "تم تثبيت TurquoiseMind." ;;
        path_label)      echo "المجلد:" ;;
        launcher_label)  echo "الأمر:" ;;
        desktop_label)   echo "اختصار قائمة التطبيقات:" ;;
        none)            echo "لا يوجد" ;;
        run_hint)        echo "شغّل TurquoiseMind من قائمة التطبيقات أو بالأمر:" ;;
        path_hint)       echo "أضف ‎~/.local/bin إلى PATH إذا لم يُعثر على الأمر." ;;
        uninstalling)    echo "جارٍ الإزالة..." ;;
        uninstalled)     echo "تمت إزالة TurquoiseMind." ;;
        not_installed)   echo "لا يوجد تثبيت مسجّل لـ TurquoiseMind لهذا المستخدم." ;;
        bad_lang)        echo "لغة غير معروفة (fr, en, tr, es, pt, it, ar). الافتراضية: fr." ;;
        cancelled)       echo "تم إلغاء التثبيت." ;;
      esac ;;
  esac
}

# Commentaire du raccourci bureau, dans la langue choisie.
desktop_comment() {
  case "$LANG_CHOICE" in
    fr) echo "Jeu de puzzle aux couleurs de l'héritage turcique" ;;
    en) echo "Puzzle game inspired by Turkic heritage" ;;
    tr) echo "Türk mirasından esinlenen bulmaca oyunu" ;;
    es) echo "Juego de ingenio inspirado en la herencia túrquica" ;;
    pt) echo "Jogo de raciocínio inspirado na herança turcomana" ;;
    it) echo "Gioco di logica ispirato all'eredità turcica" ;;
    ar) echo "لعبة ألغاز مستوحاة من التراث التركي" ;;
  esac
}

choose_lang() {
  local default_code
  default_code="$(detect_lang)"
  case "$default_code" in
    fr) echo "1" ;; en) echo "2" ;; tr) echo "3" ;; es) echo "4" ;;
    pt) echo "5" ;; it) echo "6" ;; ar) echo "7" ;;
  esac
  return 0
}

lang_from_number() {
  case "$1" in
    1) echo fr ;; 2) echo en ;; 3) echo tr ;; 4) echo es ;;
    5) echo pt ;; 6) echo it ;; 7) echo ar ;;
  esac
}

# Réponse affirmative : vide (valeur par défaut), oui/yes localisé.
answer_is_yes() {
  case "$1" in
    ""|y|Y|o|O|e|E|s|S|ن|نعم) return 0 ;;
    *) return 1 ;;
  esac
}

# --------------------------- Dossiers par défaut ---------------------------

if [ "$(id -u)" -eq 0 ]; then
  DEFAULT_DIR="/opt/turquoisemind"
  DEFAULT_BIN_DIR="/usr/local/bin"
  DEFAULT_APPS_DIR="/usr/share/applications"
  DEFAULT_ICON_DIR="/usr/share/icons/hicolor/512x512/apps"
  IS_ROOT=1
else
  DEFAULT_DIR="$HOME/.local/share/turquoisemind"
  DEFAULT_BIN_DIR="$HOME/.local/bin"
  DEFAULT_APPS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
  DEFAULT_ICON_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/512x512/apps"
  IS_ROOT=0
fi

STATE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/turquoisemind"
STATE_FILE="$STATE_DIR/install.env"

# Ligne de l'archive collée à la fin de ce script.
SELF="$0"
PAYLOAD_MARKER="__TURQUOISEMIND_PAYLOAD_BELOW__"

extract_payload() {
  local dest="$1"
  local line
  line="$(awk -v marker="$PAYLOAD_MARKER" '$0 == marker { print NR; exit }' "$SELF")"
  if [ -z "$line" ]; then
    echo "Archive intégrée introuvable dans $SELF." >&2
    exit 1
  fi
  tail -n +"$((line + 1))" "$SELF" | tar -xz -C "$dest"
}

# ------------------------------ Désinstallation ------------------------------

if [ "$UNINSTALL" -eq 1 ]; then
  LANG_CHOICE="${LANG_CHOICE:-$(detect_lang)}"
  if [ -f "$STATE_FILE" ]; then
    # shellcheck disable=SC1090
    . "$STATE_FILE"
  fi
  if [ -z "${STATE_INSTALL_DIR:-}" ] && [ -z "${INSTALL_DIR:-}" ]; then
    msg not_installed
    exit 1
  fi
  TARGET_DIR="${INSTALL_DIR:-${STATE_INSTALL_DIR:-}}"
  if [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
    printf '%s' "$(msg uninstall_ask "$TARGET_DIR")"
    read -r answer || true
    if ! answer_is_yes "${answer:-y}"; then
      msg cancelled
      exit 0
    fi
  fi
  msg uninstalling
  rm -f "${STATE_APPS_DIR:-$DEFAULT_APPS_DIR}/$DESKTOP_ID.desktop"
  rm -f "${STATE_ICON_DIR:-$DEFAULT_ICON_DIR}/$DESKTOP_ID.png"
  rm -f "${STATE_BIN_DIR:-$DEFAULT_BIN_DIR}/$DESKTOP_ID"
  rm -rf "$TARGET_DIR"
  rm -f "$STATE_FILE"
  rmdir "$STATE_DIR" 2>/dev/null || true
  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q "${STATE_APPS_DIR:-$DEFAULT_APPS_DIR}" >/dev/null 2>&1 || true
  fi
  msg uninstalled
  exit 0
fi

# ------------------------------- Installation -------------------------------

if [ -n "$LANG_CHOICE" ]; then
  if ! is_supported_lang "$LANG_CHOICE"; then
    LANG_CHOICE="$(detect_lang)"
    msg bad_lang
  fi
else
  LANG_CHOICE="$(detect_lang)"
  if [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
    echo "TurquoiseMind — $(msg title)"
    echo "  1) Français (fr)     5) Português (pt)"
    echo "  2) English (en)      6) Italiano (it)"
    echo "  3) Türkçe (tr)       7) العربية (ar)"
    echo "  4) Español (es)"
    printf '%s' "$(msg lang_prompt)"
    read -r choice || true
    if [ -n "${choice:-}" ]; then
      picked="$(lang_from_number "$choice" || true)"
      if [ -n "$picked" ]; then
        LANG_CHOICE="$picked"
      fi
    fi
  fi
fi

if [ -z "$INSTALL_DIR" ]; then
  INSTALL_DIR="$DEFAULT_DIR"
  if [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
    printf '%s' "$(msg dir_prompt "$DEFAULT_DIR")"
    read -r answer || true
    if [ -n "${answer:-}" ]; then
      INSTALL_DIR="$answer"
    fi
  fi
fi
case "$INSTALL_DIR" in
  /*) ;;
  *)
    echo "Le dossier d'installation doit être un chemin absolu : $INSTALL_DIR" >&2
    exit 2 ;;
esac

CREATE_DESKTOP=1
if [ "$NO_DESKTOP" -eq 1 ]; then
  CREATE_DESKTOP=0
elif [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
  printf '%s' "$(msg desktop_prompt)"
  read -r answer || true
  if ! answer_is_yes "${answer:-}"; then
    CREATE_DESKTOP=0
  fi
fi

WORK="$(mktemp -d)"
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT

msg installing
extract_payload "$WORK"

if [ ! -f "$WORK/$BIN_NAME" ]; then
  echo "Archive invalide : binaire $BIN_NAME absent." >&2
  exit 1
fi

mkdir -p "$INSTALL_DIR"
cp -a "$WORK/." "$INSTALL_DIR/"
chmod 755 "$INSTALL_DIR/$BIN_NAME"

mkdir -p "$DEFAULT_BIN_DIR"
ln -sf "$INSTALL_DIR/$BIN_NAME" "$DEFAULT_BIN_DIR/$DESKTOP_ID"

if [ "$CREATE_DESKTOP" -eq 1 ]; then
  mkdir -p "$DEFAULT_APPS_DIR" "$DEFAULT_ICON_DIR"
  cp "$INSTALL_DIR/icon.png" "$DEFAULT_ICON_DIR/$DESKTOP_ID.png"
  cat > "$DEFAULT_APPS_DIR/$DESKTOP_ID.desktop" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=$APP_NAME
Comment=$(desktop_comment)
Exec="$INSTALL_DIR/$BIN_NAME"
Icon=$DESKTOP_ID
Terminal=false
Categories=Game;LogicGame;
StartupNotify=true
EOF
  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q "$DEFAULT_APPS_DIR" >/dev/null 2>&1 || true
  fi
fi

# Mémorise l'installation pour la désinstallation (--uninstall).
mkdir -p "$STATE_DIR"
cat > "$STATE_FILE" <<EOF
STATE_INSTALL_DIR='$INSTALL_DIR'
STATE_BIN_DIR='$DEFAULT_BIN_DIR'
STATE_APPS_DIR='$DEFAULT_APPS_DIR'
STATE_ICON_DIR='$DEFAULT_ICON_DIR'
EOF

echo
msg done
echo "  $(msg path_label)    $INSTALL_DIR"
echo "  $(msg launcher_label)  $DEFAULT_BIN_DIR/$DESKTOP_ID"
if [ "$CREATE_DESKTOP" -eq 1 ]; then
  echo "  $(msg desktop_label) $DEFAULT_APPS_DIR/$DESKTOP_ID.desktop"
else
  echo "  $(msg desktop_label) $(msg none)"
fi
echo
msg run_hint
echo "  $DEFAULT_BIN_DIR/$DESKTOP_ID"
if [ "$IS_ROOT" -eq 0 ]; then
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) echo; msg path_hint ;;
  esac
fi
exit 0

__TURQUOISEMIND_PAYLOAD_BELOW__
