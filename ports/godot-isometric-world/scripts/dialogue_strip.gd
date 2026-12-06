extends Control
## Non-Obstructive Live-World NPC Dialogue Strip (Layer 2) + Ambient Bark Library (Layer 1).
## Occupies only the bottom ~21% of the viewport so the top ~79% of the game world stays live & visible.
## Walking away automatically closes the conversation; inside buildings a pill opens the functional Service Window.

const MapStyle := preload("res://scripts/map_style.gd")
const ForgedUI := preload("res://scripts/forged_ui.gd")

const BIOME_LORE := {
	"pyra": "Twierdza Popiołu stoi nad żyłami magmy od czasów Pierwszej Przysięgi. Każda droga prowadzi tu między bazaltowymi mostami a gorącymi kuźniami.",
	"verdant": "Zielona Przystań żyje w harmonii ze szmaragdową doliną. Kupcy z portu i rzemieślnicy strzegą dawnych traktów przez lasy i rzeki.",
	"aether": "Lodowe Sanktuarium wzniesiono tam, gdzie kryształy Ki zamarzają w czyste pieczęcie. Mędrcy Aetherii badają tu echa planety.",
	"nexus": "Węzeł Świadomości Nexus-9 łączy sieci energetyczne całego kontynentu. Każdy sektor synchronizuje tu dane, sprzęt i rdzenie Ki.",
	"hell-realm": "Piekielny Wymiar leży poza planetą Superior — to bezkresne, mroczne pustkowie popiołu, wrzących gejzerów i rzek lawy, gdzie ścierają się najgroźniejsi wojownicy.",
}

const ROLE_ICON := {
	"guide": "emblem_compass.webp",
	"steward": "emblem_crown.webp",
	"smith": "emblem_anvil.webp",
	"smithy": "emblem_anvil.webp",
	"innkeeper": "emblem_scroll.webp",
	"inn": "emblem_scroll.webp",
	"merchant": "emblem_coin.webp",
	"shop": "emblem_coin.webp",
	"banker": "emblem_vault.webp",
	"depot": "emblem_vault.webp",
	"arena": "emblem_swords.webp",
	"hall": "emblem_crown.webp",
	"landmark": "emblem_crown.webp",
}

const AMBIENT_BARKS := {
	"pyra": [
		"Ogień w piecach dziś nie gaśnie!",
		"Uważaj na krawędziach lawowych traktów, wędrowcze.",
		"Chwała Twierdzy Popiołu! Potrzebujesz wieści?",
		"Stal wykuta w Pyrze wytrzyma każde starcie.",
	],
	"verdant": [
		"Świeży wiatr znad przystani zapowiada dobry dzień.",
		"Trakty przez dolinę są dziś bezpieczne i czyste.",
		"Zajrzyj do naszych rzemieślników, podróżniku!",
		"Szmaragdowy gaj pamięta kroki każdego bohatera.",
	],
	"aether": [
		"Kryształy w sanktuarium drżą spokojnym rytmem Ki.",
		"Cisza śnieżnych szczytów wyostrza umysł.",
		"Szukasz mądrości Rady czy pieczęci ochronnej?",
		"Zimny wiatr niesie echa z północy.",
	],
	"nexus": [
		"Sygnał rdzenia stabilny. Witaj w sektorze Nexus-9.",
		"Wszystkie węzły komunikacyjne działają na 100%.",
		"Potrzebujesz kalibracji sprzętu albo danych mapy?",
		"Synchronizacja kontynentu przebiega bez zakłóceń.",
	],
	"hell-realm": [
		"Popiół i żar otaczają cały horyzont...",
		"Uważaj na erupcje gorących gejzerów w głębi pustkowia.",
		"Areny wojowników płoną w mroku — przygotuj broń.",
		"Portal powrotny prowadzi z powrotem na planetę Superior.",
	],
}

var world: Node2D
var panel := PanelContainer.new()
var icon_rect := TextureRect.new()
var name_lbl := Label.new()
var role_lbl := Label.new()
var body_lbl := Label.new()
var choices_vbox := GridContainer.new()
var portal_backdrop := ColorRect.new()
var portal_panel := Panel.new()
var portal_input := LineEdit.new()
var portal_err_lbl := Label.new()
var portal_modal_open := false

var is_open := false
var active_npc: Dictionary = {} # {"id", "name", "role", "quest_mark", "land", "actor", "is_interior", "building_role", "service_cb"}
var completed_quests: Dictionary = {} # npc_key -> true
var full_text := ""
var shown_chars := 0.0
var _opened_ms := 0

static func pick_ambient_bark(land: String, role_str: String, seed_idx: int) -> String:
	var rl := role_str.to_lower()
	if "kowal" in rl or "smith" in rl or "uzbrojen" in rl:
		return "Młot i żar czekają — wpadnij do kuźni!"
	if "kupiec" in rl or "handl" in rl or "sklep" in rl:
		return "Świeże towary prosto z karawan! Podejdź!"
	if "bank" in rl or "skarbn" in rl or "depozyt" in rl:
		return "Twoje złoto i skarby są bezpieczne w skarbcu."
	if "karczm" in rl or "gospodyn" in rl or "herbat" in rl or "regenerac" in rl:
		return "Odpocznij chwilę i odzyskaj pełnię sił Ki."
	var arr: Array = AMBIENT_BARKS.get(land, AMBIENT_BARKS["pyra"])
	return str(arr[abs(seed_idx) % arr.size()])

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	var panel_sb := ForgedUI.compact_panel_box(24.0, 14.0, Color(0.88, 0.70, 0.34, 0.96))
	panel_sb.bg_color = Color(0.045, 0.04, 0.068, 0.93)
	panel.add_theme_stylebox_override("panel", panel_sb)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	panel.add_child(hbox)

	# Left: Role emblem + speaker identity
	var left_v := VBoxContainer.new()
	left_v.custom_minimum_size = Vector2(196.0, 0.0)
	left_v.alignment = BoxContainer.ALIGNMENT_CENTER
	left_v.add_theme_constant_override("separation", 4)
	hbox.add_child(left_v)

	var id_row := HBoxContainer.new()
	id_row.add_theme_constant_override("separation", 10)
	left_v.add_child(id_row)

	icon_rect.custom_minimum_size = Vector2(44, 44)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	id_row.add_child(icon_rect)

	var name_v := VBoxContainer.new()
	name_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_v.add_theme_constant_override("separation", 2)
	id_row.add_child(name_v)

	name_lbl.add_theme_font_override("font", MapStyle.font())
	name_lbl.add_theme_font_size_override("font_size", 16)
	name_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.48))
	name_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.01, 0.96))
	name_lbl.add_theme_constant_override("outline_size", 4)
	name_v.add_child(name_lbl)

	role_lbl.add_theme_font_override("font", MapStyle.body_font())
	role_lbl.add_theme_font_size_override("font_size", 12)
	role_lbl.add_theme_color_override("font_color", Color(0.54, 0.90, 0.98))
	role_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_v.add_child(role_lbl)

	var hint := Label.new()
	hint.text = "Odejdź, aby zakończyć"
	hint.add_theme_font_override("font", MapStyle.body_font())
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.68, 0.66, 0.72))
	left_v.add_child(hint)

	# Center: Compact readable dialogue text (1-2 crisp sentences)
	body_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	body_lbl.add_theme_font_override("font", MapStyle.body_font())
	body_lbl.add_theme_font_size_override("font_size", 15)
	body_lbl.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88))
	body_lbl.mouse_filter = Control.MOUSE_FILTER_STOP
	body_lbl.gui_input.connect(func(ev: InputEvent) -> void:
		if (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed) or (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed):
			shown_chars = float(full_text.length())
			body_lbl.text = full_text
	)
	hbox.add_child(body_lbl)

	# Right: Adaptive 1- or 2-column forged pill choices (never overflows bottom edge!)
	choices_vbox.columns = 1
	choices_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	choices_vbox.add_theme_constant_override("h_separation", 8)
	choices_vbox.add_theme_constant_override("v_separation", 6)
	hbox.add_child(choices_vbox)

	_build_portal_modal()

	resized.connect(_layout)
	_layout()

func _build_portal_modal() -> void:
	portal_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	portal_backdrop.color = Color(0.02, 0.008, 0.016, 0.72)
	portal_backdrop.visible = false
	portal_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	portal_backdrop.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			_close_portal_modal()
	)
	add_child(portal_backdrop)

	var psb := ForgedUI.compact_panel_box(24.0, 18.0, Color(0.95, 0.32, 0.36, 0.96))
	psb.bg_color = Color(0.055, 0.024, 0.038, 0.97)
	portal_panel.add_theme_stylebox_override("panel", psb)
	portal_panel.visible = false
	portal_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(portal_panel)

	var pm := MarginContainer.new()
	pm.set_anchors_preset(Control.PRESET_FULL_RECT)
	pm.add_theme_constant_override("margin_left", 24)
	pm.add_theme_constant_override("margin_right", 24)
	pm.add_theme_constant_override("margin_top", 18)
	pm.add_theme_constant_override("margin_bottom", 18)
	portal_panel.add_child(pm)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	pm.add_child(pv)

	var p_title := Label.new()
	p_title.text = "🌀 PORTAL DO PIEKIELNEGO WYMIARU"
	p_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_title.add_theme_font_override("font", MapStyle.font())
	p_title.add_theme_font_size_override("font_size", 18)
	p_title.add_theme_color_override("font_color", Color(1.0, 0.56, 0.42))
	p_title.add_theme_color_override("font_outline_color", Color(0.03, 0.01, 0.01, 0.98))
	p_title.add_theme_constant_override("outline_size", 4)
	pv.add_child(p_title)

	var p_desc := Label.new()
	p_desc.text = "Ten portal prowadzi poza planetę Superior do mrocznego pustkowia lawy i gejzerów. Podaj hasło dostępu:"
	p_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p_desc.custom_minimum_size = Vector2(390.0, 0.0)
	p_desc.add_theme_font_override("font", MapStyle.body_font())
	p_desc.add_theme_font_size_override("font_size", 13)
	p_desc.add_theme_color_override("font_color", Color(0.96, 0.90, 0.88))
	pv.add_child(p_desc)

	portal_input.placeholder_text = "Wpisz hasło portalu..."
	portal_input.custom_minimum_size = Vector2(360.0, 40.0)
	portal_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	portal_input.add_theme_font_override("font", MapStyle.body_font())
	portal_input.add_theme_font_size_override("font_size", 16)
	portal_input.add_theme_color_override("font_color", Color(1.0, 0.94, 0.86))
	portal_input.text_submitted.connect(func(_txt: String) -> void: _submit_portal_password())
	pv.add_child(portal_input)

	portal_err_lbl.text = ""
	portal_err_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	portal_err_lbl.add_theme_font_override("font", MapStyle.body_font())
	portal_err_lbl.add_theme_font_size_override("font_size", 13)
	portal_err_lbl.add_theme_color_override("font_color", Color(1.0, 0.36, 0.34))
	pv.add_child(portal_err_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 12)
	pv.add_child(btn_row)

	var b_go := Button.new()
	b_go.text = "🌀 OTWÓRZ PORTAL"
	b_go.custom_minimum_size = Vector2(188.0, 40.0)
	ForgedUI.style_button(b_go, "crimson", 14, 16.0, 6.0)
	b_go.pressed.connect(_submit_portal_password)
	btn_row.add_child(b_go)

	var b_cancel := Button.new()
	b_cancel.text = "Anuluj"
	b_cancel.custom_minimum_size = Vector2(124.0, 40.0)
	ForgedUI.style_button(b_cancel, "slate", 14, 14.0, 6.0)
	b_cancel.pressed.connect(_close_portal_modal)
	btn_row.add_child(b_cancel)

func _open_portal_modal() -> void:
	portal_modal_open = true
	portal_backdrop.visible = true
	portal_panel.visible = true
	portal_input.text = ""
	portal_err_lbl.text = ""
	_layout()
	portal_input.grab_focus()
	if world != null and world.get("audio") != null:
		world.audio.sfx("ui/open")

func _close_portal_modal() -> void:
	portal_modal_open = false
	portal_backdrop.visible = false
	portal_panel.visible = false
	portal_err_lbl.text = ""

func _submit_portal_password() -> void:
	var entered := portal_input.text.strip_edges().to_lower()
	if entered != "hell":
		portal_err_lbl.text = "Nieprawidłowe hasło portalu."
		if world != null and world.get("audio") != null:
			world.audio.sfx("common/no-energy", 0.85, 0.04)
		portal_input.grab_focus()
		portal_input.select_all()
		return
	_close_portal_modal()
	close_dialogue(false)
	if world != null and world.has_method("enter_hell_realm"):
		world.enter_hell_realm(entered)

func _layout() -> void:
	var vs := get_viewport_rect().size
	if vs.x < 100.0:
		vs = Vector2(1280.0, 720.0)
	var pw := clampf(vs.x - 36.0, 660.0, 1240.0)
	panel.size = Vector2(pw, 0.0)
	var needed_h := panel.get_combined_minimum_size().y
	var max_h := maxf(164.0, vs.y * 0.42)
	var ph := clampf(maxf(needed_h, 138.0), 138.0, max_h)
	panel.size = Vector2(pw, ph)
	panel.position = Vector2((vs.x - pw) * 0.5, maxf(12.0, vs.y - ph - 14.0))

	var mw := clampf(vs.x * 0.40, 440.0, 520.0)
	var mh := 248.0
	portal_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	portal_panel.size = Vector2(mw, mh)
	portal_panel.position = Vector2((vs.x - mw) * 0.5, maxf(32.0, (vs.y - mh) * 0.40))

func _style_pill(btn: Button, bg: Color, border: Color) -> void:
	btn.custom_minimum_size = Vector2(228.0, 34.0)
	btn.clip_text = true
	var variant := "slate"
	if bg.r > bg.b + 0.10 and bg.g < 0.14:
		variant = "crimson"
	elif border.r > 0.88 and border.g > 0.72:
		variant = "gold"
	elif border.b > 0.92 and border.g > 0.85:
		variant = "gold"
	ForgedUI.style_button(btn, variant, 13, 16.0, 4.0)

func _icon_for(npc: Dictionary) -> Texture2D:
	if world == null:
		return null
	var brole := str(npc.get("building_role", ""))
	if ROLE_ICON.has(brole):
		return world.load_tex("res://assets/ui/icons/" + str(ROLE_ICON[brole]))
	var aid := str(npc.get("id", "")).to_lower()
	for k: String in ROLE_ICON.keys():
		if k in aid:
			return world.load_tex("res://assets/ui/icons/" + str(ROLE_ICON[k]))
	return world.load_tex("res://assets/ui/icons/emblem_scroll.webp")

func _set_text(msg: String) -> void:
	full_text = msg
	shown_chars = 0.0
	body_lbl.text = ""

func apply_server_quests(st: Dictionary) -> void:
	var cq: Dictionary = st.get("completedQuests", {})
	completed_quests.clear()
	for k in cq.keys():
		completed_quests[str(k)] = true

func open_dialogue(npc: Dictionary) -> void:
	if world != null and world.get("audio") != null:
		world.audio.sfx("ui/open")
	active_npc = npc
	is_open = true
	visible = true
	_opened_ms = Time.get_ticks_msec()
	_layout()

	var n_name := str(npc.get("name", "Mieszkaniec"))
	var n_role := str(npc.get("role", "Obywatel"))
	var land := str(npc.get("land", "pyra"))
	name_lbl.text = n_name
	role_lbl.text = n_role
	icon_rect.texture = _icon_for(npc)

	var actor = npc.get("actor", null)
	if is_instance_valid(actor) and actor.has_method("hide_bubble"):
		actor.hide_bubble()

	var greeting := _greeting_for(n_name, n_role, land, bool(npc.get("is_interior", false)))
	var authored := _authored_dialogue(str(npc.get("id", "")))
	var greetings: Array = authored.get("greetings", [])
	if not greetings.is_empty():
		greeting = str(greetings[0])
	if world != null and world.get("quest_engine") != null and not bool(npc.get("is_interior", false)):
		var adv: Array = world.quest_engine.on_talk_to_npc(str(npc.get("id", "")), n_name)
		if not adv.is_empty():
			greeting = "Zaktualizowano postęp zadania (%d)! %s" % [adv.size(), greeting]
	_set_text(greeting)
	_rebuild_choices()
	_layout.call_deferred()
	if world != null and world.has_method("layout_minimap"):
		world.layout_minimap()

func close_dialogue(farewell: bool = false) -> void:
	_close_portal_modal()
	if not is_open:
		return
	if farewell:
		var actor = active_npc.get("actor", null)
		if is_instance_valid(actor) and actor.has_method("show_bubble"):
			actor.show_bubble("Powodzenia na szlaku!", 2.8)
	is_open = false
	visible = false
	active_npc = {}
	if world != null and world.has_method("layout_minimap"):
		world.layout_minimap()

func _is_guide_npc(n_name: String, n_role: String) -> bool:
	var nm := n_name.to_lower()
	var rl := n_role.to_lower()
	return nm in ["kaena", "aira", "sora", "lyra-7"] or ("przewodnicz" in rl) or ("przysięg" in rl) or ("opiekun" in rl)

func _is_kharven_npc(npc_id: String, n_name: String) -> bool:
	return npc_id == "hell_npc_kharven" or n_name.to_lower() == "kharven"

func _is_trainer_npc(n_name: String, n_role: String) -> bool:
	var nm := n_name.to_lower()
	var rl := n_role.to_lower()
	return nm in ["kenzo", "iwo", "raku", "kron-9"] or ("trening" in rl) or ("ćwiczeń" in rl) or ("kalibrac" in rl) or ("skupienia" in rl) or str(active_npc.get("building_role", "")) == "arena"

func _greeting_for(n_name: String, n_role: String, land: String, is_int: bool) -> String:
	if _is_kharven_npc(str(active_npc.get("id", "")), n_name):
		return "Ach... kolejny śmiałek z planety Superior, który ośmielił się wypowiedzieć zakazane hasło! Jestem Kharven — Strażnik Szczeliny. Stoisz w Bezpiecznym Sanktuarium (5% całego wymiaru): tu żaden potwór Cię nie tknie. Za czterema Bramami rozciągają się szlaki Czarcich Strusiów (Poz. 5) i osiemnaście krwawych aren dziesięciu Sług Boga Mroku. O co chcesz zapytać, zanim ruszysz w popiół?"
	if is_int:
		if _is_trainer_npc(n_name, n_role):
			return "Witaj na sali ćwiczeń! Jestem %s. Trening w mieście NIE daje PD i nie wbija poziomu, ale na stałe podnosi Twoje statystyki! Pierwsze 3 sesje każdej dyscypliny są darmowe — otwórz usługi i sprawdź swój rytm Ki!" % n_name
		return "Witaj w środku! Jestem %s. W czym mogę Ci dziś pomóc? Możesz spokojnie się rozejrzeć albo od razu skorzystać z moich usług." % n_name
	if _is_guide_npc(n_name, n_role):
		return "Witaj, wojowniku! Jestem %s (%s) — przygotuję Cię do wyprawy. Zanim wyjdziesz za mury, zajrzyj na Arenę i do Sali/Sanktuarium: trening miejski (0 PD) na stałe wzmocni Twój Atak, HP, Obronę, Szybkość, KI i Kryt bez awansu poziomu (pierwsze 3 serie za darmo!). Kliknij temat poniżej, jeśli chcesz poznać szczegóły." % [n_name, n_role]
	if _is_trainer_npc(n_name, n_role):
		var m_title := "Rekrut"
		if world != null and world.get("rpg_hud") != null and world.rpg_hud.has_method("get_training_mastery_title"):
			m_title = str(world.rpg_hud.get_training_mastery_title())
		return "Stój prosto, adepcie! Jestem %s (%s). Twoja obecna Ranga Miejska to: %s. Na Arenie wyćwiczysz ATK, HP, DEF i SPD, a w Sanktuarium KI i Kryt — wszystko bez wbijania poziomu (0 PD), z próbą skupienia Ki!" % [n_name, n_role, m_title]
	var qm := str(active_npc.get("quest_mark", ""))
	if qm == "!":
		return "Dobrze, że jesteś, wędrowcze! Nazywam się %s (%s). Mam dla Ciebie pilne zadanie w tym regionie." % [n_name, n_role]
	if qm == "?":
		return "Witaj ponownie! Jako %s czekam na wieści z okolicy. Jeśli sprawdziłeś już szlaki, odbierz swoją nagrodę." % n_role
	return "Witaj, podróżniku! Jestem %s (%s). %s" % [n_name, n_role, pick_ambient_bark(land, n_role, n_name.length())]

func _authored_dialogue(npc_id: String) -> Dictionary:
	if world == null or world.get("quest_engine") == null:
		return {}
	return world.quest_engine.dialogues_by_npc.get(npc_id, {})

func _build_kharven_choices(branch: String = "root") -> void:
	for ch in choices_vbox.get_children():
		choices_vbox.remove_child(ch)
		ch.queue_free()

	if branch == "root":
		var b_lore := Button.new()
		b_lore.text = "🔥 KIM JESTEŚ I TEN WYMIAR?"
		_style_pill(b_lore, Color(0.26, 0.08, 0.14, 0.96), Color(1.0, 0.56, 0.42, 0.98))
		b_lore.pressed.connect(func() -> void:
			_set_text("Piekielny Wymiar to oderwany odłamek rzeczywistości zawieszony poza planetą Superior w samej czasoprzestrzeni — trzykrotnie rozleglejszy od całej Pyry. Dawniej służyłem na dworze popiołu, ale gdy Bóg Mroku rozkazał zamknąć szczelinę, zbuntowałem się i zapieczętowałem ten azyl, by wojownicy z Superior mieli gdzie stanąć stopą.")
			_build_kharven_choices("lore")
		)
		choices_vbox.add_child(b_lore)

		var b_sanc := Button.new()
		b_sanc.text = "🛡 SANKTUARIUM (5%) I SZLAKI"
		_style_pill(b_sanc, Color(0.14, 0.12, 0.28, 0.96), Color(0.76, 0.58, 1.0, 0.98))
		b_sanc.pressed.connect(func() -> void:
			_set_text("Fioletowo-złoty krąg w promieniu 1280 metrów od Portalu to Bezpieczne Sanktuarium — równe 5% powierzchni wymiaru. Żaden wróg nie przekroczy czterech Bram Granicznych. Rozejrzyj się przy placu: stoją tu cztery drogowskazy wskazujące jasne szlaki z popiołu i skamielin. Trzymaj się ich, by ominąć 14 jezior wrzącej lawy i 96 wybuchających gejzerów!")
			_build_kharven_choices("root")
		)
		choices_vbox.add_child(b_sanc)

		var b_strus := Button.new()
		b_strus.text = "🪶 CZARCI STRUŚ (POZ. 5)"
		_style_pill(b_strus, Color(0.24, 0.15, 0.06, 0.96), Color(1.0, 0.78, 0.34, 0.98))
		b_strus.pressed.connect(func() -> void:
			_set_text("Zaraz za Bramami Sanktuarium grasują stada Czarcich Strusiów (Poziom 5). Nie lekceważ tych piekielnych ptaszysk — mają ogniste oczy, pędzą po popiele szybciej niż koń i kłują dziobem jak włócznią! To jednak doskonała rozgrzewka, złoto i doświadczenie w drodze na odległe areny. Są podatne na Lód i Światło, lecz odporne na Ogień.")
			_build_kharven_choices("root")
		)
		choices_vbox.add_child(b_strus)

		var b_war := Button.new()
		b_war.text = "⚔ 10 WOJOWNIKÓW PIEKIEŁ"
		_style_pill(b_war, Color(0.32, 0.07, 0.10, 0.98), Color(1.0, 0.38, 0.32, 0.98))
		b_war.pressed.connect(func() -> void:
			_set_text("Daleko za linią strusiów, od 2500 metrów wzwyż, płonie 18 aren dziesięciu humanoidalnych Sług Boga Mroku — od Malphasa (dobrze wytrenowany Poz. 10+) aż po Samaela na Tronie Popiołów (Poz. 40+, wyzwanie drużynowe!). Każdy walczy własnym stylem, blokuje, kontruje i zmienia fazy. Wybierz kierunek z drogowskazu, by poznać ich słabości:")
			_build_kharven_choices("warriors")
		)
		choices_vbox.add_child(b_war)

		var b_party := Button.new()
		b_party.text = "👥 WALKA DRUŻYNOWA I UNIK"
		_style_pill(b_party, Color(0.10, 0.22, 0.28, 0.96), Color(0.46, 0.90, 1.0, 0.98))
		b_party.pressed.connect(func() -> void:
			_set_text("Ta kraina powstała z myślą o zgranych drużynach (1–5 graczy) — moc wojowników skaluje się do liczebności ekipy. W starciu nie stój w miejscu: obserwuj krwawe kręgi telegrafów na ziemi, łap ★ IDEALNY UNIK by natychmiast odnowić Ki, przerywaj ich postawy kontrataku i nie bij w ślepo w tarcze fazowe!")
			_build_kharven_choices("root")
		)
		choices_vbox.add_child(b_party)

		var b_ret := Button.new()
		b_ret.text = "🌀 WRÓĆ NA SUPERIOR"
		_style_pill(b_ret, Color(0.22, 0.08, 0.26, 0.96), Color(0.96, 0.56, 0.88, 0.98))
		b_ret.pressed.connect(func() -> void:
			close_dialogue(false)
			if world != null and world.has_method("leave_hell_realm"):
				world.leave_hell_realm()
		)
		choices_vbox.add_child(b_ret)

	elif branch == "lore":
		var b_horn := Button.new()
		b_horn.text = "⏳ SKĄD ZŁAMANY RÓG?"
		_style_pill(b_horn, Color(0.28, 0.14, 0.08, 0.96), Color(1.0, 0.80, 0.40, 0.98))
		b_horn.pressed.connect(func() -> void:
			_set_text("Pamiątka po pojedynku z samym Samaelem, Panem Popiołów. Złamał mi róg jednym ciosem kosy, gdy wyrywałem klucz do tutejszego Portalu. Oprawiłem kikut w złoto, by pamiętać dwie rzeczy: że Sługi Boga Mroku można przechytrzyć... i że nigdy nie wolno wchodzić na Tron Popiołów bez przygotowanej drużyny.")
		)
		choices_vbox.add_child(b_horn)

		var b_map := Button.new()
		b_map.text = "🗺 JAK DZIAŁA MAPA WYMIARU?"
		_style_pill(b_map, Color(0.14, 0.16, 0.28, 0.96), Color(0.68, 0.84, 1.0, 0.98))
		b_map.pressed.connect(func() -> void:
			_set_text("Otwórz mapę [M] albo kliknij minimapę: zobaczysz nasz oderwany odłamek unoszący się w gwiazdach czasoprzestrzeni, fioletowy krąg Bezpiecznego Sanktuarium (5%), 14 jezior lawy, białe szlaki popiołu oraz wszystkie 18 krwawych aren. W Atlasie [G] planeta Superior kręci się daleko obok nas — tu obowiązują już inne prawa.")
		)
		choices_vbox.add_child(b_map)

		var b_back := Button.new()
		b_back.text = "↩ WRÓĆ DO TEMATÓW"
		_style_pill(b_back, Color(0.14, 0.14, 0.20, 0.95), Color(0.74, 0.82, 0.96, 0.94))
		b_back.pressed.connect(func() -> void:
			_set_text("Pytaj śmiało, wędrowcze. W Bezpiecznym Sanktuarium mamy cały czas tej wieczności.")
			_build_kharven_choices("root")
		)
		choices_vbox.add_child(b_back)

	elif branch == "warriors":
		var b_w := Button.new()
		b_w.text = "⬅ ZACHÓD (10–27+)"
		_style_pill(b_w, Color(0.18, 0.12, 0.26, 0.96), Color(0.90, 0.76, 1.0, 0.98))
		b_w.pressed.connect(func() -> void:
			_set_text("Zachodni szlak przez Popielną Równinę to najlepszy start: czeka tam 01 Malphas (Poz. 10+, skrytobójca cienia z zasadzkami), głębiej 04 Belial (Poz. 20+, mistrz szpady, parowania i riposty) oraz 06 Aeshma (Poz. 27+, berserker furii, który rośnie w siłę, gdy traci HP!).")
		)
		choices_vbox.add_child(b_w)

		var b_e := Button.new()
		b_e.text = "➡ WSCHÓD (13–37+)"
		_style_pill(b_e, Color(0.28, 0.14, 0.06, 0.96), Color(1.0, 0.72, 0.34, 0.98))
		b_e.pressed.connect(func() -> void:
			_set_text("Wschodni szlak nad Jeziorami Lawy strzegą: 02 Amon (Poz. 13+, ogniowy wojownik z zionięciem i falą żaru), 05 Asmodeusz (Poz. 24+, szermierz uroku z runicznymi barierami) oraz potężny 09 Abaddon (Poz. 37+, Niszczyciel Otchłani przyzywający kolumny ruiny!).")
		)
		choices_vbox.add_child(b_e)

		var b_n := Button.new()
		b_n.text = "⬆ PÓŁNOC (17–34+)"
		_style_pill(b_n, Color(0.22, 0.16, 0.08, 0.96), Color(1.0, 0.86, 0.42, 0.98))
		b_n.pressed.connect(func() -> void:
			_set_text("Północne Pole Wrzących Gejzerów należy do 03 Nergala (Poz. 17+, żniwiarz zarazy i krwawienia z ogromną kosą) oraz 08 Azazela (Poz. 34+, piekielnego kozła-egzekutora z łańcuchami klątwy i przełamaniem pancerza). Uważaj na wybuchające gejzery w trakcie walki!")
		)
		choices_vbox.add_child(b_n)

		var b_s := Button.new()
		b_s.text = "⬇ POŁUDNIE: YAMA I SAMAEL"
		_style_pill(b_s, Color(0.34, 0.06, 0.08, 0.98), Color(1.0, 0.36, 0.30, 0.98))
		b_s.pressed.connect(func() -> void:
			_set_text("Południe to Cmentarzysko Tytanów i Tron Popiołów. Drogi strzeże 07 Yama (Poz. 30+, Sędzia Dusz karzący chciwych natychmiastowym wyrokiem), a na samym krańcu czeka 10 SAMAEL (Poz. 40+, Anioł Śmierci i Popiołów) — trzy fazy, piekielne zaćmienie i siła dla pełnej drużyny legend!")
		)
		choices_vbox.add_child(b_s)

		var b_back2 := Button.new()
		b_back2.text = "↩ WRÓĆ DO TEMATÓW"
		_style_pill(b_back2, Color(0.14, 0.14, 0.20, 0.95), Color(0.74, 0.82, 0.96, 0.94))
		b_back2.pressed.connect(func() -> void:
			_set_text("Wybierz dobrze swój pierwszy cel — i pamiętaj o Czarcich Strusiach po drodze!")
			_build_kharven_choices("root")
		)
		choices_vbox.add_child(b_back2)

	var b_bye_k := Button.new()
	b_bye_k.text = "✕ ŻEGNAJ, KHARVENIE"
	_style_pill(b_bye_k, Color(0.24, 0.10, 0.10, 0.95), Color(0.92, 0.50, 0.36, 0.92))
	b_bye_k.pressed.connect(func() -> void:
		close_dialogue(true)
	)
	choices_vbox.add_child(b_bye_k)

	var cnt_k := choices_vbox.get_child_count()
	choices_vbox.columns = 2 if cnt_k > 3 else 1
	var btn_wk := 228.0 if choices_vbox.columns == 2 else 284.0
	for ch in choices_vbox.get_children():
		if ch is Button:
			(ch as Button).custom_minimum_size = Vector2(btn_wk, 34.0)
	_layout.call_deferred()

func _rebuild_choices() -> void:
	for ch in choices_vbox.get_children():
		choices_vbox.remove_child(ch)
		ch.queue_free()

	var land_s := str(active_npc.get("land", "pyra"))
	var name_s := str(active_npc.get("name", ""))
	var role_s := str(active_npc.get("role", ""))
	var npc_id := str(active_npc.get("id", ""))
	if _is_kharven_npc(npc_id, name_s):
		_build_kharven_choices("root")
		return
	var authored := _authored_dialogue(npc_id)
	var quest_lines: Dictionary = authored.get("quests", {})

	# 1) Inside building: Direct pill to open the functional Service Window!
	if bool(active_npc.get("is_interior", false)):
		var b_srv := Button.new()
		b_srv.text = "⚔ ROZPOCZNIJ TRENING / USŁUGI" if _is_trainer_npc(name_s, role_s) else "◆ OTWÓRZ USŁUGI"
		_style_pill(b_srv, Color(0.10, 0.28, 0.34, 0.96), Color(0.38, 0.92, 1.0, 0.98))
		b_srv.pressed.connect(func() -> void:
			var cb = active_npc.get("service_cb", null)
			close_dialogue(false)
			if cb is Callable and (cb as Callable).is_valid():
				(cb as Callable).call()
		)
		choices_vbox.add_child(b_srv)
	elif world != null and world.get("quest_engine") != null:
		var qbundle: Dictionary = world.quest_engine.quests_for_npc(npc_id, name_s, land_s)
		for q_done: Dictionary in (qbundle.get("turn_in", []) as Array).slice(0, 2):
			var qid_d := str(q_done.get("id", ""))
			var b_done := Button.new()
			var qt_d := str(q_done.get("title", qid_d))
			if qt_d.length() > 26: qt_d = qt_d.substr(0, 25) + "…"
			b_done.text = "? ODBIERZ: %s" % qt_d
			_style_pill(b_done, Color(0.12, 0.30, 0.16, 0.98), Color(0.46, 0.98, 0.68, 0.98))
			b_done.pressed.connect(func() -> void:
				if world.quest_engine.complete_quest(qid_d):
					var lines: Dictionary = quest_lines.get(qid_d, {})
					var fallback := "Dobra robota, wędrowcze! Zadanie \"%s\" zostało zapisane w kronice." % str(q_done.get("title", qid_d))
					_set_text(str(lines.get("after", fallback)))
				_rebuild_choices()
			)
			choices_vbox.add_child(b_done)
		for q_av: Dictionary in (qbundle.get("available", []) as Array).slice(0, 2):
			var qid_a := str(q_av.get("id", ""))
			var b_av := Button.new()
			var qt_a := str(q_av.get("title", qid_a))
			if qt_a.length() > 26: qt_a = qt_a.substr(0, 25) + "…"
			b_av.text = "! PRZYJMIJ: %s" % qt_a
			_style_pill(b_av, Color(0.28, 0.20, 0.06, 0.96), Color(1.0, 0.84, 0.30, 0.98))
			b_av.pressed.connect(func() -> void:
				if world.quest_engine.accept_quest(qid_a):
					var lines: Dictionary = quest_lines.get(qid_a, {})
					_set_text("Przyjęto: %s — %s" % [str(q_av.get("title", qid_a)), str(lines.get("before", q_av.get("summary", "")))])
				_rebuild_choices()
			)
			choices_vbox.add_child(b_av)

	var rumors: Array = authored.get("rumors", [])
	if not rumors.is_empty():
		var b_clue := Button.new()
		b_clue.text = "ZAPYTAJ O ŚLADY"
		_style_pill(b_clue, Color(0.12, 0.21, 0.25, 0.96), Color(0.53, 0.84, 0.91, 0.98))
		b_clue.pressed.connect(func() -> void: _set_text(str(rumors[0])))
		choices_vbox.add_child(b_clue)

	# 1b) Guided Capital Tour, Portal to Piekielny Wymiar & Onboarding Topics for City Guides / Trainers
	if not bool(active_npc.get("is_interior", false)) and _is_guide_npc(name_s, role_s) and world != null and world.has_method("enter_hell_realm"):
		var b_portal := Button.new()
		b_portal.text = "🌀 PORTAL"
		_style_pill(b_portal, Color(0.32, 0.07, 0.12, 0.98), Color(1.0, 0.42, 0.36, 0.98))
		b_portal.pressed.connect(func() -> void:
			_set_text("Ten portal prowadzi poza planetę Superior — do Piekielnego Wymiaru. Podaj hasło dostępu, jeśli masz odwagę tam wkroczyć.")
			_open_portal_modal()
		)
		choices_vbox.add_child(b_portal)

	if not bool(active_npc.get("is_interior", false)) and _is_guide_npc(name_s, role_s) and world != null and world.has_method("start_capital_guide_tour"):
		var tour_on := bool(world.get("guide_tour_active"))
		var b_tour := Button.new()
		b_tour.text = "✕ ZAKOŃCZ OPROWADZANIE" if tour_on else "🧭 OPROWADŹ MNIE PO STOLICY"
		_style_pill(b_tour, Color(0.28, 0.10, 0.10, 0.95) if tour_on else Color(0.28, 0.20, 0.06, 0.96), Color(0.96, 0.52, 0.36, 0.95) if tour_on else Color(1.0, 0.86, 0.34, 0.98))
		b_tour.pressed.connect(func() -> void:
			close_dialogue(false)
			if tour_on:
				world.stop_capital_guide_tour(true)
			else:
				world.start_capital_guide_tour(true)
		)
		choices_vbox.add_child(b_tour)

	if not bool(active_npc.get("is_interior", false)) and (_is_guide_npc(name_s, role_s) or _is_trainer_npc(name_s, role_s)):
		var b_tr := Button.new()
		b_tr.text = "⚔ O TRENINGU (0 PD)"
		_style_pill(b_tr, Color(0.24, 0.14, 0.06, 0.96), Color(1.0, 0.78, 0.32, 0.98))
		b_tr.pressed.connect(func() -> void:
			_set_text("Na Arenie wyćwiczysz ATK, HP, DEF i SPD, a w Sali/Sanktuarium energię KI oraz KRYT. Trening daje 0 PD (nigdy nie wbija poziomu), ale trwale podnosi Twoje statystyki! Pierwsze 3 serie każdej dyscypliny są darmowe.")
		)
		choices_vbox.add_child(b_tr)

		var b_eq := Button.new()
		b_eq.text = "⚒ SKLEP VS KUŹNIA"
		_style_pill(b_eq, Color(0.10, 0.22, 0.28, 0.96), Color(0.46, 0.88, 1.0, 0.96))
		b_eq.pressed.connect(func() -> void:
			_set_text("W Sklepie kupisz mikstury, zwoje i sprzęt startowy (Tier 1) oraz sprzedasz łupy. Sprzęt Tier 2–4 wykuwasz w Kuźni z surowców ze zbieractwa i trofeów potworów!")
		)
		choices_vbox.add_child(b_eq)

	# 2) Region / Building Lore
	var b_lore := Button.new()
	b_lore.text = "◆ O REGIONIE"
	_style_pill(b_lore, Color(0.12, 0.14, 0.22, 0.95), Color(0.64, 0.78, 0.96, 0.92))
	b_lore.pressed.connect(func() -> void:
		var land := str(active_npc.get("land", "pyra"))
		_set_text(str(BIOME_LORE.get(land, BIOME_LORE["pyra"])))
	)
	choices_vbox.add_child(b_lore)

	# 3) Close
	var b_bye := Button.new()
	b_bye.text = "✕ ŻEGNAJ"
	_style_pill(b_bye, Color(0.24, 0.10, 0.10, 0.95), Color(0.92, 0.50, 0.36, 0.92))
	b_bye.pressed.connect(func() -> void:
		close_dialogue(true)
	)
	choices_vbox.add_child(b_bye)

	# Switch cleanly to 2-column grid whenever there are >3 buttons so strip NEVER overflows bottom!
	var cnt := choices_vbox.get_child_count()
	choices_vbox.columns = 2 if cnt > 3 else 1
	var btn_w := 214.0 if choices_vbox.columns == 2 else 274.0
	for ch in choices_vbox.get_children():
		if ch is Button:
			(ch as Button).custom_minimum_size = Vector2(btn_w, 34.0)
	_layout.call_deferred()

func _process(delta: float) -> void:
	if not is_open:
		return
	if shown_chars < float(full_text.length()):
		shown_chars = minf(float(full_text.length()), shown_chars + 78.0 * delta)
		body_lbl.text = full_text.substr(0, int(shown_chars))
