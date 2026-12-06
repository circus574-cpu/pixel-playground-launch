extends Control
## Playable Canonical Racial Trials Arena & Tactical Chamber (All 48 Trials × 3 Tiers = 144 Tiers).
## Implements:
## - Real-time playable 60 Hz isometric/2D Trial Arena (27 arena kinds: combat waves, guard-break,
##   ordered/moving/marked shots, counter/restraint/position duels, earth rhythm, core/ember bands
##   & windows, KI budget, wind/burden/camp/messenger routes, cover/barrier waves, escort/defense/return,
##   focus/power/sustain resonance rings).
## - Interactive 8x8 Optical Mirror Ray-Tracing Board (TA05) matching src/game/development/trials/mirrors.ts.
## - Interactive Expedition Supplies Pack (TV07) & Android Module Energy Workshop (TN08).
## - Interactive Dual-Settlement Water Allocation Board (TV08).
## - Interactive Multi-Step Canonical Evidence / Fieldwork / Circuit / Diagnosis Board (17 kinds).

const ActorScript := preload("res://scripts/actor_view.gd")
const MapStyle := preload("res://scripts/map_style.gd")
const ForgedUI := preload("res://scripts/forged_ui.gd")

const SIM_DT := 1.0 / 60.0
const ARENA_W := 860.0
const ARENA_H := 430.0
const TIER_ROMAN := ["0", "I", "II", "III"]

const BIOME_THEME := {
	"planetary": {"bg": Color(0.03, 0.06, 0.045), "floor": Color(0.09, 0.16, 0.11), "accent": Color(0.46, 0.96, 0.62), "trim": Color(0.76, 0.86, 0.44)},
	"sage": {"bg": Color(0.03, 0.05, 0.09), "floor": Color(0.09, 0.14, 0.22), "accent": Color(0.46, 0.92, 1.0), "trim": Color(0.62, 0.86, 1.0)},
	"android": {"bg": Color(0.03, 0.05, 0.075), "floor": Color(0.08, 0.13, 0.18), "accent": Color(0.24, 0.96, 0.94), "trim": Color(0.32, 0.86, 0.98)},
	"legend": {"bg": Color(0.06, 0.03, 0.03), "floor": Color(0.17, 0.09, 0.08), "accent": Color(1.0, 0.62, 0.24), "trim": Color(0.98, 0.78, 0.34)},
}

const MODULE_ROLES := {
	"mn-cooling": ["chłodzenie"],
	"mn-optics": ["celowanie"],
	"mn-shield": ["osłona"],
	"mn-precision": ["celowanie"],
	"mn-scanner": ["badanie"],
	"mn-routing": ["zasilanie"],
}

var world: Node2D
var trial_active := false
var trial_finished := false
var trial_passed := false
var current_race := "legend"
var current_trial: Dictionary = {}
var current_tier := 1
var current_mode := "arena"
var current_kind := ""
var target_count := 3
var dodge_target_count := 0
var max_errors := 0

# Shared counters
var progress_count := 0
var dodge_count := 0
var errors_count := 0
var elapsed_time := 0.0
var time_limit := 120.0
var _sim_accum := 0.0

# Root HUD nodes
var bg_rect := ColorRect.new()
var top_bar := PanelContainer.new()
var btn_abort := Button.new()
var title_lbl := Label.new()
var status_lbl := Label.new()
var rule_lbl := Label.new()
var body_host := Control.new()
var result_scrim := ColorRect.new()
var result_panel := PanelContainer.new()
var result_vbox := VBoxContainer.new()

# Mode 1: Real-time Arena nodes & state
var arena_wrap := Control.new()
var arena_canvas: Control = null
var arena_action_bar := HBoxContainer.new()
var arena_meter_lbl := Label.new()
var arena_hint_lbl := Label.new()
var hero_pos := Vector2(140.0, 215.0)
var hero_target := Vector2(140.0, 215.0)
var hero_has_target := false
var hero_facing := Vector2.RIGHT
var hero_hp := 100.0
var hero_max_hp := 100.0
var hero_ki := 100.0
var hero_max_ki := 100.0
var hero_ki_budget := 70.0
var hero_ki_spent := 0.0
var hero_resource := 40.0 # Core Charge (0..100) or Legend Ember (0..100)
var hero_dodge_t := 0.0
var hero_dodge_cd := 0.0
var hero_attack_cd := 0.0
var hero_skill_cd: Array[float] = [0.0, 0.0, 0.0]
var hero_barrier_t := 0.0
var hero_potions := 1
var hero_moved_recently := 0.0
var arena_pillars: Array[Rect2] = []
var arena_entities: Array = [] # enemies, targets, nodes, wards, waypoints, hazards
var arena_projectiles: Array = []
var arena_vfx: Array = []
var arena_window_open := false
var arena_window_timer := 0.0
var arena_window_phase := 0 # 0=idle/neutral, 1=telegraph/danger, 2=open/counter/green
var arena_band_seconds := 0.0
var arena_band_goal := 15.0
var arena_wave_idx := 0
var arena_wave_respite := 0.0
var arena_retreat_step := 0 # 0=attack flank, 1=retreat to cover
var arena_discharge_done := 0
var arena_discharge_goal := 1
var arena_relic_hp := 100.0
var arena_spawn_timer := 0.0
var arena_hero_actor = null

# Mode 2-5: Tactical Board nodes & state
var board_scroll := ScrollContainer.new()
var board_vbox := VBoxContainer.new()
var puzzle_list: Array = []
var puzzle_idx := 0
var mirror_orientations: Array[String] = []
var mirror_trace_path: Array = []
var mirror_status_text := ""
var mirror_canvas: Control = null
var selected_ids: Array[String] = []
var water_a := 0
var water_b := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false

	bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_rect.color = Color(0.03, 0.025, 0.04, 1.0)
	add_child(bg_rect)

	var root_v := VBoxContainer.new()
	root_v.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_v.add_theme_constant_override("separation", 8)
	add_child(root_v)

	# Top Forged Obsidian header bar
	top_bar.add_theme_stylebox_override("panel", ForgedUI.compact_panel_box(16.0, 10.0, Color(0.92, 0.74, 0.34, 0.92)))
	root_v.add_child(top_bar)
	var top_v := VBoxContainer.new()
	top_v.add_theme_constant_override("separation", 6)
	top_bar.add_child(top_v)

	var top_h := HBoxContainer.new()
	top_h.add_theme_constant_override("separation", 14)
	top_v.add_child(top_h)

	btn_abort.text = "← PRZERWIJ"
	btn_abort.custom_minimum_size = Vector2(170.0, 48.0)
	ForgedUI.style_button(btn_abort, "slate", 18, 16.0, 8.0)
	btn_abort.pressed.connect(func() -> void:
		if world != null and world.has_method("exit_racial_trial"):
			world.exit_racial_trial()
		else:
			close_trial()
	)
	top_h.add_child(btn_abort)

	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_override("font", MapStyle.font())
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.58))
	title_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.02, 0.96))
	title_lbl.add_theme_constant_override("outline_size", 4)
	top_h.add_child(title_lbl)

	status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_override("font", MapStyle.body_font())
	status_lbl.add_theme_font_size_override("font_size", 19)
	status_lbl.add_theme_color_override("font_color", Color(0.56, 0.98, 0.78))
	top_h.add_child(status_lbl)

	rule_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule_lbl.add_theme_font_override("font", MapStyle.body_font())
	rule_lbl.add_theme_font_size_override("font_size", 16)
	rule_lbl.add_theme_color_override("font_color", Color(0.86, 0.90, 0.96))
	top_v.add_child(rule_lbl)

	# Body host (switches between real-time arena and interactive tactical board)
	body_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_child(body_host)

	_build_arena_widgets()
	_build_board_widgets()
	_build_result_overlay()

func _build_arena_widgets() -> void:
	arena_wrap.set_anchors_preset(Control.PRESET_FULL_RECT)
	arena_wrap.visible = false
	body_host.add_child(arena_wrap)

	var av := VBoxContainer.new()
	av.set_anchors_preset(Control.PRESET_FULL_RECT)
	av.add_theme_constant_override("separation", 6)
	arena_wrap.add_child(av)

	var meter_h := HBoxContainer.new()
	meter_h.add_theme_constant_override("separation", 16)
	av.add_child(meter_h)

	arena_meter_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arena_meter_lbl.add_theme_font_override("font", MapStyle.body_font())
	arena_meter_lbl.add_theme_font_size_override("font_size", 17)
	arena_meter_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.56))
	meter_h.add_child(arena_meter_lbl)

	arena_hint_lbl.add_theme_font_override("font", MapStyle.body_font())
	arena_hint_lbl.add_theme_font_size_override("font_size", 15)
	arena_hint_lbl.add_theme_color_override("font_color", Color(0.72, 0.88, 0.98))
	arena_hint_lbl.text = "Dotknij areny lub WASD aby biec • [R/Spacja] Atak • [1/2/3] Techniki • [V/Shift] Unik"
	meter_h.add_child(arena_hint_lbl)

	arena_canvas = Control.new()
	arena_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arena_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena_canvas.custom_minimum_size = Vector2(640.0, 300.0)
	arena_canvas.draw.connect(_draw_arena_canvas)
	arena_canvas.gui_input.connect(_on_arena_gui_input)
	av.add_child(arena_canvas)

	arena_action_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	arena_action_bar.add_theme_constant_override("separation", 10)
	av.add_child(arena_action_bar)

	var btns := [
		["⚔ ATAK [R]", "gold", func() -> void: perform_arena_attack()],
		["⚡ A1 [1]", "slate", func() -> void: perform_arena_skill(0)],
		["🛡 B1 [2]", "slate", func() -> void: perform_arena_skill(1)],
		["🔥 C1/C4 [3]", "crimson", func() -> void: perform_arena_skill(2)],
		["💨 UNIK [V]", "slate", func() -> void: perform_arena_dodge()],
		["🧪 MIKSTURA [Q]", "slate", func() -> void: perform_arena_potion()],
	]
	for bspec: Array in btns:
		var b := Button.new()
		b.text = str(bspec[0])
		b.custom_minimum_size = Vector2(142.0, 52.0)
		ForgedUI.style_button(b, str(bspec[1]), 17, 14.0, 8.0)
		b.pressed.connect(bspec[2] as Callable)
		arena_action_bar.add_child(b)

func _build_board_widgets() -> void:
	board_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	board_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	board_scroll.visible = false
	body_host.add_child(board_scroll)

	var mg := MarginContainer.new()
	mg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mg.add_theme_constant_override("margin_left", 28)
	mg.add_theme_constant_override("margin_right", 28)
	mg.add_theme_constant_override("margin_top", 10)
	mg.add_theme_constant_override("margin_bottom", 22)
	board_scroll.add_child(mg)

	board_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_vbox.add_theme_constant_override("separation", 12)
	mg.add_child(board_vbox)

func _build_result_overlay() -> void:
	result_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_scrim.color = Color(0.01, 0.01, 0.02, 0.84)
	result_scrim.visible = false
	add_child(result_scrim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_scrim.add_child(center)

	result_panel.custom_minimum_size = Vector2(580.0, 260.0)
	result_panel.add_theme_stylebox_override("panel", ForgedUI.panel_box(28.0, 24.0))
	center.add_child(result_panel)

	result_vbox.add_theme_constant_override("separation", 14)
	result_panel.add_child(result_vbox)

func start_trial(race: String, trial_def: Dictionary, tier: int) -> void:
	current_race = race
	current_trial = trial_def.duplicate(true)
	current_tier = clampi(tier, 1, 3)
	current_mode = str(trial_def.get("mode", "arena"))
	current_kind = str(trial_def.get("kind", ""))
	var targets: Variant = trial_def.get("targets", [3, 4, 5])
	target_count = int((targets as Array)[current_tier - 1]) if targets is Array and (targets as Array).size() >= current_tier else 3
	var d_targets: Variant = trial_def.get("dodgeTargets", [])
	dodge_target_count = int((d_targets as Array)[current_tier - 1]) if d_targets is Array and (d_targets as Array).size() >= current_tier else 0
	max_errors = int(trial_def.get("maxErrors", 0))

	progress_count = 0
	dodge_count = 0
	errors_count = 0
	elapsed_time = 0.0
	time_limit = [120.0, 150.0, 180.0][current_tier - 1]
	if current_kind == "burden-route":
		time_limit = [180.0, 210.0, 240.0][current_tier - 1]
	_sim_accum = 0.0
	trial_active = true
	trial_finished = false
	trial_passed = false
	result_scrim.visible = false
	visible = true

	var theme: Dictionary = BIOME_THEME.get(race, BIOME_THEME["legend"])
	bg_rect.color = theme["bg"]
	title_lbl.text = "%s • %s — STOPIEŃ %s (%s)" % [
		str(trial_def.get("id", "")),
		str(trial_def.get("name", "Próba")),
		TIER_ROMAN[current_tier],
		str(trial_def.get("domainName", "")),
	]
	rule_lbl.text = str(trial_def.get("rule", ""))

	if current_mode == "arena":
		arena_wrap.visible = true
		board_scroll.visible = false
		_setup_arena_trial()
	else:
		arena_wrap.visible = false
		board_scroll.visible = true
		_setup_board_trial()
	_refresh_header_status()

func close_trial() -> void:
	trial_active = false
	trial_finished = false
	visible = false
	result_scrim.visible = false

func get_trial_snapshot() -> Dictionary:
	return {
		"active": trial_active,
		"finished": trial_finished,
		"passed": trial_passed,
		"trial_id": str(current_trial.get("id", "")),
		"tier": current_tier,
		"mode": current_mode,
		"kind": current_kind,
		"progress": progress_count,
		"target": target_count,
		"dodges": dodge_count,
		"dodge_target": dodge_target_count,
		"errors": errors_count,
		"max_errors": max_errors,
		"elapsed": elapsed_time,
		"hero_hp": hero_hp,
	}

func _refresh_header_status() -> void:
	var prog_str := "%d/%d" % [progress_count, target_count]
	if current_kind == "earth-rhythm":
		prog_str = "Ciosy %d/%d • Uniki %d/%d" % [progress_count, target_count, dodge_count, dodge_target_count]
	elif current_kind == "core-sequence":
		prog_str = "R %d/%d • C1 %d/%d" % [progress_count, target_count, arena_discharge_done, arena_discharge_goal]
	elif current_kind in ["core-band", "ember-band", "retreat-defense"]:
		prog_str = "%.1f / %.0f s" % [arena_band_seconds, arena_band_goal]
	elif current_mode == "puzzle" and puzzle_list.size() > 0:
		prog_str = "Krok %d/%d" % [mini(puzzle_idx + 1, puzzle_list.size()), puzzle_list.size()]
	status_lbl.text = "Postęp: %s  |  Błędy: %d/%d  |  %.0fs" % [prog_str, errors_count, max_errors, elapsed_time]

func _record_error(reason: String) -> void:
	if trial_finished:
		return
	errors_count += 1
	arena_vfx.append({"pos": hero_pos + Vector2(0, -28), "text": "✗ %s" % reason, "color": Color(1.0, 0.34, 0.34), "t": 1.1})
	if errors_count > max_errors:
		_finish_trial(false, "%s (Błędy: %d/%d)" % [reason, errors_count, max_errors])
	else:
		_refresh_header_status()

func _finish_trial(passed: bool, summary: String) -> void:
	if trial_finished:
		return
	trial_finished = true
	trial_passed = passed
	trial_active = false
	_refresh_header_status()

	var reward_info: Dictionary = {}
	if passed and world != null and world.has_method("on_racial_trial_completed"):
		var score := maxi(50, 100 - errors_count * 12)
		reward_info = world.on_racial_trial_completed(
			str(current_trial.get("id", "")),
			current_tier,
			score,
			errors_count
		)

	for ch in result_vbox.get_children():
		ch.queue_free()

	var hdr := Label.new()
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.text = "✦ PRÓBA ZALICZONA! ✦" if passed else "✕ PRÓBA NIEZALICZONA"
	hdr.add_theme_font_override("font", MapStyle.font())
	hdr.add_theme_font_size_override("font_size", 28)
	hdr.add_theme_color_override("font_color", Color(0.56, 0.98, 0.72) if passed else Color(1.0, 0.44, 0.42))
	result_vbox.add_child(hdr)

	var body := Label.new()
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_override("font", MapStyle.body_font())
	body.add_theme_font_size_override("font_size", 19)
	body.add_theme_color_override("font_color", Color(0.92, 0.95, 0.98))
	var lines: Array[String] = [
		"%s — Stopień %s" % [str(current_trial.get("name", "")), TIER_ROMAN[current_tier]],
		summary,
		"Czas: %.1fs • Błędy: %d/%d" % [elapsed_time, errors_count, max_errors],
	]
	if passed:
		var pg := int(reward_info.get("practice_gain", 0))
		var cg := int(reward_info.get("coin_gain", 0))
		if pg > 0:
			lines.append("Nagroda: +%d Praktyki • +%d zł (zapisano w Kronice)" % [pg, cg])
		else:
			lines.append("Powtórzenie zaliczone — zapisano w Kronice (nagroda Praktyki jednorazowa).")
		var nv: Variant = reward_info.get("new_variants", [])
		if nv is Array and (nv as Array).size() > 0:
			lines.append("✦ ODBLOKOWANO WARIANT MISTRZOWSKI UMIEJĘTNOŚCI! Sprawdź w Sali Prób.")
		var nm: Variant = reward_info.get("new_modules", [])
		if nm is Array and (nm as Array).size() > 0:
			lines.append("⚙ ODBLOKOWANO NOWY MODUŁ KONSTRUKCYJNY ANDROIDÓW!")
		var nt := str(reward_info.get("new_title", ""))
		if not nt.is_empty():
			lines.append("👑 ZDOBYTO TYTUŁ MISTRZOWSKI: %s!" % nt)
	body.text = "\n".join(lines)
	result_vbox.add_child(body)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)
	result_vbox.add_child(btn_row)

	if passed and current_tier < 3:
		var b_next := Button.new()
		b_next.text = "▶ STOPIEŃ %s" % TIER_ROMAN[current_tier + 1]
		b_next.custom_minimum_size = Vector2(210.0, 54.0)
		ForgedUI.style_button(b_next, "gold", 19, 18.0, 10.0)
		b_next.pressed.connect(func() -> void: start_trial(current_race, current_trial, current_tier + 1))
		btn_row.add_child(b_next)
	elif not passed:
		var b_retry := Button.new()
		b_retry.text = "↻ SPRÓBUJ PONOWNIE"
		b_retry.custom_minimum_size = Vector2(230.0, 54.0)
		ForgedUI.style_button(b_retry, "gold", 19, 18.0, 10.0)
		b_retry.pressed.connect(func() -> void: start_trial(current_race, current_trial, current_tier))
		btn_row.add_child(b_retry)

	var b_back := Button.new()
	b_back.text = "🏛 POWRÓT DO SALI PRÓB"
	b_back.custom_minimum_size = Vector2(240.0, 54.0)
	ForgedUI.style_button(b_back, "slate", 19, 18.0, 10.0)
	b_back.pressed.connect(func() -> void:
		if world != null and world.has_method("exit_racial_trial"):
			world.exit_racial_trial()
		else:
			close_trial()
	)
	btn_row.add_child(b_back)

	result_scrim.visible = true

# ==============================================================================
# MODE 1: REAL-TIME PLAYABLE TRIAL ARENA (27 CANONICAL ARENA KINDS)
# ==============================================================================

func _setup_arena_trial() -> void:
	hero_pos = Vector2(130.0, ARENA_H * 0.5)
	hero_target = hero_pos
	hero_has_target = false
	hero_facing = Vector2.RIGHT
	hero_max_hp = 100.0
	hero_hp = hero_max_hp
	hero_max_ki = 100.0
	hero_ki = hero_max_ki
	hero_ki_budget = [70.0, 65.0, 60.0][current_tier - 1]
	hero_ki_spent = 0.0
	hero_resource = 45.0 if current_kind in ["core-band", "ember-band"] else 15.0
	hero_dodge_t = 0.0
	hero_dodge_cd = 0.0
	hero_attack_cd = 0.0
	hero_skill_cd = [0.0, 0.0, 0.0]
	hero_barrier_t = 0.0
	hero_potions = 1
	hero_moved_recently = 2.0
	arena_pillars.clear()
	arena_entities.clear()
	arena_projectiles.clear()
	arena_vfx.clear()
	arena_window_open = false
	arena_window_timer = 1.6
	arena_window_phase = 0
	arena_band_seconds = 0.0
	arena_band_goal = [15.0, 20.0, 25.0][current_tier - 1]
	arena_wave_idx = 0
	arena_wave_respite = 0.0
	arena_retreat_step = 0
	arena_discharge_done = 0
	arena_discharge_goal = current_tier
	arena_relic_hp = 100.0
	arena_spawn_timer = 1.0

	match current_kind:
		"combat-waves":
			arena_pillars.append(Rect2(390, 80, 60, 60))
			arena_pillars.append(Rect2(390, 290, 60, 60))
			_spawn_combat_wave(1)
		"break-windows", "counter", "restraint", "position", "earth-rhythm", "ki-budget", "core-sequence", "core-band", "core-windows", "ember-band", "ember-windows":
			arena_entities.append({
				"type": "boss_dummy",
				"label": "Konstrukt Próbny",
				"pos": Vector2(610.0, ARENA_H * 0.5),
				"hp": 999.0,
				"max_hp": 999.0,
				"r": 28.0,
				"vel": Vector2.ZERO,
				"marked": false,
			})
			if current_kind == "position":
				arena_entities.append({"type": "flank_zone", "label": "FLANKA", "pos": Vector2(610.0, 95.0), "r": 46.0})
				arena_entities.append({"type": "retreat_zone", "label": "ODWRÓT", "pos": Vector2(180.0, ARENA_H * 0.5), "r": 50.0})
		"ordered-shots":
			arena_pillars.append(Rect2(330, 120, 44, 170))
			arena_pillars.append(Rect2(520, 60, 44, 140))
			for i: int in range(target_count):
				var angle := TAU * float(i) / float(target_count)
				var pt := Vector2(560.0 + cos(angle) * 210.0, ARENA_H * 0.5 + sin(angle) * 145.0)
				pt.x = clampf(pt.x, 220.0, ARENA_W - 55.0)
				pt.y = clampf(pt.y, 55.0, ARENA_H - 55.0)
				arena_entities.append({"type": "ordered_target", "num": i + 1, "pos": pt, "r": 22.0, "alive": true})
		"moving-shots":
			var spd: float = [40.0, 55.0, 70.0][current_tier - 1] * 2.2
			for i: int in range(target_count):
				var py := 75.0 + float(i) * ((ARENA_H - 150.0) / maxf(1.0, float(target_count - 1)))
				arena_entities.append({
					"type": "moving_target",
					"pos": Vector2(460.0 + float(i % 2) * 180.0, py),
					"vel": Vector2(spd if i % 2 == 0 else -spd, spd * 0.45),
					"r": 21.0,
					"alive": true,
				})
		"marked-shots":
			for i: int in range(target_count):
				arena_entities.append({
					"type": "valid_target",
					"label": "CEL",
					"pos": Vector2(500.0 + float(i % 3) * 110.0, 95.0 + float(i / 3) * 185.0),
					"r": 22.0,
					"marked": false,
					"alive": true,
				})
			arena_entities.append({"type": "protected_unit", "label": "CHRONIONY", "pos": Vector2(390.0, 120.0), "r": 24.0, "alive": true})
			arena_entities.append({"type": "decoy_unit", "label": "WABIK", "pos": Vector2(390.0, 310.0), "r": 22.0, "alive": true})
		"wind-route", "burden-route", "camp", "messenger":
			for i: int in range(target_count):
				var bx := 180.0 + float(i + 1) * ((ARENA_W - 240.0) / float(target_count))
				var by := 95.0 if i % 2 == 0 else ARENA_H - 95.0
				arena_entities.append({"type": "beacon", "num": i + 1, "pos": Vector2(bx, by), "r": 26.0, "done": false})
			for h: int in range(current_tier + 1):
				arena_entities.append({
					"type": "hazard_orb",
					"pos": Vector2(280.0 + float(h) * 145.0, ARENA_H * 0.5),
					"vel": Vector2(0.0, (95.0 + float(current_tier) * 24.0) * (1.0 if h % 2 == 0 else -1.0)),
					"r": 28.0,
				})
		"cover-windows":
			arena_pillars.append(Rect2(250, 145, 58, 140))
			arena_pillars.append(Rect2(520, 145, 58, 140))
			for i: int in range(target_count):
				var gx := 180.0 + float(i) * ((ARENA_W - 300.0) / maxf(1.0, float(target_count - 1)))
				var gy := 75.0 if i % 2 == 0 else ARENA_H - 75.0
				arena_entities.append({"type": "glyph", "num": i + 1, "pos": Vector2(gx, gy), "r": 24.0, "done": false})
		"barrier-waves":
			arena_entities.append({"type": "relic", "label": "RELIKT ARCHIWUM", "pos": Vector2(120.0, ARENA_H * 0.5), "r": 32.0})
			hero_pos = Vector2(260.0, ARENA_H * 0.5)
			arena_spawn_timer = 0.8
		"rescue-escort":
			arena_entities.append({"type": "ward", "label": "PODOPIECZNY", "pos": Vector2(110.0, ARENA_H * 0.5), "hp": 100.0, "max_hp": 100.0, "r": 20.0, "cp": 0})
			arena_entities.append({"type": "checkpoint", "label": "PUNKT 1", "pos": Vector2(450.0, 120.0), "r": 34.0, "idx": 0})
			arena_entities.append({"type": "checkpoint", "label": "PUNKT 2", "pos": Vector2(740.0, ARENA_H * 0.5), "r": 34.0, "idx": 1})
			_spawn_raiders(2)
		"retreat-defense":
			arena_band_goal = [24.0, 32.0, 40.0][current_tier - 1]
			for i: int in range(target_count):
				var ay := 85.0 + float(i) * ((ARENA_H - 170.0) / maxf(1.0, float(target_count - 1)))
				arena_entities.append({"type": "anchor", "label": "PUNKT %d" % (i + 1), "pos": Vector2(230.0 + float(i % 2) * 140.0, ay), "hp": 100.0, "max_hp": 100.0, "r": 26.0})
			_spawn_raiders(2)
		"rescue-return":
			arena_entities.append({"type": "ward_pick", "label": "PODOPIECZNY", "pos": Vector2(580.0, 130.0), "r": 26.0})
			arena_entities.append({"type": "bait_enemy", "label": "POŚCIG (NIE GONIĆ!)", "pos": Vector2(740.0, 320.0), "r": 26.0})
			arena_entities.append({"type": "retreat_zone", "label": "OSŁONA", "pos": Vector2(130.0, ARENA_H * 0.5), "r": 48.0})
		"focus-cycles", "power-targets", "sustain-nodes":
			for i: int in range(target_count):
				var fx := 260.0 + float(i) * ((ARENA_W - 360.0) / maxf(1.0, float(target_count - 1)))
				var fy := 125.0 if i % 2 == 0 else ARENA_H - 125.0
				arena_entities.append({"type": "focus_node", "num": i + 1, "pos": Vector2(fx, fy), "r": 32.0, "charge": 0.0, "done": false})
	if arena_canvas != null:
		arena_canvas.queue_redraw()

func _spawn_combat_wave(wave_num: int) -> void:
	arena_wave_idx = wave_num
	var cnt := 1 + current_tier + (1 if wave_num >= 3 else 0)
	for i: int in range(cnt):
		var ey := 85.0 + float(i) * ((ARENA_H - 170.0) / maxf(1.0, float(cnt - 1)))
		arena_entities.append({
			"type": "wave_enemy",
			"label": "Wojownik Fali %d" % wave_num,
			"pos": Vector2(ARENA_W - 95.0 - float(i % 2) * 55.0, ey),
			"hp": 45.0 + float(current_tier) * 18.0 + float(wave_num) * 10.0,
			"max_hp": 45.0 + float(current_tier) * 18.0 + float(wave_num) * 10.0,
			"r": 21.0,
			"atk_cd": 1.1 + float(i) * 0.35,
			"alive": true,
		})

func _spawn_raiders(cnt: int) -> void:
	for i: int in range(cnt):
		arena_entities.append({
			"type": "raider",
			"label": "Napastnik",
			"pos": Vector2(ARENA_W - 65.0, 90.0 + float(i) * 140.0),
			"hp": 40.0 + float(current_tier) * 12.0,
			"max_hp": 40.0 + float(current_tier) * 12.0,
			"r": 19.0,
			"atk_cd": 1.2,
			"alive": true,
		})

func _process(delta: float) -> void:
	if not visible or not trial_active or trial_finished:
		return
	elapsed_time += delta
	if current_mode == "arena":
		_sim_accum += minf(delta, 0.1)
		while _sim_accum >= SIM_DT and trial_active and not trial_finished:
			_sim_accum -= SIM_DT
			debug_step_arena(SIM_DT)
		if arena_canvas != null:
			arena_canvas.queue_redraw()
	_refresh_header_status()

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not trial_active or trial_finished or current_mode != "arena":
		return
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var kc := (event as InputEventKey).keycode
		if kc == KEY_R or kc == KEY_SPACE:
			perform_arena_attack()
		elif kc == KEY_1:
			perform_arena_skill(0)
		elif kc == KEY_2:
			perform_arena_skill(1)
		elif kc == KEY_3 or kc == KEY_4:
			perform_arena_skill(2)
		elif kc == KEY_V or kc == KEY_SHIFT:
			perform_arena_dodge()
		elif kc == KEY_Q:
			perform_arena_potion()

func _arena_to_screen_transform() -> Dictionary:
	if arena_canvas == null:
		return {"scale": 1.0, "offset": Vector2.ZERO}
	var sz := arena_canvas.size
	var sc := minf(maxf(1.0, sz.x - 16.0) / ARENA_W, maxf(1.0, sz.y - 16.0) / ARENA_H)
	var off := (sz - Vector2(ARENA_W, ARENA_H) * sc) * 0.5
	return {"scale": sc, "offset": off}

func _on_arena_gui_input(event: InputEvent) -> void:
	if not trial_active or trial_finished or current_mode != "arena":
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var mb := event as InputEventMouseButton
		var xf := _arena_to_screen_transform()
		var p := (mb.position - (xf["offset"] as Vector2)) / float(xf["scale"])
		p.x = clampf(p.x, 28.0, ARENA_W - 28.0)
		p.y = clampf(p.y, 28.0, ARENA_H - 28.0)
		if mb.button_index == MOUSE_BUTTON_LEFT:
			hero_target = p
			hero_has_target = true
			if (p - hero_pos).length() > 6.0:
				hero_facing = (p - hero_pos).normalized()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			if (p - hero_pos).length() > 6.0:
				hero_facing = (p - hero_pos).normalized()
			perform_arena_attack()

func debug_step_arena(dt: float) -> void:
	if not trial_active or trial_finished or current_mode != "arena":
		return
	if elapsed_time >= time_limit:
		_finish_trial(false, "Upłynął limit czasu (%.0fs)." % time_limit)
		return

	# Cooldowns & regeneration
	hero_dodge_t = maxf(0.0, hero_dodge_t - dt)
	hero_dodge_cd = maxf(0.0, hero_dodge_cd - dt)
	hero_attack_cd = maxf(0.0, hero_attack_cd - dt)
	hero_barrier_t = maxf(0.0, hero_barrier_t - dt)
	for i: int in range(3):
		hero_skill_cd[i] = maxf(0.0, hero_skill_cd[i] - dt)
	if current_kind != "ki-budget":
		hero_ki = minf(hero_max_ki, hero_ki + 10.0 * dt)

	# Movement (keyboard + tap-to-move)
	var move_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move_dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move_dir.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move_dir.x += 1.0
	if move_dir.length() > 0.01:
		move_dir = move_dir.normalized()
		hero_has_target = false
	elif hero_has_target:
		var diff := hero_target - hero_pos
		if diff.length() > 8.0:
			move_dir = diff.normalized()
		else:
			hero_has_target = false

	var move_spd := 230.0
	if current_kind == "burden-route":
		move_spd *= 0.80
	if hero_dodge_t > 0.0:
		move_spd *= 1.85
	if move_dir.length() > 0.01:
		hero_facing = move_dir
		hero_moved_recently = 2.0
		var next_p := hero_pos + move_dir * move_spd * dt
		next_p.x = clampf(next_p.x, 26.0, ARENA_W - 26.0)
		next_p.y = clampf(next_p.y, 26.0, ARENA_H - 26.0)
		var blocked := false
		for pr: Rect2 in arena_pillars:
			if pr.grow(16.0).has_point(next_p):
				blocked = true
				break
		if not blocked:
			hero_pos = next_p
	else:
		hero_moved_recently = maxf(0.0, hero_moved_recently - dt)

	# Update projectiles
	var keep_proj: Array = []
	for p_var: Variant in arena_projectiles:
		var prj: Dictionary = p_var
		prj["pos"] = (prj["pos"] as Vector2) + (prj["vel"] as Vector2) * dt
		prj["ttl"] = float(prj.get("ttl", 1.0)) - dt
		var ppos: Vector2 = prj["pos"]
		if float(prj["ttl"]) <= 0.0 or ppos.x < 8.0 or ppos.x > ARENA_W - 8.0 or ppos.y < 8.0 or ppos.y > ARENA_H - 8.0:
			if current_kind in ["ordered-shots", "moving-shots"] and str(prj.get("owner", "")) == "hero":
				_record_error("Chybiony strzał!")
			continue
		var hit_pillar := false
		for pil: Rect2 in arena_pillars:
			if pil.has_point(ppos):
				hit_pillar = true
				break
		if hit_pillar:
			if current_kind in ["ordered-shots", "moving-shots"] and str(prj.get("owner", "")) == "hero":
				_record_error("Pocisk zablokowany przez filar!")
			continue
		if _check_projectile_hit(prj):
			continue
		keep_proj.append(prj)
	arena_projectiles = keep_proj

	# Update VFX floating labels
	var keep_vfx: Array = []
	for v_var: Variant in arena_vfx:
		var vd: Dictionary = v_var
		vd["t"] = float(vd.get("t", 0.0)) - dt
		vd["pos"] = (vd["pos"] as Vector2) + Vector2(0.0, -26.0 * dt)
		if float(vd["t"]) > 0.0:
			keep_vfx.append(vd)
	arena_vfx = keep_vfx

	_step_kind_specific_arena(dt)
	_update_arena_meter_text()

func _step_kind_specific_arena(dt: float) -> void:
	match current_kind:
		"combat-waves":
			var alive_cnt := 0
			for e_var: Variant in arena_entities:
				var e: Dictionary = e_var
				if str(e.get("type", "")) != "wave_enemy" or not bool(e.get("alive", false)):
					continue
				alive_cnt += 1
				var dir: Vector2 = (hero_pos - (e["pos"] as Vector2))
				if dir.length() > 42.0:
					e["pos"] = (e["pos"] as Vector2) + dir.normalized() * (85.0 + float(current_tier) * 14.0) * dt
				else:
					e["atk_cd"] = float(e.get("atk_cd", 0.5)) - dt
					if float(e["atk_cd"]) <= 0.0:
						e["atk_cd"] = 1.25
						if hero_dodge_t <= 0.0 and hero_barrier_t <= 0.0:
							hero_hp = maxf(0.0, hero_hp - (10.0 + float(current_tier) * 2.5))
							arena_vfx.append({"pos": hero_pos + Vector2(0, -24), "text": "-HP", "color": Color(1.0, 0.35, 0.35), "t": 0.7})
							if hero_hp <= 0.0:
								_finish_trial(false, "Pokonany podczas fali %d." % arena_wave_idx)
								return
			if alive_cnt == 0:
				progress_count = arena_wave_idx
				if progress_count >= target_count:
					_finish_trial(true, "Pokonano wszystkie %d fale przeciwników testowych!" % target_count)
				else:
					arena_wave_respite += dt
					if arena_wave_respite >= 2.2:
						arena_wave_respite = 0.0
						_spawn_combat_wave(arena_wave_idx + 1)

		"break-windows", "counter", "restraint", "core-windows", "ember-windows":
			arena_window_timer -= dt
			if arena_window_timer <= 0.0:
				arena_window_phase = (arena_window_phase + 1) % 3
				if arena_window_phase == 0:
					arena_window_timer = 1.3
					arena_window_open = false
				elif arena_window_phase == 1:
					arena_window_timer = 1.15
					arena_window_open = false
				else:
					arena_window_timer = 2.0
					arena_window_open = true
			if current_kind in ["core-windows", "ember-windows"]:
				hero_resource = maxf(0.0, hero_resource - 6.0 * dt)

		"core-band", "ember-band":
			hero_resource = maxf(0.0, hero_resource - (9.5 if current_kind == "core-band" else 10.5) * dt)
			var low_b := 25.0 if current_kind == "core-band" else 30.0
			var high_b := 65.0 if current_kind == "core-band" else 70.0
			if hero_resource >= low_b and hero_resource <= high_b and hero_moved_recently > 0.0:
				arena_band_seconds += dt
				progress_count = mini(target_count, int(floor(arena_band_seconds / (arena_band_goal / float(target_count)))))
				if arena_band_seconds >= arena_band_goal:
					_finish_trial(true, "Utrzymano stabilny poziom przez %.0f aktywnych sekund!" % arena_band_goal)
			elif hero_resource >= 100.0:
				_record_error("Przegrzanie ponad 100%!")

		"core-sequence":
			hero_resource = maxf(0.0, hero_resource - 5.0 * dt)
			if hero_resource >= 100.0:
				_record_error("Przegrzanie rdzenia!")

		"earth-rhythm":
			arena_window_timer -= dt
			if arena_window_timer <= 0.0:
				arena_window_timer = 2.2 - float(current_tier) * 0.2
				arena_entities.append({"type": "shock_ring", "pos": Vector2(610.0, ARENA_H * 0.5), "r": 24.0, "max_r": 620.0, "hit": false})
			var keep_e: Array = []
			for e_var: Variant in arena_entities:
				var e: Dictionary = e_var
				if str(e.get("type", "")) == "shock_ring":
					e["r"] = float(e["r"]) + (210.0 + float(current_tier) * 25.0) * dt
					var dist := hero_pos.distance_to(e["pos"] as Vector2)
					if not bool(e["hit"]) and absf(dist - float(e["r"])) < 22.0:
						e["hit"] = true
						if hero_dodge_t > 0.0:
							dodge_count += 1
							arena_vfx.append({"pos": hero_pos + Vector2(0, -28), "text": "✓ UNIK FALI!", "color": Color(0.48, 0.98, 0.72), "t": 0.9})
							if dodge_count >= dodge_target_count and progress_count >= target_count:
								_finish_trial(true, "Opanowano rytm ziemi (%d uników, %d kontrataków)!" % [dodge_count, progress_count])
						else:
							_record_error("Trafiony falą sejsmiczną!")
					if float(e["r"]) < float(e["max_r"]):
						keep_e.append(e)
				else:
					keep_e.append(e)
			arena_entities = keep_e

		"moving-shots":
			for e_var: Variant in arena_entities:
				var e: Dictionary = e_var
				if str(e.get("type", "")) != "moving_target" or not bool(e.get("alive", false)):
					continue
				var p: Vector2 = (e["pos"] as Vector2) + (e["vel"] as Vector2) * dt
				var v: Vector2 = e["vel"]
				if p.x < 240.0 or p.x > ARENA_W - 42.0:
					v.x = -v.x
				if p.y < 42.0 or p.y > ARENA_H - 42.0:
					v.y = -v.y
				e["pos"] = Vector2(clampf(p.x, 240.0, ARENA_W - 42.0), clampf(p.y, 42.0, ARENA_H - 42.0))
				e["vel"] = v

		"wind-route", "burden-route", "camp", "messenger":
			for e_var: Variant in arena_entities:
				var e: Dictionary = e_var
				var etype := str(e.get("type", ""))
				if etype == "hazard_orb":
					var p: Vector2 = (e["pos"] as Vector2) + (e["vel"] as Vector2) * dt
					var v: Vector2 = e["vel"]
					if p.y < 44.0 or p.y > ARENA_H - 44.0:
						v.y = -v.y
					e["pos"] = Vector2(p.x, clampf(p.y, 44.0, ARENA_H - 44.0))
					e["vel"] = v
					if hero_pos.distance_to(e["pos"] as Vector2) < float(e["r"]) + 16.0 and hero_dodge_t <= 0.0:
						if current_kind == "burden-route":
							hero_hp = maxf(0.0, hero_hp - 36.0 * dt)
							if hero_hp < 30.0:
								_finish_trial(false, "Zdrowie spadło poniżej 30% na trasie z obciążeniem!")
								return
						else:
							hero_dodge_t = 0.65
							_record_error("Wejście w strefę zagrożenia!")
				elif etype == "beacon" and not bool(e.get("done", false)):
					var need_num := progress_count + 1
					if int(e.get("num", 0)) == need_num and hero_pos.distance_to(e["pos"] as Vector2) < float(e["r"]) + 20.0:
						e["done"] = true
						progress_count += 1
						arena_vfx.append({"pos": e["pos"] as Vector2, "text": "✓ %d/%d" % [progress_count, target_count], "color": Color(0.52, 0.98, 0.72), "t": 0.9})
						if progress_count >= target_count:
							_finish_trial(true, "Ukończono trasę (%d/%d punktów)!" % [progress_count, target_count])

		"cover-windows":
			arena_window_timer -= dt
			if arena_window_timer <= 0.0:
				arena_window_phase = (arena_window_phase + 1) % 3
				arena_window_timer = 2.0 if arena_window_phase != 1 else 1.4
				arena_window_open = (arena_window_phase == 2) # 2 = red storm blast!
			if arena_window_phase == 2:
				var sheltered := false
				for pil: Rect2 in arena_pillars:
					if hero_pos.x < pil.position.x and absf(hero_pos.y - pil.get_center().y) < pil.size.y * 0.55:
						sheltered = true
						break
				if not sheltered and hero_dodge_t <= 0.0 and hero_barrier_t <= 0.0:
					hero_dodge_t = 0.8
					_record_error("Brak osłony przed falą burzy!")
			else:
				for e_var: Variant in arena_entities:
					var e: Dictionary = e_var
					if str(e.get("type", "")) == "glyph" and not bool(e.get("done", false)):
						if hero_pos.distance_to(e["pos"] as Vector2) < float(e["r"]) + 20.0:
							e["done"] = true
							progress_count += 1
							arena_vfx.append({"pos": e["pos"] as Vector2, "text": "✓ ZNAK %d/%d" % [progress_count, target_count], "color": Color(0.48, 0.92, 1.0), "t": 0.9})
							if progress_count >= target_count:
								_finish_trial(true, "Oznaczono wszystkie %d znaki w oknach osłony!" % target_count)

		"barrier-waves":
			arena_spawn_timer -= dt
			if arena_spawn_timer <= 0.0:
				arena_spawn_timer = 2.2 - float(current_tier) * 0.2
				arena_entities.append({
					"type": "wave_orb",
					"pos": Vector2(ARENA_W - 40.0, ARENA_H * 0.5 + randf_range(-110.0, 110.0)),
					"vel": Vector2(-175.0 - float(current_tier) * 28.0, 0.0),
					"r": 20.0,
				})
			var keep_b: Array = []
			for e_var: Variant in arena_entities:
				var e: Dictionary = e_var
				if str(e.get("type", "")) == "wave_orb":
					e["pos"] = (e["pos"] as Vector2) + (e["vel"] as Vector2) * dt
					var ep: Vector2 = e["pos"]
					if hero_pos.distance_to(ep) < (66.0 if hero_barrier_t > 0.0 else 32.0):
						progress_count += 1
						arena_vfx.append({"pos": ep, "text": "🛡 PRZECHWYCONO!", "color": Color(0.46, 0.94, 1.0), "t": 0.9})
						if progress_count >= target_count:
							_finish_trial(true, "Osłonięto relikt przed wszystkimi %d falami!" % target_count)
						continue
					if ep.x <= 152.0:
						_record_error("Fala uderzyła w Relikt Archiwum!")
						continue
				keep_b.append(e)
			arena_entities = keep_b

		"rescue-escort":
			var ward: Dictionary = {}
			for e_var: Variant in arena_entities:
				if str((e_var as Dictionary).get("type", "")) == "ward":
					ward = e_var
					break
			if not ward.is_empty():
				var wpos: Vector2 = ward["pos"]
				if hero_pos.distance_to(wpos) < 165.0 and hero_pos.distance_to(wpos) > 36.0:
					ward["pos"] = wpos + (hero_pos - wpos).normalized() * 140.0 * dt
				for cp_var: Variant in arena_entities:
					var cp: Dictionary = cp_var
					if str(cp.get("type", "")) == "checkpoint" and int(cp.get("idx", -1)) == int(ward.get("cp", 0)):
						if (ward["pos"] as Vector2).distance_to(cp["pos"] as Vector2) < 42.0:
							ward["cp"] = int(ward["cp"]) + 1
							arena_vfx.append({"pos": cp["pos"] as Vector2, "text": "✓ CHECKPOINT!", "color": Color(0.54, 0.98, 0.72), "t": 1.0})
							if int(ward["cp"]) >= 2:
								progress_count += 1
								if progress_count >= target_count:
									_finish_trial(true, "Ocalono wszystkich %d podopiecznych!" % target_count)
									return
								ward["pos"] = Vector2(110.0, ARENA_H * 0.5)
								ward["hp"] = 100.0
								ward["cp"] = 0
								_spawn_raiders(2)
			_step_raiders(dt, "ward")

		"retreat-defense":
			arena_band_seconds += dt
			arena_spawn_timer -= dt
			if arena_spawn_timer <= 0.0:
				arena_spawn_timer = 5.5
				_spawn_raiders(1 + (1 if current_tier >= 2 else 0))
			_step_raiders(dt, "anchor")
			progress_count = mini(target_count, int(floor(arena_band_seconds / (arena_band_goal / float(target_count)))))
			if arena_band_seconds >= arena_band_goal:
				_finish_trial(true, "Utrzymano wszystkie punkty odwrotu (>50% HP)!")

		"rescue-return":
			for e_var: Variant in arena_entities:
				var e: Dictionary = e_var
				var et := str(e.get("type", ""))
				if et == "ward_pick" and arena_retreat_step == 0 and hero_pos.distance_to(e["pos"] as Vector2) < 44.0:
					arena_retreat_step = 1
					arena_vfx.append({"pos": hero_pos + Vector2(0, -28), "text": "✓ ZABRANO! WRACAJ ZA OSŁONĘ!", "color": Color(1.0, 0.90, 0.44), "t": 1.2})
				elif et == "bait_enemy" and hero_pos.distance_to(e["pos"] as Vector2) < 46.0:
					_record_error("Dałeś się wciągnąć w pościg zamiast wrócić za osłonę!")
				elif et == "retreat_zone" and arena_retreat_step == 1 and hero_pos.distance_to(e["pos"] as Vector2) < 56.0:
					arena_retreat_step = 0
					progress_count += 1
					arena_vfx.append({"pos": e["pos"] as Vector2, "text": "✓ POWRÓT %d/%d!" % [progress_count, target_count], "color": Color(0.52, 0.98, 0.72), "t": 1.0})
					if progress_count >= target_count:
						_finish_trial(true, "Wykonano wszystkie %d kroki ratunku i odwrotu!" % target_count)

		"position":
			if arena_retreat_step == 1:
				for e_var: Variant in arena_entities:
					var e: Dictionary = e_var
					if str(e.get("type", "")) == "retreat_zone" and hero_pos.distance_to(e["pos"] as Vector2) < 58.0:
						arena_retreat_step = 0
						progress_count += 1
						arena_vfx.append({"pos": e["pos"] as Vector2, "text": "✓ ODWRÓT %d/%d!" % [progress_count, target_count], "color": Color(0.52, 0.98, 0.72), "t": 1.0})
						if progress_count >= target_count:
							_finish_trial(true, "Opanowano ustawienie flanki i odwrót (%d/%d)!" % [progress_count, target_count])

		"focus-cycles", "power-targets", "sustain-nodes":
			for e_var: Variant in arena_entities:
				var e: Dictionary = e_var
				if str(e.get("type", "")) == "focus_node":
					if not bool(e.get("done", false)) and hero_pos.distance_to(e["pos"] as Vector2) < float(e["r"]) + 24.0:
						e["charge"] = minf(100.0, float(e["charge"]) + 55.0 * dt)
						if float(e["charge"]) >= 100.0:
							e["done"] = true
							progress_count += 1
							arena_vfx.append({"pos": e["pos"] as Vector2, "text": "✦ WĘZEŁ %d/%d" % [progress_count, target_count], "color": Color(0.48, 0.92, 1.0), "t": 1.0})
							if progress_count >= target_count:
								_finish_trial(true, "Zsynchronizowano wszystkie %d węzły skupienia!" % target_count)

func _step_raiders(dt: float, protect_type: String) -> void:
	var target_obj: Dictionary = {}
	for p_var: Variant in arena_entities:
		if str((p_var as Dictionary).get("type", "")) == protect_type:
			target_obj = p_var
			break
	if target_obj.is_empty():
		return
	for e_var: Variant in arena_entities:
		var e: Dictionary = e_var
		if str(e.get("type", "")) != "raider" or not bool(e.get("alive", false)):
			continue
		var tpos: Vector2 = target_obj["pos"]
		var diff: Vector2 = tpos - (e["pos"] as Vector2)
		if diff.length() > 32.0:
			e["pos"] = (e["pos"] as Vector2) + diff.normalized() * (68.0 + float(current_tier) * 12.0) * dt
		else:
			e["atk_cd"] = float(e.get("atk_cd", 0.6)) - dt
			if float(e["atk_cd"]) <= 0.0:
				e["atk_cd"] = 1.4
				target_obj["hp"] = maxf(0.0, float(target_obj["hp"]) - 9.0)
				arena_vfx.append({"pos": tpos + Vector2(0, -24), "text": "-9 HP", "color": Color(1.0, 0.36, 0.36), "t": 0.8})
				if float(target_obj["hp"]) < 50.0:
					_finish_trial(false, "%s spadł poniżej 50%% HP!" % str(target_obj.get("label", "Cel")))
					return

func _check_projectile_hit(prj: Dictionary) -> bool:
	var ppos: Vector2 = prj["pos"]
	var skill_tag := str(prj.get("skill", "R"))
	for e_var: Variant in arena_entities:
		var e: Dictionary = e_var
		var et := str(e.get("type", ""))
		if et in ["beacon", "glyph", "relic", "ward", "checkpoint", "anchor", "flank_zone", "retreat_zone", "focus_node", "shock_ring", "hazard_orb", "ward_pick"]:
			continue
		if e.has("alive") and not bool(e["alive"]):
			continue
		if ppos.distance_to(e["pos"] as Vector2) > float(e.get("r", 22.0)) + 12.0:
			continue

		if et == "ordered_target":
			var expected_num := progress_count + 1
			if int(e.get("num", 0)) == expected_num:
				e["alive"] = false
				progress_count += 1
				arena_vfx.append({"pos": e["pos"] as Vector2, "text": "✓ #%d" % expected_num, "color": Color(0.24, 0.96, 0.94), "t": 0.9})
				if progress_count >= target_count:
					_finish_trial(true, "Trafiono wszystkie %d cele we właściwej kolejności!" % target_count)
			else:
				_record_error("Zła kolejność! Oczekiwano celu #%d" % expected_num)
			return true

		if et == "moving_target":
			e["alive"] = false
			progress_count += 1
			arena_vfx.append({"pos": e["pos"] as Vector2, "text": "✓ TRAFIONY %d/%d" % [progress_count, target_count], "color": Color(0.24, 0.96, 0.94), "t": 0.9})
			if progress_count >= target_count:
				_finish_trial(true, "Zestrzelono wszystkie %d ruchome cele!" % target_count)
			return true

		if et == "protected_unit" or et == "decoy_unit":
			_record_error("Trafiono %s!" % str(e.get("label", "cel chroniony")))
			return true

		if et == "valid_target":
			if skill_tag == "A1":
				e["marked"] = true
				arena_vfx.append({"pos": e["pos"] as Vector2, "text": "◎ OZNACZONY!", "color": Color(1.0, 0.90, 0.36), "t": 0.9})
			else:
				if bool(e.get("marked", false)):
					e["alive"] = false
					progress_count += 1
					arena_vfx.append({"pos": e["pos"] as Vector2, "text": "✓ ZALICZONE %d/%d" % [progress_count, target_count], "color": Color(0.52, 0.98, 0.72), "t": 0.9})
					if progress_count >= target_count:
						_finish_trial(true, "Oznaczono A1 i trafiono wszystkie %d właściwe cele!" % target_count)
				else:
					_record_error("Najpierw oznacz cel techniką A1 [1]!")
			return true

		if et in ["wave_enemy", "raider"]:
			var dmg := 26.0 if skill_tag == "R" else 44.0
			e["hp"] = maxf(0.0, float(e["hp"]) - dmg)
			arena_vfx.append({"pos": e["pos"] as Vector2, "text": "-%d" % int(dmg), "color": Color(1.0, 0.88, 0.42), "t": 0.7})
			if float(e["hp"]) <= 0.0:
				e["alive"] = false
			return true

		if et == "bait_enemy":
			_record_error("Zaangażowano pościg zamiast przerwać i wrócić za osłonę!")
			return true

		if et == "boss_dummy":
			_on_boss_dummy_hit(skill_tag, e["pos"] as Vector2)
			return true
	return false

func _on_boss_dummy_hit(skill_tag: String, pos: Vector2) -> void:
	match current_kind:
		"break-windows":
			if skill_tag == "B1" and arena_window_open:
				progress_count += 1
				arena_window_open = false
				arena_window_phase = 0
				arena_window_timer = 1.4
				arena_vfx.append({"pos": pos, "text": "⚡ PRZEŁAMANIE %d/%d!" % [progress_count, target_count], "color": Color(1.0, 0.84, 0.28), "t": 1.0})
				if progress_count >= target_count:
					_finish_trial(true, "Wykonano wszystkie %d skuteczne przełamania B1!" % target_count)
			else:
				_record_error("Użyj B1 [2] wyłącznie w otwartym złotym oknie!")

		"counter":
			if arena_window_open:
				progress_count += 1
				arena_window_open = false
				arena_window_phase = 0
				arena_window_timer = 1.3
				arena_vfx.append({"pos": pos, "text": "⚔ KONTRATAK %d/%d!" % [progress_count, target_count], "color": Color(1.0, 0.88, 0.34), "t": 1.0})
				if progress_count >= target_count:
					_finish_trial(true, "Wykonano wszystkie %d celne kontrataki!" % target_count)
			else:
				_record_error("Uderzenie poza oknem kontrataku!")

		"restraint":
			if arena_window_open:
				progress_count += 1
				arena_window_open = false
				arena_window_phase = 0
				arena_window_timer = 1.3
				arena_vfx.append({"pos": pos, "text": "✓ CZYSTY CIOS %d/%d" % [progress_count, target_count], "color": Color(0.52, 0.98, 0.72), "t": 1.0})
				if progress_count >= target_count:
					_finish_trial(true, "Wzorowa kontrola ciosu i wstrzemięźliwości (%d/%d)!" % [progress_count, target_count])
			elif arena_window_phase == 1:
				_record_error("Złamano powstrzymanie ciosu w czerwonym oknie!")

		"position":
			var in_flank := false
			for e_var: Variant in arena_entities:
				if str((e_var as Dictionary).get("type", "")) == "flank_zone":
					if hero_pos.distance_to((e_var as Dictionary)["pos"] as Vector2) < 62.0:
						in_flank = true
			if arena_retreat_step == 0 and in_flank:
				arena_retreat_step = 1
				arena_vfx.append({"pos": pos, "text": "✓ FLANKA! WYCOFAJ SIĘ!", "color": Color(1.0, 0.90, 0.42), "t": 1.1})
			else:
				_record_error("Uderzaj wyłącznie ze złotej strefy flanki!")

		"earth-rhythm":
			progress_count += 1
			arena_vfx.append({"pos": pos, "text": "✦ RYTM %d/%d" % [progress_count, target_count], "color": Color(0.52, 0.98, 0.68), "t": 0.9})
			if progress_count >= target_count and dodge_count >= dodge_target_count:
				_finish_trial(true, "Opanowano kamienny rytm ziemi!")

		"ki-budget":
			if skill_tag in ["A1", "B1", "C1"]:
				progress_count += 1
				arena_vfx.append({"pos": pos, "text": "✓ AKCJA %d/%d" % [progress_count, target_count], "color": Color(1.0, 0.84, 0.36), "t": 0.9})
				if progress_count >= target_count:
					_finish_trial(true, "Trafiono %d akcjami w limicie %.0f%% KI!" % [target_count, hero_ki_budget])

		"core-sequence":
			if skill_tag == "R":
				hero_resource = minf(105.0, hero_resource + 16.0)
				progress_count = mini(target_count, progress_count + 1)
				arena_vfx.append({"pos": pos, "text": "R %d/%d (+Ładunek)" % [progress_count, target_count], "color": Color(0.32, 0.96, 0.98), "t": 0.8})
			elif skill_tag == "C1" and hero_resource >= 25.0:
				hero_resource = maxf(0.0, hero_resource - 30.0)
				arena_discharge_done = mini(arena_discharge_goal, arena_discharge_done + 1)
				arena_vfx.append({"pos": pos, "text": "⚡ WYŁADOWANIE %d/%d!" % [arena_discharge_done, arena_discharge_goal], "color": Color(0.46, 1.0, 0.82), "t": 1.0})
			if progress_count >= target_count and arena_discharge_done >= arena_discharge_goal:
				_finish_trial(true, "Ukończono sekwencję R i wyładowań C1 bez przegrzania!")

		"core-band", "ember-band":
			hero_resource = minf(105.0, hero_resource + (14.0 if skill_tag == "R" else 22.0))
			arena_vfx.append({"pos": pos, "text": "+Zasób %.0f" % hero_resource, "color": Color(1.0, 0.84, 0.34), "t": 0.6})

		"core-windows", "ember-windows":
			if skill_tag == "R":
				hero_resource = minf(100.0, hero_resource + 22.0)
				arena_vfx.append({"pos": pos, "text": "+Zasób (%.0f)" % hero_resource, "color": Color(0.56, 0.94, 1.0), "t": 0.7})
			elif skill_tag == "C1":
				if arena_window_open and hero_resource >= 30.0:
					hero_resource = maxf(0.0, hero_resource - 30.0)
					progress_count += 1
					arena_window_open = false
					arena_window_phase = 0
					arena_window_timer = 1.4
					arena_vfx.append({"pos": pos, "text": "🔥 OKNO %d/%d!" % [progress_count, target_count], "color": Color(1.0, 0.72, 0.24), "t": 1.0})
					if progress_count >= target_count:
						_finish_trial(true, "Wykonano wszystkie %d celne wyładowania w oknach!" % target_count)
				else:
					_record_error("Użyj [3] wyłącznie w otwartym oknie z zasobem >= 30!")

func _aim_direction() -> Vector2:
	var best_pos := hero_pos + hero_facing * 120.0
	var best_d := 99999.0
	for e_var: Variant in arena_entities:
		var e: Dictionary = e_var
		var et := str(e.get("type", ""))
		if et in ["wave_enemy", "raider", "boss_dummy", "ordered_target", "moving_target", "valid_target"]:
			if e.has("alive") and not bool(e["alive"]):
				continue
			if et == "ordered_target" and int(e.get("num", 0)) != progress_count + 1:
				continue
			var d := hero_pos.distance_to(e["pos"] as Vector2)
			if d < best_d:
				best_d = d
				best_pos = e["pos"] as Vector2
	var delta := best_pos - hero_pos
	return delta.normalized() if delta.length() > 2.0 else Vector2.RIGHT

func perform_arena_attack() -> void:
	if not trial_active or trial_finished or current_mode != "arena" or hero_attack_cd > 0.0:
		return
	hero_attack_cd = 0.28
	var dir := _aim_direction()
	hero_facing = dir
	arena_projectiles.append({
		"owner": "hero",
		"skill": "R",
		"pos": hero_pos + dir * 20.0,
		"vel": dir * 560.0,
		"ttl": 1.6,
		"color": Color(1.0, 0.90, 0.44),
	})

func perform_arena_skill(idx: int) -> void:
	if not trial_active or trial_finished or current_mode != "arena" or idx < 0 or idx > 2:
		return
	if hero_skill_cd[idx] > 0.0:
		return
	var cost: float = [10.0, 12.0, 14.0][idx]
	if current_kind == "ki-budget":
		if hero_ki_spent + cost > hero_ki_budget:
			_record_error("Przekroczono budżet KI (%.0f%%)!" % hero_ki_budget)
			return
		hero_ki_spent += cost
	elif hero_ki < cost:
		arena_vfx.append({"pos": hero_pos + Vector2(0, -24), "text": "Brak KI", "color": Color(0.6, 0.7, 1.0), "t": 0.6})
		return
	hero_ki = maxf(0.0, hero_ki - cost)
	hero_skill_cd[idx] = [0.65, 0.9, 1.1][idx]
	var tag: String = ["A1", "B1", "C1"][idx]
	if tag == "B1" and current_kind in ["barrier-waves", "cover-windows", "combat-waves"]:
		hero_barrier_t = 1.6
		arena_vfx.append({"pos": hero_pos, "text": "🛡 TARCZA B1!", "color": Color(0.46, 0.92, 1.0), "t": 0.9})
	if tag == "C1" and current_kind in ["focus-cycles", "power-targets", "sustain-nodes"]:
		for e_var: Variant in arena_entities:
			var e: Dictionary = e_var
			if str(e.get("type", "")) == "focus_node" and not bool(e.get("done", false)):
				if hero_pos.distance_to(e["pos"] as Vector2) < float(e["r"]) + 42.0:
					e["charge"] = 100.0
	var dir := _aim_direction()
	hero_facing = dir
	arena_projectiles.append({
		"owner": "hero",
		"skill": tag,
		"pos": hero_pos + dir * 22.0,
		"vel": dir * 610.0,
		"ttl": 1.6,
		"color": [Color(0.46, 0.96, 1.0), Color(1.0, 0.82, 0.28), Color(1.0, 0.44, 0.24)][idx],
	})

func perform_arena_dodge() -> void:
	if not trial_active or trial_finished or current_mode != "arena" or hero_dodge_cd > 0.0:
		return
	hero_dodge_t = 0.45
	hero_dodge_cd = 0.85
	arena_vfx.append({"pos": hero_pos + Vector2(0, -24), "text": "💨 UNIK!", "color": Color(0.62, 0.96, 1.0), "t": 0.6})

func perform_arena_potion() -> void:
	if not trial_active or trial_finished or current_mode != "arena":
		return
	if current_kind == "ki-budget":
		_record_error("Mikstury są zakazane w próbie budżetu KI!")
		return
	if hero_potions <= 0:
		return
	hero_potions -= 1
	hero_hp = minf(hero_max_hp, hero_hp + 55.0)
	arena_vfx.append({"pos": hero_pos + Vector2(0, -28), "text": "+55 HP", "color": Color(0.48, 0.98, 0.64), "t": 0.9})

func _update_arena_meter_text() -> void:
	var extra := ""
	if current_kind in ["core-band", "ember-band"]:
		var low_b := 25 if current_kind == "core-band" else 30
		var high_b := 65 if current_kind == "core-band" else 70
		extra = "  |  Zasób: %.0f (pasmo %d–%d)  |  Utrzymano: %.1f/%.0fs" % [hero_resource, low_b, high_b, arena_band_seconds, arena_band_goal]
	elif current_kind in ["core-sequence", "core-windows", "ember-windows"]:
		extra = "  |  Zasób: %.0f/100" % hero_resource
	elif current_kind == "ki-budget":
		extra = "  |  Zużyty budżet KI: %.0f / %.0f%%" % [hero_ki_spent, hero_ki_budget]
	elif current_kind in ["break-windows", "counter", "restraint", "cover-windows"]:
		var st := "ZŁOTE OKNO — DZIAŁAJ!" if arena_window_open else ("CZERWONY SYGNAŁ — CZEKAJ!" if arena_window_phase == 1 else "Przygotowanie...")
		if current_kind == "cover-windows":
			st = "BURZA! SCHOWAJ SIĘ ZA FILAR!" if arena_window_phase == 2 else "BEZPIECZNIE — OZNACZ ZNAKI!"
		extra = "  |  Stan: %s" % st
	arena_meter_lbl.text = "HP: %.0f/%.0f  |  KI: %.0f/%.0f  |  Mikstury: %d%s" % [hero_hp, hero_max_hp, hero_ki, hero_max_ki, hero_potions, extra]

func _draw_arena_canvas() -> void:
	if arena_canvas == null:
		return
	var xf := _arena_to_screen_transform()
	var sc: float = float(xf["scale"])
	var off: Vector2 = xf["offset"]
	var theme: Dictionary = BIOME_THEME.get(current_race, BIOME_THEME["legend"])
	var floor_rect := Rect2(off, Vector2(ARENA_W, ARENA_H) * sc)
	arena_canvas.draw_rect(floor_rect, theme["floor"], true)
	arena_canvas.draw_rect(floor_rect, theme["trim"], false, 3.0)

	# Subtle tactical grid
	for gx: int in range(1, 10):
		var x := off.x + float(gx) * (ARENA_W / 10.0) * sc
		arena_canvas.draw_line(Vector2(x, off.y), Vector2(x, off.y + ARENA_H * sc), Color(1, 1, 1, 0.05), 1.0)
	for gy: int in range(1, 6):
		var y := off.y + float(gy) * (ARENA_H / 6.0) * sc
		arena_canvas.draw_line(Vector2(off.x, y), Vector2(off.x + ARENA_W * sc, y), Color(1, 1, 1, 0.05), 1.0)

	# Cover / LOS Pillars
	for pil: Rect2 in arena_pillars:
		var sr := Rect2(off + pil.position * sc, pil.size * sc)
		arena_canvas.draw_rect(sr, Color(0.24, 0.26, 0.32, 0.96), true)
		arena_canvas.draw_rect(sr, theme["trim"], false, 2.0)

	# Entities
	var font := MapStyle.body_font()
	for e_var: Variant in arena_entities:
		var e: Dictionary = e_var
		if e.has("alive") and not bool(e["alive"]):
			continue
		var et := str(e.get("type", ""))
		var sp := off + (e["pos"] as Vector2) * sc
		var rad := float(e.get("r", 22.0)) * sc
		if et == "shock_ring":
			arena_canvas.draw_arc(sp, rad, 0.0, TAU, 48, Color(1.0, 0.36, 0.24, 0.85), 4.0)
			continue
		var col: Color = theme["accent"]
		if et in ["wave_enemy", "raider", "hazard_orb", "wave_orb", "bait_enemy"]:
			col = Color(0.96, 0.30, 0.28, 0.92)
		elif et == "protected_unit":
			col = Color(0.32, 0.74, 1.0, 0.95)
		elif et == "decoy_unit":
			col = Color(0.94, 0.56, 0.20, 0.90)
		elif et == "boss_dummy":
			col = Color(0.36, 0.98, 0.54, 0.95) if arena_window_open else (Color(1.0, 0.28, 0.28, 0.95) if arena_window_phase == 1 else Color(0.76, 0.72, 0.64, 0.92))
		elif et in ["beacon", "glyph", "focus_node"]:
			col = Color(0.24, 0.52, 0.34, 0.45) if bool(e.get("done", false)) else Color(1.0, 0.88, 0.34, 0.92)
		elif et in ["retreat_zone", "checkpoint", "ward", "ward_pick"]:
			col = Color(0.34, 0.96, 0.68, 0.86)
		elif et == "flank_zone":
			col = Color(1.0, 0.82, 0.26, 0.75)

		arena_canvas.draw_circle(sp, rad, col)
		arena_canvas.draw_arc(sp, rad + 2.0, 0.0, TAU, 28, Color(1, 1, 1, 0.72), 2.0)
		if bool(e.get("marked", false)):
			arena_canvas.draw_arc(sp, rad + 8.0, 0.0, TAU, 24, Color(1.0, 0.92, 0.30), 3.0)
		var lbl := str(e.get("label", ""))
		if e.has("num"):
			lbl = "#%d" % int(e["num"])
		if not lbl.is_empty():
			arena_canvas.draw_string(font, sp + Vector2(-rad, -rad - 6.0), lbl, HORIZONTAL_ALIGNMENT_CENTER, rad * 2.2, 13, Color(1, 1, 1, 0.95))

	# Hero
	var hp_s := off + hero_pos * sc
	var h_col: Color = Color(0.54, 0.98, 1.0) if hero_dodge_t > 0.0 else Color(1.0, 0.92, 0.54)
	arena_canvas.draw_circle(hp_s, 18.0 * sc, h_col)
	arena_canvas.draw_arc(hp_s, 20.0 * sc, 0.0, TAU, 24, Color(1, 1, 1, 0.95), 2.5)
	if hero_barrier_t > 0.0:
		arena_canvas.draw_arc(hp_s, 36.0 * sc, 0.0, TAU, 32, Color(0.46, 0.94, 1.0, 0.90), 3.5)

	# Projectiles
	for pr_var: Variant in arena_projectiles:
		var pr: Dictionary = pr_var
		arena_canvas.draw_circle(off + (pr["pos"] as Vector2) * sc, 7.0 * sc, pr.get("color", Color.YELLOW))

	# Floating VFX
	for v_var: Variant in arena_vfx:
		var vd: Dictionary = v_var
		arena_canvas.draw_string(font, off + (vd["pos"] as Vector2) * sc, str(vd.get("text", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, vd.get("color", Color.WHITE))

# ==============================================================================
# MODES 2-5: INTERACTIVE CANONICAL PUZZLES / MIRRORS / SUPPLIES / WATER / MODULES
# ==============================================================================

func _setup_board_trial() -> void:
	var pbt: Variant = current_trial.get("puzzlesByTier", {})
	puzzle_list = []
	if pbt is Dictionary:
		var arr: Variant = (pbt as Dictionary).get(str(current_tier), [])
		if arr is Array:
			puzzle_list = (arr as Array).duplicate(true)
	puzzle_idx = 0
	selected_ids.clear()
	mirror_orientations.clear()
	mirror_trace_path.clear()
	mirror_status_text = ""

	if current_mode == "mirrors" and puzzle_list.size() > 0:
		var mboard: Dictionary = (puzzle_list[0] as Dictionary).get("mirrors", {})
		var mlist: Array = mboard.get("mirrors", [])
		for _i: int in range(mlist.size()):
			mirror_orientations.append("/")
		_update_mirror_trace()
	elif current_mode == "water" and puzzle_list.size() > 0:
		var alloc: Dictionary = (puzzle_list[0] as Dictionary).get("allocation", {})
		var tot := int(alloc.get("total", 4))
		water_a = tot / 2
		water_b = tot - water_a

	_rebuild_board_ui()

func _clear_board() -> void:
	for ch in board_vbox.get_children():
		ch.queue_free()

func _add_doc_cards(puzzle: Dictionary) -> void:
	var docs: Variant = puzzle.get("documents", [])
	if docs is Array:
		for d_var: Variant in (docs as Array):
			if not (d_var is Dictionary):
				continue
			var doc: Dictionary = d_var
			var card := PanelContainer.new()
			card.add_theme_stylebox_override("panel", ForgedUI.inset_card(Color(0.86, 0.70, 0.34, 0.78), Color(0.06, 0.055, 0.09, 0.96), 16, 12))
			board_vbox.add_child(card)
			var dv := VBoxContainer.new()
			dv.add_theme_constant_override("separation", 6)
			card.add_child(dv)
			var dt := Label.new()
			dt.text = "📜 %s" % str(doc.get("title", "Materiał"))
			dt.add_theme_font_override("font", MapStyle.font())
			dt.add_theme_font_size_override("font_size", 18)
			dt.add_theme_color_override("font_color", Color(1.0, 0.90, 0.56))
			dv.add_child(dt)
			var db := Label.new()
			db.text = str(doc.get("text", ""))
			db.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			db.add_theme_font_override("font", MapStyle.body_font())
			db.add_theme_font_size_override("font_size", 17)
			db.add_theme_color_override("font_color", Color(0.88, 0.92, 0.96))
			dv.add_child(db)

func _rebuild_board_ui() -> void:
	_clear_board()
	if puzzle_list.is_empty():
		_finish_trial(false, "Brak zdefiniowanych zadań planszowych.")
		return
	var p: Dictionary = puzzle_list[clampi(puzzle_idx, 0, puzzle_list.size() - 1)]

	var prompt_lbl := Label.new()
	prompt_lbl.text = str(p.get("prompt", ""))
	prompt_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_lbl.add_theme_font_override("font", MapStyle.font())
	prompt_lbl.add_theme_font_size_override("font_size", 21)
	prompt_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.66))
	board_vbox.add_child(prompt_lbl)

	_add_doc_cards(p)

	match current_mode:
		"mirrors":
			_build_mirrors_board_ui(p)
		"supplies", "modules":
			_build_multiselect_board_ui(p)
		"water":
			_build_water_board_ui(p)
		_:
			_build_choice_board_ui(p)

func _build_choice_board_ui(p: Dictionary) -> void:
	var opts: Variant = p.get("options", [])
	if opts is Array:
		for o_var: Variant in (opts as Array):
			if not (o_var is Dictionary):
				continue
			var o: Dictionary = o_var
			var oid := str(o.get("id", ""))
			var b := Button.new()
			b.text = str(o.get("label", ""))
			b.custom_minimum_size = Vector2(0.0, 56.0)
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ForgedUI.style_button(b, "slate", 18, 18.0, 10.0)
			b.pressed.connect(func() -> void: submit_board_choice(oid))
			board_vbox.add_child(b)

func submit_board_choice(choice_id: String) -> void:
	if not trial_active or trial_finished or puzzle_list.is_empty():
		return
	var p: Dictionary = puzzle_list[puzzle_idx]
	if choice_id == str(p.get("answer", "")):
		progress_count += 1
		puzzle_idx += 1
		if puzzle_idx >= puzzle_list.size():
			_finish_trial(true, "Wszystkie kroki (%d/%d) zweryfikowane poprawnie!" % [puzzle_list.size(), puzzle_list.size()])
		else:
			_rebuild_board_ui()
			_refresh_header_status()
	else:
		_record_error("Nieprawidłowa odpowiedź w kroku %d!" % (puzzle_idx + 1))

func _build_multiselect_board_ui(p: Dictionary) -> void:
	var is_mod := current_mode == "modules"
	var rule_d: Dictionary = p.get("modules", {}) if is_mod else p.get("pack", {})
	var req_count := int(rule_d.get("count", target_count))
	var budget := int(rule_d.get("budget", 10))
	var cur_energy := 0
	if is_mod:
		var mods_cat: Dictionary = world.racial_trials_engine.modules if (world != null and world.get("racial_trials_engine") != null) else {}
		for sid: String in selected_ids:
			var md: Variant = mods_cat.get(sid, null)
			if md is Dictionary:
				cur_energy += int((md as Dictionary).get("energy", 0))

	var info := Label.new()
	info.add_theme_font_override("font", MapStyle.body_font())
	info.add_theme_font_size_override("font_size", 18)
	info.add_theme_color_override("font_color", Color(0.54, 0.96, 1.0))
	info.text = ("Wybrano: %d/%d modułów  |  Energia: %d/%d" % [selected_ids.size(), req_count, cur_energy, budget]) if is_mod else ("Wybrano składników: %d/%d" % [selected_ids.size(), req_count])
	board_vbox.add_child(info)

	var opts: Variant = p.get("options", [])
	if opts is Array:
		for o_var: Variant in (opts as Array):
			if not (o_var is Dictionary):
				continue
			var o: Dictionary = o_var
			var oid := str(o.get("id", ""))
			var picked := selected_ids.has(oid)
			var b := Button.new()
			b.text = "%s %s" % ["☑" if picked else "☐", str(o.get("label", ""))]
			b.custom_minimum_size = Vector2(0.0, 52.0)
			ForgedUI.style_button(b, "gold" if picked else "slate", 18, 16.0, 8.0)
			b.pressed.connect(func() -> void:
				if selected_ids.has(oid):
					selected_ids.erase(oid)
				else:
					selected_ids.append(oid)
				_rebuild_board_ui()
			)
			board_vbox.add_child(b)

	var confirm := Button.new()
	confirm.text = "✓ ZATWIERDŹ ZESTAW"
	confirm.custom_minimum_size = Vector2(260.0, 56.0)
	ForgedUI.style_button(confirm, "gold", 20, 22.0, 10.0)
	confirm.pressed.connect(func() -> void: submit_multiselect(selected_ids))
	board_vbox.add_child(confirm)

func submit_multiselect(ids_arr: Array[String]) -> void:
	if not trial_active or trial_finished or puzzle_list.is_empty():
		return
	var p: Dictionary = puzzle_list[0]
	if current_mode == "supplies":
		var pack_d: Dictionary = p.get("pack", {})
		var sorted := ids_arr.duplicate()
		sorted.sort()
		var joined := ",".join(sorted)
		if sorted.size() == int(pack_d.get("count", 0)) and joined == str(p.get("answer", "")):
			progress_count = target_count
			_finish_trial(true, "Skompletowano idealny zestaw %d składników wyprawy!" % target_count)
		else:
			_record_error("Nieprawidłowy zestaw składników — sprawdź wymagane potrzeby!")
	elif current_mode == "modules":
		var rule_d: Dictionary = p.get("modules", {})
		var req_cnt := int(rule_d.get("count", 0))
		var budget := int(rule_d.get("budget", 10))
		var req_roles: Array = rule_d.get("required", [])
		var energy := 0
		var energy_map := {"mn-cooling": 4, "mn-optics": 4, "mn-shield": 4, "mn-precision": 3, "mn-scanner": 2, "mn-routing": 3}
		for mid: String in ids_arr:
			energy += int(energy_map.get(mid, 99))
		var roles_ok := true
		for role_var: Variant in req_roles:
			var rname := str(role_var)
			var found := false
			for mid2: String in ids_arr:
				var mroles: Array = MODULE_ROLES.get(mid2, [])
				if mroles.has(rname):
					found = true
					break
			if not found:
				roles_ok = false
				break
		if ids_arr.size() == req_cnt and energy <= budget and roles_ok:
			progress_count = target_count
			_finish_trial(true, "Układ %d modułów mieści się w budżecie (%d/%d energii) i spełnia wszystkie role!" % [req_cnt, energy, budget])
		else:
			_record_error("Układ nie spełnia wymagań ról lub budżetu energii (%d/%d)!" % [energy, budget])

func _build_water_board_ui(p: Dictionary) -> void:
	var alloc: Dictionary = p.get("allocation", {})
	var tot := int(alloc.get("total", 4))
	var demands: Array = alloc.get("demands", [1, 3])
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	board_vbox.add_child(row)

	var b_minus := Button.new()
	b_minus.text = "◀ −1 Brzeg / +1 Las"
	b_minus.custom_minimum_size = Vector2(210.0, 54.0)
	ForgedUI.style_button(b_minus, "slate", 18, 14.0, 8.0)
	b_minus.pressed.connect(func() -> void:
		if water_a > 0:
			water_a -= 1
			water_b = tot - water_a
			_rebuild_board_ui()
	)
	row.add_child(b_minus)

	var val_lbl := Label.new()
	val_lbl.text = "Brzeg: %d (min %d)   |   Las: %d (min %d)   [Suma: %d/%d]" % [water_a, int(demands[0]), water_b, int(demands[1]), water_a + water_b, tot]
	val_lbl.add_theme_font_override("font", MapStyle.font())
	val_lbl.add_theme_font_size_override("font_size", 19)
	val_lbl.add_theme_color_override("font_color", Color(0.48, 0.94, 1.0))
	row.add_child(val_lbl)

	var b_plus := Button.new()
	b_plus.text = "+1 Brzeg / −1 Las ▶"
	b_plus.custom_minimum_size = Vector2(210.0, 54.0)
	ForgedUI.style_button(b_plus, "slate", 18, 14.0, 8.0)
	b_plus.pressed.connect(func() -> void:
		if water_a < tot:
			water_a += 1
			water_b = tot - water_a
			_rebuild_board_ui()
	)
	row.add_child(b_plus)

	var b_ok := Button.new()
	b_ok.text = "💧 OTWÓRZ ŚLUZY I ROZDZIEL WODĘ"
	b_ok.custom_minimum_size = Vector2(310.0, 58.0)
	ForgedUI.style_button(b_ok, "gold", 19, 20.0, 10.0)
	b_ok.pressed.connect(func() -> void: submit_water_allocation(water_a, water_b))
	board_vbox.add_child(b_ok)

func submit_water_allocation(a: int, b: int) -> void:
	if not trial_active or trial_finished or puzzle_list.is_empty():
		return
	var alloc: Dictionary = (puzzle_list[0] as Dictionary).get("allocation", {})
	var tot := int(alloc.get("total", 4))
	var demands: Array = alloc.get("demands", [1, 3])
	if a >= 0 and b >= 0 and a + b == tot and a >= int(demands[0]) and b >= int(demands[1]):
		progress_count = target_count
		_finish_trial(true, "Sprawiedliwie rozdzielono %d jedn. wody (%d i %d)!" % [tot, a, b])
	else:
		_record_error("Podział %d/%d nie spełnia minimalnych potrzeb osad!" % [a, b])

func _build_mirrors_board_ui(p: Dictionary) -> void:
	var mboard: Dictionary = p.get("mirrors", {})
	var mlist: Array = mboard.get("mirrors", [])

	var ctrl_row := HBoxContainer.new()
	ctrl_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ctrl_row.add_theme_constant_override("separation", 12)
	board_vbox.add_child(ctrl_row)

	for i: int in range(mlist.size()):
		var pt: Dictionary = mlist[i]
		var bm := Button.new()
		bm.text = "Lustro #%d (%d,%d): [ %s ]" % [i + 1, int(pt["x"]), int(pt["y"]), mirror_orientations[i]]
		bm.custom_minimum_size = Vector2(190.0, 50.0)
		ForgedUI.style_button(bm, "slate", 17, 14.0, 8.0)
		var idx_copy := i
		bm.pressed.connect(func() -> void:
			mirror_orientations[idx_copy] = "\\" if mirror_orientations[idx_copy] == "/" else "/"
			_update_mirror_trace()
			_rebuild_board_ui()
		)
		ctrl_row.add_child(bm)

	mirror_canvas = Control.new()
	mirror_canvas.custom_minimum_size = Vector2(360.0, 320.0)
	mirror_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mirror_canvas.draw.connect(_draw_mirror_canvas)
	board_vbox.add_child(mirror_canvas)

	var st_lbl := Label.new()
	st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st_lbl.text = mirror_status_text
	st_lbl.add_theme_font_override("font", MapStyle.body_font())
	st_lbl.add_theme_font_size_override("font_size", 17)
	st_lbl.add_theme_color_override("font_color", Color(0.56, 0.94, 1.0))
	board_vbox.add_child(st_lbl)

	var b_fire := Button.new()
	b_fire.text = "⚡ URUCHOM PROMIEŃ"
	b_fire.custom_minimum_size = Vector2(260.0, 56.0)
	ForgedUI.style_button(b_fire, "gold", 20, 22.0, 10.0)
	b_fire.pressed.connect(func() -> void: submit_mirrors(mirror_orientations))
	board_vbox.add_child(b_fire)

func _trace_mirrors(orientations: Array[String]) -> Dictionary:
	if puzzle_list.is_empty():
		return {"passed": false, "outcome": "invalid", "path": []}
	var board: Dictionary = (puzzle_list[0] as Dictionary).get("mirrors", {})
	var sz := int(board.get("size", 8))
	var src: Dictionary = board.get("source", {"x": 0, "y": 6})
	var rcv: Dictionary = board.get("receiver", {"x": 0, "y": 3})
	var prot: Dictionary = board.get("protected", {"x": 2, "y": 7})
	var mirrors: Array = board.get("mirrors", [])
	var path: Array = [Vector2i(int(src["x"]), int(src["y"]))]
	var visited: Dictionary = {}
	var touched: Dictionary = {}
	var x := int(src["x"])
	var y := int(src["y"])
	var dx := 1
	var dy := 0
	for _step: int in range(sz * sz * 4):
		x += dx
		y += dy
		if x < 0 or y < 0 or x >= sz or y >= sz:
			return {"passed": false, "outcome": "outside", "path": path}
		path.append(Vector2i(x, y))
		if x == int(prot["x"]) and y == int(prot["y"]):
			return {"passed": false, "outcome": "protected", "path": path}
		if x == int(rcv["x"]) and y == int(rcv["y"]):
			return {"passed": touched.size() == mirrors.size(), "outcome": "receiver", "path": path}
		var vkey := "%d:%d:%d:%d" % [x, y, dx, dy]
		if visited.has(vkey):
			return {"passed": false, "outcome": "loop", "path": path}
		visited[vkey] = true
		for i: int in range(mirrors.size()):
			var m: Dictionary = mirrors[i]
			if int(m["x"]) == x and int(m["y"]) == y:
				touched[i] = true
				var ori := orientations[i] if i < orientations.size() else "/"
				var ndx := -dy if ori == "/" else dy
				var ndy := -dx if ori == "/" else dx
				dx = ndx
				dy = ndy
				break
	return {"passed": false, "outcome": "loop", "path": path}

func _update_mirror_trace() -> void:
	var res := _trace_mirrors(mirror_orientations)
	mirror_trace_path = res.get("path", [])
	var out := str(res.get("outcome", ""))
	if bool(res.get("passed", false)):
		mirror_status_text = "✦ Promień przechodzi przez WSZYSTKIE zwierciadła prosto do Odbiornika O!"
	elif out == "protected":
		mirror_status_text = "⚠ Uwaga: promień trafia w chroniony punkt (!)"
	elif out == "receiver":
		mirror_status_text = "⚠ Promień dociera do O, ale pomija część zwierciadeł!"
	else:
		mirror_status_text = "Podgląd trasy promienia (%s) — obróć zwierciadła." % out

func submit_mirrors(orientations: Array[String]) -> void:
	if not trial_active or trial_finished:
		return
	mirror_orientations = orientations.duplicate()
	var res := _trace_mirrors(mirror_orientations)
	if bool(res.get("passed", false)):
		progress_count = target_count
		_finish_trial(true, "Promień przeszedł przez wszystkie %d zwierciadła prosto do odbiornika!" % target_count)
	else:
		_record_error("Błędna trasa promienia (%s)!" % str(res.get("outcome", "")))

func _draw_mirror_canvas() -> void:
	if mirror_canvas == null or puzzle_list.is_empty():
		return
	var board: Dictionary = (puzzle_list[0] as Dictionary).get("mirrors", {})
	var sz := int(board.get("size", 8))
	var cell := minf((mirror_canvas.size.x - 40.0) / float(sz), (mirror_canvas.size.y - 20.0) / float(sz))
	var ox := (mirror_canvas.size.x - cell * float(sz)) * 0.5
	var oy := (mirror_canvas.size.y - cell * float(sz)) * 0.5
	var font := MapStyle.font()

	for gx: int in range(sz):
		for gy: int in range(sz):
			var r := Rect2(ox + float(gx) * cell, oy + float(gy) * cell, cell, cell)
			mirror_canvas.draw_rect(r, Color(0.08, 0.11, 0.17, 0.96), true)
			mirror_canvas.draw_rect(r, Color(0.32, 0.56, 0.72, 0.45), false, 1.2)

	# Ray trace preview
	if mirror_trace_path.size() >= 2:
		for k: int in range(mirror_trace_path.size() - 1):
			var a: Vector2i = mirror_trace_path[k]
			var b: Vector2i = mirror_trace_path[k + 1]
			var pa := Vector2(ox + (float(a.x) + 0.5) * cell, oy + (float(a.y) + 0.5) * cell)
			var pb := Vector2(ox + (float(b.x) + 0.5) * cell, oy + (float(b.y) + 0.5) * cell)
			mirror_canvas.draw_line(pa, pb, Color(0.38, 0.96, 1.0, 0.92), 3.5)

	var src: Dictionary = board.get("source", {})
	var rcv: Dictionary = board.get("receiver", {})
	var prot: Dictionary = board.get("protected", {})
	var markers := [
		[src, "Ź", Color(0.36, 0.98, 0.68)],
		[rcv, "O", Color(1.0, 0.88, 0.32)],
		[prot, "!", Color(1.0, 0.34, 0.34)],
	]
	for mk: Array in markers:
		var md: Dictionary = mk[0]
		var cx := ox + (float(int(md.get("x", 0))) + 0.5) * cell
		var cy := oy + (float(int(md.get("y", 0))) + 0.5) * cell
		mirror_canvas.draw_circle(Vector2(cx, cy), cell * 0.34, mk[2] as Color)
		mirror_canvas.draw_string(font, Vector2(cx - 8.0, cy + 7.0), str(mk[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.04, 0.05, 0.08))

	var mirrors: Array = board.get("mirrors", [])
	for i: int in range(mirrors.size()):
		var m: Dictionary = mirrors[i]
		var mx := ox + float(int(m["x"])) * cell
		var my := oy + float(int(m["y"])) * cell
		var ori := mirror_orientations[i] if i < mirror_orientations.size() else "/"
		if ori == "/":
			mirror_canvas.draw_line(Vector2(mx + 6.0, my + cell - 6.0), Vector2(mx + cell - 6.0, my + 6.0), Color(0.96, 0.98, 1.0), 4.5)
		else:
			mirror_canvas.draw_line(Vector2(mx + 6.0, my + 6.0), Vector2(mx + cell - 6.0, my + cell - 6.0), Color(0.96, 0.98, 1.0), 4.5)
