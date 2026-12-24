<div align="center">

<img src="assets/images/logo.png" alt="TurquoiseMind logo" width="320">

# 🧩 TurquoiseMind

**A cross-platform puzzle game inspired by Turkic heritage.**<br>
Sudoku, Crosswords, Göktürk runes, flags of the 16 Great Turkic Empires and Türkiye — in 7 languages.

![Flutter](https://img.shields.io/badge/Flutter-3.50.4-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%E2%89%A5%203.3-0175C2?logo=dart&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20Windows%20%7C%20Linux-14B8A6)
![Version](https://img.shields.io/badge/version-0.1.0-F59E0B)
![License](https://img.shields.io/badge/license-proprietary-lightgrey)

*Created by David HARPUTOGLU — Version 0.1*

<p align="center">
  <a href="#english">🇬🇧 English</a> ·
  <a href="#francais">🇫🇷 Français</a> ·
  <a href="#turkce">🇹🇷 Türkçe</a>
</p>

</div>

---

<a id="english"></a>

## 🇬🇧 English

### 📖 About

TurquoiseMind is a collection of thinking games built with **Flutter / Dart** from **one codebase** for **Android, Windows and Linux**. It mixes classic puzzles with a visual identity inspired by Turkic history: Göktürk runes, flags of the great Turkic empires and themes to unlock.

Everything runs **offline** and **locally**: no account, no trackers, no ads.

### 🎮 Features (v0.1)

| Game | Status | Details |
|---|---|---|
| **Sudoku** | ✅ Playable | 4 levels (Easy → Expert), **guaranteed unique solution**, pencil notes, undo, row/column/block and matching-digit highlight, real-time error check, pause, score |
| **Crosswords** | ✅ Playable | Grids loaded from JSON files (3 grids in French), clue list, physical keyboard (desktop) and on-screen keyboard (Android), score |
| **Sliding Puzzle** | ✅ Playable | 3×3 (easy) and 4×4 (hard) grids, always solvable shuffle, move counter, pause, score (speed bonus, move penalty) |
| **Memory** | ✅ Playable | 6 pairs (easy) or 8 pairs (medium), 8 card symbols, two flipped cards stay visible briefly, try counter, pause, score |
| **Connect Four** | ✅ Playable | 7×6 grid, against the computer or two players on the same screen, 4-in-a-row detection (horizontal, vertical, diagonal), draw, score |
| **Hangman** | ✅ Playable | 6 attempts, random word from 15 words per language (7 languages, keyboard adapted to each alphabet including Arabic and Turkish), found and missed letters shown, pause, score |
| **Mahjong** | 🚧 Coming soon | "Coming soon" screen |

Every playable game has a **Rune style** option: when it is on, the score of a finished game counts toward the Rune Highscore and unlocks rune themes.

Games in progress are **saved automatically**: you can quit and resume later, game by game. Each game has a "Resume current game" button, a timer, a pause button and a "Play again" button.

### 🏛️ Turkic identity

- **Old Turkic runes** (Unicode block *Old Turkic*, font *Noto Sans Old Turkic*) used as decoration.
- **Configurable runic watermark**: entered text is transliterated into runes and shown in the background. Some words are mandatory and cannot be removed.
- **17 rune themes**: 16 themes based on the "16 Great Turkic Empires", each with its **flag**, unlocked by playing (number of games or score reached) — from the Huns to the Ottomans, the final theme — plus the **Türkiye** theme (Turkish flag, always unlocked).
- **Local Rune Highscore**, across all games (games played in "rune style").

### 🎨 Customization and accessibility

- **11 visual themes**: Turquoise (default), Aquamarine, Emerald, Amethyst, Ruby, Sapphire, Topaz, Onyx, Dark, Black AMOLED, Custom (palette generated from a base color, saved as JSON).
- **7 languages**: English, French (default), Turkish, Spanish, Portuguese, Italian and **Arabic with right-to-left (RTL) display**.
- Interface made for touch (48 dp minimum targets) and for mouse/keyboard.

### 🌐 Optional translation to Turkish

Off by default. When enabled, text entered for the watermark can be translated to Turkish before being converted to runes, through the provider of your choice with **your own API key**:

Microsoft Azure Translator · Google Cloud Translate · DeepL · Yandex Cloud · Google Gemini · Mistral AI · DeepSeek · Qwen · custom provider (free REST endpoint).

> ⚠️ When this feature is on, entered text is sent to the selected provider's server. While it stays off, **no data leaves the device**. No API key is embedded in the app.

### 🔒 Privacy

- No personal data collected, no account required.
- Progress, scores and preferences are stored **on the device only**.
- Legal notice, disclaimer, license and privacy policy can be read in the app (*Settings → Legal*), in all 7 languages.

### ⚠️ Known limits (v0.1)

- **Mahjong** is not developed yet.
- Crosswords only have grids in **French**; in other languages, these grids are offered as a fallback. The on-screen keyboard only covers A–Z.
- **Hangman** has only 15 words per language, with no hints and no gallows drawing.
- The **Connect Four** computer is simple: it wins if it can, blocks a line of 3, otherwise plays in the center.
- **Score scales** (speed bonus, penalties) are temporary and will be recalibrated when all games are in place (rune theme unlock thresholds depend on them).
- Tested so far **only on Linux (Fedora)**. Android and Windows builds have not been validated yet.
- Automated tests cover only the logic of the 4 newest games (`test/new_games_logic_test.dart`, 13 tests). No UI tests.

### 🚀 Installation

You can either download a ready release or build the app yourself.

#### Option A — Download a release (recommended)

Open [**GitHub Releases**](https://github.com/davidharputoglu/turquoise-mind/releases) and download the file for your machine:

| Platform | File to download | Automatic updates |
|---|---|---|
| **Windows x64** | `TurquoiseMind-<version>-windows-x64-setup.exe` | ✅ Yes, if you keep the default folder |
| **Windows x64** (portable) | `TurquoiseMind-<version>-windows-x64-portable.zip` | ❌ No |
| **Linux x86_64 / ARM 64** | `TurquoiseMind-<version>-linux-installer.sh` (all formats) or the `.AppImage` | ✅ Yes for AppImage and user folder |
| **Android 8.0+** | `TurquoiseMind-<version>-android.apk` | ✅ Yes (APK from GitHub) |

> The first automatic update needs a first manual install. macOS is not supported yet.

#### 🪟 Windows (x64)

1. Download `TurquoiseMind-<version>-windows-x64-setup.exe` and run it.
2. Choose the installer language (French, English, Turkish, Spanish, Portuguese, Italian) and the folder.
3. **Keep the default folder** (`%LOCALAPPDATA%\Programs\TurquoiseMind`) to get automatic updates. No administrator rights are needed.
4. You can add a desktop shortcut.
5. SmartScreen may show a warning at the first download: click *More info → Run anyway*.

Updates are downloaded in the background and installed **when you close the game**. Nothing restarts.

**Portable version**: unzip `...-windows-x64-portable.zip` anywhere and run `turquoise_mind.exe`. It does not update itself; the **Updates** card is hidden in the settings.

#### 🐧 Linux (x86_64 and ARM 64)

The universal installer is one file for every distribution and both architectures (**x86_64** and **ARM 64 / aarch64**: Raspberry Pi 3 and later, 64-bit system). Other architectures (32-bit ARM, etc.) are refused with a clear message.

```bash
chmod +x TurquoiseMind-<version>-linux-installer.sh
./TurquoiseMind-<version>-linux-installer.sh
```

Before installing, the script checks the system libraries needed to start the game: GTK 3 and its dependencies, OpenGL/EGL, then X11 or Wayland. If one is missing, it shows its name and the command to install it (`apt-get` or `dnf`). It also detects the distribution family and shows a menu:

| Method | Installs to | Admin rights | Automatic updates |
|---|---|---|---|
| `.deb` (Debian, Ubuntu, Mint…) | `/opt/turquoisemind`, command `turquoisemind` | Yes (`sudo`) | ❌ No |
| `.rpm` (Fedora, RHEL, Rocky, AlmaLinux, SUSE…) | `/opt/turquoisemind`, command `turquoisemind` | Yes (`sudo`) | ❌ No |
| **User folder** (`user`) | `~/.local/share/turquoisemind/app` | No | ✅ Yes, at game close |
| **AppImage** | `~/Applications` (or chosen folder), menu shortcut and `turquoisemind` command | No | ✅ Yes, at game close |
| **Source code** (`source`) | Chosen folder (built locally) | No | ❌ No |

The `source` method checks for build tools (clang, cmake, ninja, GTK 3) and shows the command to install them if they are missing. It uses Flutter if installed, otherwise offers to download it (internet required).

Installer options:

| Option | Effect |
|---|---|
| `--method <deb\|rpm\|user\|appimage\|source>` | Skip the menu |
| `--dir <folder>` | Install folder (user, AppImage, source) |
| `--lang <fr\|en\|tr\|es\|pt\|it\|ar>` | Shortcut language |
| `--no-desktop` | Do not create the application menu shortcut |
| `--yes` | Answer yes to all questions |
| `--uninstall` | Uninstall TurquoiseMind |
| `--help` | Show help |

For `AppImage`, `.deb`, `.rpm` and `portable.tar.gz` alone, you can also use the separate files of the release:

- **AppImage**: `chmod +x TurquoiseMind-<version>-linux-<arch>.AppImage` then run it. It updates itself at close.
- **Portable archive**: unpack `...-portable.tar.gz` in its own folder and run `turquoise_mind`. It updates itself at close if the folder is writable.
- **`.deb` / `.rpm`**: install with `sudo apt install ./...deb` or `sudo dnf install ./...rpm`. No automatic updates.

To uninstall: run the installer with `--uninstall` (user folder, AppImage, source), or use your package manager (`.deb`, `.rpm`, package `turquoisemind`).

#### 🤖 Android

1. Download `TurquoiseMind-<version>-android.apk`. The APK is distributed on GitHub, **not on Google Play**.
2. Android asks to allow "Install unknown apps" for the browser or file manager. Accept it once.
3. **Android 8.0 (API 26) or later** is required.
4. Automatic updates: the game downloads the signed APK in the background and gives it to Android. If the "Install unknown apps" permission is missing, the **Updates** card in the settings offers **Allow updates**; when you come back to the game, the update starts. Allow notifications so the game can notify you.
5. Some phones (Xiaomi, Samsung with Auto Blocker) ask for confirmation. The game shows the Android dialog when it is in the foreground, or reopens it when you come back.
6. Installing an update closes the game. A notification lets you reopen it.

### 🛠️ Build from source

#### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) **3.50.4** (stable) — Dart ≥ 3.3
- **Linux**: `clang`, `cmake`, `ninja`, `pkg-config`, GTK 3
  Fedora: `sudo dnf install clang cmake ninja-build pkgconf-pkg-config gtk3-devel`
  Debian/Ubuntu: `sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev`
- **Windows**: Visual Studio with the "Desktop development with C++" workload
- **Android**: Android SDK, Java 17, a device or an emulator

#### Run

```bash
git clone https://github.com/davidharputoglu/turquoise-mind.git
cd turquoise-mind

flutter pub get
flutter run -d linux        # or: -d windows / -d <Android device id>
```

> If `linux/`, `android/` or `windows/` folders are missing, generate them with `flutter create .` (existing code is not changed).

#### Build

```bash
flutter build linux --release
flutter build windows --release
flutter build apk --release
```

#### Tests

```bash
flutter analyze
flutter test
```

#### Update signing keys

Automatic updates use public keys passed at build time. Without them, the **Updates** card stays hidden. To enable updates in your own builds:

```bash
flutter build linux --release \
  --dart-define=UPDATE_PUBLIC_KEY_MAIN="<public key>" \
  --dart-define=UPDATE_PUBLIC_KEY_BACKUP="<backup public key>"
```

The complete key setup, GitHub secrets and release process are described in [docs/UPDATE_AUTO.md](docs/UPDATE_AUTO.md) (in French).

### 🔄 Automatic updates

TurquoiseMind checks GitHub Releases at startup, then every 6 hours. If a newer signed version exists for the platform, the game downloads and installs it without a dialog:

- **Windows** (`setup.exe`, default folder): the installer starts silently when you close the game.
- **Linux** (AppImage, user folder, portable archive in its own folder): the app is replaced when you close the game.
- **Android** (GitHub APK): the APK is handed to the system after download.

Every release contains a signed `release.json` file. The game rejects any file without the signature of one of its public keys. On installations that cannot update themselves (`.deb`, `.rpm`, system folder, Windows portable), the **Updates** card does not appear in the settings.

### 🏗️ Architecture

State management with **Provider** (`ChangeNotifier`). Each major feature has its own independent "manager", injected at startup in `main.dart`.

```
lib/
├── main.dart                     # entry point, providers, MaterialApp (locale + RTL)
├── config/                       # managers (state + persistence)
│   ├── theme/                    # ThemeManager, 11 themes, custom palette
│   ├── localization/             # LocalizationManager (JSON → dotted keys, t())
│   ├── watermark/                # watermark phrases (mandatory + free)
│   ├── translation/              # TranslationManager (translation providers)
│   ├── rune_themes/              # progress, unlocking, rune highscore
│   ├── sudoku/                   # Sudoku game controller
│   ├── crossword/                # Crosswords game controller
│   ├── common/                   # shared base for simple games (timer, pause, save, score)
│   ├── taquin/                   # Sliding Puzzle game controller
│   ├── memory/                   # Memory game controller
│   ├── connect4/                 # Connect Four game controller (including the computer)
│   └── hangman/                  # Hangman game controller
├── models/                       # data models
├── services/                     # Sudoku solver/generator, Hangman word bank,
│                                 # translation clients, rune transliteration, local storage,
│                                 # automatic update service
├── screens/                      # main_menu, settings, legal, sudoku, crossword, mahjong,
│                                 # taquin, memory, connect4, hangman, common
└── widgets/                      # runic watermark, flags, separators, shared game dialogs
assets/
├── l10n/                         # fr, en, tr, es, pt, it, ar (.json)
├── crossword_levels/             # crossword grids (.json)
├── images/                       # logo, empire flags
└── fonts/                        # Noto Sans Old Turkic
```

**Local persistence**: `SharedPreferences` for simple settings, JSON files in `<documents>/config/` for richer structures (custom theme, watermark, progress, games in progress).

### 🤝 Contributing content

#### Add or change a translation

Texts are in `assets/l10n/<code>.json`, in nested sections (`{"theme": {"dark": "Dark"}}`), called in code with `t('theme.dark')`. Every new key must exist **in all 7 files**. A missing key is shown as-is instead of crashing the app.

#### Add a Hangman word

Words are in `lib/services/hangman/hangman_words.dart`, in uppercase, without spaces or accents. Every letter of the word must exist in its language alphabet (same file), otherwise it cannot be offered on the keyboard.

#### Add a crossword grid

1. Create `assets/crossword_levels/<id>.json`:

```json
{
  "id": "fr_example_01",
  "languageCode": "fr",
  "rows": 6,
  "cols": 8,
  "entries": [
    { "number": 1, "answer": "RUNE", "clue": "Old Turkic character",
      "startRow": 0, "startCol": 7, "direction": "down" }
  ]
}
```

2. Declare the file in `lib/services/crossword/crossword_level_loader.dart` (list `_levelFiles`) — Flutter cannot list an asset folder at runtime.

Words are written in **uppercase, without accents or spaces**, and every intersection must carry the same letter in both words.

### 🗺️ Roadmap

- [ ] Mahjong (board shapes, classic / modern / runic tiles)
- [ ] Solitaire (Klondike) — texts already ready in all 7 languages
- [ ] Sound effects and music
- [ ] More crossword grids, in all 7 languages
- [ ] More Hangman words and a hints mode
- [ ] Android / Windows validation
- [ ] Score scale recalibration

### 📚 Credits and third-party components

- **Font** [Noto Sans Old Turkic](https://github.com/notofonts) — © The Noto Project Authors, under the [SIL Open Font License 1.1](https://openfontlicense.org). The license text must ship with the font in `assets/fonts/`.
- **Flutter/Dart packages**: `provider`, `shared_preferences`, `path_provider`, `http`, `flutter_localizations`, `app_self_update`, `package_info_plus` — each under its own license (see [pub.dev](https://pub.dev)).
- **The "16 Great Turkic Empires"**: a list recognized and used symbolically by the Turkish Presidency. It is a construction of nationalist origin (1960s) and not a strict historical consensus: the inclusion of some peoples (Huns, Mongols…) is debated by historians. The associated flags are mostly modern reconstructions and not historically attested emblems (except the 1844 Ottoman flag). They are used here for their symbolic and cultural value.
- **Flags and emblems** (`assets/images/flags/`): third-party images, used under their respective original licenses.
- **Sounds** (later versions): synthesized by code for the project.

Trademarks, names and logos of third parties mentioned belong to their respective owners.

### 📄 License

**Copyright © 2026 David HARPUTOGLU. All rights reserved.**

Use of TurquoiseMind is allowed for strictly personal and non-commercial purposes only. Any redistribution, sale, modification, decompilation or reverse engineering without the prior written consent of the author is prohibited. See the [LICENSE](LICENSE) file.

This is **not** an open-source license.

### ✉️ Contact

David HARPUTOGLU — kasparof57@gmail.com

---

<a id="francais"></a>

## 🇫🇷 Français

### 📖 Présentation

TurquoiseMind est un recueil de jeux de réflexion développé en **Flutter / Dart**, avec **une seule base de code** pour **Android, Windows et Linux**. Le jeu mêle des classiques du puzzle à une identité visuelle inspirée de l'histoire turcique : écriture runique des Göktürks, drapeaux des grands empires et thèmes à débloquer.

Tout fonctionne **hors ligne** et **en local** : aucun compte, aucun traceur, aucune publicité.

### 🎮 Fonctionnalités de la v0.1

| Jeu | État | Détails |
|---|---|---|
| **Sudoku** | ✅ Jouable | 4 niveaux (Facile → Expert), génération avec **solution unique garantie**, notes au crayon, annulation, mise en évidence des lignes/colonnes/blocs et des chiffres identiques, détection des erreurs en temps réel, pause, score |
| **Mots Croisés** | ✅ Jouable | Grilles chargées depuis des fichiers JSON (3 grilles en français), liste d'indices, clavier physique (desktop) et clavier virtuel (Android), score |
| **Taquin** | ✅ Jouable | Grilles 3×3 (facile) et 4×4 (difficile), mélange toujours résoluble, compteur de coups, pause, score (bonus de rapidité, pénalité par coup) |
| **Memory** | ✅ Jouable | 6 paires (facile) ou 8 paires (moyen), 8 symboles de cartes, deux cartes retournées face visible un court instant, compteur d'essais, pause, score |
| **4 en ligne** | ✅ Jouable | Grille 7×6, contre l'ordinateur ou à deux joueurs sur le même écran, détection des alignements de 4 (horizontal, vertical, diagonal), match nul, score |
| **Pendu** | ✅ Jouable | 6 essais, mot tiré au hasard parmi 15 mots par langue (7 langues, clavier adapté à chaque alphabet dont l'arabe et le turc), lettres trouvées et lettres manquées affichées, pause, score |
| **Mahjong** | 🚧 À venir | Écran « bientôt disponible » |

Tous les jeux jouables proposent l'option **Style runique** : le score de la partie terminée compte alors pour le Highscore Runique et débloque les thèmes de runes.

Les parties en cours sont **sauvegardées automatiquement** : on peut quitter et reprendre plus tard, jeu par jeu. Chaque jeu a son bouton « Reprendre la partie en cours », son minuteur, sa pause et son bouton « Rejouer ».

### 🏛️ Identité turcique

- **Runes turciques anciennes** (bloc Unicode *Old Turkic*, police *Noto Sans Old Turkic*) utilisées en décor.
- **Filigrane runique** configurable : le texte saisi est translittéré en runes et affiché en arrière-plan. Certains mots sont obligatoires et non supprimables.
- **17 thèmes de runes** : les 16 thèmes basés sur les « 16 grands empires turcs », chacun avec son **drapeau**, à débloquer en jouant (nombre de parties ou score atteint) — des Huns jusqu'aux Ottomans, thème ultime — plus le thème **Turquie** (drapeau turc, toujours débloqué).
- **Highscore runique** local, tous jeux confondus (parties jouées en « style runique »).

### 🎨 Personnalisation et accessibilité

- **11 thèmes visuels** : Turquoise (défaut), Aigue-marine, Émeraude, Améthyste, Rubis, Saphir, Topaze, Onyx, Sombre, Noir AMOLED, Personnalisé (palette générée depuis une couleur de base, sauvegardée en JSON).
- **7 langues** : français (défaut), anglais, turc, espagnol, portugais, italien et **arabe avec affichage de droite à gauche (RTL)**.
- Interface adaptée au tactile (zones de 48 dp minimum) et à la souris/clavier.

### 🌐 Traduction optionnelle vers le turc

Désactivée par défaut. Si le joueur l'active, le texte saisi pour le filigrane peut être traduit en turc avant d'être converti en runes, via le fournisseur de son choix avec **sa propre clé API** :

Microsoft Azure Translator · Google Cloud Translate · DeepL · Yandex Cloud · Google Gemini · Mistral AI · DeepSeek · Qwen · fournisseur personnalisé (endpoint REST libre).

> ⚠️ Quand cette fonction est activée, le texte saisi est envoyé au serveur du fournisseur choisi. Tant qu'elle reste désactivée, **aucune donnée ne quitte l'appareil**. Aucune clé API n'est embarquée dans l'application.

### 🔒 Vie privée

- Aucune donnée personnelle collectée, aucun compte requis.
- Progression, scores et préférences stockés **uniquement sur l'appareil**.
- Mentions légales, clause de non-responsabilité, licence et politique de confidentialité consultables dans l'application (*Paramètres → Mentions légales*), dans les 7 langues.

### ⚠️ Limites connues (v0.1)

- Le **Mahjong** n'est pas encore développé.
- Les Mots Croisés n'ont des grilles qu'en **français** ; dans les autres langues, ces grilles sont proposées en repli. Le clavier virtuel ne couvre que A–Z.
- Le **Pendu** n'a que 15 mots par langue, sans indices ni dessin de pendu.
- L'ordinateur du **4 en ligne** est simple : il gagne s'il peut, bloque un alignement de 3, sinon joue au centre.
- Les **barèmes de score** (bonus de rapidité, pénalités) sont provisoires et seront recalibrés quand tous les jeux seront en place (les seuils de déblocage des thèmes de runes en dépendent).
- Testé pour l'instant **uniquement sous Linux (Fedora)**. Les builds Android et Windows n'ont pas encore été validés.
- Tests automatisés limités à la logique des 4 nouveaux jeux (`test/new_games_logic_test.dart`, 13 tests). Pas de tests d'interface.

### 🚀 Installation

Tu peux télécharger une release prête ou compiler l'application toi-même.

#### Option A — Télécharger une release (recommandé)

Ouvre [**GitHub Releases**](https://github.com/davidharputoglu/turquoise-mind/releases) et prends le fichier de ta machine :

| Système | Fichier à télécharger | Mise à jour automatique |
|---|---|---|
| **Windows x64** | `TurquoiseMind-<version>-windows-x64-setup.exe` | ✅ Oui, si tu gardes le dossier par défaut |
| **Windows x64** (portable) | `TurquoiseMind-<version>-windows-x64-portable.zip` | ❌ Non |
| **Linux x86_64 / ARM 64** | `TurquoiseMind-<version>-linux-installer.sh` (tous formats) ou l'`.AppImage` | ✅ Oui pour l'AppImage et le dossier utilisateur |
| **Android 8.0+** | `TurquoiseMind-<version>-android.apk` | ✅ Oui (APK GitHub) |

> La première mise à jour automatique demande une première installation manuelle. macOS n'est pas encore pris en charge.

#### 🪟 Windows (x64)

1. Télécharge `TurquoiseMind-<version>-windows-x64-setup.exe` et lance-le.
2. Choisis la langue de l'installateur (français, anglais, turc, espagnol, portugais, italien) et le dossier.
3. **Garde le dossier par défaut** (`%LOCALAPPDATA%\Programs\TurquoiseMind`) pour recevoir les mises à jour automatiques. Aucun droit administrateur n'est nécessaire.
4. Tu peux ajouter un raccourci sur le bureau.
5. SmartScreen peut afficher un avertissement au premier téléchargement : clique sur *Informations complémentaires → Exécuter quand même*.

Les mises à jour se téléchargent en arrière-plan et s'installent **à la fermeture du jeu**. Rien ne redémarre tout seul.

**Version portable** : décompresse `...-windows-x64-portable.zip` où tu veux, puis lance `turquoise_mind.exe`. Elle ne se met pas à jour toute seule ; la carte **Mises à jour** est masquée dans les paramètres.

#### 🐧 Linux (x86_64 et ARM 64)

L'installateur universel est un seul fichier pour toutes les distributions et les deux architectures (**x86_64** et **ARM 64 / aarch64** : Raspberry Pi 3 et plus, système 64 bits). Les autres architectures (ARM 32 bits, etc.) sont refusées avec un message clair.

```bash
chmod +x TurquoiseMind-<version>-linux-installer.sh
./TurquoiseMind-<version>-linux-installer.sh
```

Avant d'installer, le script vérifie les bibliothèques système nécessaires au démarrage : GTK 3 et ses dépendances, OpenGL/EGL, puis X11 ou Wayland. Si une bibliothèque manque, il affiche son nom et la commande pour l'installer (`apt-get` ou `dnf`). Il détecte aussi la famille de la distribution et affiche un menu :

| Méthode | Installation | Droits administrateur | Mise à jour automatique |
|---|---|---|---|
| `.deb` (Debian, Ubuntu, Mint…) | `/opt/turquoisemind`, commande `turquoisemind` | Oui (`sudo`) | ❌ Non |
| `.rpm` (Fedora, RHEL, Rocky, AlmaLinux, SUSE…) | `/opt/turquoisemind`, commande `turquoisemind` | Oui (`sudo`) | ❌ Non |
| **Dossier utilisateur** (`user`) | `~/.local/share/turquoisemind/app` | Non | ✅ Oui, à la fermeture du jeu |
| **AppImage** | `~/Applications` (ou dossier choisi), raccourci menu et commande `turquoisemind` | Non | ✅ Oui, à la fermeture du jeu |
| **Code source** (`source`) | Dossier choisi (compilation locale) | Non | ❌ Non |

La méthode `source` vérifie les outils de compilation (clang, cmake, ninja, GTK 3) et affiche la commande pour les installer s'ils manquent. Elle utilise Flutter s'il est installé, sinon propose de le télécharger (internet requis).

Options de l'installateur :

| Option | Effet |
|---|---|
| `--method <deb\|rpm\|user\|appimage\|source>` | Ne pas passer par le menu |
| `--dir <dossier>` | Dossier d'installation (user, AppImage, source) |
| `--lang <fr\|en\|tr\|es\|pt\|it\|ar>` | Langue du raccourci |
| `--no-desktop` | Ne pas créer le raccourci dans le menu applications |
| `--yes` | Répondre oui à toutes les questions |
| `--uninstall` | Désinstaller TurquoiseMind |
| `--help` | Afficher l'aide |

Pour l'`AppImage`, le `.deb`, le `.rpm` et l'archive `portable.tar.gz` seuls, tu peux aussi prendre les fichiers séparés de la release :

- **AppImage** : `chmod +x TurquoiseMind-<version>-linux-<arch>.AppImage` puis lance-le. Il se met à jour tout seul à sa fermeture.
- **Archive portable** : décompresse `...-portable.tar.gz` dans son propre dossier et lance `turquoise_mind`. Elle se met à jour toute seule à la fermeture si le dossier est accessible en écriture.
- **`.deb` / `.rpm`** : `sudo apt install ./...deb` ou `sudo dnf install ./...rpm`. Pas de mise à jour automatique.

Désinstallation : relance l'installateur avec `--uninstall` (dossier utilisateur, AppImage, code source), ou utilise ton gestionnaire de paquets (`.deb`, `.rpm`, paquet `turquoisemind`).

#### 🤖 Android

1. Télécharge `TurquoiseMind-<version>-android.apk`. L'APK est distribué sur GitHub, **hors Google Play**.
2. Android demande d'autoriser « Installer des applications inconnues » pour le navigateur ou le gestionnaire de fichiers. Accepte une fois.
3. **Android 8.0 (API 26) ou plus récent** est requis.
4. Mises à jour automatiques : le jeu télécharge l'APK signé en arrière-plan et le confie à Android. Si l'autorisation « Installer des applications inconnues » manque, la carte **Mises à jour** des paramètres propose **Autoriser les mises à jour** ; au retour dans le jeu, la mise à jour démarre. Autorise les notifications pour que le jeu puisse te prévenir.
5. Certains téléphones (Xiaomi, Samsung avec Auto Blocker) demandent une confirmation. Le jeu ouvre la boîte d'Android s'il est au premier plan, ou la rouvre à ton retour dans le jeu.
6. L'installation d'une mise à jour ferme le jeu. Une notification permet de le rouvrir.

### 🛠️ Compiler depuis le code source

#### Prérequis

- [Flutter](https://docs.flutter.dev/get-started/install) **3.50.4** (stable) — Dart ≥ 3.3
- **Linux** : `clang`, `cmake`, `ninja`, `pkg-config`, GTK 3
  Fedora : `sudo dnf install clang cmake ninja-build pkgconf-pkg-config gtk3-devel`
  Debian/Ubuntu : `sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev`
- **Windows** : Visual Studio avec la charge de travail « Développement Desktop en C++ »
- **Android** : Android SDK, Java 17, un appareil ou un émulateur

#### Lancer

```bash
git clone https://github.com/davidharputoglu/turquoise-mind.git
cd turquoise-mind

flutter pub get
flutter run -d linux        # ou : -d windows / -d <id appareil Android>
```

> Si les dossiers `linux/`, `android/` ou `windows/` sont absents, génère-les avec `flutter create .` (le code existant n'est pas modifié).

#### Compiler

```bash
flutter build linux --release
flutter build windows --release
flutter build apk --release
```

#### Tests

```bash
flutter analyze
flutter test
```

#### Clés de signature des mises à jour

La mise à jour automatique utilise des clés publiques passées à la compilation. Sans elles, la carte **Mises à jour** reste masquée. Pour activer les mises à jour dans tes propres builds :

```bash
flutter build linux --release \
  --dart-define=UPDATE_PUBLIC_KEY_MAIN="<clé publique>" \
  --dart-define=UPDATE_PUBLIC_KEY_BACKUP="<clé publique de secours>"
```

La configuration complète des clés, des secrets GitHub et du processus de release est décrite dans [docs/UPDATE_AUTO.md](docs/UPDATE_AUTO.md) (en français).

### 🔄 Mise à jour automatique

TurquoiseMind vérifie les nouveautés sur GitHub au démarrage, puis toutes les 6 heures. Si une version signée plus récente existe pour la plateforme, le jeu la télécharge et l'installe sans boîte de dialogue :

- **Windows** (`setup.exe`, dossier par défaut) : l'installateur silencieux démarre à la fermeture du jeu.
- **Linux** (AppImage, dossier utilisateur, archive portable dans son propre dossier) : l'application est remplacée à la fermeture du jeu.
- **Android** (APK GitHub) : l'APK est confié au système après le téléchargement.

Chaque release contient un fichier `release.json` signé. Le jeu refuse tout fichier qui ne porte pas la signature d'une de ses clés publiques. Sur les installations qui ne peuvent pas se mettre à jour (`.deb`, `.rpm`, dossier système, version portable Windows), la carte **Mises à jour** n'apparaît pas dans les paramètres.

### 🏗️ Architecture

Gestion d'état avec **Provider** (`ChangeNotifier`). Chaque grande fonction a son « manager » indépendant, injecté au démarrage dans `main.dart`.

```
lib/
├── main.dart                     # point d'entrée, providers, MaterialApp (locale + RTL)
├── config/                       # managers (état + persistance)
│   ├── theme/                    # ThemeManager, 11 thèmes, palette personnalisée
│   ├── localization/             # LocalizationManager (JSON → clés pointées, t())
│   ├── watermark/                # phrases du filigrane (obligatoires + libres)
│   ├── translation/              # TranslationManager (fournisseurs de traduction)
│   ├── rune_themes/              # progression, déblocage, highscore runique
│   ├── sudoku/                   # contrôleur de partie Sudoku
│   ├── crossword/                # contrôleur de partie Mots Croisés
│   ├── common/                   # base commune des jeux simples (minuteur, pause, sauvegarde, score)
│   ├── taquin/                   # contrôleur de partie Taquin
│   ├── memory/                   # contrôleur de partie Memory
│   ├── connect4/                 # contrôleur de partie 4 en ligne (dont l'ordinateur)
│   └── hangman/                  # contrôleur de partie Pendu
├── models/                       # modèles de données
├── services/                     # solveur/générateur Sudoku, banque de mots du Pendu,
│                                 # clients de traduction, translittération en runes,
│                                 # stockage local, service de mise à jour automatique
├── screens/                      # main_menu, settings, legal, sudoku, crossword, mahjong,
│                                 # taquin, memory, connect4, hangman, common
└── widgets/                      # filigrane runique, drapeaux, séparateurs, dialogues de jeu communes
assets/
├── l10n/                         # fr, en, tr, es, pt, it, ar (.json)
├── crossword_levels/             # grilles de mots croisés (.json)
├── images/                       # logo, drapeaux des empires
└── fonts/                        # Noto Sans Old Turkic
```

**Persistance locale** : `SharedPreferences` pour les réglages simples, fichiers JSON dans `<documents>/config/` pour les structures plus riches (thème personnalisé, filigrane, progression, parties en cours).

### 🤝 Contribuer au contenu

#### Ajouter ou modifier une traduction

Les textes sont dans `assets/l10n/<code>.json`, en sections imbriquées (`{"theme": {"dark": "Sombre"}}`), appelés dans le code par `t('theme.dark')`. Toute nouvelle clé doit exister **dans les 7 fichiers**. Une clé introuvable s'affiche telle quelle plutôt que de faire planter l'application.

#### Ajouter un mot au Pendu

Les mots sont dans `lib/services/hangman/hangman_words.dart`, en majuscules, sans espaces ni accents. Chaque lettre du mot doit exister dans l'alphabet de sa langue (même fichier), sinon elle ne pourra pas être proposée au clavier.

#### Ajouter une grille de mots croisés

1. Crée `assets/crossword_levels/<id>.json` :

```json
{
  "id": "fr_exemple_01",
  "languageCode": "fr",
  "rows": 6,
  "cols": 8,
  "entries": [
    { "number": 1, "answer": "RUNE", "clue": "Ancien caractère turcique",
      "startRow": 0, "startCol": 7, "direction": "down" }
  ]
}
```

2. Déclare le fichier dans `lib/services/crossword/crossword_level_loader.dart` (liste `_levelFiles`) — Flutter ne peut pas lister un dossier d'assets à l'exécution.

Les mots s'écrivent en **majuscules, sans accents ni espaces**, et toute intersection doit porter la même lettre dans les deux mots.

### 🗺️ Feuille de route

- [ ] Mahjong (formes de plateau, tuiles classiques / modernes / runiques)
- [ ] Solitaire (Klondike) — textes déjà prêts dans les 7 langues
- [ ] Effets sonores et musique
- [ ] Davantage de grilles de mots croisés, dans les 7 langues
- [ ] Davantage de mots pour le Pendu et un mode à indices
- [ ] Validation Android / Windows
- [ ] Recalibrage des barèmes de score

### 📚 Crédits et composants tiers

- **Police** [Noto Sans Old Turkic](https://github.com/notofonts) — © The Noto Project Authors, sous licence [SIL Open Font License 1.1](https://openfontlicense.org). Le texte de la licence doit accompagner la police dans `assets/fonts/`.
- **Packages Flutter/Dart** : `provider`, `shared_preferences`, `path_provider`, `http`, `flutter_localizations`, `app_self_update`, `package_info_plus` — chacun sous sa propre licence (voir [pub.dev](https://pub.dev)).
- **Les « 16 grands empires turcs »** : liste reconnue et utilisée symboliquement par la Présidence turque. C'est une construction d'origine nationaliste (années 1960) et non un consensus historique strict : le rattachement de certains peuples (Huns, Moghols…) est débattu par les historiens. Les drapeaux associés sont, pour l'essentiel, des reconstitutions modernes et non des emblèmes historiquement attestés (à l'exception du drapeau ottoman de 1844). Ils sont repris ici pour leur valeur symbolique et culturelle.
- **Drapeaux et armoiries** (`assets/images/flags/`) : images tierces, utilisées avec leurs licences d'origine respectives.
- **Sons** (versions ultérieures) : synthétisés par code pour le projet.

Les marques, noms et logos de tiers éventuellement cités appartiennent à leurs propriétaires respectifs.

### 📄 Licence

**Copyright © 2026 David HARPUTOGLU. Tous droits réservés.**

L'utilisation de TurquoiseMind est autorisée à titre strictement personnel et non commercial. Toute redistribution, vente, modification, décompilation ou ingénierie inverse sans l'accord écrit préalable de l'auteur est interdite. Voir le fichier [LICENSE](LICENSE).

Ce n'est **pas** une licence open source.

### ✉️ Contact

David HARPUTOGLU — kasparof57@gmail.com

---

<a id="turkce"></a>

## 🇹🇷 Türkçe

### 📖 Genel bakış

TurquoiseMind, **Android, Windows ve Linux** için **tek bir kod tabanıyla** **Flutter / Dart** ile geliştirilmiş bir düşünme oyunları derlemesidir. Klasik bulmacaları Türk tarihinden esinlenen görsel bir kimlikle birleştirir: Göktürk runik yazısı, büyük Türk imparatorluklarının bayrakları ve açılacak temalar.

Her şey **çevrimdışı** ve **cihazda** çalışır: hesap yok, izleyici yok, reklam yok.

### 🎮 v0.1 özellikleri

| Oyun | Durum | Ayrıntılar |
|---|---|---|
| **Sudoku** | ✅ Oynanabilir | 4 seviye (Kolay → Uzman), **garantili tek çözüm**, kalem notları, geri alma, satır/sütun/blok ve aynı sayıların vurgulanması, gerçek zamanlı hata denetimi, duraklatma, puan |
| **Kare Bulmaca** | ✅ Oynanabilir | JSON dosyalarından yüklenen ızgaralar (Fransızca 3 bulmaca), ipucu listesi, fiziksel klavye (masaüstü) ve ekran klavyesi (Android), puan |
| **Kaydırmalı Bulmaca** | ✅ Oynanabilir | 3×3 (kolay) ve 4×4 (zor) ızgaralar, her zaman çözülebilir karıştırma, hamle sayacı, duraklatma, puan (hız bonusu, hamle cezası) |
| **Hafıza** | ✅ Oynanabilir | 6 çift (kolay) veya 8 çift (orta), 8 kart simgesi, açılan iki kart kısa süre görünür, deneme sayacı, duraklatma, puan |
| **Dörtlü Sıra** | ✅ Oynanabilir | 7×6 ızgara, bilgisayara karşı veya aynı ekranda iki kişi, 4'lü dizileri bulma (yatay, dikey, çapraz), beraberlik, puan |
| **Adam Asmaca** | ✅ Oynanabilir | 6 hak, her dilde 15 kelimeden rastgele kelime (7 dil, alfabeye göre klavye; Arapça ve Türkçe dahil), bulunan ve kaçırılan harfler gösterilir, duraklatma, puan |
| **Mahjong** | 🚧 Yakında | "Yakında geliyor" ekranı |

Oynanabilen her oyunda **Runik stil** seçeneği vardır: bu seçenek açıkken biten oyunun puanı Runik Yüksek Skora sayılır ve runik temaları açar.

Devam eden oyunlar **otomatik kaydedilir**: çıkıp daha sonra oyun bazında devam edebilirsiniz. Her oyunun "Devam eden oyunu sürdür" düğmesi, süre sayacı, duraklatma düğmesi ve "Yeniden oyna" düğmesi vardır.

### 🏛️ Türk kimliği

- Süslemede **eski Türk runları** (Unicode *Old Turkic* bloğu, *Noto Sans Old Turkic* yazı tipi) kullanılır.
- **Ayarlanabilir runik filigran**: girilen metin runlara dönüştürülüp arka planda gösterilir. Bazı kelimeler zorunludur ve silinemez.
- **17 runik tema**: "16 Büyük Türk İmparatorluğu"na dayanan 16 tema, her biri kendi **bayrağıyla**, oynayarak açılır (oyun sayısı veya ulaşılan puan) — Hunlardan Osmanlılara, son tema — ve **Türkiye** teması (Türk bayrağı, her zaman açık).
- **Yerel Runik Yüksek Skor**, tüm oyunlar için ("runik stil"de oynanan oyunlar).

### 🎨 Kişiselleştirme ve erişilebilirlik

- **11 görsel tema**: Turkuaz (varsayılan), Akuamarin, Zümrüt, Ametist, Yakut, Safir, Topaz, Oniks, Koyu, Siyah AMOLED, Özel (temel renkten üretilen palet, JSON olarak kaydedilir).
- **7 dil**: İngilizce, Fransızca (varsayılan), Türkçe, İspanyolca, Portekizce, İtalyanca ve **sağdan sola (RTL) görüntülenen Arapça**.
- Dokunmatik ekrana (en az 48 dp hedefler) ve fare/klavyeye uygun arayüz.

### 🌐 İsteğe bağlı Türkçeye çeviri

Varsayılan olarak kapalıdır. Açılırsa, filigran için girilen metin runlara dönüştürülmeden önce seçtiğiniz sağlayıcı ve **kendi API anahtarınızla** Türkçeye çevrilebilir:

Microsoft Azure Translator · Google Cloud Translate · DeepL · Yandex Cloud · Google Gemini · Mistral AI · DeepSeek · Qwen · özel sağlayıcı (serbest REST uç noktası).

> ⚠️ Bu özellik açıkken girilen metin seçilen sağlayıcının sunucusuna gönderilir. Kapalı kaldığı sürece **cihazdan hiçbir veri çıkmaz**. Uygulamaya hiçbir API anahtarı gömülü değildir.

### 🔒 Gizlilik

- Kişisel veri toplanmaz, hesap gerekmez.
- İlerleme, puanlar ve tercihler **yalnızca cihazda** saklanır.
- Yasal bildirimler, sorumluluk reddi, lisans ve gizlilik politikası uygulama içinde (*Ayarlar → Yasal*) 7 dilde okunabilir.

### ⚠️ Bilinen sınırlamalar (v0.1)

- **Mahjong** henüz geliştirilmedi.
- Kare Bulmaca ızgaraları yalnızca **Fransızca**dır; diğer dillerde bu ızgaralar yedek olarak sunulur. Ekran klavyesi yalnızca A–Z harflerini kapsar.
- **Adam Asmaca** her dilde yalnızca 15 kelime içerir; ipucu ve asmaca çizimi yoktur.
- **Dörtlü Sıra** bilgisayarı basittir: kazanabiliyorsa kazanır, 3'lü diziyi engeller, yoksa ortaya oynar.
- **Puan kuralları** (hız bonusu, cezalar) geçicidir ve tüm oyunlar tamamlanınca yeniden ayarlanacaktır (runik tema açma eşikleri bunlara bağlıdır).
- Şu ana kadar **yalnızca Linux (Fedora)** üzerinde test edildi. Android ve Windows derlemeleri henüz doğrulanmadı.
- Otomatik testler yalnızca 4 yeni oyunun mantığını kapsar (`test/new_games_logic_test.dart`, 13 test). Arayüz testi yoktur.

### 🚀 Kurulum

Hazır bir sürümü indirebilir veya uygulamayı kendiniz derleyebilirsiniz.

#### Seçenek A — Bir sürümü indirin (önerilen)

[**GitHub Releases**](https://github.com/davidharputoglu/turquoise-mind/releases) sayfasını açın ve cihazınıza uygun dosyayı indirin:

| Platform | İndirilecek dosya | Otomatik güncelleme |
|---|---|---|
| **Windows x64** | `TurquoiseMind-<version>-windows-x64-setup.exe` | ✅ Evet, varsayılan klasörü korursanız |
| **Windows x64** (taşınabilir) | `TurquoiseMind-<version>-windows-x64-portable.zip` | ❌ Hayır |
| **Linux x86_64 / ARM 64** | `TurquoiseMind-<version>-linux-installer.sh` (tüm biçimler) veya `.AppImage` | ✅ AppImage ve kullanıcı klasörü için evet |
| **Android 8.0+** | `TurquoiseMind-<version>-android.apk` | ✅ Evet (GitHub APK'sı) |

> İlk otomatik güncelleme için önce elle bir kurulum gerekir. macOS henüz desteklenmiyor.

#### 🪟 Windows (x64)

1. `TurquoiseMind-<version>-windows-x64-setup.exe` dosyasını indirin ve çalıştırın.
2. Kurulum dilini (Fransızca, İngilizce, Türkçe, İspanyolca, Portekizce, İtalyanca) ve klasörü seçin.
3. Otomatik güncellemeler için **varsayılan klasörü koruyun** (`%LOCALAPPDATA%\Programs\TurquoiseMind`). Yönetici hakları gerekmez.
4. Masaüstü kısayolu ekleyebilirsiniz.
5. SmartScreen ilk indirmede uyarı gösterebilir: *Ek bilgi → Yine de çalıştır* seçeneğine tıklayın.

Güncellemeler arka planda indirilir ve **oyunu kapattığınızda** kurulur. Hiçbir şey kendiliğinden yeniden başlamaz.

**Taşınabilir sürüm**: `...-windows-x64-portable.zip` dosyasını istediğiniz yere açın ve `turquoise_mind.exe` dosyasını çalıştırın. Kendini güncellemez; ayarlarda **Güncellemeler** kartı görünmez.

#### 🐧 Linux (x86_64 ve ARM 64)

Evrensel kurulum dosyası, tüm dağıtımlar ve iki mimari (**x86_64** ve **ARM 64 / aarch64**: Raspberry Pi 3 ve üstü, 64 bit sistem) için tek bir dosyadır. Diğer mimariler (32 bit ARM vb.) açık bir mesajla reddedilir.

```bash
chmod +x TurquoiseMind-<version>-linux-installer.sh
./TurquoiseMind-<version>-linux-installer.sh
```

Kurulumdan önce betik, oyunun açılması için gereken sistem kitaplıklarını denetler: GTK 3 ve bağımlılıkları, OpenGL/EGL, ardından X11 veya Wayland. Bir kitaplık eksikse adını ve kurulum komutunu (`apt-get` veya `dnf`) gösterir. Ayrıca dağıtım ailesini bulur ve bir menü sunar:

| Yöntem | Kurulum yeri | Yönetici hakları | Otomatik güncelleme |
|---|---|---|---|
| `.deb` (Debian, Ubuntu, Mint…) | `/opt/turquoisemind`, `turquoisemind` komutu | Evet (`sudo`) | ❌ Hayır |
| `.rpm` (Fedora, RHEL, Rocky, AlmaLinux, SUSE…) | `/opt/turquoisemind`, `turquoisemind` komutu | Evet (`sudo`) | ❌ Hayır |
| **Kullanıcı klasörü** (`user`) | `~/.local/share/turquoisemind/app` | Hayır | ✅ Evet, oyun kapanırken |
| **AppImage** | `~/Applications` (veya seçilen klasör), menü kısayolu ve `turquoisemind` komutu | Hayır | ✅ Evet, oyun kapanırken |
| **Kaynak kodu** (`source`) | Seçilen klasör (yerel derleme) | Hayır | ❌ Hayır |

`source` yöntemi derleme araçlarını (clang, cmake, ninja, GTK 3) denetler ve eksikse kurulum komutunu gösterir. Flutter kuruluysa onu kullanır, değilse indirmeyi önerir (internet gerekir).

Kurulum seçenekleri:

| Seçenek | Etkisi |
|---|---|
| `--method <deb\|rpm\|user\|appimage\|source>` | Menüyü atla |
| `--dir <klasör>` | Kurulum klasörü (user, AppImage, source) |
| `--lang <fr\|en\|tr\|es\|pt\|it\|ar>` | Kısayol dili |
| `--no-desktop` | Uygulama menüsü kısayolu oluşturma |
| `--yes` | Tüm sorulara evet yanıtı ver |
| `--uninstall` | TurquoiseMind'ı kaldır |
| `--help` | Yardımı göster |

Yalnızca `AppImage`, `.deb`, `.rpm` veya `portable.tar.gz` için sürümdeki ayrı dosyaları da kullanabilirsiniz:

- **AppImage**: `chmod +x TurquoiseMind-<version>-linux-<arch>.AppImage` ardından çalıştırın. Kapanırken kendini günceller.
- **Taşınabilir arşiv**: `...-portable.tar.gz` dosyasını kendi klasörüne açın ve `turquoise_mind` dosyasını çalıştırın. Klasör yazılabilirse kapanırken kendini günceller.
- **`.deb` / `.rpm`**: `sudo apt install ./...deb` veya `sudo dnf install ./...rpm` ile kurun. Otomatik güncelleme yoktur.

Kaldırma: kurulum dosyasını `--uninstall` ile yeniden çalıştırın (kullanıcı klasörü, AppImage, kaynak kodu) veya paket yöneticinizi kullanın (`.deb`, `.rpm`, `turquoisemind` paketi).

#### 🤖 Android

1. `TurquoiseMind-<version>-android.apk` dosyasını indirin. APK GitHub üzerinden dağıtılır, **Google Play'de değildir**.
2. Android, tarayıcı veya dosya yöneticisi için "Bilinmeyen uygulamaları yükle" iznini ister. Bir kez kabul edin.
3. **Android 8.0 (API 26) veya üstü** gerekir.
4. Otomatik güncellemeler: oyun imzalı APK'yı arka planda indirir ve Android'e teslim eder. "Bilinmeyen uygulamaları yükle" izni yoksa ayarlardaki **Güncellemeler** kartı **Güncellemelere izin ver** seçeneğini sunar; oyuna döndüğünüzde güncelleme başlar. Oyunun sizi uyarabilmesi için bildirimlere izin verin.
5. Bazı telefonlar (Xiaomi, Auto Blocker'lı Samsung) onay ister. Oyun ön plandaysa Android penceresini açar, oyuna döndüğünüzde yeniden açar.
6. Güncelleme kurulurken oyun kapanır. Bir bildirim oyunu yeniden açmanızı sağlar.

### 🛠️ Kaynak koddan derleme

#### Gereksinimler

- [Flutter](https://docs.flutter.dev/get-started/install) **3.50.4** (stable) — Dart ≥ 3.3
- **Linux**: `clang`, `cmake`, `ninja`, `pkg-config`, GTK 3
  Fedora: `sudo dnf install clang cmake ninja-build pkgconf-pkg-config gtk3-devel`
  Debian/Ubuntu: `sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev`
- **Windows**: "Desktop development with C++" iş yüküyle Visual Studio
- **Android**: Android SDK, Java 17, bir cihaz veya emülatör

#### Çalıştırma

```bash
git clone https://github.com/davidharputoglu/turquoise-mind.git
cd turquoise-mind

flutter pub get
flutter run -d linux        # veya: -d windows / -d <Android cihaz kimliği>
```

> `linux/`, `android/` veya `windows/` klasörleri yoksa `flutter create .` ile oluşturun (mevcut kod değişmez).

#### Derleme

```bash
flutter build linux --release
flutter build windows --release
flutter build apk --release
```

#### Testler

```bash
flutter analyze
flutter test
```

#### Güncelleme imza anahtarları

Otomatik güncelleme, derleme sırasında verilen açık anahtarları kullanır. Anahtar yoksa **Güncellemeler** kartı gizli kalır. Kendi derlemelerinizde güncellemeleri açmak için:

```bash
flutter build linux --release \
  --dart-define=UPDATE_PUBLIC_KEY_MAIN="<açık anahtar>" \
  --dart-define=UPDATE_PUBLIC_KEY_BACKUP="<yedek açık anahtar>"
```

Anahtarların tam kurulumu, GitHub gizli bilgileri ve sürüm yayınlama adımları [docs/UPDATE_AUTO.md](docs/UPDATE_AUTO.md) dosyasında anlatılır (Fransızca).

### 🔄 Otomatik güncelleme

TurquoiseMind başlangıçta ve ardından her 6 saatte GitHub'daki yeni sürümleri denetler. Platform için imzalı daha yeni bir sürüm varsa oyun onu iletişim kutusu göstermeden indirir ve kurar:

- **Windows** (`setup.exe`, varsayılan klasör): sessiz kurulum oyunu kapattığınızda başlar.
- **Linux** (AppImage, kullanıcı klasörü, kendi klasöründeki taşınabilir arşiv): uygulama oyun kapanırken değiştirilir.
- **Android** (GitHub APK'sı): APK indirildikten sonra sisteme teslim edilir.

Her sürümde imzalı bir `release.json` dosyası bulunur. Oyun, açık anahtarlarından birinin imzasını taşımayan hiçbir dosyayı kabul etmez. Kendini güncelleyemeyen kurulumlarda (`.deb`, `.rpm`, sistem klasörü, Windows taşınabilir sürümü) **Güncellemeler** kartı ayarlarda görünmez.

### 🏗️ Mimari

Durum yönetimi **Provider** (`ChangeNotifier`) ile yapılır. Her büyük özelliğin, `main.dart` içinde başlangıçta yüklenen bağımsız bir "yöneticisi" vardır.

```
lib/
├── main.dart                     # giriş noktası, provider'lar, MaterialApp (yerel ayar + RTL)
├── config/                       # yöneticiler (durum + kalıcılık)
│   ├── theme/                    # ThemeManager, 11 tema, özel palet
│   ├── localization/             # LocalizationManager (JSON → noktalı anahtarlar, t())
│   ├── watermark/                # filigran cümleleri (zorunlu + serbest)
│   ├── translation/              # TranslationManager (çeviri sağlayıcıları)
│   ├── rune_themes/              # ilerleme, açma, runik yüksek skor
│   ├── sudoku/                   # Sudoku oyun denetleyicisi
│   ├── crossword/                # Kare Bulmaca oyun denetleyicisi
│   ├── common/                   # basit oyunların ortak tabanı (süre, duraklatma, kayıt, puan)
│   ├── taquin/                   # Kaydırmalı Bulmaca denetleyicisi
│   ├── memory/                   # Hafıza oyunu denetleyicisi
│   ├── connect4/                 # Dörtlü Sıra denetleyicisi (bilgisayar dahil)
│   └── hangman/                  # Adam Asmaca oyun denetleyicisi
├── models/                       # veri modelleri
├── services/                     # Sudoku çözücü/üretici, Adam Asmaca kelime bankası,
│                                 # çeviri istemcileri, runa dönüştürme, yerel depolama,
│                                 # otomatik güncelleme hizmeti
├── screens/                      # main_menu, settings, legal, sudoku, crossword, mahjong,
│                                 # taquin, memory, connect4, hangman, common
└── widgets/                      # runik filigran, bayraklar, ayırıcılar, ortak oyun pencereleri
assets/
├── l10n/                         # fr, en, tr, es, pt, it, ar (.json)
├── crossword_levels/             # kare bulmaca ızgaraları (.json)
├── images/                       # logo, imparatorluk bayrakları
└── fonts/                        # Noto Sans Old Turkic
```

**Yerel kalıcılık**: basit ayarlar için `SharedPreferences`, daha zengin yapılar için `<documents>/config/` içindeki JSON dosyaları (özel tema, filigran, ilerleme, devam eden oyunlar).

### 🤝 İçeriğe katkı

#### Çeviri ekleme veya değiştirme

Metinler `assets/l10n/<code>.json` dosyalarında, iç içe bölümler halindedir (`{"theme": {"dark": "Koyu"}}`) ve kodda `t('theme.dark')` ile çağrılır. Her yeni anahtar **7 dosyanın tümünde** bulunmalıdır. Bulunamayan anahtar uygulamayı çökertmek yerine olduğu gibi gösterilir.

#### Adam Asmaca'ya kelime ekleme

Kelimeler `lib/services/hangman/hangman_words.dart` dosyasında, büyük harfle, boşluksuz ve aksansız yazılır. Kelimenin her harfi, dilinin alfabesinde (aynı dosya) bulunmalıdır; yoksa klavyede sunulamaz.

#### Kare Bulmaca ızgarası ekleme

1. `assets/crossword_levels/<id>.json` dosyasını oluşturun:

```json
{
  "id": "fr_exemple_01",
  "languageCode": "fr",
  "rows": 6,
  "cols": 8,
  "entries": [
    { "number": 1, "answer": "RUNE", "clue": "Eski Türk karakteri",
      "startRow": 0, "startCol": 7, "direction": "down" }
  ]
}
```

2. Dosyayı `lib/services/crossword/crossword_level_loader.dart` içinde (`_levelFiles` listesi) bildirin — Flutter çalışma anında bir varlık klasörünü listeleyemez.

Kelimeler **büyük harfle, aksansız ve boşluksuz** yazılır; her kesişim iki kelimede de aynı harfi taşımalıdır.

### 🗺️ Yol haritası

- [ ] Mahjong (tahta biçimleri, klasik / modern / runik taşlar)
- [ ] Solitaire (Klondike) — metinler 7 dilde hazır
- [ ] Ses efektleri ve müzik
- [ ] 7 dilde daha fazla kare bulmaca ızgarası
- [ ] Adam Asmaca için daha fazla kelime ve ipucu modu
- [ ] Android / Windows doğrulaması
- [ ] Puan kurallarının yeniden ayarlanması

### 📚 Krediler ve üçüncü taraf bileşenleri

- **Yazı tipi** [Noto Sans Old Turkic](https://github.com/notofonts) — © The Noto Project Authors, [SIL Open Font License 1.1](https://openfontlicense.org) altında. Lisans metni yazı tipiyle birlikte `assets/fonts/` içinde bulunmalıdır.
- **Flutter/Dart paketleri**: `provider`, `shared_preferences`, `path_provider`, `http`, `flutter_localizations`, `app_self_update`, `package_info_plus` — her biri kendi lisansı altındadır (bkz. [pub.dev](https://pub.dev)).
- **"16 Büyük Türk İmparatorluğu"**: Türkiye Cumhurbaşkanlığı tarafından sembolik olarak tanınan ve kullanılan bir listedir. 1960'larda milliyetçi çevrelerce oluşturulmuş bir tasarımdır ve kesin bir tarihsel uzlaşma değildir: bazı halkların (Hunlar, Moğollar…) dahil edilmesi tarihçiler arasında tartışmalıdır. İlgili bayraklar çoğunlukla modern yeniden yapımlardır ve tarihsel olarak belgelenmiş amblemler değildir (1844 Osmanlı bayrağı hariç). Burada sembolik ve kültürel değerleri için kullanılmıştır.
- **Bayraklar ve armalar** (`assets/images/flags/`): üçüncü taraf görseller, kendi özgün lisanslarıyla kullanılır.
- **Sesler** (sonraki sürümler): proje için kodla sentezlenir.

Sözü edilen üçüncü taraf marka, ad ve logolar sahiplerine aittir.

### 📄 Lisans

**Copyright © 2026 David HARPUTOGLU. Tüm hakları saklıdır.**

TurquoiseMind'ın kullanımı yalnızca kişisel ve ticari olmayan amaçlarla izin verilir. Yazarın önceden yazılı izni olmadan yeniden dağıtım, satış, değiştirme, kaynak koda dönüştürme veya ters mühendislik yasaktır. Bkz. [LICENSE](LICENSE).

Bu bir **açık kaynak lisansı değildir**.

### ✉️ İletişim

David HARPUTOGLU — kasparof57@gmail.com
