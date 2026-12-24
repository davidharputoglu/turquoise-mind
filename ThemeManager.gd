# ============================================================
# ThemeManager.gd
# Singleton / Autoload — Gestionnaire de thèmes pour TurquoiseMind
# ============================================================
# Auteur  : David HARPUTOGLU
# Version : 0.1
# Licence : Copyright © 2026 David HARPUTOGLU — Tous droits réservés
#
# USAGE :
#   ThemeManager.set_theme("dark")
#   var bg = ThemeManager.color("bg_primary")
#   ThemeManager.theme_changed.connect(_on_theme_changed)
# ============================================================

extends Node

# ────────────────────────────────────────────────────────────
# SIGNAUX
# ────────────────────────────────────────────────────────────

## Émis dès qu'un nouveau thème est appliqué.
## Les scènes s'y abonnent pour se re-coloriser dynamiquement.
signal theme_changed(theme_name: String)

# ────────────────────────────────────────────────────────────
# CONSTANTES — NOMS DE THÈMES
# ────────────────────────────────────────────────────────────

const THEME_TURQUOISE : String = "turquoise"  # Thème par défaut
const THEME_DARK      : String = "dark"       # Mode Sombre
const THEME_AMOLED    : String = "amoled"     # Mode Noir AMOLED
const THEME_CUSTOM    : String = "custom"     # Thème personnalisé

const ALL_THEMES : Array[String] = [
	THEME_TURQUOISE,
	THEME_DARK,
	THEME_AMOLED,
	THEME_CUSTOM,
]

# ────────────────────────────────────────────────────────────
# CHEMINS DE FICHIERS (user:// = dossier AppData / stockage app)
# ────────────────────────────────────────────────────────────

const CONFIG_PATH       : String = "user://settings.cfg"
const CUSTOM_THEME_PATH : String = "user://custom_theme.json"

# ────────────────────────────────────────────────────────────
# PALETTE — THÈME TURQUOISE (DÉFAUT)
# Design : moderne, accessible, identité visuelle TurquoiseMind
# ────────────────────────────────────────────────────────────

const _PALETTE_TURQUOISE : Dictionary = {
	# ── Arrière-plans ────────────────────────────────────
	"bg_primary"        : "#F0FAFA",  # Blanc teinté turquoise (fond général)
	"bg_secondary"      : "#E0F5F1",  # Légèrement plus foncé (panneaux, sidebars)
	"bg_surface"        : "#FFFFFF",  # Surface pure (cartes, dialogs)
	"bg_overlay"        : "#1ABC9C22",# Overlay semi-transparent (modals)

	# ── Couleurs de marque ────────────────────────────────
	"brand_primary"     : "#1ABC9C",  # Turquoise principal — couleur signature
	"brand_secondary"   : "#16A085",  # Turquoise foncé — hover, focus
	"brand_light"       : "#76D7C4",  # Turquoise clair — highlights, sélections légères
	"brand_accent"      : "#2980B9",  # Bleu accent — boutons secondaires, liens

	# ── Textes ────────────────────────────────────────────
	"text_primary"      : "#1A3A3A",  # Texte principal (contraste élevé sur fond clair)
	"text_secondary"    : "#4A7A7A",  # Texte secondaire, labels, sous-titres
	"text_on_brand"     : "#FFFFFF",  # Texte blanc sur fond turquoise
	"text_muted"        : "#8AACAC",  # Texte discret, placeholders
	"text_link"         : "#2980B9",  # Liens hypertexte

	# ── Boutons ────────────────────────────────────────────
	"btn_primary_bg"    : "#1ABC9C",  # Fond bouton principal
	"btn_primary_hover" : "#17A589",  # Hover bouton principal
	"btn_primary_press" : "#148F77",  # Pressé bouton principal
	"btn_primary_text"  : "#FFFFFF",  # Texte bouton principal
	"btn_secondary_bg"  : "#2980B9",  # Fond bouton secondaire
	"btn_secondary_text": "#FFFFFF",  # Texte bouton secondaire
	"btn_ghost_text"    : "#1ABC9C",  # Bouton ghost (texte seulement)
	"btn_ghost_border"  : "#1ABC9C",  # Bordure bouton ghost
	"btn_disabled_bg"   : "#BDC3C7",  # Bouton désactivé
	"btn_disabled_text" : "#7F8C8D",  # Texte bouton désactivé

	# ── Grille Sudoku ─────────────────────────────────────
	"grid_bg"           : "#FFFFFF",  # Fond de la grille complète
	"grid_border_thin"  : "#A8DDD5",  # Bordures internes (entre cases)
	"grid_border_bold"  : "#1ABC9C",  # Bordures épaisses (entre blocs 3×3)
	"grid_border_outer" : "#16A085",  # Bordure externe de la grille

	# ── Cases Sudoku ─────────────────────────────────────
	"cell_default"      : "#FFFFFF",  # Case vide par défaut
	"cell_given"        : "#EAF8F4",  # Case avec chiffre donné (pré-rempli)
	"cell_selected"     : "#1ABC9C28",# Case actuellement sélectionnée (alpha ~16%)
	"cell_highlight"    : "#76D7C460",# Même ligne/colonne/bloc que la case active
	"cell_peer"         : "#E0F5F1",  # Cases "paires" (même chiffre)
	"cell_error"        : "#FADBD8",  # Case contenant une erreur
	"cell_complete"     : "#D5F5E3",  # Case validée (correction mode)

	# ── Chiffres dans les cases ──────────────────────────
	"cell_text_given"   : "#1A3A3A",  # Chiffre donné (noir sombre, bold)
	"cell_text_input"   : "#1ABC9C",  # Chiffre saisi par le joueur
	"cell_text_note"    : "#4A7A7A",  # Notes / annotations (petits chiffres)
	"cell_text_error"   : "#E74C3C",  # Chiffre invalide (rouge)
	"cell_text_complete": "#27AE60",  # Chiffre validé (vert)

	# ── Grille Mots Croisés ───────────────────────────────
	"cw_cell_letter"    : "#FFFFFF",  # Case lettre (blanche)
	"cw_cell_black"     : "#1A3A3A",  # Case noire (bloquée)
	"cw_cell_active"    : "#1ABC9C28",# Case active (même que Sudoku)
	"cw_cell_word"      : "#E0F5F1",  # Mot actuellement sélectionné
	"cw_clue_number"    : "#4A7A7A",  # Numéro de l'indice dans la case
	"cw_text_input"     : "#1A3A3A",  # Lettre saisie
	"cw_text_correct"   : "#27AE60",  # Lettre correcte (mode vérification)
	"cw_text_error"     : "#E74C3C",  # Lettre incorrecte

	# ── Pavé numérique / Clavier virtuel ─────────────────
	"numpad_bg"         : "#E8F8F5",  # Fond du numpad
	"numpad_btn_bg"     : "#FFFFFF",  # Fond touche
	"numpad_btn_hover"  : "#1ABC9C",  # Survol touche
	"numpad_btn_press"  : "#16A085",  # Pressée touche
	"numpad_btn_text"   : "#1A3A3A",  # Chiffre sur touche
	"numpad_btn_text_hover" : "#FFFFFF", # Chiffre sur touche survolée
	"numpad_erase_bg"   : "#F8E0DC",  # Fond touche Effacer
	"numpad_erase_text" : "#E74C3C",  # Texte touche Effacer

	# ── Timer / Chrono ────────────────────────────────────
	"timer_text"        : "#1A3A3A",
	"timer_warning"     : "#F39C12",  # Temps presque écoulé
	"timer_danger"      : "#E74C3C",  # Temps critique

	# ── Feedbacks & États ─────────────────────────────────
	"success"           : "#27AE60",  # Succès (vert)
	"success_bg"        : "#D5F5E3",  # Fond notification succès
	"error"             : "#E74C3C",  # Erreur (rouge)
	"error_bg"          : "#FADBD8",  # Fond notification erreur
	"warning"           : "#F39C12",  # Avertissement (orange)
	"warning_bg"        : "#FDEBD0",  # Fond notification warning
	"info"              : "#2980B9",  # Information (bleu)
	"info_bg"           : "#D6EAF8",  # Fond notification info

	# ── Composants UI généraux ────────────────────────────
	"border"            : "#A8DDD5",  # Bordures générales
	"border_focus"      : "#1ABC9C",  # Bordure focus / sélection active
	"shadow"            : "#00000018",# Ombres légères
	"separator"         : "#D5EEE8",  # Séparateurs horizontaux/verticaux
	"scrollbar_track"   : "#E0F5F1",  # Rail de la scrollbar
	"scrollbar_thumb"   : "#76D7C4",  # Curseur de la scrollbar
	"progress_bg"       : "#E0F5F1",  # Fond barre de progression
	"progress_fill"     : "#1ABC9C",  # Remplissage barre de progression
	"difficulty_easy"   : "#27AE60",  # Badge Facile
	"difficulty_medium" : "#F39C12",  # Badge Moyen
	"difficulty_hard"   : "#E74C3C",  # Badge Difficile
	"difficulty_expert" : "#8E44AD",  # Badge Expert
}

# ────────────────────────────────────────────────────────────
# PALETTE — THÈME SOMBRE (DARK)
# ────────────────────────────────────────────────────────────

const _PALETTE_DARK : Dictionary = {
	"bg_primary"        : "#1A2530",
	"bg_secondary"      : "#1E2D3A",
	"bg_surface"        : "#243340",
	"bg_overlay"        : "#1ABC9C22",
	"brand_primary"     : "#1ABC9C",
	"brand_secondary"   : "#148F77",
	"brand_light"       : "#48C9B0",
	"brand_accent"      : "#3498DB",
	"text_primary"      : "#E8F5F5",
	"text_secondary"    : "#90BEBE",
	"text_on_brand"     : "#FFFFFF",
	"text_muted"        : "#4A7070",
	"text_link"         : "#48C9B0",
	"btn_primary_bg"    : "#1ABC9C",
	"btn_primary_hover" : "#17A589",
	"btn_primary_press" : "#148F77",
	"btn_primary_text"  : "#FFFFFF",
	"btn_secondary_bg"  : "#2980B9",
	"btn_secondary_text": "#FFFFFF",
	"btn_ghost_text"    : "#1ABC9C",
	"btn_ghost_border"  : "#1ABC9C",
	"btn_disabled_bg"   : "#2C3A44",
	"btn_disabled_text" : "#4A6070",
	"grid_bg"           : "#1E2D3A",
	"grid_border_thin"  : "#2A4050",
	"grid_border_bold"  : "#1ABC9C",
	"grid_border_outer" : "#148F77",
	"cell_default"      : "#1E2D3A",
	"cell_given"        : "#182535",
	"cell_selected"     : "#1ABC9C40",
	"cell_highlight"    : "#1ABC9C1A",
	"cell_peer"         : "#1E3040",
	"cell_error"        : "#3A1A1A",
	"cell_complete"     : "#1A3525",
	"cell_text_given"   : "#E8F5F5",
	"cell_text_input"   : "#1ABC9C",
	"cell_text_note"    : "#4A7070",
	"cell_text_error"   : "#E74C3C",
	"cell_text_complete": "#2ECC71",
	"cw_cell_letter"    : "#1E2D3A",
	"cw_cell_black"     : "#0D1520",
	"cw_cell_active"    : "#1ABC9C40",
	"cw_cell_word"      : "#182535",
	"cw_clue_number"    : "#4A7070",
	"cw_text_input"     : "#E8F5F5",
	"cw_text_correct"   : "#2ECC71",
	"cw_text_error"     : "#E74C3C",
	"numpad_bg"         : "#1A2530",
	"numpad_btn_bg"     : "#243340",
	"numpad_btn_hover"  : "#1ABC9C",
	"numpad_btn_press"  : "#148F77",
	"numpad_btn_text"   : "#E8F5F5",
	"numpad_btn_text_hover" : "#FFFFFF",
	"numpad_erase_bg"   : "#3A1A1A",
	"numpad_erase_text" : "#E74C3C",
	"timer_text"        : "#E8F5F5",
	"timer_warning"     : "#F39C12",
	"timer_danger"      : "#E74C3C",
	"success"           : "#2ECC71",
	"success_bg"        : "#1A3525",
	"error"             : "#E74C3C",
	"error_bg"          : "#3A1A1A",
	"warning"           : "#F39C12",
	"warning_bg"        : "#3A2A10",
	"info"              : "#3498DB",
	"info_bg"           : "#182535",
	"border"            : "#2A4050",
	"border_focus"      : "#1ABC9C",
	"shadow"            : "#00000040",
	"separator"         : "#1E3040",
	"scrollbar_track"   : "#1A2530",
	"scrollbar_thumb"   : "#1ABC9C",
	"progress_bg"       : "#1E2D3A",
	"progress_fill"     : "#1ABC9C",
	"difficulty_easy"   : "#2ECC71",
	"difficulty_medium" : "#F39C12",
	"difficulty_hard"   : "#E74C3C",
	"difficulty_expert" : "#9B59B6",
}

# ────────────────────────────────────────────────────────────
# PALETTE — THÈME AMOLED (NOIR PUR — idéal écrans OLED)
# ────────────────────────────────────────────────────────────

const _PALETTE_AMOLED : Dictionary = {
	"bg_primary"        : "#000000",
	"bg_secondary"      : "#080808",
	"bg_surface"        : "#101010",
	"bg_overlay"        : "#00E5CC22",
	"brand_primary"     : "#00E5CC",  # Turquoise néon sur noir
	"brand_secondary"   : "#00C4AE",
	"brand_light"       : "#4DFFF0",
	"brand_accent"      : "#00AAFF",
	"text_primary"      : "#F0FAFA",
	"text_secondary"    : "#70A0A0",
	"text_on_brand"     : "#000000",
	"text_muted"        : "#305050",
	"text_link"         : "#00E5CC",
	"btn_primary_bg"    : "#00E5CC",
	"btn_primary_hover" : "#00C4AE",
	"btn_primary_press" : "#00A090",
	"btn_primary_text"  : "#000000",
	"btn_secondary_bg"  : "#00AAFF",
	"btn_secondary_text": "#000000",
	"btn_ghost_text"    : "#00E5CC",
	"btn_ghost_border"  : "#00E5CC",
	"btn_disabled_bg"   : "#181818",
	"btn_disabled_text" : "#303030",
	"grid_bg"           : "#080808",
	"grid_border_thin"  : "#1A2828",
	"grid_border_bold"  : "#00E5CC",
	"grid_border_outer" : "#00C4AE",
	"cell_default"      : "#080808",
	"cell_given"        : "#0C1818",
	"cell_selected"     : "#00E5CC44",
	"cell_highlight"    : "#00E5CC18",
	"cell_peer"         : "#0C1818",
	"cell_error"        : "#200000",
	"cell_complete"     : "#001A10",
	"cell_text_given"   : "#F0FAFA",
	"cell_text_input"   : "#00E5CC",
	"cell_text_note"    : "#305050",
	"cell_text_error"   : "#FF4444",
	"cell_text_complete": "#00FF88",
	"cw_cell_letter"    : "#080808",
	"cw_cell_black"     : "#000000",
	"cw_cell_active"    : "#00E5CC44",
	"cw_cell_word"      : "#0C1818",
	"cw_clue_number"    : "#305050",
	"cw_text_input"     : "#F0FAFA",
	"cw_text_correct"   : "#00FF88",
	"cw_text_error"     : "#FF4444",
	"numpad_bg"         : "#000000",
	"numpad_btn_bg"     : "#101010",
	"numpad_btn_hover"  : "#00E5CC",
	"numpad_btn_press"  : "#00C4AE",
	"numpad_btn_text"   : "#F0FAFA",
	"numpad_btn_text_hover" : "#000000",
	"numpad_erase_bg"   : "#200000",
	"numpad_erase_text" : "#FF4444",
	"timer_text"        : "#F0FAFA",
	"timer_warning"     : "#FFAA00",
	"timer_danger"      : "#FF4444",
	"success"           : "#00FF88",
	"success_bg"        : "#001A10",
	"error"             : "#FF4444",
	"error_bg"          : "#200000",
	"warning"           : "#FFAA00",
	"warning_bg"        : "#1A1000",
	"info"              : "#00AAFF",
	"info_bg"           : "#001018",
	"border"            : "#1A2828",
	"border_focus"      : "#00E5CC",
	"shadow"            : "#00000000",  # Pas d'ombre sur AMOLED (économie d'énergie)
	"separator"         : "#101010",
	"scrollbar_track"   : "#000000",
	"scrollbar_thumb"   : "#00E5CC",
	"progress_bg"       : "#101010",
	"progress_fill"     : "#00E5CC",
	"difficulty_easy"   : "#00FF88",
	"difficulty_medium" : "#FFAA00",
	"difficulty_hard"   : "#FF4444",
	"difficulty_expert" : "#CC44FF",
}

# ────────────────────────────────────────────────────────────
# ÉTAT INTERNE
# ────────────────────────────────────────────────────────────

var _current_theme_name : String     = THEME_TURQUOISE
var _current_palette    : Dictionary = {}
var _custom_palette     : Dictionary = {}
var _config             : ConfigFile = ConfigFile.new()

# ────────────────────────────────────────────────────────────
# CYCLE DE VIE
# ────────────────────────────────────────────────────────────

func _ready() -> void:
	_load_config()
	_apply_palette(_current_theme_name)
	print("[ThemeManager] Initialisé — Thème actif : ", _current_theme_name)


# ────────────────────────────────────────────────────────────
# API PUBLIQUE
# ────────────────────────────────────────────────────────────

## Retourne la couleur associée au token donné dans la palette active.
## Exemple : ThemeManager.color("bg_primary")
func color(token: String) -> Color:
	if _current_palette.has(token):
		return Color(_current_palette[token])
	push_warning("[ThemeManager] Token inconnu : '%s' — Fallback magenta." % token)
	return Color.MAGENTA


## Change le thème actif et sauvegarde la préférence.
## Émet le signal theme_changed pour que les scènes se mettent à jour.
func set_theme(theme_name: String) -> void:
	if not theme_name in ALL_THEMES:
		push_warning("[ThemeManager] Thème inconnu : '%s'" % theme_name)
		return
	if theme_name == _current_theme_name:
		return
	_apply_palette(theme_name)
	_save_config()
	theme_changed.emit(_current_theme_name)
	print("[ThemeManager] Thème changé → ", _current_theme_name)


## Retourne le nom du thème actuellement actif.
func get_current_theme() -> String:
	return _current_theme_name


## Retourne la liste de tous les thèmes disponibles.
func get_available_themes() -> Array[String]:
	return ALL_THEMES


## Applique une palette personnalisée (dictionnaire {token: hex_string}).
## Sauvegarde automatiquement en JSON et active le thème custom.
func apply_custom_palette(palette: Dictionary) -> void:
	if palette.is_empty():
		push_warning("[ThemeManager] apply_custom_palette() : palette vide, ignorée.")
		return
	_custom_palette = palette.duplicate(true)
	_save_custom_palette()
	_apply_palette(THEME_CUSTOM)
	_save_config()
	theme_changed.emit(_current_theme_name)


## Retourne une copie de la palette active (utile pour l'éditeur de thème).
func get_current_palette() -> Dictionary:
	return _current_palette.duplicate(true)


## Retourne la palette Turquoise par défaut (référence pour l'éditeur de thème custom).
func get_default_palette() -> Dictionary:
	return _PALETTE_TURQUOISE.duplicate(true)


## Vérifie si un token de couleur existe dans la palette active.
func has_color(token: String) -> bool:
	return _current_palette.has(token)


## Retourne la version alpha d'une couleur (utile pour les overlays).
## Exemple : ThemeManager.color_alpha("brand_primary", 0.15)
func color_alpha(token: String, alpha: float) -> Color:
	var c = color(token)
	c.a = alpha
	return c


# ────────────────────────────────────────────────────────────
# MÉTHODES PRIVÉES
# ────────────────────────────────────────────────────────────

func _apply_palette(theme_name: String) -> void:
	match theme_name:
		THEME_TURQUOISE:
			_current_palette = _PALETTE_TURQUOISE.duplicate(true)
		THEME_DARK:
			_current_palette = _PALETTE_DARK.duplicate(true)
		THEME_AMOLED:
			_current_palette = _PALETTE_AMOLED.duplicate(true)
		THEME_CUSTOM:
			if _custom_palette.is_empty():
				_load_custom_palette()
			if _custom_palette.is_empty():
				# Fallback Turquoise si aucun custom n'est sauvegardé
				push_warning("[ThemeManager] Aucun thème custom trouvé. Fallback Turquoise.")
				_current_palette = _PALETTE_TURQUOISE.duplicate(true)
				_current_theme_name = THEME_TURQUOISE
				return
			_current_palette = _custom_palette.duplicate(true)
		_:
			push_warning("[ThemeManager] Thème inconnu '%s'. Fallback Turquoise." % theme_name)
			_current_palette = _PALETTE_TURQUOISE.duplicate(true)
			_current_theme_name = THEME_TURQUOISE
			return
	_current_theme_name = theme_name


func _load_config() -> void:
	var err := _config.load(CONFIG_PATH)
	if err == OK:
		_current_theme_name = _config.get_value("display", "theme", THEME_TURQUOISE)
		print("[ThemeManager] Préférence chargée : ", _current_theme_name)
	else:
		print("[ThemeManager] Pas de config. Thème par défaut : turquoise.")
		_current_theme_name = THEME_TURQUOISE


func _save_config() -> void:
	_config.set_value("display", "theme", _current_theme_name)
	var err := _config.save(CONFIG_PATH)
	if err != OK:
		push_warning("[ThemeManager] Échec sauvegarde config : %s" % str(err))
	else:
		print("[ThemeManager] Config sauvegardée.")


func _load_custom_palette() -> void:
	if not FileAccess.file_exists(CUSTOM_THEME_PATH):
		print("[ThemeManager] Aucun fichier custom_theme.json trouvé.")
		return

	var file := FileAccess.open(CUSTOM_THEME_PATH, FileAccess.READ)
	if file == null:
		push_warning("[ThemeManager] Impossible d'ouvrir custom_theme.json.")
		return

	var json_text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var parse_err := json.parse(json_text)
	if parse_err != OK:
		push_warning("[ThemeManager] JSON invalide dans custom_theme.json : %s" % json.get_error_message())
		return

	var data = json.get_data()
	if not data is Dictionary:
		push_warning("[ThemeManager] custom_theme.json : format attendu = objet JSON.")
		return

	_custom_palette.clear()
	for key in data.keys():
		# Validation : vérifier que la valeur est bien un string de couleur hex
		if data[key] is String:
			_custom_palette[key] = data[key]
		else:
			push_warning("[ThemeManager] Token ignoré (valeur invalide) : '%s'" % key)

	print("[ThemeManager] Palette custom chargée (%d tokens)." % _custom_palette.size())


func _save_custom_palette() -> void:
	var export_dict : Dictionary = {}

	for key in _custom_palette.keys():
		var val = _custom_palette[key]
		if val is Color:
			# Convertir Color → "#RRGGBB" (sans alpha si opaque)
			export_dict[key] = "#" + val.to_html(val.a < 1.0)
		elif val is String:
			export_dict[key] = val
		else:
			push_warning("[ThemeManager] Token ignoré lors de la sauvegarde : '%s'" % key)

	var json_string := JSON.stringify(export_dict, "\t")
	var file := FileAccess.open(CUSTOM_THEME_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("[ThemeManager] Impossible d'écrire custom_theme.json.")
		return

	file.store_string(json_string)
	file.close()
	print("[ThemeManager] Palette custom sauvegardée → ", CUSTOM_THEME_PATH)
