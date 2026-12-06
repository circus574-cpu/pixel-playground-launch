class_name PyraTitleScreen
extends Control
const Look := preload("res://scripts/look.gd")   # the look that can change with server updates (see look.gd)

signal city_started(city: PyraGame)

const CITY_PATH := "res://scenes/city.tscn"
const Characters := preload("res://scripts/characters.gd")
const KiLang := preload("res://scripts/ki_lang.gd")
const INTRO_VIDEO_PATHS := ["res://assets/branding/intro.ogv", "res://service_preview/pyra/assets/branding/intro.ogv"]
const INTRO_LAST_PATHS := ["res://assets/branding/intro-last.webp", "res://service_preview/pyra/assets/branding/intro-last.webp"]
const INTRO_SIZE := Vector2(1280.0, 720.0)
const INTRO_MAX_CROP := 0.10
const INTRO_SKIP_AFTER := 0.8

var loading := false
var city_instance: PyraGame
var start_button := Button.new()
var status := Label.new()
var powered := TextureRect.new()
var powered_caption := Label.new()
var version_label := Label.new()
var content := VBoxContainer.new()
var safe_root := Control.new()
var lang_pill: HBoxContainer
var active_pointer := -1
var mouse_armed := false
var gate_active := false
var overlay_active := false

var intro := TextureRect.new()
var floor_shade := TextureRect.new()
var menu_music := AudioStreamPlayer.new()

# OTA-capable owner intro film player (runs whenever the installed APK's boot.gd did NOT play intro.ogv!)
var intro_overlay: Control
var intro_video: VideoStreamPlayer
var intro_last_frame: TextureRect
var intro_skip_pill: PanelContainer
var intro_playing := false
var intro_waiting_tap := false
var intro_elapsed := 0.0

func _load_menu_stream() -> AudioStream:
	for p in [
		"res://service_preview/pyra/assets/audio/music/menu.mp3",
		"res://assets/audio/music/menu.mp3",
		"res://assets/audio/music/loading_theme.mp3",
		"res://assets/audio/music/loadings.mp3",
	]:
		if ResourceLoader.exists(p):
			var loaded := load(p)
			if loaded is AudioStream:
				return loaded
		if FileAccess.file_exists(p):
			var mp3 := AudioStreamMP3.new()
			mp3.data = FileAccess.get_file_as_bytes(p)
			mp3.loop = true
			return mp3
	return null

func start_menu_music() -> void:
	if intro_playing:
		return
	var vol := 0.35
	if FileAccess.file_exists("user://audio.json"):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://audio.json"))
		if v is Dictionary:
			vol = clampf(float((v as Dictionary).get("music", vol)), 0.0, 1.0)
	if vol <= 0.01:
		menu_music.stop()
		return
	if menu_music.stream == null:
		menu_music.stream = _load_menu_stream()
	if menu_music.stream is AudioStreamMP3:
		(menu_music.stream as AudioStreamMP3).loop = true
	menu_music.volume_db = linear_to_db(maxf(vol * 0.72, 0.0001))
	if menu_music.stream != null and not menu_music.playing:
		menu_music.play()

func stop_menu_music() -> void:
	if menu_music.playing:
		menu_music.stop()

func _intro_volume() -> float:
	var music := 0.35
	if FileAccess.file_exists("user://audio.json"):
		var value: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://audio.json"))
		if value is Dictionary:
			music = clampf(float((value as Dictionary).get("music", music)), 0.0, 1.0)
	return clampf(music * 1.6, 0.0, 1.0)

func _load_intro_stream() -> VideoStream:
	for p in INTRO_VIDEO_PATHS:
		if ResourceLoader.exists(p):
			var res := load(p)
			if res is VideoStream:
				return res as VideoStream
		if FileAccess.file_exists(p):
			var vs := VideoStreamTheora.new()
			vs.file = p
			return vs
	return null

func _load_intro_last_tex() -> Texture2D:
	for p in INTRO_LAST_PATHS:
		if ResourceLoader.exists(p):
			var res := load(p)
			if res is Texture2D:
				return res as Texture2D
		if FileAccess.file_exists(p):
			var bytes := FileAccess.get_file_as_bytes(p)
			if not bytes.is_empty():
				var img := Image.new()
				if img.load_webp_from_buffer(bytes) == OK:
					return ImageTexture.create_from_image(img)
	return null

static func _film_rect(area: Vector2) -> Rect2:
	var contain := minf(area.x / INTRO_SIZE.x, area.y / INTRO_SIZE.y)
	var cover := maxf(area.x / INTRO_SIZE.x, area.y / INTRO_SIZE.y)
	var factor := minf(cover, contain / (1.0 - INTRO_MAX_CROP))
	var film := INTRO_SIZE * factor
	var cut := maxf(0.0, film.y - area.y)
	return Rect2(Vector2((area.x - film.x) / 2.0, -cut * 0.8), film)

func _fit_intro_overlay() -> void:
	if intro_overlay == null or not is_instance_valid(intro_overlay):
		return
	var area := size
	if area.x <= 0.0 or area.y <= 0.0:
		return
	var rect := _film_rect(area)
	if intro_video != null:
		intro_video.position = rect.position
		intro_video.size = rect.size
	if intro_last_frame != null:
		intro_last_frame.position = rect.position
		intro_last_frame.size = rect.size

func _try_play_ota_intro() -> bool:
	var uargs := OS.get_cmdline_user_args()
	if DisplayServer.get_name() == "headless" or "--skip-intro" in uargs or "--fresh" in uargs or "--qa-output" in uargs:
		return false
	var stream := _load_intro_stream()
	if stream == null:
		return false
	Engine.set_meta("ki_intro_played", true)
	stop_menu_music()
	intro_overlay = Control.new()
	intro_overlay.name = "OwnerIntroOverlay"
	intro_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_overlay.clip_contents = true
	intro_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	intro_overlay.z_index = 250
	add_child(intro_overlay)

	var bg := ColorRect.new()
	bg.color = Color(0.051, 0.082, 0.125, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_overlay.add_child(bg)

	intro_last_frame = TextureRect.new()
	intro_last_frame.texture = _load_intro_last_tex()
	intro_last_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	intro_last_frame.stretch_mode = TextureRect.STRETCH_SCALE
	intro_last_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_last_frame.visible = false
	intro_overlay.add_child(intro_last_frame)

	intro_video = VideoStreamPlayer.new()
	intro_video.stream = stream
	intro_video.expand = true
	intro_video.volume_db = linear_to_db(maxf(0.0001, _intro_volume()))
	intro_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_video.finished.connect(_on_intro_video_finished)
	intro_overlay.add_child(intro_video)

	intro_skip_pill = PanelContainer.new()
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.03, 0.04, 0.08, 0.72)
	ps.border_color = Color(0.88, 0.72, 0.36, 0.75)
	ps.set_border_width_all(1)
	ps.set_corner_radius_all(16)
	ps.content_margin_left = 16
	ps.content_margin_right = 16
	ps.content_margin_top = 6
	ps.content_margin_bottom = 6
	intro_skip_pill.add_theme_stylebox_override("panel", ps)
	intro_skip_pill.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	intro_skip_pill.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	intro_skip_pill.grow_vertical = Control.GROW_DIRECTION_BEGIN
	intro_skip_pill.offset_right = -24
	intro_skip_pill.offset_bottom = -20
	intro_skip_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_skip_pill.visible = false
	var pl := Label.new()
	pl.text = "Dotknij, aby pominąć ›"
	pl.add_theme_font_size_override("font_size", 15)
	pl.add_theme_color_override("font_color", Color("f3e6c4"))
	intro_skip_pill.add_child(pl)
	intro_overlay.add_child(intro_skip_pill)

	intro_playing = true
	intro_waiting_tap = false
	intro_elapsed = 0.0
	_fit_intro_overlay()
	intro_video.play()
	return true

func _on_intro_video_finished() -> void:
	if not intro_playing:
		return
	intro_playing = false
	if intro_video != null:
		intro_video.stop()
		intro_video.visible = false
	if intro_skip_pill != null:
		intro_skip_pill.visible = false
	if intro_last_frame != null and intro_last_frame.texture != null:
		intro_last_frame.visible = true
		intro_waiting_tap = true
		start_menu_music()
	else:
		_finish_ota_intro()

func _finish_ota_intro() -> void:
	intro_playing = false
	intro_waiting_tap = false
	if intro_video != null and is_instance_valid(intro_video):
		intro_video.stop()
	if intro_overlay != null and is_instance_valid(intro_overlay):
		intro_overlay.queue_free()
	intro_overlay = null
	intro_video = null
	intro_last_frame = null
	intro_skip_pill = null
	start_menu_music()
	start_city.call_deferred()

class TitleAtmosphereFX extends Control:
	var t := 0.0
	var motes: Array[Dictionary] = []
	var cta_rect := Rect2()

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rng := RandomNumberGenerator.new()
		rng.seed = 20261202
		for i in 34:
			var kind := i % 3
			motes.append({
				"x": rng.randf(),
				"y": rng.randf(),
				"vx": rng.randf_range(-0.012, 0.014),
				"vy": rng.randf_range(0.022, 0.068),
				"sz": rng.randf_range(2.2, 6.4),
				"ph": rng.randf_range(0.0, TAU),
				"kind": kind,
			})

	func _process(delta: float) -> void:
		if not visible or DisplayServer.get_name() == "headless":
			return
		t += delta
		for m: Dictionary in motes:
			m["x"] = fposmod(float(m["x"]) + float(m["vx"]) * delta + 1.0, 1.0)
			m["y"] = fposmod(float(m["y"]) - float(m["vy"]) * delta + 1.0, 1.0)
			m["ph"] = float(m["ph"]) + delta * 2.4
		queue_redraw()

	func _draw() -> void:
		var s := size
		if s.x < 16.0 or s.y < 16.0:
			return
		# Subtle golden Ki light shaft & radial pulse behind primary CTA
		if cta_rect.has_area():
			var c := cta_rect.get_center()
			var pulse := 0.72 + 0.28 * sin(t * 2.6)
			for ring_i in 4:
				var frac := float(ring_i + 1) / 4.0
				var rx := cta_rect.size.x * (0.46 + frac * 0.26)
				var ry := cta_rect.size.y * (0.62 + frac * 0.55)
				var pts := PackedVector2Array()
				for k in 24:
					var a := TAU * float(k) / 24.0
					pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
				draw_colored_polygon(pts, Color(1.0, 0.74, 0.24, (0.095 * (1.0 - frac * 0.65)) * pulse))
			# Shimmering sweeping highlight line across CTA top/bottom frame
			var sweep := fposmod(t * 0.42, 1.4) - 0.2
			if sweep >= 0.0 and sweep <= 1.0:
				var sx := lerpf(cta_rect.position.x + 22.0, cta_rect.end.x - 22.0, sweep)
				var sa := sin(sweep * PI) * 0.55
				draw_line(Vector2(sx - 34.0, cta_rect.position.y + 2.0), Vector2(sx + 34.0, cta_rect.position.y + 2.0), Color(1.0, 0.94, 0.72, sa), 2.4, true)
				draw_line(Vector2(sx - 26.0, cta_rect.end.y - 2.0), Vector2(sx + 26.0, cta_rect.end.y - 2.0), Color(1.0, 0.86, 0.48, sa * 0.8), 2.0, true)

		# Rising golden embers, warm volcanic sparks & pale cyan Ki wisps
		for m: Dictionary in motes:
			var px := float(m["x"]) * s.x + sin(float(m["ph"]) * 0.9) * 14.0
			var py := float(m["y"]) * s.y
			var sz := float(m["sz"])
			var edge_fade := clampf(minf(py / (s.y * 0.22), (s.y - py) / (s.y * 0.14)), 0.0, 1.0)
			var tw := (0.45 + 0.55 * sin(float(m["ph"]) * 1.3)) * edge_fade
			if tw <= 0.02:
				continue
			var pos := Vector2(px, py)
			var kind := int(m["kind"])
			if kind == 0:
				draw_circle(pos, sz * 2.8, Color(1.0, 0.62, 0.16, 0.12 * tw))
				draw_circle(pos, sz * 1.4, Color(1.0, 0.82, 0.36, 0.28 * tw))
				draw_circle(pos, sz * 0.55, Color(1.0, 0.96, 0.78, 0.86 * tw))
			elif kind == 1:
				draw_circle(pos, sz * 3.0, Color(0.28, 0.84, 1.0, 0.10 * tw))
				draw_circle(pos, sz * 1.35, Color(0.55, 0.94, 1.0, 0.24 * tw))
				draw_circle(pos, sz * 0.50, Color(0.92, 0.99, 1.0, 0.78 * tw))
			else:
				draw_circle(pos, sz * 2.4, Color(1.0, 0.38, 0.10, 0.14 * tw))
				draw_circle(pos, sz * 0.65, Color(1.0, 0.78, 0.32, 0.72 * tw))

var _atmo_fx: TitleAtmosphereFX
var _ken_burns_t := 0.0

func _ready() -> void:
	get_tree().quit_on_go_back = false
	PyraSkin.install(get_tree())
	Look.install_letters(get_tree())
	menu_music.name = "MenuMusicPlayer"
	add_child(menu_music)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The owner's key art as a landscape composition (the game is landscape-only): it fills the whole screen.
	intro.texture = load("res://assets/branding/intro-wide.webp")
	intro.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	intro.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	intro.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	intro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(intro)
	var gradient := Gradient.new()
	gradient.set_color(0, Color(0.02, 0.032, 0.058, 0.0))
	gradient.set_color(1, Color(0.015, 0.022, 0.042, 0.92))
	var gradient_texture := GradientTexture2D.new()
	gradient_texture.gradient = gradient
	gradient_texture.fill_from = Vector2(0, 0)
	gradient_texture.fill_to = Vector2(0, 1)
	floor_shade.texture = gradient_texture
	floor_shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	floor_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(floor_shade)
	_atmo_fx = TitleAtmosphereFX.new()
	_atmo_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_atmo_fx)
	add_child(safe_root)
	safe_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe_root.add_child(content)
	content.add_theme_constant_override("separation", 12)
	content.alignment = BoxContainer.ALIGNMENT_END
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status.text = "✦  CZTERY ŚWIATY  ·  JEDNA LEGENDA  ✦"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 15)
	status.add_theme_color_override("font_color", Color("f6e4bc"))
	status.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.02, 0.96))
	status.add_theme_constant_override("outline_size", 6)
	content.add_child(status)
	start_button.text = "DOTKNIJ, ABY WEJŚĆ"
	start_button.custom_minimum_size = Vector2(400, 72)
	start_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	start_button.focus_mode = Control.FOCUS_NONE
	start_button.add_theme_font_override("font", Look.title_font())
	start_button.add_theme_font_size_override("font_size", 24)
	start_button.add_theme_color_override("font_color", Color("fff4d6"))
	PyraSkin.style_button(start_button)
	start_button.add_theme_stylebox_override("normal", PyraSkin.button_box("hover", 34.0, 12.0))   # the start button always shines
	start_button.pressed.connect(start_city)
	content.add_child(start_button)
	powered.texture = load("res://assets/branding/godot/logo-large-color-dark.svg")
	powered.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	powered.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	powered.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe_root.add_child(powered)
	powered_caption.text = "Powered by GODOT ENGINE"
	powered_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	powered_caption.add_theme_font_size_override("font_size", 14)
	powered_caption.add_theme_color_override("font_color", Color("d6e0dc"))
	powered_caption.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.02, 0.95))
	powered_caption.add_theme_constant_override("outline_size", 5)
	safe_root.add_child(powered_caption)
	version_label.text = "KI LEGENDS  " + shown_version()
	version_label.add_theme_font_size_override("font_size", 14)
	version_label.add_theme_color_override("font_color", Color("d6e0dc"))
	version_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.02, 0.95))
	version_label.add_theme_constant_override("outline_size", 5)
	version_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe_root.add_child(version_label)
	lang_pill = KiLang.make_toggle_pill(func() -> void: KiLang.apply_tree(self))
	safe_root.add_child(lang_pill)
	resized.connect(_layout)
	_layout()
	KiLang.apply_tree(self)
	_confirm_ota_core_healthy.call_deferred()
	if Engine.has_meta("ki_autostart"):
		Engine.remove_meta("ki_autostart")   # set by scripts/boot.gd after the entry film already played
		Engine.set_meta("ki_intro_played", true)
		start_menu_music.call_deferred()
		start_city.call_deferred()
	elif not Engine.has_meta("ki_intro_played") and _try_play_ota_intro():
		pass
	else:
		start_menu_music.call_deferred()

## Confirms the mounted OTA core-c101 pack in user://core.json once both host scripts (checked by boot.gd)
## and the modular isometric world entrypoint compile cleanly, preventing boot.gd from blacklisting healthy cores after 3 launches.
func _confirm_ota_core_healthy() -> void:
	var world_path := "res://service_preview/pyra/scripts/world.gd"
	if ResourceLoader.exists(world_path):
		var ws: Variant = load(world_path)
		if ws is GDScript and (ws as GDScript).can_instantiate():
			KiNet.core_ok()

static func _is_release_version(release: String) -> bool:
	var parts := release.split(".")
	if parts.size() < 2 or parts.size() > 3:
		return false
	for part in parts:
		if not part.is_valid_int():
			return false
	return parts[0].length() <= 3

static func mounted_core_version() -> String:
	var stamp_path := "res://service_preview/pyra/core_release.json"
	if not FileAccess.file_exists(stamp_path):
		return ""
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(stamp_path))
	if parsed is Dictionary:
		var ver := str((parsed as Dictionary).get("version", ""))
		if _is_release_version(ver):
			return ver
	return ""

## The version the player sees: 1.0/1.14.40 is the installed app; every release published on the server (1.2, 1.14.48, ...) is an update of the game
## that the app downloads by itself, and the number of the mounted/downloaded release replaces it. `manifest_text` is passed directly by tests.
static func shown_version(manifest_text: String = "") -> String:
	var app_version := str(ProjectSettings.get_setting("application/config/version", "1.0"))
	if manifest_text == "":
		var core_ver := mounted_core_version()
		if core_ver != "":
			return core_ver
		if FileAccess.file_exists(PyraContent.MANIFEST_PATH):
			manifest_text = FileAccess.get_file_as_string(PyraContent.MANIFEST_PATH)
	var parser := JSON.new()
	var value: Variant = parser.data if manifest_text != "" and parser.parse(manifest_text) == OK else null
	if value is Dictionary and (value as Dictionary).get("manifest") is Dictionary:
		var release := str(((value as Dictionary).manifest as Dictionary).get("version", ""))
		if _is_release_version(release):
			return release
	return app_version

func _layout() -> void:
	var area := Rect2(Vector2.ZERO, size)
	if OS.get_name() == "Android":
		var safe := DisplayServer.get_display_safe_area()
		if safe.has_area():
			area = (get_tree().root.get_screen_transform().affine_inverse() * Rect2(safe)).intersection(area)
	safe_root.position = area.position
	safe_root.size = area.size
	floor_shade.position = Vector2(0, size.y - 300)
	floor_shade.size = Vector2(size.x, 300)
	intro.pivot_offset = size * 0.5
	# Landscape: the start button sits bottom-centre, the engine credit in the bottom-right corner.
	powered.size = Vector2(120, 49)
	powered.position = Vector2(area.size.x - 136, area.size.y - 60)
	powered_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	powered_caption.position = Vector2(area.size.x - 336, powered.position.y - 22)
	powered_caption.size = Vector2(320, 20)
	version_label.position = Vector2(16, area.size.y - 30)
	version_label.size = Vector2(320, 20)
	if lang_pill != null:
		lang_pill.size = Vector2(96, 36)
		lang_pill.position = Vector2(area.size.x - 112, 16)
	content.size = Vector2(minf(560, area.size.x - 360), 124)
	content.position = Vector2((area.size.x - content.size.x) / 2, area.size.y - content.size.y - 26)
	if _atmo_fx != null:
		_atmo_fx.cta_rect = Rect2(
			area.position + content.position + Vector2((content.size.x - minf(400.0, content.size.x)) * 0.5, content.size.y - 72.0),
			Vector2(minf(400.0, content.size.x), 72.0)
		)
	_fit_intro_overlay()

func start_city() -> void:
	if loading or gate_active or overlay_active or intro_playing or intro_waiting_tap or is_instance_valid(city_instance):
		return
	if OS.has_feature("android") or not PyraContent.embedded() or Engine.has_meta("ki_service_required"):
		Engine.remove_meta("ki_service_required")
		run_gate()
		return
	choose_character()

## Android always enters through the authenticated server character selection.
func run_gate() -> void:
	gate_active = true
	start_button.disabled = true
	var gate := PyraGate.new()
	add_child(gate)
	await gate.run_boot()
	gate.queue_free()
	get_tree().quit()

## A device with several characters asks which one enters the game (also when a new character was begun and not finished: the old ones must stay reachable).
func choose_character() -> void:
	var roster := Characters.list()
	var no_active := not FileAccess.file_exists(Characters.ACTIVE)
	if "--fresh" in OS.get_cmdline_user_args() or roster.size() < 2 and not (roster.size() == 1 and no_active):
		begin_load()
		return
	overlay_active = true
	start_button.disabled = true
	var view = load("res://scripts/character_select.gd").new()
	view.setup(roster)
	add_child(view)
	view.picked.connect(func(id: String) -> void:
		overlay_active = false
		view.queue_free()
		Characters.activate(id)
		begin_load())
	view.new_character.connect(func() -> void:
		overlay_active = false
		view.queue_free()
		Characters.begin_new()
		begin_load())
	view.closed.connect(func() -> void:
		overlay_active = false
		view.queue_free()
		start_button.disabled = false)

func begin_load() -> void:
	active_pointer = -1
	mouse_armed = false
	loading = true
	start_button.disabled = true
	start_button.text = "ŁADOWANIE…"
	status.text = "Wczytywanie świata"
	var error := ResourceLoader.load_threaded_request(CITY_PATH)
	if error != OK:
		load_failed()

func load_failed() -> void:
	loading = false
	start_button.disabled = false
	start_button.text = "SPRÓBUJ PONOWNIE"
	status.text = "Nie udało się wczytać gry. Spróbuj ponownie."

func _process(delta: float) -> void:
	if DisplayServer.get_name() != "headless" and not intro_playing and not gate_active and not overlay_active:
		_ken_burns_t += delta
		var breathe := 1.022 + 0.020 * sin(_ken_burns_t * 0.22)
		intro.scale = Vector2(breathe, breathe)
		intro.position = Vector2(sin(_ken_burns_t * 0.16) * 10.0, cos(_ken_burns_t * 0.13) * 6.0)
	if intro_playing:
		intro_elapsed += delta
		if intro_skip_pill != null and intro_elapsed >= INTRO_SKIP_AFTER:
			intro_skip_pill.visible = true
	if not loading:
		return
	var state := ResourceLoader.load_threaded_get_status(CITY_PATH)
	if state == ResourceLoader.THREAD_LOAD_FAILED or state == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		load_failed()
	elif state == ResourceLoader.THREAD_LOAD_LOADED:
		var scene := ResourceLoader.load_threaded_get(CITY_PATH) as PackedScene
		if scene == null:
			load_failed()
			return
		loading = false
		city_instance = scene.instantiate()
		get_parent().add_child(city_instance)
		get_tree().current_scene = city_instance
		# No touch capture is passed to the city's joystick or action button.
		hide()
		set_process_input(false)
		set_process(false)
		city_started.emit(city_instance)
		queue_free()

func _input(event: InputEvent) -> void:
	if intro_playing or intro_waiting_tap:
		var pressed := false
		if event is InputEventScreenTouch:
			pressed = (event as InputEventScreenTouch).pressed
		elif event is InputEventMouseButton and (event as InputEventMouseButton).device != InputEvent.DEVICE_ID_EMULATION:
			pressed = (event as InputEventMouseButton).pressed
		elif event is InputEventKey:
			var k := event as InputEventKey
			pressed = k.pressed and not k.echo
		if pressed:
			if intro_waiting_tap or (intro_playing and intro_elapsed >= INTRO_SKIP_AFTER):
				_finish_ota_intro()
		if event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey:
			get_viewport().set_input_as_handled()
		return
	if gate_active or overlay_active:
		return
	if loading:
		if event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey:
			get_viewport().set_input_as_handled()
		return
	var hit := start_button.get_global_rect()
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled and active_pointer == -1 and hit.has_point(event.position):
			active_pointer = event.index
			get_viewport().set_input_as_handled()
		elif not event.pressed or event.canceled:
			if active_pointer == event.index:
				active_pointer = -1
				if not event.canceled and hit.has_point(event.position):
					start_city()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			mouse_armed = hit.has_point(event.position)
			if mouse_armed:
				get_viewport().set_input_as_handled()
		else:
			var activate := mouse_armed and hit.has_point(event.position)
			mouse_armed = false
			if activate:
				start_city()
				get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		start_city()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		active_pointer = -1
		mouse_armed = false
