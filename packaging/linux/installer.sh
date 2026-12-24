#!/usr/bin/env bash
# TurquoiseMind — installateur Linux universel (x86_64 et ARM 64).
#
# Un seul fichier .sh pour toutes les distributions et les deux
# architectures prises en charge (x86_64 et ARM 64 / aarch64).
#
# Ce script contient, après la ligne __TURQUOISEMIND_PAYLOAD_BELOW__ :
#   x64/    paquets .deb, .rpm et AppImage pour x86_64
#   arm64/  paquets .deb, .rpm et AppImage pour ARM 64
#   source/ archive du code source (.tar.gz), commune aux deux
#   icon.png
#
# Au lancement, il détecte l'architecture de la machine, vérifie les
# bibliothèques système nécessaires (GTK 3, OpenGL/EGL, X11 ou Wayland),
# puis la famille de la distribution (Debian, RPM, autre) et propose le
# format adapté :
#   Debian et dérivés : .deb, AppImage, code source (compilation locale)
#   Red Hat et dérivés : .rpm, AppImage, code source
#   Autres distributions : AppImage, code source
#
# Les placeholders @VERSION@ et @FLUTTER_VERSION@ sont remplacés par
# packaging/linux/make-installer.sh au moment de la construction.

set -euo pipefail

APP_NAME="TurquoiseMind"
DESKTOP_ID="turquoisemind"
BIN_NAME="turquoise_mind"
PKG_NAME="turquoisemind"
VERSION="@VERSION@"
FLUTTER_VERSION="@FLUTTER_VERSION@"

INSTALL_DIR=""
LANG_CHOICE=""
METHOD=""
NO_DESKTOP=0
UNINSTALL=0
ASSUME_YES=0

usage() {
  cat <<'EOF'
TurquoiseMind — installateur Linux

Usage : TurquoiseMind-<version>-linux-installer.sh [options]

  Un seul fichier pour x86_64 et ARM 64 (aarch64) et pour toutes les
  distributions Linux (Debian, Red Hat, autres).

  --method <nom>    Méthode d'installation sans passer par le menu :
                    deb, rpm, user, appimage ou source.
                    (deb : Debian et dérivés ; rpm : Red Hat et dérivés.)
                    user : dossier personnel, sans administrateur, avec
                    mises à jour automatiques (recommandé).
  --dir <dossier>   Dossier d'installation (user, AppImage et code source).
  --lang <code>     Langue du raccourci bureau : fr, en, tr, es, pt, it, ar.
  --no-desktop      Ne pas créer de raccourci dans le menu applications.
  --yes             Répondre oui par défaut à toutes les questions.
  --uninstall       Désinstaller TurquoiseMind.
  -h, --help        Afficher cette aide.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --method)     METHOD="${2:-}"; shift 2 ;;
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
  local loc="${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}"
  case "$loc" in
    tr*) echo tr ;;
    en*) echo en ;;
    es*) echo es ;;
    pt*) echo pt ;;
    it*) echo it ;;
    ar*) echo ar ;;
    *)   echo fr ;;
  esac
}

is_supported_lang() {
  case " fr en tr es pt it ar " in *" $1 "*) return 0 ;; *) return 1 ;; esac
}

# Messages de l'installateur dans les 7 langues de l'application.
msg() {
  local key="$1" arg="${2:-}" arg2="${3:-}"
  case "$LANG_CHOICE" in
    fr) case "$key" in
      title)                echo "Installation de TurquoiseMind $VERSION ($ARCH)" ;;
      lang_prompt)          printf "Choisissez la langue / Choose language [1-7] : " ;;
      detect_family)        printf "Système détecté : %s\n" "$arg" ;;
      family_debian)        echo "Debian et dérivés" ;;
      family_rpm)           echo "Red Hat / Fedora et dérivés" ;;
      family_other)         echo "autre distribution" ;;
      method_prompt)        echo "Que voulez-vous installer ?" ;;
      method_deb)           echo "Paquet .deb (installation système)" ;;
      method_rpm)           echo "Paquet .rpm (installation système)" ;;
      method_appimage)      echo "AppImage (fichier unique, sans installation système)" ;;
      method_user)          echo "Dossier utilisateur (sans mot de passe, mises à jour automatiques)" ;;
      method_source)        echo "Code source (compilation locale)" ;;
      choice_prompt)        printf "Votre choix [%s] : " "$arg" ;;
      bad_choice)           echo "Choix invalide, valeur par défaut utilisée." ;;
      dir_prompt)           printf "Dossier d'installation [%s] : " "$arg" ;;
      desktop_prompt)       printf "Créer un raccourci dans le menu applications ? [O/n] : " ;;
      uninstall_ask)        printf "Désinstaller TurquoiseMind ? [o/N] : " ;;
      installing)           echo "Installation en cours..." ;;
      done)                 echo "TurquoiseMind est installé." ;;
      path_label)           echo "Dossier :" ;;
      launcher_label)       echo "Commande :" ;;
      desktop_label)        echo "Raccourci menu applications :" ;;
      none)                 echo "aucun" ;;
      run_hint)             echo "Lancez TurquoiseMind depuis le menu applications, ou avec la commande :" ;;
      path_hint)            echo "Ajoutez ~/.local/bin à votre PATH si la commande n'est pas trouvée." ;;
      uninstalling)         echo "Désinstallation..." ;;
      uninstalled)          echo "TurquoiseMind a été désinstallé." ;;
      not_installed)        echo "Aucune installation de TurquoiseMind enregistrée pour cet utilisateur." ;;
      bad_lang)             echo "Langue inconnue (fr, en, tr, es, pt, it, ar). Langue par défaut : fr." ;;
      bad_method)           echo "Méthode inconnue ou non disponible sur cette distribution : $arg" ;;
      cancelled)            echo "Installation annulée." ;;
      need_root)            echo "Droits administrateur requis (root ou sudo) pour installer ce paquet." ;;
      user_root)            echo "N'utilisez pas sudo : cette installation se fait dans votre dossier personnel." ;;
      user_dir_busy)        echo "Ce dossier contient déjà d'autres fichiers. Choisissez un autre dossier." ;;
      pkg_installing)       echo "Installation du paquet système..." ;;
      pkg_done)             echo "Paquet installé. Désinstallation : avec votre gestionnaire de paquets (paquet turquoisemind)." ;;
      tools_missing)        printf "Outils manquants pour compiler : %s\n" "$arg" ;;
      tools_hint)           echo "Installez-les puis relancez ce fichier. Exemples :" ;;
      flutter_prompt)       printf "Flutter n'est pas installé. Télécharger Flutter %s (environ 1 Go) ? [O/n] : " "$arg" ;;
      flutter_downloading)  echo "Téléchargement de Flutter..." ;;
      flutter_failed)       echo "Téléchargement de Flutter impossible. Installez Flutter manuellement puis relancez." ;;
      source_building)      echo "Compilation en cours, cela peut prendre plusieurs minutes..." ;;
      source_build_failed)  echo "La compilation a échoué." ;;
      download_tool_missing) echo "curl ou wget est nécessaire pour télécharger Flutter." ;;
      unsupported_arch)     printf "Architecture non prise en charge : %s. Ce fichier fonctionne sur x86_64 et aarch64 (ARM 64).\n" "$arg" ;;
      libs_missing)         printf "Bibliothèques système manquantes : %s\n" "$arg" ;;
      libs_stop)            echo "Installez ces bibliothèques puis relancez ce fichier." ;;
      libs_pkg)             echo "Le gestionnaire de paquets peut les installer automatiquement ; l'installation continue." ;;
    esac ;;
    en) case "$key" in
      title)                echo "Installing TurquoiseMind $VERSION ($ARCH)" ;;
      lang_prompt)          printf "Choose language / Choisissez la langue [1-7] : " ;;
      detect_family)        printf "Detected system: %s\n" "$arg" ;;
      family_debian)        echo "Debian and derivatives" ;;
      family_rpm)           echo "Red Hat / Fedora and derivatives" ;;
      family_other)         echo "other distribution" ;;
      method_prompt)        echo "What do you want to install?" ;;
      method_deb)           echo ".deb package (system install)" ;;
      method_rpm)           echo ".rpm package (system install)" ;;
      method_appimage)      echo "AppImage (single file, no system install)" ;;
      method_user)          echo "User folder (no password, automatic updates)" ;;
      method_source)        echo "Source code (local build)" ;;
      choice_prompt)        printf "Your choice [%s] : " "$arg" ;;
      bad_choice)           echo "Invalid choice, default used." ;;
      dir_prompt)           printf "Installation folder [%s] : " "$arg" ;;
      desktop_prompt)       printf "Create an application menu shortcut? [Y/n] : " ;;
      uninstall_ask)        printf "Uninstall TurquoiseMind? [y/N] : " ;;
      installing)           echo "Installing..." ;;
      done)                 echo "TurquoiseMind is installed." ;;
      path_label)           echo "Folder:" ;;
      launcher_label)       echo "Command:" ;;
      desktop_label)        echo "Application menu shortcut:" ;;
      none)                 echo "none" ;;
      run_hint)             echo "Start TurquoiseMind from the application menu, or with the command:" ;;
      path_hint)            echo "Add ~/.local/bin to your PATH if the command is not found." ;;
      uninstalling)         echo "Uninstalling..." ;;
      uninstalled)          echo "TurquoiseMind has been uninstalled." ;;
      not_installed)        echo "No TurquoiseMind installation recorded for this user." ;;
      bad_lang)             echo "Unknown language (fr, en, tr, es, pt, it, ar). Default: fr." ;;
      bad_method)           echo "Unknown method or not available on this distribution: $arg" ;;
      cancelled)            echo "Installation cancelled." ;;
      need_root)            echo "Administrator rights (root or sudo) are required to install this package." ;;
      user_root)            echo "Do not use sudo: this install goes into your own home folder." ;;
      user_dir_busy)        echo "This folder already contains other files. Choose another folder." ;;
      pkg_installing)       echo "Installing the system package..." ;;
      pkg_done)             echo "Package installed. To remove it, use your package manager (package turquoisemind)." ;;
      tools_missing)        printf "Missing tools to build: %s\n" "$arg" ;;
      tools_hint)           echo "Install them, then run this file again. Examples:" ;;
      flutter_prompt)       printf "Flutter is not installed. Download Flutter %s (about 1 GB)? [Y/n] : " "$arg" ;;
      flutter_downloading)  echo "Downloading Flutter..." ;;
      flutter_failed)       echo "Flutter download failed. Install Flutter manually, then run this file again." ;;
      source_building)      echo "Building, this may take several minutes..." ;;
      source_build_failed)  echo "The build failed." ;;
      download_tool_missing) echo "curl or wget is required to download Flutter." ;;
      unsupported_arch)     printf "Unsupported architecture: %s. This file works on x86_64 and aarch64 (ARM 64).\n" "$arg" ;;
      libs_missing)         printf "Missing system libraries: %s\n" "$arg" ;;
      libs_stop)            echo "Install these libraries, then run this file again." ;;
      libs_pkg)             echo "The package manager can install them automatically; installation continues." ;;
    esac ;;
    tr) case "$key" in
      title)                echo "TurquoiseMind $VERSION ($ARCH) kurulumu" ;;
      lang_prompt)          printf "Dil seçin / Choose language [1-7] : " ;;
      detect_family)        printf "Algılanan sistem: %s\n" "$arg" ;;
      family_debian)        echo "Debian ve türevleri" ;;
      family_rpm)           echo "Red Hat / Fedora ve türevleri" ;;
      family_other)         echo "diğer dağıtım" ;;
      method_prompt)        echo "Neyi kurmak istiyorsunuz?" ;;
      method_deb)           echo ".deb paketi (sistem kurulumu)" ;;
      method_rpm)           echo ".rpm paketi (sistem kurulumu)" ;;
      method_appimage)      echo "AppImage (tek dosya, sistem kurulumu yok)" ;;
      method_user)          echo "Kullanıcı klasörü (parola yok, otomatik güncellemeler)" ;;
      method_source)        echo "Kaynak kodu (yerel derleme)" ;;
      choice_prompt)        printf "Seçiminiz [%s] : " "$arg" ;;
      bad_choice)           echo "Geçersiz seçim, varsayılan kullanıldı." ;;
      dir_prompt)           printf "Kurulum klasörü [%s] : " "$arg" ;;
      desktop_prompt)       printf "Uygulama menüsünde kısayol oluşturulsun mu? [E/h] : " ;;
      uninstall_ask)        printf "TurquoiseMind kaldırılsın mı? [e/H] : " ;;
      installing)           echo "Kuruluyor..." ;;
      done)                 echo "TurquoiseMind kuruldu." ;;
      path_label)           echo "Klasör:" ;;
      launcher_label)       echo "Komut:" ;;
      desktop_label)        echo "Uygulama menüsü kısayolu:" ;;
      none)                 echo "yok" ;;
      run_hint)             echo "TurquoiseMind'ı uygulama menüsünden veya şu komutla başlatın:" ;;
      path_hint)            echo "Komut bulunamazsa ~/.local/bin klasörünü PATH değişkeninize ekleyin." ;;
      uninstalling)         echo "Kaldırılıyor..." ;;
      uninstalled)          echo "TurquoiseMind kaldırıldı." ;;
      not_installed)        echo "Bu kullanıcı için kayıtlı TurquoiseMind kurulumu yok." ;;
      bad_lang)             echo "Bilinmeyen dil (fr, en, tr, es, pt, it, ar). Varsayılan: fr." ;;
      bad_method)           echo "Bilinmeyen yöntem ya da bu dağıtımda kullanılamaz: $arg" ;;
      cancelled)            echo "Kurulum iptal edildi." ;;
      need_root)            echo "Bu paketi kurmak için yönetici hakları (root veya sudo) gerekir." ;;
      user_root)            echo "sudo kullanmayın: bu kurulum kendi ana klasörünüze yapılır." ;;
      user_dir_busy)        echo "Bu klasörde başka dosyalar var. Başka bir klasör seçin." ;;
      pkg_installing)       echo "Sistem paketi kuruluyor..." ;;
      pkg_done)             echo "Paket kuruldu. Kaldırmak için paket yöneticinizi kullanın (paket turquoisemind)." ;;
      tools_missing)        printf "Derleme için eksik araçlar: %s\n" "$arg" ;;
      tools_hint)           echo "Bunları kurun ve bu dosyayı yeniden çalıştırın. Örnekler:" ;;
      flutter_prompt)       printf "Flutter kurulu değil. Flutter %s indirilsin mi (yaklaşık 1 GB)? [E/h] : " "$arg" ;;
      flutter_downloading)  echo "Flutter indiriliyor..." ;;
      flutter_failed)       echo "Flutter indirilemedi. Flutter'ı elle kurun ve bu dosyayı yeniden çalıştırın." ;;
      source_building)      echo "Derleniyor, bu birkaç dakika sürebilir..." ;;
      source_build_failed)  echo "Derleme başarısız oldu." ;;
      download_tool_missing) echo "Flutter indirmek için curl veya wget gerekir." ;;
      unsupported_arch)     printf "Desteklenmeyen mimari: %s. Bu dosya x86_64 ve aarch64 (ARM 64) üzerinde çalışır.\n" "$arg" ;;
      libs_missing)         printf "Eksik sistem kütüphaneleri: %s\n" "$arg" ;;
      libs_stop)            echo "Bu kütüphaneleri kurun ve bu dosyayı yeniden çalıştırın." ;;
      libs_pkg)             echo "Paket yöneticisi bunları otomatik kurabilir; kurulum devam ediyor." ;;
    esac ;;
    es) case "$key" in
      title)                echo "Instalación de TurquoiseMind $VERSION ($ARCH)" ;;
      lang_prompt)          printf "Elija el idioma / Choose language [1-7] : " ;;
      detect_family)        printf "Sistema detectado: %s\n" "$arg" ;;
      family_debian)        echo "Debian y derivados" ;;
      family_rpm)           echo "Red Hat / Fedora y derivados" ;;
      family_other)         echo "otra distribución" ;;
      method_prompt)        echo "¿Qué desea instalar?" ;;
      method_deb)           echo "Paquete .deb (instalación del sistema)" ;;
      method_rpm)           echo "Paquete .rpm (instalación del sistema)" ;;
      method_appimage)      echo "AppImage (archivo único, sin instalación)" ;;
      method_user)          echo "Carpeta de usuario (sin contraseña, actualizaciones automáticas)" ;;
      method_source)        echo "Código fuente (compilación local)" ;;
      choice_prompt)        printf "Su elección [%s] : " "$arg" ;;
      bad_choice)           echo "Elección no válida, se usa el valor por defecto." ;;
      dir_prompt)           printf "Carpeta de instalación [%s] : " "$arg" ;;
      desktop_prompt)       printf "¿Crear un acceso directo en el menú de aplicaciones? [S/n] : " ;;
      uninstall_ask)        printf "¿Desinstalar TurquoiseMind? [s/N] : " ;;
      installing)           echo "Instalando..." ;;
      done)                 echo "TurquoiseMind está instalado." ;;
      path_label)           echo "Carpeta:" ;;
      launcher_label)       echo "Comando:" ;;
      desktop_label)        echo "Acceso directo en el menú:" ;;
      none)                 echo "ninguno" ;;
      run_hint)             echo "Inicie TurquoiseMind desde el menú de aplicaciones o con el comando:" ;;
      path_hint)            echo "Añada ~/.local/bin a su PATH si no se encuentra el comando." ;;
      uninstalling)         echo "Desinstalando..." ;;
      uninstalled)          echo "TurquoiseMind se ha desinstalado." ;;
      not_installed)        echo "No hay ninguna instalación de TurquoiseMind registrada para este usuario." ;;
      bad_lang)             echo "Idioma desconocido (fr, en, tr, es, pt, it, ar). Por defecto: fr." ;;
      bad_method)           echo "Método desconocido o no disponible en esta distribución: $arg" ;;
      cancelled)            echo "Instalación cancelada." ;;
      need_root)            echo "Se necesitan permisos de administrador (root o sudo) para instalar este paquete." ;;
      user_root)            echo "No use sudo: esta instalación va en su carpeta personal." ;;
      user_dir_busy)        echo "Esta carpeta ya contiene otros archivos. Elija otra carpeta." ;;
      pkg_installing)       echo "Instalando el paquete del sistema..." ;;
      pkg_done)             echo "Paquete instalado. Para desinstalarlo, use su gestor de paquetes (paquete turquoisemind)." ;;
      tools_missing)        printf "Faltan herramientas para compilar: %s\n" "$arg" ;;
      tools_hint)           echo "Instálelas y vuelva a ejecutar este archivo. Ejemplos:" ;;
      flutter_prompt)       printf "Flutter no está instalado. ¿Descargar Flutter %s (unos 1 GB)? [S/n] : " "$arg" ;;
      flutter_downloading)  echo "Descargando Flutter..." ;;
      flutter_failed)       echo "No se pudo descargar Flutter. Instálelo manualmente y vuelva a ejecutar." ;;
      source_building)      echo "Compilando, puede tardar varios minutos..." ;;
      source_build_failed)  echo "La compilación ha fallado." ;;
      download_tool_missing) echo "Se necesita curl o wget para descargar Flutter." ;;
      unsupported_arch)     printf "Arquitectura no compatible: %s. Este archivo funciona en x86_64 y aarch64 (ARM 64).\n" "$arg" ;;
      libs_missing)         printf "Bibliotecas del sistema que faltan: %s\n" "$arg" ;;
      libs_stop)            echo "Instale estas bibliotecas y vuelva a ejecutar este archivo." ;;
      libs_pkg)             echo "El gestor de paquetes puede instalarlas automáticamente; la instalación continúa." ;;
    esac ;;
    pt) case "$key" in
      title)                echo "Instalação do TurquoiseMind $VERSION ($ARCH)" ;;
      lang_prompt)          printf "Escolha o idioma / Choose language [1-7] : " ;;
      detect_family)        printf "Sistema detetado: %s\n" "$arg" ;;
      family_debian)        echo "Debian e derivados" ;;
      family_rpm)           echo "Red Hat / Fedora e derivados" ;;
      family_other)         echo "outra distribuição" ;;
      method_prompt)        echo "O que deseja instalar?" ;;
      method_deb)           echo "Pacote .deb (instalação no sistema)" ;;
      method_rpm)           echo "Pacote .rpm (instalação no sistema)" ;;
      method_appimage)      echo "AppImage (arquivo único, sem instalação)" ;;
      method_user)          echo "Pasta do utilizador (sem palavra-passe, atualizações automáticas)" ;;
      method_source)        echo "Código-fonte (compilação local)" ;;
      choice_prompt)        printf "Sua escolha [%s] : " "$arg" ;;
      bad_choice)           echo "Escolha inválida, valor padrão usado." ;;
      dir_prompt)           printf "Pasta de instalação [%s] : " "$arg" ;;
      desktop_prompt)       printf "Criar um atalho no menu de aplicativos? [S/n] : " ;;
      uninstall_ask)        printf "Desinstalar o TurquoiseMind? [s/N] : " ;;
      installing)           echo "Instalando..." ;;
      done)                 echo "TurquoiseMind está instalado." ;;
      path_label)           echo "Pasta:" ;;
      launcher_label)       echo "Comando:" ;;
      desktop_label)        echo "Atalho no menu:" ;;
      none)                 echo "nenhum" ;;
      run_hint)             echo "Inicie o TurquoiseMind pelo menu de aplicativos ou com o comando:" ;;
      path_hint)            echo "Adicione ~/.local/bin ao seu PATH se o comando não for encontrado." ;;
      uninstalling)         echo "Desinstalando..." ;;
      uninstalled)          echo "O TurquoiseMind foi desinstalado." ;;
      not_installed)        echo "Nenhuma instalação do TurquoiseMind registrada para este usuário." ;;
      bad_lang)             echo "Idioma desconhecido (fr, en, tr, es, pt, it, ar). Padrão: fr." ;;
      bad_method)           echo "Método desconhecido ou indisponível nesta distribuição: $arg" ;;
      cancelled)            echo "Instalação cancelada." ;;
      need_root)            echo "São necessários privilégios de administrador (root ou sudo) para instalar este pacote." ;;
      user_root)            echo "Não use sudo: esta instalação vai para a sua pasta pessoal." ;;
      user_dir_busy)        echo "Esta pasta já contém outros ficheiros. Escolha outra pasta." ;;
      pkg_installing)       echo "Instalando o pacote do sistema..." ;;
      pkg_done)             echo "Pacote instalado. Para removê-lo, use seu gerenciador de pacotes (pacote turquoisemind)." ;;
      tools_missing)        printf "Ferramentas ausentes para compilar: %s\n" "$arg" ;;
      tools_hint)           echo "Instale-as e execute este arquivo novamente. Exemplos:" ;;
      flutter_prompt)       printf "O Flutter não está instalado. Baixar o Flutter %s (cerca de 1 GB)? [S/n] : " "$arg" ;;
      flutter_downloading)  echo "Baixando o Flutter..." ;;
      flutter_failed)       echo "Não foi possível baixar o Flutter. Instale-o manualmente e execute novamente." ;;
      source_building)      echo "Compilando, isso pode levar vários minutos..." ;;
      source_build_failed)  echo "A compilação falhou." ;;
      download_tool_missing) echo "curl ou wget é necessário para baixar o Flutter." ;;
      unsupported_arch)     printf "Arquitetura não suportada: %s. Este arquivo funciona em x86_64 e aarch64 (ARM 64).\n" "$arg" ;;
      libs_missing)         printf "Bibliotecas do sistema em falta: %s\n" "$arg" ;;
      libs_stop)            echo "Instale estas bibliotecas e execute este arquivo novamente." ;;
      libs_pkg)             echo "O gerenciador de pacotes pode instalá-las automaticamente; a instalação continua." ;;
    esac ;;
    it) case "$key" in
      title)                echo "Installazione di TurquoiseMind $VERSION ($ARCH)" ;;
      lang_prompt)          printf "Scegli la lingua / Choose language [1-7] : " ;;
      detect_family)        printf "Sistema rilevato: %s\n" "$arg" ;;
      family_debian)        echo "Debian e derivate" ;;
      family_rpm)           echo "Red Hat / Fedora e derivate" ;;
      family_other)         echo "altra distribuzione" ;;
      method_prompt)        echo "Cosa vuoi installare?" ;;
      method_deb)           echo "Pacchetto .deb (installazione di sistema)" ;;
      method_rpm)           echo "Pacchetto .rpm (installazione di sistema)" ;;
      method_appimage)      echo "AppImage (file unico, senza installazione)" ;;
      method_user)          echo "Cartella utente (senza password, aggiornamenti automatici)" ;;
      method_source)        echo "Codice sorgente (compilazione locale)" ;;
      choice_prompt)        printf "La tua scelta [%s] : " "$arg" ;;
      bad_choice)           echo "Scelta non valida, usato il valore predefinito." ;;
      dir_prompt)           printf "Cartella di installazione [%s] : " "$arg" ;;
      desktop_prompt)       printf "Creare un collegamento nel menu applicazioni? [S/n] : " ;;
      uninstall_ask)        printf "Disinstallare TurquoiseMind? [s/N] : " ;;
      installing)           echo "Installazione in corso..." ;;
      done)                 echo "TurquoiseMind è installato." ;;
      path_label)           echo "Cartella:" ;;
      launcher_label)       echo "Comando:" ;;
      desktop_label)        echo "Collegamento nel menu:" ;;
      none)                 echo "nessuno" ;;
      run_hint)             echo "Avvia TurquoiseMind dal menu applicazioni o con il comando:" ;;
      path_hint)            echo "Aggiungi ~/.local/bin al PATH se il comando non viene trovato." ;;
      uninstalling)         echo "Disinstallazione..." ;;
      uninstalled)          echo "TurquoiseMind è stato disinstallato." ;;
      not_installed)        echo "Nessuna installazione di TurquoiseMind registrata per questo utente." ;;
      bad_lang)             echo "Lingua sconosciuta (fr, en, tr, es, pt, it, ar). Predefinita: fr." ;;
      bad_method)           echo "Metodo sconosciuto o non disponibile su questa distribuzione: $arg" ;;
      cancelled)            echo "Installazione annullata." ;;
      need_root)            echo "Servono diritti di amministratore (root o sudo) per installare questo pacchetto." ;;
      user_root)            echo "Non usare sudo: questa installazione va nella tua cartella personale." ;;
      user_dir_busy)        echo "Questa cartella contiene già altri file. Scegli un'altra cartella." ;;
      pkg_installing)       echo "Installazione del pacchetto di sistema..." ;;
      pkg_done)             echo "Pacchetto installato. Per rimuoverlo usa il tuo gestore di pacchetti (pacchetto turquoisemind)." ;;
      tools_missing)        printf "Strumenti mancanti per compilare: %s\n" "$arg" ;;
      tools_hint)           echo "Installali e rilancia questo file. Esempi:" ;;
      flutter_prompt)       printf "Flutter non è installato. Scaricare Flutter %s (circa 1 GB)? [S/n] : " "$arg" ;;
      flutter_downloading)  echo "Download di Flutter..." ;;
      flutter_failed)       echo "Download di Flutter non riuscito. Installa Flutter manualmente e riprova." ;;
      source_building)      echo "Compilazione in corso, può richiedere diversi minuti..." ;;
      source_build_failed)  echo "La compilazione non è riuscita." ;;
      download_tool_missing) echo "Serve curl o wget per scaricare Flutter." ;;
      unsupported_arch)     printf "Architettura non supportata: %s. Questo file funziona su x86_64 e aarch64 (ARM 64).\n" "$arg" ;;
      libs_missing)         printf "Librerie di sistema mancanti: %s\n" "$arg" ;;
      libs_stop)            echo "Installa queste librerie e rilancia questo file." ;;
      libs_pkg)             echo "Il gestore di pacchetti può installarle automaticamente; l'installazione continua." ;;
    esac ;;
    ar) case "$key" in
      title)                echo "تثبيت TurquoiseMind $VERSION ($ARCH)" ;;
      lang_prompt)          printf "اختر اللغة / Choose language [1-7] : " ;;
      detect_family)        printf "النظام المكتشف: %s\n" "$arg" ;;
      family_debian)        echo "Debian ومشتقاتها" ;;
      family_rpm)           echo "Red Hat / Fedora ومشتقاتها" ;;
      family_other)         echo "توزيعة أخرى" ;;
      method_prompt)        echo "ماذا تريد أن تثبّت؟" ;;
      method_deb)           echo "حزمة .deb (تثبيت في النظام)" ;;
      method_rpm)           echo "حزمة .rpm (تثبيت في النظام)" ;;
      method_appimage)      echo "AppImage (ملف واحد، بدون تثبيت في النظام)" ;;
      method_user)          echo "مجلد المستخدم (بدون كلمة مرور، تحديثات تلقائية)" ;;
      method_source)        echo "الشيفرة المصدرية (بناء محلي)" ;;
      choice_prompt)        printf "اختيارك [%s] : " "$arg" ;;
      bad_choice)           echo "اختيار غير صالح، تم استخدام القيمة الافتراضية." ;;
      dir_prompt)           printf "مجلد التثبيت [%s] : " "$arg" ;;
      desktop_prompt)       printf "إنشاء اختصار في قائمة التطبيقات؟ [ن/ي] : " ;;
      uninstall_ask)        printf "إزالة TurquoiseMind؟ [ن/ي] : " ;;
      installing)           echo "جارٍ التثبيت..." ;;
      done)                 echo "تم تثبيت TurquoiseMind." ;;
      path_label)           echo "المجلد:" ;;
      launcher_label)       echo "الأمر:" ;;
      desktop_label)        echo "اختصار قائمة التطبيقات:" ;;
      none)                 echo "لا يوجد" ;;
      run_hint)             echo "شغّل TurquoiseMind من قائمة التطبيقات أو بالأمر:" ;;
      path_hint)            echo "أضف ‎~/.local/bin إلى PATH إذا لم يُعثر على الأمر." ;;
      uninstalling)         echo "جارٍ الإزالة..." ;;
      uninstalled)          echo "تمت إزالة TurquoiseMind." ;;
      not_installed)        echo "لا يوجد تثبيت مسجّل لـ TurquoiseMind لهذا المستخدم." ;;
      bad_lang)             echo "لغة غير معروفة (fr, en, tr, es, pt, it, ar). الافتراضية: fr." ;;
      bad_method)           echo "طريقة غير معروفة أو غير متاحة على هذه التوزيعة: $arg" ;;
      cancelled)            echo "تم إلغاء التثبيت." ;;
      need_root)            echo "صلاحيات المسؤول (root أو sudo) مطلوبة لتثبيت هذه الحزمة." ;;
      user_root)            echo "لا تستخدم sudo: هذا التثبيت يتم في مجلدك الشخصي." ;;
      user_dir_busy)        echo "هذا المجلد يحتوي بالفعل على ملفات أخرى. اختر مجلدًا آخر." ;;
      pkg_installing)       echo "جارٍ تثبيت حزمة النظام..." ;;
      pkg_done)             echo "تم تثبيت الحزمة. لإزالتها استخدم مدير الحزم (الحزمة turquoisemind)." ;;
      tools_missing)        printf "أدوات ناقصة للبناء: %s\n" "$arg" ;;
      tools_hint)           echo "ثبّتها ثم أعد تشغيل هذا الملف. أمثلة:" ;;
      flutter_prompt)       printf "Flutter غير مثبّت. تنزيل Flutter %s (حوالي 1 غيغابايت)؟ [ن/ي] : " "$arg" ;;
      flutter_downloading)  echo "جارٍ تنزيل Flutter..." ;;
      flutter_failed)       echo "تعذّر تنزيل Flutter. ثبّته يدويًا ثم أعد المحاولة." ;;
      source_building)      echo "جارٍ البناء، قد يستغرق عدة دقائق..." ;;
      source_build_failed)  echo "فشل البناء." ;;
      download_tool_missing) echo "يجب توفّر curl أو wget لتنزيل Flutter." ;;
      unsupported_arch)     printf "معمارية غير مدعومة: %s. يعمل هذا الملف على x86_64 وaarch64 (ARM 64).\n" "$arg" ;;
      libs_missing)         printf "مكتبات النظام الناقصة: %s\n" "$arg" ;;
      libs_stop)            echo "ثبّت هذه المكتبات ثم أعد تشغيل هذا الملف." ;;
      libs_pkg)             echo "يمكن لمدير الحزم تثبيتها تلقائيًا؛ التثبيت مستمر." ;;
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

# ------------------------- Détection de la distribution -------------------------

# Retourne "debian" (ou dérivés), "rpm" (Red Hat, Fedora, SUSE...) ou "other".
detect_family() {
  local id="" like=""
  if [ -r /etc/os-release ]; then
    id="$( . /etc/os-release 2>/dev/null; printf '%s' "${ID:-}" )"
    like="$( . /etc/os-release 2>/dev/null; printf '%s' "${ID_LIKE:-}" )"
  fi
  local tokens=" $id $like "
  case "$tokens" in
    *" debian "*|*" ubuntu "*|*" raspbian "*|*" linuxmint "*|*" pop "*|*" elementary "*|*" zorin "*|*" kali "*)
      echo debian ;;
    *" rhel "*|*" redhat "*|*" fedora "*|*" centos "*|*" rocky "*|*" almalinux "*|*" ol "*|*" suse "*|*" opensuse"*|*" amzn "*|*" sles "*|*" sled "*|*" mageia "*)
      echo rpm ;;
    *)
      echo other ;;
  esac
}

OS_ID="linux"
if [ -r /etc/os-release ]; then
  OS_ID="$( . /etc/os-release 2>/dev/null; printf '%s' "${PRETTY_NAME:-${ID:-linux}}" )"
fi

FAMILY="$(detect_family)"

if [ "$(id -u)" -eq 0 ]; then
  IS_ROOT=1
  DEFAULT_APPIMAGE_DIR="/opt/turquoisemind"
  DEFAULT_SOURCE_DIR="/opt/turquoisemind"
  DEFAULT_BIN_DIR="/usr/local/bin"
  DEFAULT_APPS_DIR="/usr/share/applications"
  DEFAULT_ICON_DIR="/usr/share/icons/hicolor/512x512/apps"
else
  IS_ROOT=0
  DEFAULT_APPIMAGE_DIR="$HOME/Applications"
  DEFAULT_SOURCE_DIR="$HOME/.local/share/turquoisemind"
  DEFAULT_BIN_DIR="$HOME/.local/bin"
  DEFAULT_APPS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
  DEFAULT_ICON_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/512x512/apps"
fi

STATE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/turquoisemind"
DEFAULT_USER_APP_DIR="$HOME/.local/share/turquoisemind/app"
STATE_FILE="$STATE_DIR/install.env"
CACHE_ROOT="${XDG_CACHE_HOME:-$HOME/.cache}/turquoisemind"
FLUTTER_CACHE="$CACHE_ROOT/flutter"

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

write_desktop_shortcut() {
  local exec_path="$1"
  mkdir -p "$DEFAULT_APPS_DIR" "$DEFAULT_ICON_DIR"
  cp "$WORK/icon.png" "$DEFAULT_ICON_DIR/$DESKTOP_ID.png"
  cat > "$DEFAULT_APPS_DIR/$DESKTOP_ID.desktop" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=$APP_NAME
Comment=$(desktop_comment)
Exec="$exec_path"
Icon=$DESKTOP_ID
Terminal=false
Categories=Game;LogicGame;
StartupNotify=true
EOF
  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q "$DEFAULT_APPS_DIR" >/dev/null 2>&1 || true
  fi
}

save_state() {
  local method="$1" dir="${2:-}"
  mkdir -p "$STATE_DIR"
  cat > "$STATE_FILE" <<EOF
STATE_METHOD='$method'
STATE_INSTALL_DIR='$dir'
STATE_BIN_DIR='$DEFAULT_BIN_DIR'
STATE_APPS_DIR='$DEFAULT_APPS_DIR'
STATE_ICON_DIR='$DEFAULT_ICON_DIR'
EOF
}

print_summary() {
  local dir="$1"
  echo
  msg done
  if [ -n "$dir" ]; then
    echo "  $(msg path_label)    $dir"
  fi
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
}

ask_language() {
  if [ -n "$LANG_CHOICE" ]; then
    if ! is_supported_lang "$LANG_CHOICE"; then
      LANG_CHOICE="$(detect_lang)"
      msg bad_lang
    fi
    return 0
  fi
  LANG_CHOICE="$(detect_lang)"
  if [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
    echo "  1) Français (fr)     5) Português (pt)"
    echo "  2) English (en)      6) Italiano (it)"
    echo "  3) Türkçe (tr)       7) العربية (ar)"
    echo "  4) Español (es)"
    printf '%s' "$(msg lang_prompt)"
    local choice="" picked=""
    read -r choice || true
    if [ -n "${choice:-}" ]; then
      picked="$(lang_from_number "$choice" || true)"
      if [ -n "$picked" ]; then
        LANG_CHOICE="$picked"
      fi
    fi
  fi
}

require_root() {
  if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
    return 0
  fi
  if command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
    return 0
  fi
  msg need_root >&2
  exit 1
}

# -------------------- Architecture et bibliothèques système --------------------

# L'archive contient les fichiers pour x86_64 et ARM 64. Choisit le dossier
# correspondant à la machine. Les autres architectures sont refusées.
MACHINE_ARCH="$(uname -m)"
case "$MACHINE_ARCH" in
  x86_64|amd64)  ARCH="x64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *)
    if [ -z "$LANG_CHOICE" ] || ! is_supported_lang "$LANG_CHOICE"; then
      LANG_CHOICE="$(detect_lang)"
    fi
    msg unsupported_arch "$MACHINE_ARCH" >&2
    exit 1
    ;;
esac

BASE_NAME="$APP_NAME-$VERSION-linux-$ARCH"
DEB_FILE="$BASE_NAME.deb"
RPM_FILE="$BASE_NAME.rpm"
APPIMAGE_FILE="$BASE_NAME.AppImage"
PORTABLE_FILE="$BASE_NAME-portable.tar.gz"
SOURCE_FILE="$APP_NAME-$VERSION-source.tar.gz"

# Vrai si la bibliothèque partagée (soname) est présente sur le système.
lib_present() {
  local soname="$1" dir
  if command -v ldconfig >/dev/null 2>&1; then
    ldconfig -p 2>/dev/null | awk -v lib="$soname" '$1 == lib { found = 1 } END { exit !found }'
    return $?
  fi
  for dir in /lib /usr/lib /lib64 /usr/lib64 \
             /lib/x86_64-linux-gnu /usr/lib/x86_64-linux-gnu \
             /lib/aarch64-linux-gnu /usr/lib/aarch64-linux-gnu; do
    [ -e "$dir/$soname" ] && return 0
  done
  return 1
}

# Affiche la commande d'installation des bibliothèques selon la famille.
print_libs_hint() {
  case "$FAMILY" in
    debian)
      local gtk_pkg="libgtk-3-0" id="" ver=""
      if [ -r /etc/os-release ]; then
        id="$( . /etc/os-release 2>/dev/null; printf '%s' "${ID:-}" )"
        ver="$( . /etc/os-release 2>/dev/null; printf '%s' "${VERSION_ID:-}" )"
      fi
      # Ubuntu 24.04+ et Debian 13+ utilisent le nom « t64 » pour GTK 3.
      case "$id:$ver" in
        ubuntu:2[4-9]*|ubuntu:[3-9][0-9]*|debian:1[3-9]*|debian:[2-9][0-9]*) gtk_pkg="libgtk-3-0t64" ;;
      esac
      echo "  Debian/Ubuntu : sudo apt-get install -y $gtk_pkg libstdc++6 libgl1 libegl1 libx11-6 libwayland-client0 libwayland-egl1" >&2
      ;;
    rpm)
      echo "  Fedora/RHEL   : sudo dnf install -y gtk3 libstdc++ mesa-libGL mesa-libEGL libX11 libwayland-client libwayland-egl" >&2
      ;;
    *)
      echo "  Autres        : gtk3, Mesa (OpenGL/EGL), libX11, libwayland-client, libwayland-egl" >&2
      ;;
  esac
}

# Vérifie les bibliothèques dont l'application a besoin pour démarrer :
# GTK 3 (et ses dépendances), OpenGL/EGL, puis X11 ou Wayland selon la
# session graphique. Si une session n'est pas visible (SSH...), X11 et
# Wayland ne sont pas exigés.
check_runtime_libraries() {
  local missing=() lib session="${XDG_SESSION_TYPE:-}"
  for lib in libgtk-3.so.0 libgdk-3.so.0 libglib-2.0.so.0 \
             libpango-1.0.so.0 libcairo.so.2 libgdk_pixbuf-2.0.so.0 \
             libstdc++.so.6; do
    lib_present "$lib" || missing+=("$lib")
  done
  if ! lib_present libGL.so.1 && ! lib_present libEGL.so.1; then
    missing+=("libGL.so.1 / libEGL.so.1 (OpenGL)")
  fi
  if [ -n "${WAYLAND_DISPLAY:-}" ] || [ "$session" = "wayland" ]; then
    lib_present libwayland-client.so.0 || missing+=("libwayland-client.so.0 (Wayland)")
    lib_present libwayland-egl.so.1 || missing+=("libwayland-egl.so.1 (Wayland EGL)")
  elif [ -n "${DISPLAY:-}" ] || [ "$session" = "x11" ]; then
    lib_present libX11.so.6 || missing+=("libX11.so.6 (X11)")
  fi
  if [ "${#missing[@]}" -eq 0 ]; then
    return 0
  fi
  msg libs_missing "${missing[*]}" >&2
  print_libs_hint
  case "$METHOD" in
    deb|rpm)
      msg libs_pkg ;;
    *)
      msg libs_stop >&2
      exit 1 ;;
  esac
}

# ------------------------------ Désinstallation ------------------------------

if [ "$UNINSTALL" -eq 1 ]; then
  LANG_CHOICE="${LANG_CHOICE:-$(detect_lang)}"
  if [ -f "$STATE_FILE" ]; then
    # shellcheck disable=SC1090
    . "$STATE_FILE"
  fi
  if [ -z "${STATE_METHOD:-}" ]; then
    msg not_installed
    exit 1
  fi
  if [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
    printf '%s' "$(msg uninstall_ask)"
    read -r answer || true
    if ! answer_is_yes "${answer:-}"; then
      msg cancelled
      exit 0
    fi
  fi
  msg uninstalling
  case "$STATE_METHOD" in
    deb)
      require_root
      if command -v apt-get >/dev/null 2>&1; then
        $SUDO apt-get remove -y "$PKG_NAME"
      else
        $SUDO dpkg -r "$PKG_NAME"
      fi
      ;;
    rpm)
      require_root
      if command -v dnf >/dev/null 2>&1; then
        $SUDO dnf remove -y "$PKG_NAME"
      elif command -v yum >/dev/null 2>&1; then
        $SUDO yum remove -y "$PKG_NAME"
      else
        $SUDO rpm -e "$PKG_NAME"
      fi
      ;;
    user|appimage|source)
      rm -f "${STATE_BIN_DIR:-$DEFAULT_BIN_DIR}/$DESKTOP_ID"
      rm -f "${STATE_APPS_DIR:-$DEFAULT_APPS_DIR}/$DESKTOP_ID.desktop"
      rm -f "${STATE_ICON_DIR:-$DEFAULT_ICON_DIR}/$DESKTOP_ID.png"
      if [ -n "${STATE_INSTALL_DIR:-}" ]; then
        if [ "$STATE_METHOD" = "appimage" ] && [ -f "$STATE_INSTALL_DIR" ]; then
          # AppImage : STATE_INSTALL_DIR est le fichier lui-même.
          rm -f "$STATE_INSTALL_DIR"
          rmdir "$(dirname "$STATE_INSTALL_DIR")" 2>/dev/null || true
        else
          rm -rf "$STATE_INSTALL_DIR"
        fi
      fi
      if command -v update-desktop-database >/dev/null 2>&1; then
        update-desktop-database -q "${STATE_APPS_DIR:-$DEFAULT_APPS_DIR}" >/dev/null 2>&1 || true
      fi
      ;;
  esac
  rm -f "$STATE_FILE"
  rmdir "$STATE_DIR" 2>/dev/null || true
  msg uninstalled
  exit 0
fi

# ------------------------------- Installation -------------------------------

ask_language

echo "TurquoiseMind — $(msg title)"
msg detect_family "$OS_ID"
case "$FAMILY" in
  debian) msg family_debian ;;
  rpm)    msg family_rpm ;;
  *)      msg family_other ;;
esac

# Les méthodes proposées dépendent de la famille de distribution et des
# fichiers réellement présents dans l'archive.
WORK="$(mktemp -d)"
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT
extract_payload "$WORK"

if [ ! -f "$WORK/icon.png" ]; then
  echo "Archive invalide : icône absente." >&2
  exit 1
fi

OPTIONS=()
case "$FAMILY" in
  debian) [ -f "$WORK/$ARCH/$DEB_FILE" ] && OPTIONS+=("deb") ;;
  rpm)    [ -f "$WORK/$ARCH/$RPM_FILE" ] && OPTIONS+=("rpm") ;;
esac
[ -f "$WORK/$ARCH/$PORTABLE_FILE" ] && OPTIONS+=("user")
[ -f "$WORK/$ARCH/$APPIMAGE_FILE" ] && OPTIONS+=("appimage")
[ -f "$WORK/source/$SOURCE_FILE" ] && OPTIONS+=("source")

if [ "${#OPTIONS[@]}" -eq 0 ]; then
  echo "Aucun fichier installable dans l'archive." >&2
  exit 1
fi

method_available() {
  local m="$1" o
  for o in "${OPTIONS[@]}"; do
    [ "$o" = "$m" ] && return 0
  done
  return 1
}

if [ -n "$METHOD" ]; then
  if ! method_available "$METHOD"; then
    msg bad_method "$METHOD" >&2
    exit 2
  fi
else
  echo
  msg method_prompt
  i=1
  for m in "${OPTIONS[@]}"; do
    echo "  $i) $(msg "method_$m")"
    i=$((i + 1))
  done
  METHOD="${OPTIONS[0]}"
  if [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
    printf '%s' "$(msg choice_prompt "1-${#OPTIONS[@]}")"
    read -r choice || true
    if [ -n "${choice:-}" ]; then
      if [ "$choice" -ge 1 ] 2>/dev/null && [ "$choice" -le "${#OPTIONS[@]}" ]; then
        METHOD="${OPTIONS[$((choice - 1))]}"
      else
        msg bad_choice
      fi
    fi
  fi
fi

CREATE_DESKTOP=1
[ "$NO_DESKTOP" -eq 1 ] && CREATE_DESKTOP=0

ask_desktop_shortcut() {
  if [ "$CREATE_DESKTOP" -eq 1 ] && [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
    printf '%s' "$(msg desktop_prompt)"
    read -r answer || true
    answer_is_yes "${answer:-}" || CREATE_DESKTOP=0
  fi
}

check_runtime_libraries

case "$METHOD" in
  deb)
    require_root
    msg pkg_installing
    if command -v apt-get >/dev/null 2>&1; then
      $SUDO apt-get install -y "$WORK/$ARCH/$DEB_FILE"
    else
      $SUDO dpkg -i "$WORK/$ARCH/$DEB_FILE" || $SUDO apt-get -f install -y
    fi
    save_state "deb"
    echo
    msg done
    msg pkg_done
    ;;

  rpm)
    require_root
    msg pkg_installing
    if command -v dnf >/dev/null 2>&1; then
      $SUDO dnf install -y --nogpgcheck "$WORK/$ARCH/$RPM_FILE"
    elif command -v yum >/dev/null 2>&1; then
      $SUDO yum install -y --nogpgcheck "$WORK/$ARCH/$RPM_FILE"
    else
      $SUDO rpm -Uvh --replacepkgs "$WORK/$ARCH/$RPM_FILE"
    fi
    save_state "rpm"
    echo
    msg done
    msg pkg_done
    ;;

  user)
    # Installation dans le dossier personnel : pas de droits administrateur
    # et le jeu peut se mettre à jour tout seul (remplacement du dossier à la
    # fermeture). Refusée si le script a été lancé avec sudo/root.
    if [ "$IS_ROOT" -eq 1 ]; then
      msg user_root >&2
      exit 1
    fi
    DEST_DIR="$DEFAULT_USER_APP_DIR"
    if [ -n "$INSTALL_DIR" ]; then
      DEST_DIR="$INSTALL_DIR"
    elif [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
      printf '%s' "$(msg dir_prompt "$DEFAULT_USER_APP_DIR")"
      read -r answer || true
      [ -n "${answer:-}" ] && DEST_DIR="$answer"
    fi
    case "$DEST_DIR" in
      /*) ;;
      *) echo "Le dossier doit être un chemin absolu : $DEST_DIR" >&2; exit 2 ;;
    esac
    # Un dossier existant n'est remplacé que s'il contient déjà TurquoiseMind.
    if [ -d "$DEST_DIR" ] && [ -n "$(ls -A "$DEST_DIR" 2>/dev/null)" ] \
       && [ ! -x "$DEST_DIR/$BIN_NAME" ]; then
      msg user_dir_busy >&2
      exit 1
    fi
    ask_desktop_shortcut
    msg installing
    USER_EXTRACT="$WORK/user-app"
    rm -rf "$USER_EXTRACT"
    mkdir -p "$USER_EXTRACT"
    tar -xzf "$WORK/$ARCH/$PORTABLE_FILE" -C "$USER_EXTRACT"
    USER_BUNDLE="$USER_EXTRACT/$BASE_NAME"
    if [ ! -x "$USER_BUNDLE/$BIN_NAME" ]; then
      echo "Archive utilisateur invalide : $PORTABLE_FILE" >&2
      exit 1
    fi
    if [ -d "$DEST_DIR" ]; then
      rm -rf "$DEST_DIR"
    fi
    mkdir -p "$(dirname "$DEST_DIR")"
    cp -a "$USER_BUNDLE" "$DEST_DIR"
    chmod 755 "$DEST_DIR/$BIN_NAME"
    mkdir -p "$DEFAULT_BIN_DIR"
    ln -sf "$DEST_DIR/$BIN_NAME" "$DEFAULT_BIN_DIR/$DESKTOP_ID"
    if [ "$CREATE_DESKTOP" -eq 1 ]; then
      write_desktop_shortcut "$DEST_DIR/$BIN_NAME"
    fi
    save_state "user" "$DEST_DIR"
    print_summary "$DEST_DIR"
    ;;

  appimage)
    DEST_DIR="$DEFAULT_APPIMAGE_DIR"
    if [ -n "$INSTALL_DIR" ]; then
      DEST_DIR="$INSTALL_DIR"
    elif [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
      printf '%s' "$(msg dir_prompt "$DEFAULT_APPIMAGE_DIR")"
      read -r answer || true
      [ -n "${answer:-}" ] && DEST_DIR="$answer"
    fi
    case "$DEST_DIR" in
      /*) ;;
      *) echo "Le dossier doit être un chemin absolu : $DEST_DIR" >&2; exit 2 ;;
    esac
    ask_desktop_shortcut
    msg installing
    AP_IMAGE="$DEST_DIR/$APP_NAME.AppImage"
    mkdir -p "$DEST_DIR"
    cp "$WORK/$ARCH/$APPIMAGE_FILE" "$AP_IMAGE"
    chmod 755 "$AP_IMAGE"
    mkdir -p "$DEFAULT_BIN_DIR"
    ln -sf "$AP_IMAGE" "$DEFAULT_BIN_DIR/$DESKTOP_ID"
    if [ "$CREATE_DESKTOP" -eq 1 ]; then
      write_desktop_shortcut "$AP_IMAGE"
    fi
    save_state "appimage" "$AP_IMAGE"
    print_summary "$AP_IMAGE"
    ;;

  source)
    DEST_DIR="$DEFAULT_SOURCE_DIR"
    if [ -n "$INSTALL_DIR" ]; then
      DEST_DIR="$INSTALL_DIR"
    elif [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
      printf '%s' "$(msg dir_prompt "$DEFAULT_SOURCE_DIR")"
      read -r answer || true
      [ -n "${answer:-}" ] && DEST_DIR="$answer"
    fi
    case "$DEST_DIR" in
      /*) ;;
      *) echo "Le dossier doit être un chemin absolu : $DEST_DIR" >&2; exit 2 ;;
    esac
    ask_desktop_shortcut

    # Outils nécessaires à la compilation Flutter Linux.
    MISSING=()
    for tool in clang cmake ninja pkg-config git; do
      command -v "$tool" >/dev/null 2>&1 || MISSING+=("$tool")
    done
    if ! pkg-config --exists gtk+-3.0 2>/dev/null; then
      MISSING+=("gtk+-3.0 (libgtk-3-dev / gtk3-devel)")
    fi
    if [ "${#MISSING[@]}" -gt 0 ]; then
      msg tools_missing "${MISSING[*]}" >&2
      msg tools_hint >&2
      echo "  Debian/Ubuntu : sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev git xz-utils" >&2
      echo "  Fedora/RHEL   : sudo dnf install -y clang cmake ninja-build pkgconf-pkg-config gtk3-devel git xz" >&2
      exit 1
    fi

    FLUTTER_BIN=""
    if command -v flutter >/dev/null 2>&1; then
      FLUTTER_BIN="$(command -v flutter)"
    elif [ -x "$FLUTTER_CACHE/flutter/bin/flutter" ]; then
      FLUTTER_BIN="$FLUTTER_CACHE/flutter/bin/flutter"
    fi

    if [ -z "$FLUTTER_BIN" ]; then
      DO_DOWNLOAD=1
      if [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
        printf '%s' "$(msg flutter_prompt "$FLUTTER_VERSION")"
        read -r answer || true
        answer_is_yes "${answer:-}" || DO_DOWNLOAD=0
      fi
      if [ "$DO_DOWNLOAD" -eq 0 ]; then
        msg cancelled
        exit 0
      fi
      msg flutter_downloading
      mkdir -p "$FLUTTER_CACHE"
      rm -rf "$FLUTTER_CACHE/flutter"
      if [ "$ARCH" = "arm64" ]; then
        # Pas d'archive Linux ARM 64 : Flutter s'installe depuis Git.
        if ! git clone --depth 1 --branch "$FLUTTER_VERSION" \
          https://github.com/flutter/flutter.git "$FLUTTER_CACHE/flutter"; then
          msg flutter_failed >&2
          exit 1
        fi
      else
        if command -v curl >/dev/null 2>&1; then
          FETCH="curl -fsSL -o"
        elif command -v wget >/dev/null 2>&1; then
          FETCH="wget -q -O"
        else
          msg download_tool_missing >&2
          exit 1
        fi
        if ! command -v xz >/dev/null 2>&1 && ! tar --help 2>/dev/null | grep -q xz; then
          msg tools_missing "xz" >&2
          exit 1
        fi
        FLUTTER_ARCHIVE="$FLUTTER_CACHE/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
        FLUTTER_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
        if ! $FETCH "$FLUTTER_ARCHIVE" "$FLUTTER_URL" \
          || ! tar -xJf "$FLUTTER_ARCHIVE" -C "$FLUTTER_CACHE"; then
          rm -f "$FLUTTER_ARCHIVE"
          msg flutter_failed >&2
          exit 1
        fi
        rm -f "$FLUTTER_ARCHIVE"
      fi
      FLUTTER_BIN="$FLUTTER_CACHE/flutter/bin/flutter"
    fi

    FLUTTER_ARCH="$ARCH"

    BUILD_ROOT="$CACHE_ROOT/build"
    SRC_DIR="$BUILD_ROOT/TurquoiseMind-$VERSION"
    msg installing
    rm -rf "$SRC_DIR"
    mkdir -p "$BUILD_ROOT"
    tar -xzf "$WORK/source/$SOURCE_FILE" -C "$BUILD_ROOT"
    msg source_building
    if ! (cd "$SRC_DIR" && "$FLUTTER_BIN" pub get && "$FLUTTER_BIN" build linux --release); then
      msg source_build_failed >&2
      exit 1
    fi
    BUNDLE_DIR="$SRC_DIR/build/linux/$FLUTTER_ARCH/release/bundle"
    if [ ! -x "$BUNDLE_DIR/$BIN_NAME" ]; then
      msg source_build_failed >&2
      exit 1
    fi

    mkdir -p "$DEST_DIR"
    cp -a "$BUNDLE_DIR/." "$DEST_DIR/"
    chmod 755 "$DEST_DIR/$BIN_NAME"
    mkdir -p "$DEFAULT_BIN_DIR"
    ln -sf "$DEST_DIR/$BIN_NAME" "$DEFAULT_BIN_DIR/$DESKTOP_ID"
    if [ "$CREATE_DESKTOP" -eq 1 ]; then
      write_desktop_shortcut "$DEST_DIR/$BIN_NAME"
    fi
    rm -rf "$SRC_DIR"
    save_state "source" "$DEST_DIR"
    print_summary "$DEST_DIR"
    ;;
esac
exit 0

__TURQUOISEMIND_PAYLOAD_BELOW__
