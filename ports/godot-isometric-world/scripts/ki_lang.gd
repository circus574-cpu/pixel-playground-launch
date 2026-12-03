extends RefCounted
## Bilingual PL / EN localization engine for KI Legends (Godot 4.6.3 Android & Isometric World).
## Persists choice in user://lang.json, supports --lang=en CLI flag, merges data/i18n_en.json,
## and provides bidirectional live UI tree translation + PL|EN Obsidian-Gold toggle pills.

const LANG_PATH := "user://lang.json"
const DATA_PATHS := [
	"res://data/i18n_en.json",
	"res://service_preview/pyra/data/i18n_en.json",
]

static var _lang_loaded := false
static var _lang := "pl"
static var _dict_loaded := false
static var _exact: Dictionary = {}
static var _phrases: Array = []
static var _cache_en: Dictionary = {}

# Built-in entry & core fallback dictionary (works even before OTA data packs are mounted)
const CORE_EXACT := {
	"DOTKNIJ, ABY WEJŚĆ": "TAP TO ENTER",
	"Dotknij, aby pominąć ›": "Tap to skip ›",
	"✦  CZTERY ŚWIATY  ·  JEDNA LEGENDA  ✦": "✦  FOUR WORLDS  ·  ONE LEGEND  ✦",
	"✦  CZTERY ŚWIATY  ·  PLANETA SUPERIOR  ✦": "✦  FOUR WORLDS  ·  PLANET SUPERIOR  ✦",
	"ŁADOWANIE…": "LOADING…",
	"Wczytywanie świata": "Loading world",
	"Wczytywanie świata…": "Loading world…",
	"SPRÓBUJ PONOWNIE": "TRY AGAIN",
	"Nie udało się wczytać gry. Spróbuj ponownie.": "Failed to load the game. Please try again.",
	"WEJŚCIE DO ŚWIATA": "ENTER THE WORLD",
	"NOWE KONTO": "NEW ACCOUNT",
	"Wprowadź dane swojego konta Ki Legends, aby wejść na Planetę Superior.": "Enter your Ki Legends account details to enter Planet Superior.",
	"Załóż konto — na podany adres e-mail otrzymasz link aktywacyjny.": "Create an account — you will receive an activation link by email.",
	"Adres e-mail": "Email address",
	"Nazwa konta (nowe konto)": "Account nickname (new account)",
	"Hasło": "Password",
	"Zapamiętaj mnie": "Remember me",
	"Pokaż hasło": "Show password",
	"ZALOGUJ SIĘ": "SIGN IN",
	"UTWÓRZ KONTO": "CREATE ACCOUNT",
	"MAM JUŻ KONTO": "I ALREADY HAVE AN ACCOUNT",
	"TRYB OFFLINE": "OFFLINE MODE",
	"WEJDŹ DO GRY": "ENTER GAME",
	"ZMIEŃ KONTO / WYLOGUJ": "SWITCH ACCOUNT / SIGN OUT",
	"ZAMKNIJ GRĘ": "QUIT GAME",
	"ZAMKNIJ": "CLOSE",
	"SPRAWDŹ PONOWNIE": "CHECK AGAIN",
	"✦ TRANSFORMACJA KI ✦": "✦ KI TRANSFORMATION ✦",
	"✦ FORMA KI ✦": "✦ KI FORM ✦",
	"WYJDŹ": "EXIT",
	"ANULUJ": "CANCEL",
	"Wpisz adres e-mail oraz hasło.": "Please enter your email and password.",
	"Łączenie z serwerem…": "Connecting to server…",
	"Łączenie z Planetą Superior…": "Connecting to Planet Superior…",
	"Konto zostało utworzone! Kliknij link w e-mailu aktywacyjnym i zaloguj się.": "Account created! Click the link in your activation email and sign in.",
	"Nie udało się założyć konta.": "Failed to create account.",
	"Logowanie nie powiodło się.": "Sign-in failed.",
	"Serwer": "Server",
	"Brak połączenia": "No connection",
	"Pobieranie": "Downloading",
	"Nie udało się przygotować gry.": "Failed to prepare game data.",
	"Pobieranie zasobów świata": "Downloading world assets",
	"Weryfikacja i uruchamianie zasobów…": "Verifying and launching assets…",
	"WYBIERZ BOHATERA": "SELECT HERO",
	"Przesuwaj listę góra / dół i dotknij bohatera, aby rozwinąć jego statystyki": "Scroll up/down and tap a hero to inspect their stats",
	"+ NOWA POSTAĆ": "+ NEW HERO",
	"GRAJ": "PLAY",
	"USUŃ POSTAĆ": "DELETE HERO",
	"NA PEWNO? USUŃ": "SURE? DELETE",
	"← WSTECZ": "← BACK",
	"← WRÓĆ · TRYB SERWISOWY": "← BACK · SERVICE MODE",
	"ŻYCIE (HP)": "HEALTH (HP)",
	"ENERGIA KI": "KI ENERGY",
	"ATAK": "ATTACK",
	"OBRONA": "DEFENSE",
	"SZYBKOŚĆ": "SPEED",
	"ZŁOTO / BANK": "GOLD / BANK",
	"WYBIERZ SWOJĄ RASĘ": "CHOOSE YOUR ORIGIN",
	"Dotknij rasy, aby uruchomić transformację w Formę KI i przejść do wpisania nicku.": "Tap an origin to preview Ki Transformation and name your hero.",
	"WYBIERZ RASĘ POWYŻEJ": "SELECT AN ORIGIN ABOVE",
	"UTWÓRZ POSTAĆ": "CREATE HERO",
	"Nick musi mieć co najmniej 3 znaki!": "Nickname must be at least 3 characters!",
	"Wpisz od 3 do 16 znaków (litery, cyfry lub myślnik).": "Enter 3 to 16 characters (letters, digits, or hyphen).",
	"Np. Ignis, Jan, Aurelius...": "e.g. Ignis, Nova, Aurelius...",
	"PLANETARNI": "PLANERIANS",
	"MĘDRCY": "SAGES",
	"ANDROIDY": "ANDROIDS",
	"LEGENDY": "LEGENDS",
	"Verdantia · Wojownik wręcz": "Verdantia · Melee Fighter",
	"Aetheria · Mag i wsparcie": "Aetheria · Mage & Support",
	"Nexus-9 · Strzelec z tarczami": "Nexus-9 · Shield Marksman",
	"Pyra · Wojownik burst": "Pyra · Burst Warrior",
	"Mechanika: Adaptacja do terenu": "Mechanic: Terrain Adaptation",
	"Mechanika: Kręgi światła": "Mechanic: Circles of Light",
	"Mechanika: Ładunek Rdzenia": "Mechanic: Core Charge",
	"Mechanika: Żar": "Mechanic: Ember",
	"Wojownik wręcz": "Melee Fighter",
	"Mag dystansowy": "Ranged Mage",
	"Strzelec z tarczami": "Shield Gunner",
	"Wojownik w zwarciu": "Close-Quarters Burst",
	"Planetarny": "Planerian",
	"Planetarni": "Planerians",
	"Mędrzec": "Sage",
	"Mędrcy": "Sages",
	"Androidy": "Androids",
	"Legenda": "Legend",
	"Legendy": "Legends",
	"1 wątek · bez limitu": "1 thread · unlimited",
}

const CORE_PHRASES := [
	["DOŚWIADCZENIE (PD):", "EXPERIENCE (XP):"],
	["TWOJE POSTACIE (", "YOUR HEROES ("],
	["NAZWIJ BOHATERA · ", "NAME YOUR HERO · "],
	["Pobieranie zasobów świata", "Downloading world assets"],
	["wątki równolegle · bez limitu", "parallel threads · unlimited"],
	["Sprawdź e-mail i hasło (kod", "Check email and password (code"],
	["DALEJ: ", "NEXT: "],
	["Mechanika: ", "Mechanic: "],
	["Poziom ", "Level "],
	["Poz. ", "Lv. "],
	["KRYT ", "CRIT "],
	[" zł", " gold"],
	[" PD", " XP"],
	["Planetarny", "Planerian"],
	["Mędrzec", "Sage"],
	["Legenda", "Legend"],
]

static func _ensure_lang() -> void:
	if _lang_loaded:
		return
	_lang_loaded = true
	for arg in OS.get_cmdline_user_args():
		if arg == "--lang=en":
			_lang = "en"
			TranslationServer.set_locale("en")
			return
		elif arg == "--lang=pl":
			_lang = "pl"
			TranslationServer.set_locale("pl")
			return
	if FileAccess.file_exists(LANG_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LANG_PATH))
		if parsed is Dictionary:
			var code := str((parsed as Dictionary).get("lang", "pl")).to_lower()
			if code == "en" or code == "pl":
				_lang = code
	TranslationServer.set_locale(_lang)

static func get_lang() -> String:
	_ensure_lang()
	return _lang

static func is_en() -> bool:
	return get_lang() == "en"

static func set_lang(code: String) -> void:
	var norm := "en" if code.to_lower() == "en" else "pl"
	_lang_loaded = true
	_lang = norm
	TranslationServer.set_locale(norm)
	var f := FileAccess.open(LANG_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"lang": norm}))
		f.close()

static func reload_dictionary() -> void:
	_dict_loaded = false
	_cache_en.clear()
	_ensure_dict()

static func _ensure_dict() -> void:
	if _dict_loaded:
		return
	_dict_loaded = true
	_exact = CORE_EXACT.duplicate()
	_phrases = CORE_PHRASES.duplicate()
	for p in DATA_PATHS:
		if not FileAccess.file_exists(p):
			continue
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
		if raw is Dictionary:
			var d := raw as Dictionary
			var ex: Variant = d.get("exact", {})
			if ex is Dictionary:
				for k in (ex as Dictionary).keys():
					_exact[str(k)] = str((ex as Dictionary)[k])
			var ph: Variant = d.get("phrases", [])
			if ph is Array:
				_phrases = (ph as Array).duplicate()
				for item in CORE_PHRASES:
					_phrases.append(item)
			break

static func tr_text(text: String) -> String:
	if text.is_empty() or not is_en():
		return text
	_ensure_dict()
	if _cache_en.has(text):
		return str(_cache_en[text])
	var result := _translate_en(text)
	if _cache_en.size() < 4096:
		_cache_en[text] = result
	return result

static func _translate_en(text: String) -> String:
	if _exact.has(text):
		return str(_exact[text])
	var trimmed := text.strip_edges()
	if trimmed != text and _exact.has(trimmed):
		return text.replace(trimmed, str(_exact[trimmed]))
	if "\n" in text:
		var lines := text.split("\n")
		var out_lines := PackedStringArray()
		for ln in lines:
			out_lines.append(_translate_line(ln))
		return "\n".join(out_lines)
	return _translate_line(text)

static func _translate_line(line: String) -> String:
	if line.is_empty():
		return line
	if _exact.has(line):
		return str(_exact[line])
	var trimmed := line.strip_edges()
	if trimmed != line and _exact.has(trimmed):
		return line.replace(trimmed, str(_exact[trimmed]))
	var cur := line
	for pair in _phrases:
		if pair is Array and (pair as Array).size() >= 2:
			var src := str((pair as Array)[0])
			if src in cur:
				cur = cur.replace(src, str((pair as Array)[1]))
	return cur

static func _sync_prop(node: Object, key: String, cur_val: String) -> String:
	var pl_meta := "_ki_pl_" + key
	var en_meta := "_ki_en_" + key
	if is_en():
		var last_en := str(node.get_meta(en_meta, ""))
		if node.has_meta(en_meta) and cur_val == last_en:
			return cur_val
		node.set_meta(pl_meta, cur_val)
		var translated := tr_text(cur_val)
		node.set_meta(en_meta, translated)
		return translated
	else:
		if node.has_meta(pl_meta) and cur_val == str(node.get_meta(en_meta, "")):
			return str(node.get_meta(pl_meta))
		return cur_val

static func apply_node(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node.has_meta("_ki_skip_i18n"):
		return
	if node is Label:
		var lbl := node as Label
		var next := _sync_prop(lbl, "text", lbl.text)
		if next != lbl.text:
			lbl.text = next
	elif node is Button:
		var btn := node as Button
		var next := _sync_prop(btn, "text", btn.text)
		if next != btn.text:
			btn.text = next
	elif node is RichTextLabel:
		var rtl := node as RichTextLabel
		var next := _sync_prop(rtl, "text", rtl.text)
		if next != rtl.text:
			rtl.text = next
	elif node is LineEdit:
		var le := node as LineEdit
		if not le.placeholder_text.is_empty():
			var next := _sync_prop(le, "ph", le.placeholder_text)
			if next != le.placeholder_text:
				le.placeholder_text = next
	elif node is TextEdit:
		var te := node as TextEdit
		if not te.placeholder_text.is_empty():
			var next := _sync_prop(te, "ph", te.placeholder_text)
			if next != te.placeholder_text:
				te.placeholder_text = next
	elif node is TabBar:
		var tb := node as TabBar
		for i in range(tb.tab_count):
			var title := tb.get_tab_title(i)
			var next := _sync_prop(tb, "tab_" + str(i), title)
			if next != title:
				tb.set_tab_title(i, next)
	if node is Control:
		var ctrl := node as Control
		if not ctrl.tooltip_text.is_empty():
			var next_tt := _sync_prop(ctrl, "tt", ctrl.tooltip_text)
			if next_tt != ctrl.tooltip_text:
				ctrl.tooltip_text = next_tt

static func apply_tree(root: Node) -> void:
	if root == null or not is_instance_valid(root):
		return
	if root.has_meta("_ki_skip_i18n"):
		return
	apply_node(root)
	for child in root.get_children():
		apply_tree(child)

static func _pill_style(active: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.92, 0.70, 0.24, 0.96) if active else Color(0.06, 0.10, 0.16, 0.88)
	sb.border_color = Color(1.0, 0.88, 0.54, 0.98) if active else Color(0.68, 0.56, 0.30, 0.65)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 4.0
	sb.content_margin_bottom = 4.0
	return sb

static func make_toggle_pill(on_changed: Callable = Callable()) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.name = "KiLangToggle"
	box.set_meta("_ki_skip_i18n", true)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.custom_minimum_size = Vector2(96, 36)
	box.add_theme_constant_override("separation", 4)

	var btn_pl := Button.new()
	btn_pl.text = "PL"
	btn_pl.custom_minimum_size = Vector2(44, 34)
	btn_pl.focus_mode = Control.FOCUS_NONE
	btn_pl.set_meta("_ki_skip_i18n", true)

	var btn_en := Button.new()
	btn_en.text = "EN"
	btn_en.custom_minimum_size = Vector2(44, 34)
	btn_en.focus_mode = Control.FOCUS_NONE
	btn_en.set_meta("_ki_skip_i18n", true)

	var refresh := func() -> void:
		var en := is_en()
		for pair in [[btn_pl, not en], [btn_en, en]]:
			var b: Button = pair[0]
			var active: bool = pair[1]
			var st := _pill_style(active)
			b.add_theme_stylebox_override("normal", st)
			b.add_theme_stylebox_override("hover", st)
			b.add_theme_stylebox_override("pressed", st)
			b.add_theme_color_override("font_color", Color(0.08, 0.05, 0.02) if active else Color(0.86, 0.88, 0.92))
			b.add_theme_color_override("font_hover_color", Color(0.08, 0.05, 0.02) if active else Color(1.0, 0.95, 0.80))
			b.add_theme_font_size_override("font_size", 13)

	btn_pl.pressed.connect(func() -> void:
		if get_lang() != "pl":
			set_lang("pl")
			refresh.call()
			if on_changed.is_valid():
				on_changed.call()
	)
	btn_en.pressed.connect(func() -> void:
		if get_lang() != "en":
			set_lang("en")
			refresh.call()
			if on_changed.is_valid():
				on_changed.call()
	)
	refresh.call()
	box.add_child(btn_pl)
	box.add_child(btn_en)
	box.set_meta("_ki_refresh_pill", refresh)
	return box
