<div align="center">

# 🧩 TurquoiseMind

**Un jeu de puzzle multiplateforme aux couleurs de l'héritage turcique.**
Sudoku, Mots Croisés, runes Göktürk, drapeaux des 16 grands empires turcs et de la Turquie — en 7 langues.

![Flutter](https://img.shields.io/badge/Flutter-3.41.6-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.11-0175C2?logo=dart&logoColor=white)
![Plateformes](https://img.shields.io/badge/plateformes-Android%20%7C%20Windows%20%7C%20Linux-14B8A6)
![Version](https://img.shields.io/badge/version-0.1.0-F59E0B)
![Licence](https://img.shields.io/badge/licence-propri%C3%A9taire-lightgrey)

*Créé par David HARPUTOGLU — Version 0.1*

</div>

---

<!--
CAPTURES D'ÉCRAN — à ajouter avant publication :
1. Créez le dossier docs/screenshots/ et déposez-y des captures propres (sans annotations).
2. Décommentez et adaptez le bloc ci-dessous.

<p align="center">
  <img src="docs/screenshots/menu.png" width="30%" alt="Menu principal">
  <img src="docs/screenshots/sudoku.png" width="30%" alt="Sudoku">
  <img src="docs/screenshots/runes.png" width="30%" alt="Thèmes de runes">
</p>
-->

## ✨ Présentation

TurquoiseMind est un recueil de jeux de réflexion développé en **Flutter / Dart**, avec **une seule base de code** pour **Android, Windows et Linux**. Le jeu mêle des classiques du puzzle à une identité visuelle et culturelle inspirée de l'histoire turcique : écriture runique des Göktürks, drapeaux des grands empires, thèmes à débloquer.

Tout fonctionne **hors ligne** et **en local** : aucun compte, aucun traceur, aucune publicité.

## 🎮 Fonctionnalités de la v0.1

### Jeux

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

### Identité turcique

- **Runes turciques anciennes** (bloc Unicode *Old Turkic*, police *Noto Sans Old Turkic*) utilisées en décor.
- **Filigrane runique** configurable : le texte saisi est translittéré en runes et affiché en arrière-plan. Certains mots sont obligatoires et non supprimables.
- **17 thèmes de runes** : les 16 thèmes basés sur les « 16 grands empires turcs », chacun avec son **drapeau**, à débloquer en jouant (nombre de parties ou score atteint) — des Huns jusqu'aux Ottomans, thème ultime — plus le thème **Turquie** (drapeau turc, toujours débloqué).
- **Highscore runique** local, tous jeux confondus (parties jouées en « style runique »).

### Personnalisation et accessibilité

- **11 thèmes visuels** : Turquoise (défaut), Aigue-marine, Émeraude, Améthyste, Rubis, Saphir, Topaze, Onyx, Sombre, Noir AMOLED, Personnalisé (palette générée depuis une couleur de base, sauvegardée en JSON).
- **7 langues** : français (défaut), anglais, turc, espagnol, portugais, italien et **arabe avec affichage de droite à gauche (RTL)**.
- Interface adaptée au tactile (zones de 48 dp minimum) et à la souris/clavier.

### Traduction optionnelle vers le turc

Désactivée par défaut. Si le joueur l'active, le texte saisi pour le filigrane peut être traduit en turc avant d'être converti en runes, via le fournisseur de son choix avec **sa propre clé API** :

Microsoft Azure Translator · Google Cloud Translate · DeepL · Yandex Cloud · Google Gemini · Mistral AI · DeepSeek · Qwen · fournisseur personnalisé (endpoint REST libre).

> ⚠️ Quand cette fonction est activée, le texte saisi est envoyé au serveur du fournisseur choisi. Tant qu'elle reste désactivée, **aucune donnée ne quitte l'appareil**. Aucune clé API n'est embarquée dans l'application.

### Vie privée

- Aucune donnée personnelle collectée, aucun compte requis.
- Progression, scores et préférences stockés **uniquement sur l'appareil**.
- Mentions légales, clause de non-responsabilité, licence et politique de confidentialité consultables dans l'application (*Paramètres → Mentions légales*), dans les 7 langues.

## ⚠️ Limites connues (v0.1)

- Le **Mahjong** n'est pas encore développé.
- Les Mots Croisés n'ont des grilles qu'en **français** ; dans les autres langues, ces grilles sont proposées en repli. Le clavier virtuel ne couvre que A–Z.
- Le **Pendu** n'a que 15 mots par langue, sans indices ni dessin de pendu.
- L'ordinateur du **4 en ligne** est simple : il gagne s'il peut, bloque un alignement de 3, sinon joue au centre.
- Les **barèmes de score** (bonus de rapidité, pénalités) sont provisoires et seront recalibrés quand tous les jeux seront en place (les seuils de déblocage des thèmes de runes en dépendent).
- Testé pour l'instant **uniquement sous Linux (Fedora)**. Les builds Android et Windows n'ont pas encore été validés.
- Tests automatisés limités à la logique des 4 nouveaux jeux (`test/new_games_logic_test.dart`, 13 tests). Pas de tests d'interface.

## 🚀 Installation et lancement

### Prérequis

- [Flutter](https://docs.flutter.dev/get-started/install) **3.41.6** (stable) — Dart ≥ 3.3
- **Linux** : `clang`, `cmake`, `ninja`, `pkg-config`, GTK 3
  Fedora : `sudo dnf install clang cmake ninja-build pkgconf-pkg-config gtk3-devel`
- **Android** : Android SDK + un appareil ou un émulateur
- **Windows** : Visual Studio avec la charge de travail « Développement Desktop en C++ »

### Démarrer

```bash
git clone https://github.com/davidharputoglu/turquoise-mind.git
cd turquoise-mind

flutter pub get
flutter run -d linux        # ou : -d windows / -d <id appareil Android>
```

> Si les dossiers `linux/`, `android/` ou `windows/` sont absents, générez-les avec `flutter create .` (le code existant n'est pas modifié).

### Compiler

```bash
flutter build linux --release
flutter build apk --release
flutter build windows --release
```

### Installateurs (releases GitHub)

Les releases GitHub contiennent Windows (`.exe` avec choix du dossier et de la langue, `.zip` portable) et Linux x86_64 et ARM 64 (`.deb`, `.rpm`, `.AppImage`, `portable.tar.gz`), plus un installateur universel.

Le fichier `TurquoiseMind-...-linux-installer.sh` est un seul fichier pour toutes les distributions et les deux architectures : **x86_64** et **ARM 64** (aarch64 : Raspberry Pi 3 et plus, avec un système 64 bits). Les autres architectures (ARM 32 bits, etc.) sont refusées avec un message clair. Il contient tous les fichiers (paquets, AppImage, code source). Il détecte la famille de la distribution et affiche un menu :

- **Debian et dérivés** (Debian, Ubuntu, Mint…) : `.deb`, `AppImage` ou `code source`.
- **Red Hat / Fedora et dérivés** (RHEL, Rocky, AlmaLinux, SUSE…) : `.rpm`, `AppImage` ou `code source`.
- **Autres** (Arch, Alpine…) : `AppImage` ou `code source`.

- `.deb` / `.rpm` : installation système (dossier `/opt/turquoisemind`), droits administrateur demandés.
- `AppImage` : copie dans le dossier choisi (défaut `~/Applications`), raccourci menu et commande `turquoisemind`.
- `code source` : vérifie les outils de compilation (clang, cmake, ninja, GTK 3) et affiche la commande pour les installer s'ils manquent. Utilise Flutter s'il est installé, sinon propose de le télécharger (internet requis). Compile puis installe dans le dossier choisi.

La langue du raccourci (7 langues) et le dossier d'installation sont demandés. Options : `--method`, `--dir`, `--lang`, `--no-desktop`, `--yes`, `--uninstall`.

Avant d'installer, le `.sh` vérifie aussi les bibliothèques système nécessaires au démarrage : GTK 3 (et ses dépendances), OpenGL/EGL, et X11 ou Wayland selon la session graphique. Si une bibliothèque manque, il affiche son nom et la commande pour l'installer (`apt-get` ou `dnf`). Pour `AppImage` et `code source`, il s'arrête et demande de relancer après installation. Pour `.deb` et `.rpm`, il prévient et continue : le gestionnaire de paquets installe les dépendances.

## 🏗️ Architecture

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
│                                 # clients de traduction, translittération en runes, stockage local
├── screens/                      # main_menu, settings, legal, sudoku, crossword, mahjong,
│                                 # taquin, memory, connect4, hangman, common
└── widgets/                      # filigrane runique, drapeaux, séparateurs, dialogues de jeu communes
assets/
├── l10n/                         # fr, en, tr, es, pt, ar, it (.json)
├── crossword_levels/             # grilles de mots croisés (.json)
├── images/                       # logo, drapeaux des empires
└── fonts/                        # Noto Sans Old Turkic
```

**Persistance locale** : `SharedPreferences` pour les réglages simples, fichiers JSON dans `<documents>/config/` pour les structures plus riches (thème personnalisé, filigrane, progression, parties en cours).

## 🛠️ Contribuer au contenu

### Ajouter ou modifier une traduction

Les textes sont dans `assets/l10n/<code>.json`, en sections imbriquées (`{"theme": {"dark": "Sombre"}}`), appelés dans le code par `t('theme.dark')`. Toute nouvelle clé doit exister **dans les 7 fichiers**. Une clé introuvable s'affiche telle quelle plutôt que de faire planter l'application.

### Ajouter un mot au Pendu

Les mots sont dans `lib/services/hangman/hangman_words.dart`, en majuscules, sans espaces ni accents. Chaque lettre du mot doit exister dans l'alphabet de sa langue (même fichier), sinon elle ne pourra pas être proposée au clavier.

### Ajouter une grille de mots croisés

1. Créez `assets/crossword_levels/<id>.json` :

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

2. Déclarez le fichier dans `lib/services/crossword/crossword_level_loader.dart` (liste `_levelFiles`) — Flutter ne peut pas lister un dossier d'assets à l'exécution.

Les mots s'écrivent en **majuscules, sans accents ni espaces**, et toute intersection doit porter la même lettre dans les deux mots.

## 🗺️ Feuille de route

- [ ] Mahjong (formes de plateau, tuiles classiques / modernes / runiques)
- [ ] Solitaire (Klondike) — textes déjà prêts dans les 7 langues
- [ ] Effets sonores et musique
- [ ] Davantage de grilles de mots croisés, dans les 7 langues
- [ ] Davantage de mots pour le Pendu et un mode à indices
- [ ] Export et validation Android / Windows
- [ ] Recalibrage des barèmes de score

## 📚 Crédits et composants tiers

- **Police** [Noto Sans Old Turkic](https://github.com/notofonts) — © The Noto Project Authors, sous licence [SIL Open Font License 1.1](https://openfontlicense.org). Le texte de la licence doit accompagner la police dans `assets/fonts/`.
- **Packages Flutter/Dart** : `provider`, `shared_preferences`, `path_provider`, `http`, `flutter_localizations` — chacun sous sa propre licence (voir [pub.dev](https://pub.dev)).
- **Les « 16 grands empires turcs »** : liste reconnue et utilisée symboliquement par la Présidence turque. C'est une construction d'origine nationaliste (années 1960) et non un consensus historique strict : le rattachement de certains peuples (Huns, Moghols…) est débattu par les historiens. Les drapeaux associés sont, pour l'essentiel, des reconstitutions modernes et non des emblèmes historiquement attestés (à l'exception du drapeau ottoman de 1844). Ils sont repris ici pour leur valeur symbolique et culturelle.
- **Drapeaux et armoiries** (`assets/images/flags/`) : images tierces, utilisées avec leurs licences d'origine respectives.
- **Sons** (versions ultérieures) : synthétisés par code pour le projet.

Les marques, noms et logos de tiers éventuellement cités appartiennent à leurs propriétaires respectifs.

## 📄 Licence

**Copyright © 2026 David HARPUTOGLU. Tous droits réservés.**

L'utilisation de TurquoiseMind est autorisée à titre strictement personnel et non commercial. Toute redistribution, vente, modification, décompilation ou ingénierie inverse sans l'accord écrit préalable de l'auteur est interdite. Voir le fichier [LICENSE](LICENSE).

Ce n'est **pas** une licence open source.

## ✉️ Contact

David HARPUTOGLU — kasparof57@gmail.com

---

## 🇬🇧 English summary

**TurquoiseMind** is a cross-platform puzzle game (Android, Windows, Linux) built with Flutter from a single codebase. It features a full **Sudoku** (4 difficulty levels, guaranteed unique solutions, pencil notes, undo, autosave), **Crossword** (JSON-loaded grids, desktop keyboard + on-screen keyboard), **Sliding Puzzle** (Taquin, 3×3 and 4×4), **Memory** (6 or 8 pairs), **4 in a row** (Connect Four, vs computer or two players) and **Hangman** (6 attempts, 15 words per language), with **Mahjong** coming soon. Every game has a timer, pause, auto-save/resume and a score that counts toward the Rune Highscore when rune style is on.

Its identity draws on Turkic heritage: Old Turkic runes (Göktürk script), a configurable runic watermark, and **17 rune themes**: the 16 themes based on the "16 Great Turkic Empires", each with its flag and unlockable by playing, plus the **Turkey** theme (Turkish flag, always unlocked). The UI is available in **7 languages** (French, English, Turkish, Spanish, Portuguese, Italian, Arabic with RTL support) and 11 visual themes (Turquoise, Aquamarine, Emerald, Amethyst, Ruby, Sapphire, Topaz, Onyx, Dark, Black AMOLED, Custom).

Everything runs offline and locally — no account, no trackers, no ads. An optional online translation feature (disabled by default, bring-your-own API key) is the only feature that sends text to a third party.

See [Installation](#-installation-et-lancement) to build it. Released under a **proprietary, all-rights-reserved licence** (personal, non-commercial use) — see [LICENSE](LICENSE).
