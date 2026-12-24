# TurquoiseMind — Structure du Projet Godot 4.x
# Créé par David HARPUTOGLU — Version 0.1
# Architecture pensée pour : Multiplateforme (Android / Windows / Linux)

```
TurquoiseMind/
│
├── project.godot                      # Fichier projet Godot (à configurer manuellement)
├── icon.svg                           # Icône principale de l'app (logo exporté en SVG)
├── icon.png                           # Icône PNG 256x256 (pour Android / Windows)
├── export_presets.cfg                 # Profils d'export (généré par Godot)
│
├── assets/                            # Ressources statiques
│   ├── fonts/
│   │   ├── NotoSans-Regular.ttf       # Police principale (supporte caractères arabes, turcs…)
│   │   ├── NotoSans-Bold.ttf
│   │   └── NotoNaskhArabic-Regular.ttf  # Police dédiée RTL (Arabe)
│   ├── images/
│   │   ├── logo.png                   # Logo TurquoiseMind (ton fichier)
│   │   ├── logo_dark.png              # Variante logo sur fond sombre (optionnel)
│   │   └── splash.png                 # Écran de chargement
│   └── audio/
│       ├── sfx_click.wav
│       ├── sfx_success.wav
│       └── sfx_error.wav
│
├── autoloads/                         # SINGLETONS (Autoloads dans project.godot)
│   ├── ThemeManager.gd                # ★ Gestion des thèmes (ÉTAPE 1)
│   ├── LocalizationManager.gd         # Gestion i18n / traductions (ÉTAPE 2)
│   ├── AudioManager.gd                # Gestion du son / musique
│   └── SaveManager.gd                 # Sauvegarde des scores / préférences
│
├── scenes/                            # Scènes Godot (.tscn + .gd associés)
│   ├── main_menu/
│   │   ├── MainMenu.tscn              # Écran titre (ÉTAPE 3)
│   │   └── MainMenu.gd
│   ├── sudoku/
│   │   ├── SudokuGame.tscn            # Jeu Sudoku (ÉTAPE 5)
│   │   ├── SudokuGame.gd
│   │   ├── SudokuGrid.tscn            # Composant grille
│   │   ├── SudokuGrid.gd
│   │   ├── SudokuCell.tscn            # Composant case individuelle
│   │   ├── SudokuCell.gd
│   │   └── SudokuNumpad.tscn          # Pavé numérique
│   ├── crossword/
│   │   ├── CrosswordGame.tscn         # Jeu Mots Croisés (ÉTAPE 6)
│   │   ├── CrosswordGame.gd
│   │   ├── CrosswordGrid.tscn
│   │   └── CrosswordGrid.gd
│   ├── settings/
│   │   ├── Settings.tscn              # Écran paramètres
│   │   ├── Settings.gd
│   │   ├── ThemeEditor.tscn           # Éditeur thème custom
│   │   └── ThemeEditor.gd
│   └── legal/
│       ├── LegalScreen.tscn           # Écran légal / À propos (ÉTAPE 4)
│       └── LegalScreen.gd
│
├── themes/                            # Fichiers .theme Godot (resources visuelles)
│   ├── turquoise.theme                # Thème Turquoise (défaut)
│   ├── dark.theme                     # Thème Sombre
│   ├── amoled.theme                   # Thème Noir AMOLED
│   └── base.theme                     # Thème de base partagé (polices, marges)
│
├── localization/                      # Fichiers de traduction JSON (i18n)
│   ├── fr.json                        # Français (défaut)
│   ├── en.json                        # Anglais
│   ├── tr.json                        # Turc
│   ├── es.json                        # Espagnol
│   ├── pt.json                        # Portugais
│   ├── ar.json                        # Arabe (RTL)
│   └── it.json                        # Italien
│
├── data/                              # Données de jeu
│   ├── sudoku/
│   │   └── puzzles.json               # Banque de grilles pré-générées (optionnel)
│   └── crossword/
│       └── levels/
│           ├── fr/
│           │   └── level_01.json      # Niveaux en français
│           └── en/
│               └── level_01.json      # Niveaux en anglais
│
└── config_defaults/                   # Valeurs par défaut (embarquées dans le projet)
    └── default_settings.json          # Paramètres usine (theme, langue, son…)
```

---

## Configuration des Autoloads dans project.godot

Dans Godot : **Projet > Paramètres du projet > Autoloads**, ajouter :

| Nom                  | Chemin                              | Singleton |
|----------------------|-------------------------------------|-----------|
| ThemeManager         | res://autoloads/ThemeManager.gd     | ✅         |
| LocalizationManager  | res://autoloads/LocalizationManager.gd | ✅     |
| AudioManager         | res://autoloads/AudioManager.gd     | ✅         |
| SaveManager          | res://autoloads/SaveManager.gd      | ✅         |

**Ordre de chargement important :** ThemeManager et LocalizationManager doivent être
chargés EN PREMIER (ils sont des dépendances de toutes les scènes).

---

## Configuration project.godot (extraits clés)

```ini
[application]
config/name="TurquoiseMind"
config/version="0.1"
run/main_scene="res://scenes/main_menu/MainMenu.tscn"
config/icon="res://icon.png"

[display]
window/size/viewport_width=1080
window/size/viewport_height=1920
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"

[rendering]
renderer/rendering_method="gl_compatibility"  # Meilleur support Android
```

---

## Palette Turquoise — Codes Hexadécimaux de référence

| Token                 | Hex        | Rôle |
|-----------------------|------------|------|
| bg_primary            | `#F0FAFA`  | Fond principal |
| bg_secondary          | `#E0F5F1`  | Fond secondaire / panneaux |
| bg_surface            | `#FFFFFF`  | Surface cartes |
| brand_primary         | `#1ABC9C`  | Turquoise principal (brand) |
| brand_secondary       | `#16A085`  | Turquoise foncé (hover) |
| brand_light           | `#76D7C4`  | Turquoise clair (highlights) |
| brand_accent          | `#2980B9`  | Bleu accent |
| text_primary          | `#1A3A3A`  | Texte principal |
| text_secondary        | `#4A7A7A`  | Texte secondaire |
| text_on_brand         | `#FFFFFF`  | Texte sur fond turquoise |
| cell_selected         | `#1ABC9C33`| Case sélectionnée (alpha 20%) |
| cell_highlight        | `#76D7C4A0`| Même ligne/colonne (alpha 63%) |
| cell_error            | `#FADBD8`  | Case en erreur |
| cell_text_input       | `#1ABC9C`  | Chiffre saisi par joueur |
| cell_text_error       | `#E74C3C`  | Chiffre invalide |
| success               | `#27AE60`  | Validation réussie |
| error                 | `#E74C3C`  | Erreur |
| warning               | `#F39C12`  | Avertissement |
