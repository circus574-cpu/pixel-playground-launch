class_name IsoWorldActor
extends Node2D
## Animated character / NPC / Monster / Wildlife Animal for KI Legends 2D Isometric World.
## Supports all 47 Hero clips per race (4-hit attack combo, 9 skill-tree animations sk_A1..sk_C9,
## Ki-Mode transformation prefix="ki", dodge, guard, hit, death, respawn, victory, interact)
## and all 7 Monster clips (idle, walk, attack, skill, hit, death, respawn), plus crisp nameplates.

const DIRECTIONS := ["right", "down-right", "down", "down-left", "left", "up-left", "up", "up-right"]
const HERO_SCALE := 1.15
const ONE_SHOT_CLIPS := {
	"attack": true, "attack2": true, "attack3": true, "finisher": true,
	"skill": true, "skillb": true, "skillc": true,
	"sk_A1": true, "sk_A4": true, "sk_A9": true,
	"sk_B1": true, "sk_B4": true, "sk_B9": true,
	"sk_C1": true, "sk_C4": true, "sk_C9": true,
	"dodge": true, "guard": true, "hit": true, "hitheavy": true,
	"death": true, "respawn": true, "victory": true, "channel": true, "interact": true, "transform": true,
	"takeoff": true, "land": true, "heavy_strike": true, "ki_blast": true,
	"kiattack": true, "kiattack2": true, "kiskill": true, "kiskillb": true, "kiskillc": true,
	"kifinisher": true, "kidodge": true, "kiguard": true, "kihit": true, "kihitheavy": true,
	"kideath": true, "kirespawn": true, "kivictory": true, "kichannel": true, "kiinteract": true, "kitransform": true,
}

const CombatVfxRef := preload("res://scripts/combat_vfx.gd")

static var sheet_cache: Dictionary = {}
static var _ki_glow_tex: Texture2D = null
static var _ki_wisp_tex: Texture2D = null

const KI_CLIP_MAP := {
	"sk_A1": "kiskill",
	"sk_A4": "kiskill",
	"sk_A9": "kifinisher",
	"sk_B1": "kiskillb",
	"sk_B4": "kiskillb",
	"sk_B9": "kiguard",
	"sk_C1": "kiskillc",
	"sk_C4": "kiskillc",
	"sk_C9": "kiskillc",
	"attack3": "kiattack2",
}

const KI_PALETTE := {
	"legend":    {"main": Color(1.0, 0.56, 0.16), "edge": Color(1.0, 0.22, 0.06), "core": Color(1.0, 0.96, 0.78)},
	"planetary": {"main": Color(0.28, 0.96, 0.52), "edge": Color(0.96, 0.84, 0.22), "core": Color(0.90, 1.0, 0.84)},
	"sage":      {"main": Color(0.32, 0.86, 1.0),  "edge": Color(0.58, 0.44, 1.0), "core": Color(0.94, 0.98, 1.0)},
	"android":   {"main": Color(0.14, 0.96, 1.0),  "edge": Color(0.76, 0.30, 1.0), "core": Color(0.92, 0.99, 1.0)},
	"gm":        {"main": Color(0.38, 0.92, 1.0),  "edge": Color(1.0, 0.82, 0.28), "core": Color(0.98, 0.99, 1.0)},
}

const BOSS_AURA_PALETTE := {
	"pyrrhax":           {"main": Color(1.0, 0.42, 0.10), "edge": Color(0.95, 0.14, 0.04), "core": Color(1.0, 0.92, 0.62), "electric": false},
	"kharzul":           {"main": Color(1.0, 0.52, 0.16), "edge": Color(0.86, 0.16, 0.08), "core": Color(1.0, 0.90, 0.64), "electric": false},
	"ygdrasha":          {"main": Color(0.26, 0.96, 0.44), "edge": Color(0.10, 0.64, 0.26), "core": Color(0.86, 1.0, 0.74), "electric": false},
	"thorgar":           {"main": Color(1.0, 0.26, 0.16), "edge": Color(0.96, 0.62, 0.14), "core": Color(1.0, 0.88, 0.66), "electric": false},
	"aurelith":          {"main": Color(0.34, 0.88, 1.0), "edge": Color(1.0, 0.82, 0.30), "core": Color(0.94, 0.99, 1.0), "electric": false},
	"arcykaplan-pustki": {"main": Color(0.72, 0.26, 1.0), "edge": Color(0.96, 0.18, 0.74), "core": Color(0.96, 0.88, 1.0), "electric": true},
	"hydra-rdzen":              {"main": Color(0.14, 0.94, 1.0), "edge": Color(0.24, 0.42, 1.0), "core": Color(0.90, 0.99, 1.0), "electric": true},
	"arbiter-zero":             {"main": Color(0.18, 0.92, 1.0), "edge": Color(0.76, 0.26, 1.0), "core": Color(0.94, 0.99, 1.0), "electric": true},
	"hell-warrior-01-malphas":  {"main": Color(1.0, 0.44, 0.14), "edge": Color(0.86, 0.16, 0.08), "core": Color(1.0, 0.88, 0.52), "electric": false},
	"hell-warrior-02-amon":     {"main": Color(1.0, 0.24, 0.08), "edge": Color(0.72, 0.08, 0.04), "core": Color(1.0, 0.78, 0.42), "electric": false},
	"hell-warrior-03-nergal":   {"main": Color(0.96, 0.56, 0.12), "edge": Color(0.56, 0.74, 0.12), "core": Color(1.0, 0.92, 0.58), "electric": false},
	"hell-warrior-04-belial":   {"main": Color(0.96, 0.14, 0.26), "edge": Color(0.54, 0.04, 0.16), "core": Color(1.0, 0.78, 0.82), "electric": false},
	"hell-warrior-05-asmodeus": {"main": Color(1.0, 0.54, 0.12), "edge": Color(0.96, 0.18, 0.10), "core": Color(1.0, 0.94, 0.64), "electric": false},
	"hell-warrior-06-aeshma":   {"main": Color(0.98, 0.10, 0.14), "edge": Color(0.68, 0.04, 0.08), "core": Color(1.0, 0.72, 0.68), "electric": false},
	"hell-warrior-07-yama":     {"main": Color(0.98, 0.74, 0.18), "edge": Color(0.58, 0.18, 0.92), "core": Color(1.0, 0.95, 0.76), "electric": true},
	"hell-warrior-08-azazel":   {"main": Color(0.64, 0.22, 1.0), "edge": Color(0.92, 0.14, 0.58), "core": Color(0.94, 0.82, 1.0), "electric": true},
	"hell-warrior-09-abaddon":  {"main": Color(0.94, 0.16, 0.12), "edge": Color(0.38, 0.06, 0.26), "core": Color(1.0, 0.66, 0.48), "electric": true},
	"hell-warrior-10-samael":   {"main": Color(0.88, 0.14, 0.46), "edge": Color(0.46, 0.10, 0.98), "core": Color(1.0, 0.84, 0.96), "electric": true},
}

const GM_FLY_ALTITUDE := 82.0

var sprite := AnimatedSprite2D.new()
var label := Label.new()
var ki_aura_back: Node2D = null
var ki_aura_front: Node2D = null
var definition: Dictionary = {}
var frames := SpriteFrames.new()
var built: Dictionary = {}
var direction := "down"
var state := "idle"
var prefix := ""
var ki_mode_active := false
var ki_aura_alpha := 0.0
var ki_remaining_sec := 0.0
var ki_race := "legend"
var is_gm_avatar := false
var gm_flying := false
var gm_boost := false
var gm_fly_height := 0.0
var _gm_fly_t := 0.0
var _gm_bank_rad := 0.0
var _gm_bank_target := 0.0
var _base_sprite_pos := Vector2.ZERO
var _base_label_y := -140.0
var display := Vector2.ZERO
var one_shot_until := 0.0
var one_shot_clip := ""
var flash := 0.0
var shadow_scale := 1.0
var is_hero := false
var actor_kind := "hero" # "hero", "npc", "monster", "animal"
var quest_mark := ""
var role_title := ""
var monster_level := 0
var hp_ratio := 1.0
var is_elite := false
var is_boss := false
var boss_id := ""
var boss_phase := 1
var _boss_motion := false
var _boss_motion_time := 0.0
var _boss_action_duration := 0.0
var boss_shield_active := false
var weapon_glow_tier := 0
var is_locked_target := false
var status_flags: Dictionary = {}

func _ki_pal() -> Dictionary:
	if is_gm_avatar:
		return KI_PALETTE["gm"]
	return KI_PALETTE.get(ki_race, KI_PALETTE["legend"])

func _boss_pal() -> Dictionary:
	return BOSS_AURA_PALETTE.get(boss_id, BOSS_AURA_PALETTE["pyrrhax"])

static func _ensure_ki_textures() -> void:
	CombatVfxRef.ensure_shared_textures()
	_ki_glow_tex = CombatVfxRef._glow_tex
	_ki_wisp_tex = CombatVfxRef._wisp_tex

func setup(
	data: Dictionary,
	display_name: String = "",
	inside: bool = false,
	hero: bool = false,
	kind: String = "hero",
	level: int = 0,
	q_mark: String = "",
	role: String = "",
	elite: bool = false
) -> void:
	definition = data
	_boss_motion = bool(data.get("boss_motion", false))
	if not str(data.get("boss_id", "")).is_empty():
		boss_id = str(data.get("boss_id", ""))
	is_hero = hero
	actor_kind = kind
	monster_level = level
	quest_mark = q_mark
	role_title = role
	is_elite = elite
	if is_hero or is_boss:
		var add_mat := CanvasItemMaterial.new()
		add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		ki_aura_back = Node2D.new()
		ki_aura_back.z_index = -1
		ki_aura_back.material = add_mat
		ki_aura_back.draw.connect(_draw_ki_aura_back)
		add_child(ki_aura_back)
	add_child(sprite)
	if is_hero or is_boss:
		var add_mat_f := CanvasItemMaterial.new()
		add_mat_f.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		ki_aura_front = Node2D.new()
		ki_aura_front.z_index = 2
		ki_aura_front.material = add_mat_f
		ki_aura_front.draw.connect(_draw_ki_aura_front)
		add_child(ki_aura_front)
	add_child(label)
	if frames.has_animation("default"):
		frames.remove_animation("default")
	sprite.sprite_frames = frames
	var cell := float(data.get("cell", 0))
	if cell == 0.0:
		var first: Variant = data.clips.idle.directions.down[0]
		if first is Dictionary:
			cell = float((first as Dictionary).rect[2])
		elif first is Array:
			cell = float((first as Array)[2])
		else:
			cell = 200.0
	var factor := float(data.get("interiorScale", 1.0)) if inside else 1.0
	if hero:
		factor *= HERO_SCALE
	elif kind == "monster":
		factor *= 1.08
	display = Vector2(float(data["size"][0]), float(data["size"][1])) * factor
	shadow_scale = clampf(display.x / 120.0, 0.55, 2.25)
	sprite.scale = display / cell
	sprite.position = Vector2((0.5 - float(data.origin[0])) * display.x, (0.5 - float(data.origin[1])) * display.y)
	_base_sprite_pos = sprite.position
	if str(data.get("id", "")) == "hero-gm-3d":
		is_gm_avatar = true
		ki_race = "gm"
	if not display_name.is_empty():
		var full_text := display_name
		if kind == "monster" and level > 0:
			if is_boss:
				full_text = "☠ BOSS Poz.%d %s" % [level, display_name]
			else:
				full_text = ("★ Poz.%d %s" % [level, display_name]) if elite else ("Poz.%d %s" % [level, display_name])
		elif kind == "npc" and not role.is_empty():
			full_text = "%s\n<%s>" % [display_name, role]
		label.text = full_text
		_base_label_y = -display.y - (58.0 if is_boss else (52.0 if kind == "npc" and not role.is_empty() else (44.0 if elite else 36.0)))
		label.position = Vector2(-260, _base_label_y)
		label.size = Vector2(520, 58)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 28 if is_gm_avatar else (26 if is_boss else (24 if elite else (21 if kind != "hero" else 23))))
		var fcol := Color("ffe87a") if is_gm_avatar else Color("ffe8b8")
		if kind == "monster":
			fcol = Color("ff4838") if is_boss else (Color("ffd54a") if elite else (Color("ff7860") if level >= 10 else Color("ffbe78")))
		elif kind == "npc":
			fcol = Color("8ef6ff")
		elif kind == "animal":
			fcol = Color("a6f29b")
		label.add_theme_color_override("font_color", fcol)
		label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.02, 0.98))
		label.add_theme_constant_override("outline_size", 8)
	animate(Vector2.ZERO)
	queue_redraw()

func sheet(path: String) -> Texture2D:
	if not sheet_cache.has(path):
		if ResourceLoader.exists(path):
			var loaded := load(path)
			if loaded is Texture2D:
				sheet_cache[path] = loaded
				return loaded
		if FileAccess.file_exists(path):
			var bytes := FileAccess.get_file_as_bytes(path)
			if not bytes.is_empty():
				var img := Image.new()
				var err := ERR_CANT_OPEN
				if path.ends_with(".webp"):
					err = img.load_webp_from_buffer(bytes)
				elif path.ends_with(".png"):
					err = img.load_png_from_buffer(bytes)
				elif path.ends_with(".jpg") or path.ends_with(".jpeg"):
					err = img.load_jpg_from_buffer(bytes)
				if err == OK:
					sheet_cache[path] = ImageTexture.create_from_image(img)
	return sheet_cache.get(path, null)

func ensure_clip(clip_name: String) -> bool:
	if built.has(clip_name):
		return built[clip_name]
	var clips_dict: Dictionary = definition.get("clips", {})
	if not clips_dict.has(clip_name):
		built[clip_name] = false
		return false
	var clip: Dictionary = clips_dict[clip_name]
	var is_one_shot := ONE_SHOT_CLIPS.has(clip_name)
	for facing: String in clip.directions:
		var animation := clip_name + ":" + facing
		frames.add_animation(animation)
		var raw_list: Array = clip.directions[facing]
		var chosen_list: Array = raw_list
		var fps := float(clip.get("fps", 12.0))
		# Hero3D raw idle/kiidle frames 5..13 turn sideways/backwards; keep clean direction-locked breathing frames 0..3 ping-ponged!
		if is_hero and (clip_name == "idle" or clip_name == "kiidle") and raw_list.size() >= 16:
			chosen_list = [raw_list[0], raw_list[1], raw_list[2], raw_list[3], raw_list[2], raw_list[1]]
			fps = 5.5
		elif is_hero and (clip_name == "transform" or clip_name == "kitransform") and raw_list.size() >= 18:
			chosen_list = [raw_list[12], raw_list[13], raw_list[14], raw_list[15], raw_list[16], raw_list[17]]
			fps = 12.0
		frames.set_animation_speed(animation, fps)
		frames.set_animation_loop(animation, false if is_one_shot else bool(clip.get("loop", true)))
		for item: Variant in chosen_list:
			var atlas := AtlasTexture.new()
			if item is Dictionary:
				var d_item: Dictionary = item
				atlas.atlas = sheet(str(d_item.sheet))
				atlas.region = Rect2(float(d_item.rect[0]), float(d_item.rect[1]), float(d_item.rect[2]), float(d_item.rect[3]))
			elif item is Array:
				var a_item: Array = item
				atlas.atlas = sheet(str(clip.sheet))
				atlas.region = Rect2(float(a_item[0]), float(a_item[1]), float(a_item[2]), float(a_item[3]))
				atlas.margin = Rect2(float(a_item[4]), float(a_item[5]), float(a_item[6]), float(a_item[7]))
			frames.add_frame(animation, atlas)
	built[clip_name] = true
	return true

func face(vector: Vector2) -> void:
	if vector.length_squared() > 0.0004:
		direction = DIRECTIONS[posmod(roundi(vector.angle() / (PI / 4.0)), 8)]

func clip_for(wanted: String) -> String:
	if not prefix.is_empty():
		var candidate := prefix + wanted
		if ensure_clip(candidate):
			return candidate
		var mapped := str(KI_CLIP_MAP.get(wanted, ""))
		if not mapped.is_empty() and ensure_clip(mapped):
			return mapped
	if ensure_clip(wanted):
		return wanted
	if not prefix.is_empty() and ensure_clip(prefix + "idle"):
		return prefix + "idle"
	return "idle"

func play_clip(clip_name: String, force_restart: bool = false, speed_scale: float = 1.0) -> void:
	var clip_id := clip_for(clip_name)
	var clips_dict: Dictionary = definition.get("clips", {})
	if not clips_dict.has(clip_id):
		return
	var clip: Dictionary = clips_dict[clip_id]
	var animation := clip_id + ":" + direction
	if not frames.has_animation(animation):
		animation = clip_id + ":down"
	if not frames.has_animation(animation):
		return
	sprite.flip_h = direction in clip.get("mirrored", [])
	sprite.speed_scale = speed_scale
	if force_restart or sprite.animation != animation or not sprite.is_playing():
		sprite.play(animation)

func play_action(clip_name: String, fallback_clip: String = "attack", lock_sec: float = -1.0) -> float:
	var chosen := clip_name
	var has_ki_mapped := not prefix.is_empty() and not str(KI_CLIP_MAP.get(chosen, "")).is_empty() and ensure_clip(str(KI_CLIP_MAP.get(chosen, "")))
	if not has_ki_mapped and not ensure_clip(prefix + chosen) and not ensure_clip(chosen):
		chosen = fallback_clip
	var resolved := clip_for(chosen)
	var clips_dict: Dictionary = definition.get("clips", {})
	var dur := 0.55
	if clips_dict.has(resolved):
		var clip: Dictionary = clips_dict[resolved]
		var fps := maxf(float(clip.get("fps", 14.0)), 4.0)
		var fcnt := 8
		var dirs: Dictionary = clip.get("directions", {})
		if dirs.has(direction):
			fcnt = (dirs[direction] as Array).size()
		elif dirs.has("down"):
			fcnt = (dirs["down"] as Array).size()
		dur = clampf(float(fcnt) / fps, 0.25, 2.2)
	if lock_sec > 0.0:
		dur = lock_sec
	one_shot_clip = resolved
	one_shot_until = Time.get_ticks_msec() / 1000.0 + dur
	if _boss_motion:
		_boss_action_duration = dur
	play_clip(chosen, true, 1.0)
	if clip_name in ["hit", "hitheavy"]:
		flash = 0.22
	queue_redraw()
	return dur

func set_ki_mode(enabled: bool, duration_sec: float = 20.0) -> void:
	if enabled:
		ki_remaining_sec = maxf(duration_sec, 0.5)
		ki_aura_alpha = maxf(ki_aura_alpha, 0.25)
	else:
		ki_remaining_sec = 0.0
	if ki_mode_active == enabled:
		_queue_ki_redraw()
		return
	ki_mode_active = enabled
	prefix = "ki" if enabled else ""
	if enabled:
		play_action("transform", "channel")
	else:
		one_shot_until = 0.0
		animate(Vector2.ZERO, false)
	_queue_ki_redraw()

func set_ki_remaining(rem_sec: float) -> void:
	ki_remaining_sec = maxf(0.0, rem_sec)

func set_gm_flight(flying: bool, instant: bool = false) -> void:
	var was := gm_flying
	gm_flying = flying
	if instant:
		_gm_fly_t = 1.0 if flying else 0.0
		gm_fly_height = GM_FLY_ALTITUDE if flying else 0.0
	elif was != flying and is_gm_avatar:
		if flying:
			play_action("takeoff", "hover", 0.68)
		else:
			play_action("land", "idle", 0.56)
	if not flying:
		_gm_bank_target = 0.0
	_apply_gm_lift_visuals()
	_queue_ki_redraw()

func set_gm_boost(boosted: bool) -> void:
	gm_boost = boosted
	_queue_ki_redraw()

func get_gm_lift_px() -> float:
	if not is_gm_avatar or gm_fly_height <= 0.1:
		return 0.0
	var bob := 0.0
	if gm_flying and gm_fly_height > GM_FLY_ALTITUDE * 0.55:
		var t_s := Time.get_ticks_msec() / 1000.0
		var bob_amp := 5.5 if state == "glide" else 7.5
		bob = sin(t_s * (3.1 if state == "glide" else 2.2)) * bob_amp
	return maxf(0.0, gm_fly_height + bob)

func _apply_gm_lift_visuals() -> void:
	var lift := get_gm_lift_px()
	if _base_sprite_pos != Vector2.ZERO:
		sprite.position = Vector2(_base_sprite_pos.x, _base_sprite_pos.y - lift)
	if is_gm_avatar:
		sprite.rotation = _gm_bank_rad if lift > 6.0 else 0.0
		z_index = 12 if lift > 10.0 else 0
	if not label.text.is_empty():
		label.position.y = _base_label_y - lift

func _queue_ki_redraw() -> void:
	queue_redraw()
	if ki_aura_back != null:
		ki_aura_back.queue_redraw()
	if ki_aura_front != null:
		ki_aura_front.queue_redraw()

func animate(motion: Vector2, running: bool = false, stride_scale: float = 1.0) -> void:
	if quest_mark != "" or actor_kind == "monster":
		queue_redraw()
	if is_gm_avatar:
		if gm_flying and motion.length_squared() > 0.0004:
			var nx := clampf(motion.normalized().x, -1.0, 1.0)
			_gm_bank_target = nx * (0.095 if gm_boost else 0.055)
		else:
			_gm_bank_target = 0.0
	if Time.get_ticks_msec() / 1000.0 < one_shot_until:
		return
	var clips_dict: Dictionary = definition.get("clips", {})
	if is_gm_avatar and gm_flying:
		if motion.length_squared() > 0.0004:
			face(motion)
			state = "glide" if clips_dict.has("glide") else "hover"
			play_clip(state, false, maxf(stride_scale, 1.25 if gm_boost else 1.0))
		else:
			state = "hover" if clips_dict.has("hover") else "idle"
			play_clip(state, false, 1.0)
		return
	if motion.length_squared() > 0.0004:
		face(motion)
		state = "run" if running and (clips_dict.has(prefix + "run") or clips_dict.has("run")) else "walk"
		if not clips_dict.has(state) and not clips_dict.has(prefix + state):
			state = "idle"
		var eff_stride := stride_scale * (1.42 if (is_gm_avatar and gm_boost) else 1.0)
		play_clip(state, false, eff_stride)
	else:
		state = "idle"
		play_clip(state, false, 1.0)

static func _aura_hash(s: int) -> float:
	return fposmod(sin(float(s) * 12.9898 + 78.233) * 43758.5453, 1.0)

func _draw_actor_forked_arc(c: Node2D, p0: Vector2, p1: Vector2, mc: Color, cc: Color, ec: Color, width: float, alpha: float, seed_v: int) -> void:
	if alpha <= 0.02:
		return
	var diff := p1 - p0
	var length := diff.length()
	if length < 8.0:
		return
	var perp := diff.orthogonal().normalized()
	var segs := 6
	var pts := PackedVector2Array([p0])
	for s in range(1, segs):
		var frac := float(s) / float(segs)
		var env := sin(frac * PI)
		var jit := (_aura_hash(seed_v * 31 + s * 17) - 0.5) * minf(22.0, length * 0.28) * env
		pts.append(p0.lerp(p1, frac) + perp * jit)
	pts.append(p1)
	c.draw_polyline(pts, Color(ec.r, ec.g, ec.b, 0.36 * alpha), width * 2.8, true)
	c.draw_polyline(pts, Color(mc.r, mc.g, mc.b, 0.78 * alpha), width * 1.45, true)
	c.draw_polyline(pts, Color(cc.r, cc.g, cc.b, 0.96 * alpha), maxf(1.1, width * 0.62), true)
	# Two delicate crackling offshoot forks
	for bi in 2:
		var idx := clampi(2 + bi * 2, 1, pts.size() - 2)
		var bp0 := pts[idx]
		var b_dir := diff.normalized().rotated((0.55 if bi == 0 else -0.60) + (_aura_hash(seed_v * 59 + bi * 23) - 0.5) * 0.35)
		var blen := length * (0.28 + 0.16 * _aura_hash(seed_v * 71 + bi * 13))
		var bmid := bp0 + b_dir * (blen * 0.52) + b_dir.orthogonal() * ((_aura_hash(seed_v * 83 + bi * 7) - 0.5) * 8.0)
		var bp1 := bp0 + b_dir * blen
		var bpts := PackedVector2Array([bp0, bmid, bp1])
		c.draw_polyline(bpts, Color(mc.r, mc.g, mc.b, 0.62 * alpha), maxf(1.2, width * 0.85), true)
		c.draw_polyline(bpts, Color(cc.r, cc.g, cc.b, 0.86 * alpha), maxf(0.85, width * 0.42), true)

func _draw_boss_aura_back() -> void:
	_ensure_ki_textures()
	var c := ki_aura_back
	var pal := _boss_pal()
	var mc: Color = pal["main"]
	var ec: Color = pal["edge"]
	var cc: Color = pal["core"]
	var is_elec: bool = bool(pal.get("electric", false))
	var t_s := Time.get_ticks_msec() / 1000.0
	var ph_mult := 0.56 if boss_phase <= 1 else (0.92 if boss_phase == 2 else 1.24)
	var body_h := maxf(display.y * 0.98, 150.0)
	var pulse := 1.0 + sin(t_s * (3.2 + float(boss_phase) * 1.4)) * 0.08
	var sc := maxf(shadow_scale, 1.1)

	# 1. Elemental ground magic seal (rotating procedural rune + pulsing ring wave)
	var rune_r := (66.0 + float(boss_phase - 1) * 10.0) * sc * pulse
	if CombatVfxRef._rune_tex != null:
		c.draw_set_transform_matrix(Transform2D(0.0, Vector2(1.0, 0.40), 0.0, Vector2(0, -2)) * Transform2D(t_s * (0.55 + float(boss_phase) * 0.25), Vector2.ZERO))
		c.draw_texture_rect(CombatVfxRef._rune_tex, Rect2(-rune_r, -rune_r, rune_r * 2.0, rune_r * 2.0), false, Color(mc.r, mc.g, mc.b, clampf(0.42 * ph_mult, 0.0, 0.85)))
		c.draw_set_transform(Vector2.ZERO)
	if CombatVfxRef._ring_tex != null:
		var wph := fposmod(t_s * (0.55 + float(boss_phase) * 0.22), 1.0)
		var wr := (36.0 + wph * 68.0) * sc
		var wa := (1.0 - wph) * 0.50 * ph_mult
		c.draw_texture_rect(CombatVfxRef._ring_tex, Rect2(-wr, -2.0 - wr * 0.40, wr * 2.0, wr * 0.80), false, Color(ec.r, ec.g, ec.b, wa))

	# 2. Volumetric elemental backdrop halo framing the 3D boss silhouette
	if _ki_glow_tex != null:
		var rx := (84.0 + float(boss_phase - 1) * 14.0) * sc * pulse
		var ry := body_h * 0.78 * pulse
		c.draw_texture_rect(_ki_glow_tex, Rect2(-rx, -body_h * 0.48 - ry * 0.48, rx * 2.0, ry * 1.24), false, Color(ec.r, ec.g, ec.b, clampf(0.24 * ph_mult, 0.0, 0.46)))
		c.draw_texture_rect(_ki_glow_tex, Rect2(-rx * 0.65, -body_h * 0.46 - ry * 0.36, rx * 1.30, ry * 0.94), false, Color(mc.r, mc.g, mc.b, clampf(0.22 * ph_mult, 0.0, 0.40)))

	# 3. Rising elemental flame / spore / void wisps around boss perimeter
	if _ki_wisp_tex != null:
		var wcnt := 8 if boss_phase <= 1 else (14 if boss_phase == 2 else 20)
		for i in wcnt:
			var h0 := _aura_hash(i * 97 + 19)
			var h1 := _aura_hash(i * 193 + 43)
			var ph := fposmod(t_s * ((0.95 + float(boss_phase) * 0.35) + 0.55 * h0) + h1, 1.0)
			var side_s := -1.0 if i % 2 == 0 else 1.0
			var spread := (42.0 + 30.0 * h0) * (1.0 - ph * 0.14) * sc
			var wx := side_s * spread + sin(ph * 6.5 + float(i) * 1.4) * 8.0
			var wy := -8.0 - ph * body_h * 0.96
			var ww := (1.0 - ph * 0.42) * (24.0 + 16.0 * h1) * sc
			var wh := (1.0 - ph * 0.24) * (58.0 + 34.0 * h0)
			var wcol := ec.lerp(mc, ph * 0.70).lerp(cc, 0.16)
			wcol.a = sin(ph * PI) * clampf(0.46 * ph_mult, 0.0, 0.78)
			c.draw_texture_rect(_ki_wisp_tex, Rect2(wx - ww * 0.5, wy - wh * 0.75, ww, wh), false, wcol)

	# 4. Crackling forked lightning arcs for electric/void bosses AND any boss in Phase 3 Rage!
	if is_elec or boss_phase >= 3:
		var tick := int(t_s * 16.0)
		var lcnt := 5 if boss_phase >= 3 else (4 if boss_phase == 2 else 2)
		for li in lcnt:
			var side_l := -1.0 if li % 2 == 0 else 1.0
			var lh := _aura_hash(li * 83 + tick * 23)
			if lh < 0.22:
				continue
			var y0 := -12.0 - lh * body_h * 0.42
			var p0 := Vector2(side_l * (28.0 + lh * 18.0) * sc, y0)
			var p1 := Vector2(side_l * (22.0 + (1.0 - lh) * 20.0) * sc, y0 - 38.0 - lh * 34.0)
			_draw_actor_forked_arc(c, p0, p1, mc, cc, ec, 2.2, clampf(0.78 * ph_mult, 0.0, 0.96), li * 101 + tick * 37)

func _draw_boss_aura_front() -> void:
	_ensure_ki_textures()
	var c := ki_aura_front
	var pal := _boss_pal()
	var mc: Color = pal["main"]
	var ec: Color = pal["edge"]
	var cc: Color = pal["core"]
	var t_s := Time.get_ticks_msec() / 1000.0
	var ph_mult := 0.52 if boss_phase <= 1 else (0.90 if boss_phase == 2 else 1.22)
	var body_h := maxf(display.y * 0.98, 150.0)
	var sc := maxf(shadow_scale, 1.1)

	# Rising velocity streaks & ember flares outside boss silhouette
	var spark_cnt := 8 if boss_phase <= 1 else (14 if boss_phase == 2 else 18)
	for ei in spark_cnt:
		var side_e := -1.0 if ei % 2 == 0 else 1.0
		var h0 := _aura_hash(ei * 67 + 11)
		var h1 := _aura_hash(ei * 149 + 31)
		var ph := fposmod(t_s * ((0.90 + float(boss_phase) * 0.35) + 0.65 * h0) + h1, 1.0)
		var ex := side_e * (44.0 + 30.0 * h0) * sc + sin(t_s * 3.0 + float(ei)) * 6.0
		var ey := -10.0 - ph * body_h * 1.06
		var fade := sin(ph * PI) * clampf(0.68 * ph_mult, 0.0, 0.94)
		if CombatVfxRef._spark_tex != null and ei % 2 == 0:
			var slen := (18.0 + 16.0 * (1.0 - ph)) * (1.15 if boss_phase >= 3 else 0.9)
			c.draw_set_transform(Vector2(ex, ey), -PI * 0.5 + side_e * 0.14, Vector2.ONE)
			c.draw_texture_rect(CombatVfxRef._spark_tex, Rect2(-slen * 0.5, -4.0, slen, 8.0), false, Color(mc.r, mc.g, mc.b, fade * 0.85))
			c.draw_set_transform(Vector2.ZERO)
		elif CombatVfxRef._flare_tex != null:
			var fr := (8.0 + 6.0 * (1.0 - ph)) * sc * 0.72
			c.draw_texture_rect(CombatVfxRef._flare_tex, Rect2(ex - fr, ey - fr, fr * 2.0, fr * 2.0), false, Color(cc.r, cc.g, cc.b, fade * 0.78))

	# Additive hexagonal energy barrier dome when boss_shield_active!
	if boss_shield_active:
		var ctr := Vector2(0.0, -display.y * 0.46)
		var srad := maxf(display.x * 0.54, 64.0)
		var spulse := 1.0 + sin(t_s * 5.2) * 0.04
		var bc := Color(0.32, 0.92, 1.0) if boss_id in ["arbiter-zero", "hydra-rdzen", "aurelith"] else (Color(0.84, 0.42, 1.0) if boss_id == "arcykaplan-pustki" else Color(1.0, 0.64, 0.24))
		if _ki_glow_tex != null:
			c.draw_texture_rect(_ki_glow_tex, Rect2(ctr.x - srad * 1.25, ctr.y - srad * 1.25, srad * 2.5, srad * 2.5), false, Color(bc.r, bc.g, bc.b, 0.24))
		if CombatVfxRef._ring_tex != null:
			c.draw_texture_rect(CombatVfxRef._ring_tex, Rect2(ctr.x - srad * spulse, ctr.y - srad * spulse, srad * 2.0 * spulse, srad * 2.0 * spulse), false, Color(bc.r, bc.g, bc.b, 0.82))
		# Rotating faceted hex-grid rim
		for hi in 6:
			var ha := t_s * 0.9 + float(hi) * (TAU / 6.0)
			var hb := ha + TAU / 6.0
			var pa := ctr + Vector2(cos(ha), sin(ha)) * srad * 0.88 * spulse
			var pb := ctr + Vector2(cos(hb), sin(hb)) * srad * 0.88 * spulse
			c.draw_line(pa, pb, Color(bc.r, bc.g, bc.b, 0.52), 2.4, true)
			c.draw_line(pa, pb, Color(0.95, 0.99, 1.0, 0.72), 1.0, true)
		c.draw_arc(ctr, srad * spulse, 0.0, TAU, 44, Color(0.94, 0.99, 1.0, 0.76), 2.0, true)

func _draw_ki_aura_back() -> void:
	if is_boss:
		_draw_boss_aura_back()
		return
	var gm_vis := is_gm_avatar and is_hero
	var a := ki_aura_alpha
	if gm_vis:
		# Refined, dignified aura floor so the 3D GameMaster model stays razor-sharp (zero white washout)
		var gm_floor := 0.28 + (0.28 if (gm_flying or gm_fly_height > 4.0) else 0.0) + (0.24 if gm_boost else 0.0)
		a = maxf(a, clampf(gm_floor, 0.0, 0.92))
	var has_weapon_glow := is_hero and not gm_vis and weapon_glow_tier > 0
	if not is_hero or (a <= 0.01 and not has_weapon_glow):
		return
	_ensure_ki_textures()
	var c := ki_aura_back
	var t_s := Time.get_ticks_msec() / 1000.0
	var body_h := maxf(display.y * 1.04, 128.0)

	# Weapon Enhance (+4..+9) enchanted rune shimmer at hero feet even outside Ki-Mode!
	if has_weapon_glow and a <= 0.25:
		var wg_c := Color(0.32, 0.88, 1.0) if weapon_glow_tier == 1 else (Color(0.84, 0.40, 1.0) if weapon_glow_tier == 2 else Color(1.0, 0.84, 0.24))
		var wg_a := (0.28 + float(weapon_glow_tier) * 0.14) * (1.0 - a * 3.0)
		var wr := (38.0 + float(weapon_glow_tier) * 7.0) * shadow_scale
		if CombatVfxRef._rune_tex != null:
			c.draw_set_transform_matrix(Transform2D(0.0, Vector2(1.0, 0.38), 0.0, Vector2(0, -2)) * Transform2D(t_s * (0.7 + float(weapon_glow_tier) * 0.25), Vector2.ZERO))
			c.draw_texture_rect(CombatVfxRef._rune_tex, Rect2(-wr, -wr, wr * 2.0, wr * 2.0), false, Color(wg_c.r, wg_c.g, wg_c.b, wg_a))
			c.draw_set_transform(Vector2.ZERO)
		if _ki_glow_tex != null:
			c.draw_texture_rect(_ki_glow_tex, Rect2(-wr * 1.1, -body_h * 0.72, wr * 2.2, body_h * 0.86), false, Color(wg_c.r, wg_c.g, wg_c.b, wg_a * 0.30))
	if a <= 0.01:
		return

	var pal := _ki_pal()
	var mc: Color = pal["main"]
	var ec: Color = pal["edge"]
	var cc: Color = pal["core"]
	var lift := get_gm_lift_px()
	var fly_frac := clampf(lift / GM_FLY_ALTITUDE, 0.0, 1.0)
	var pulse := 1.0 + sin(t_s * (6.4 if gm_boost else 4.6)) * 0.07

	# 1. Ground isometric luminous Ki seal (procedural 12-glyph rune + expanding pulse ring)
	var g_scale := lerpf(1.0, 0.84, fly_frac) if gm_vis else 1.0
	var g_alpha := (0.68 if gm_vis else 1.0) * a
	if CombatVfxRef._rune_tex != null:
		var rr := 58.0 * shadow_scale * pulse * g_scale
		c.draw_set_transform_matrix(Transform2D(0.0, Vector2(1.0, 0.40), 0.0, Vector2(0, -2)) * Transform2D(t_s * (1.2 if gm_boost else 0.78), Vector2.ZERO))
		c.draw_texture_rect(CombatVfxRef._rune_tex, Rect2(-rr, -rr, rr * 2.0, rr * 2.0), false, Color(mc.r, mc.g, mc.b, 0.74 * g_alpha))
		c.draw_set_transform(Vector2.ZERO)
		var rr2 := 42.0 * shadow_scale * g_scale
		c.draw_set_transform_matrix(Transform2D(0.0, Vector2(1.0, 0.40), 0.0, Vector2(0, -2)) * Transform2D(-t_s * 1.35, Vector2.ZERO))
		c.draw_texture_rect(CombatVfxRef._rune_tex, Rect2(-rr2, -rr2, rr2 * 2.0, rr2 * 2.0), false, Color(cc.r, cc.g, cc.b, 0.44 * g_alpha))
		c.draw_set_transform(Vector2.ZERO)
	if CombatVfxRef._ring_tex != null:
		var wph := fposmod(t_s * (1.05 if gm_boost else 0.78), 1.0)
		var wr := (28.0 + wph * 66.0) * shadow_scale * g_scale
		c.draw_texture_rect(CombatVfxRef._ring_tex, Rect2(-wr, -2.0 - wr * 0.40, wr * 2.0, wr * 0.80), false, Color(ec.r, ec.g, ec.b, (1.0 - wph) * 0.56 * g_alpha))

	# 1B. GameMaster Airborne Levitation Updraft & Aerodynamic Celestial Wing-Plumes
	if gm_vis and fly_frac > 0.04:
		if _ki_glow_tex != null:
			var col_w := 26.0 * shadow_scale
			c.draw_texture_rect(_ki_glow_tex, Rect2(-col_w, -lift - 4.0, col_w * 2.0, lift + 6.0), false, Color(mc.r, mc.g, mc.b, 0.12 * fly_frac))
		for vi in 2:
			var vph := fposmod(t_s * (1.25 if gm_boost else 0.82) + float(vi) * 0.5, 1.0)
			var vy := -lerpf(6.0, lift + 4.0, vph)
			var vr := lerpf(44.0, 20.0, vph) * shadow_scale
			var va := sin(vph * PI) * 0.46 * fly_frac
			if CombatVfxRef._ring_tex != null:
				c.draw_texture_rect(CombatVfxRef._ring_tex, Rect2(-vr, vy - vr * 0.35, vr * 2.0, vr * 0.70), false, Color(mc.r, mc.g, mc.b, va))
		c.draw_set_transform(Vector2(0.0, -lift + 4.0), 0.0, Vector2(1.0, 0.34))
		c.draw_circle(Vector2.ZERO, 30.0 * shadow_scale * pulse, Color(mc.r, mc.g, mc.b, 0.10 * fly_frac))
		c.draw_arc(Vector2.ZERO, 32.0 * shadow_scale * pulse, 0.0, TAU, 40, Color(ec.r, ec.g, ec.b, 0.66 * fly_frac), 2.2, true)
		c.draw_arc(Vector2.ZERO, 22.0 * shadow_scale, 0.0, TAU, 32, Color(mc.r, mc.g, mc.b, 0.58 * fly_frac), 1.5, true)
		c.draw_set_transform(Vector2.ZERO)

		# Swept aerodynamic ethereal energy wing-plumes fanned behind shoulders (never covering white robes)
		var wing_w := (0.82 if gm_boost else (0.60 if state == "glide" else 0.36)) * fly_frac
		if _ki_wisp_tex != null and wing_w > 0.05:
			var shoulder_y := -lift - body_h * 0.56
			for side_s: float in [-1.0, 1.0]:
				for wi in 3:
					var spread_ang: float = side_s * (0.62 + float(wi) * 0.24 + sin(t_s * (5.2 if gm_boost else 3.0) + float(wi)) * 0.05)
					var plume_len := (72.0 + float(2 - wi) * 24.0) * (1.24 if gm_boost else 1.0) * shadow_scale * 0.70
					var plume_w := (22.0 - float(wi) * 3.5) * shadow_scale * 0.64
					var origin := Vector2(side_s * 24.0 * shadow_scale, shoulder_y + float(wi) * 9.0)
					c.draw_set_transform(origin, spread_ang + side_s * (0.38 if state == "glide" else 0.14), Vector2.ONE)
					var wcol := mc.lerp(ec, float(wi) * 0.42)
					wcol.a = (0.30 - float(wi) * 0.05) * wing_w
					c.draw_texture_rect(_ki_wisp_tex, Rect2(-plume_w * 0.5, -plume_len, plume_w, plume_len), false, wcol)
					c.draw_set_transform(Vector2.ZERO)

	# 2. Soft feathered halo envelope framing behind hero (very gentle for GM so white robes never wash out)
	if _ki_glow_tex != null:
		var rx := (74.0 if gm_vis else 92.0) * shadow_scale * pulse
		var ry := body_h * 0.90 * pulse
		var env_m := 0.28 if gm_vis else 1.0
		c.draw_texture_rect(_ki_glow_tex, Rect2(-rx, -lift - body_h * 0.54 - ry * 0.52, rx * 2.0, ry * 1.38), false, Color(ec.r, ec.g, ec.b, (0.36 if gm_boost else 0.28) * a * env_m))
		c.draw_texture_rect(_ki_glow_tex, Rect2(-rx * 0.68, -lift - body_h * 0.50 - ry * 0.42, rx * 1.36, ry * 1.10), false, Color(mc.r, mc.g, mc.b, (0.42 if gm_boost else 0.34) * a * env_m))

	# 3. 2-Layer rising anime Ki flame tongues around hero perimeter (outer elemental + inner hot core)
	if _ki_wisp_tex != null:
		var wisp_cnt := 8 if gm_vis else 20
		var wisp_a := 0.30 if gm_vis else 0.80
		for i in wisp_cnt:
			var h0 := _aura_hash(i * 97 + 13)
			var h1 := _aura_hash(i * 193 + 41)
			var ph := fposmod(t_s * ((1.80 if gm_boost else 1.30) + 0.70 * h0) + h1, 1.0)
			var side_sign := -1.0 if i % 2 == 0 else 1.0
			var spread := ((46.0 if gm_vis else 34.0) + 28.0 * h0) * (1.0 - ph * 0.16) * shadow_scale
			var wx := side_sign * spread + sin(ph * 7.8 + float(i) * 1.3) * 6.5
			var wy := -lift - 6.0 - ph * body_h * 1.12
			var ww := (1.0 - ph * 0.42) * (24.0 + 14.0 * h1) * shadow_scale
			var wh := (1.0 - ph * 0.24) * (62.0 + 32.0 * h0)
			var wcol := ec.lerp(mc, ph * 0.65)
			wcol.a = sin(ph * PI) * wisp_a * a
			c.draw_texture_rect(_ki_wisp_tex, Rect2(wx - ww * 0.5, wy - wh * 0.75, ww, wh), false, wcol)
			if not gm_vis and i % 2 == 0:
				c.draw_texture_rect(_ki_wisp_tex, Rect2(wx - ww * 0.28, wy - wh * 0.62, ww * 0.56, wh * 0.78), false, Color(cc.r, cc.g, cc.b, wcol.a * 0.52))

	# 4. Twin silky luminous Ki energy ribbons spiraling BEHIND the hero (smooth 36-point curves)
	var rib_mult := 0.90 if (ki_mode_active or gm_boost) else (0.54 if (gm_vis and gm_flying) else (0.34 if gm_vis else 1.0))
	for rib in 2:
		var pts := PackedVector2Array()
		var base_phase := float(rib) * PI + t_s * (4.6 if gm_boost else 3.0)
		for step in 36:
			var frac := float(step) / 35.0
			var ang := base_phase + frac * TAU * 1.15
			var rad := (48.0 - frac * 8.0 + sin(t_s * 3.8 + frac * 4.0) * 2.8) * shadow_scale
			var sx := cos(ang) * rad
			var sy := -lift - 10.0 - frac * body_h * 0.98 + sin(ang) * 6.5
			pts.append(Vector2(sx, sy))
		if pts.size() >= 2:
			c.draw_polyline(pts, Color(ec.r, ec.g, ec.b, 0.30 * a * rib_mult), 5.6, true)
			c.draw_polyline(pts, Color(mc.r, mc.g, mc.b, 0.58 * a * rib_mult), 2.6, true)
			c.draw_polyline(pts, Color(cc.r, cc.g, cc.b, 0.76 * a * rib_mult), 1.2, true)

	# 5. Crackling FORKED outer Ki lightning arcs ONLY for regular race Ki-Mode (NEVER cheap zig-zags on GameMaster!)
	if ki_mode_active and not gm_vis:
		var frame_tick := int(t_s * 18.0)
		var arc_cnt := 6 if ki_race == "android" else 4
		for li in arc_cnt:
			var side_l := -1.0 if li % 2 == 0 else 1.0
			var lh := _aura_hash(li * 73 + frame_tick * 19)
			if lh < 0.20:
				continue
			var y0 := -lift - 14.0 - lh * body_h * 0.56
			var p0 := Vector2(side_l * (42.0 + lh * 22.0) * shadow_scale, y0)
			var p1 := Vector2(side_l * (36.0 + (1.0 - lh) * 28.0) * shadow_scale, y0 - 44.0 - lh * 38.0)
			_draw_actor_forked_arc(c, p0, p1, mc, cc, ec, 2.3 if ki_race == "android" else 1.9, a, li * 97 + frame_tick * 41)

func _draw_ki_aura_front() -> void:
	if is_boss:
		_draw_boss_aura_front()
		return
	var gm_vis := is_gm_avatar and is_hero
	var a := ki_aura_alpha
	if gm_vis:
		var gm_floor := 0.26 + (0.26 if (gm_flying or gm_fly_height > 4.0) else 0.0) + (0.22 if gm_boost else 0.0)
		a = maxf(a, clampf(gm_floor, 0.0, 0.88))
	var has_weapon_glow := is_hero and not gm_vis and weapon_glow_tier > 0
	if not is_hero or (a <= 0.01 and not has_weapon_glow):
		return
	_ensure_ki_textures()
	var c := ki_aura_front
	var t_s := Time.get_ticks_msec() / 1000.0
	var body_h := maxf(display.y * 1.04, 128.0)

	# Enchanted weapon (+4..+9) rising star motes outside hero perimeter
	if has_weapon_glow and a <= 0.25:
		var wg_c := Color(0.32, 0.88, 1.0) if weapon_glow_tier == 1 else (Color(0.84, 0.40, 1.0) if weapon_glow_tier == 2 else Color(1.0, 0.86, 0.28))
		var m_cnt := 4 + weapon_glow_tier * 3
		for wi in m_cnt:
			var side_w := -1.0 if wi % 2 == 0 else 1.0
			var h0 := _aura_hash(wi * 53 + 17)
			var ph := fposmod(t_s * (0.75 + 0.55 * h0) + float(wi) * 0.27, 1.0)
			var wx := side_w * (32.0 + 18.0 * h0) * shadow_scale + sin(t_s * 3.0 + float(wi)) * 4.0
			var wy := -8.0 - ph * body_h * 0.92
			var wf := sin(ph * PI) * (0.45 + float(weapon_glow_tier) * 0.14)
			if CombatVfxRef._flare_tex != null:
				var fr := (6.0 + float(weapon_glow_tier) * 2.5) * (1.0 - ph * 0.4)
				c.draw_texture_rect(CombatVfxRef._flare_tex, Rect2(wx - fr, wy - fr, fr * 2.0, fr * 2.0), false, Color(wg_c.r, wg_c.g, wg_c.b, wf))
	if a <= 0.01:
		return

	var pal := _ki_pal()
	var mc: Color = pal["main"]
	var ec: Color = pal["edge"]
	var cc: Color = pal["core"]
	var lift := get_gm_lift_px()

	# Keep front layer strictly AROUND outer perimeter & beneath boots — hero silhouette always 100% crisp!
	c.draw_set_transform(Vector2(0, 2.0 - lift), 0.0, Vector2(1.0, 0.34))
	c.draw_arc(Vector2.ZERO, 38.0 * shadow_scale, 0.14, PI - 0.14, 24, Color(mc.r, mc.g, mc.b, 0.48 * a), 2.4, true)
	c.draw_set_transform(Vector2.ZERO)

	# Rising velocity spark streaks & celestial flare motes strictly outside torso width
	var spark_cnt := 16 if (gm_vis and (gm_flying or gm_boost)) else 14
	for ei in spark_cnt:
		var side_e := -1.0 if ei % 2 == 0 else 1.0
		var h0 := _aura_hash(ei * 61 + 7)
		var h1 := _aura_hash(ei * 139 + 29)
		var ph := fposmod(t_s * ((1.65 if gm_boost else 1.15) + 0.65 * h0) + h1, 1.0)
		var ex := side_e * (42.0 + 28.0 * h0) * shadow_scale + sin(t_s * 2.8 + float(ei)) * 5.5
		var ey := -lift * 0.45 - 8.0 - ph * (body_h * 1.15 + lift * 0.55)
		var fade := sin(ph * PI) * 0.84 * a
		if CombatVfxRef._spark_tex != null and ei % 2 == 0:
			var slen := (16.0 + 18.0 * (1.0 - ph)) * (1.2 if gm_boost else 1.0)
			c.draw_set_transform(Vector2(ex, ey), -PI * 0.5 + side_e * 0.10, Vector2.ONE)
			c.draw_texture_rect(CombatVfxRef._spark_tex, Rect2(-slen * 0.5, -3.5, slen, 7.0), false, Color(mc.r, mc.g, mc.b, fade * 0.85))
			c.draw_texture_rect(CombatVfxRef._spark_tex, Rect2(-slen * 0.35, -1.6, slen * 0.70, 3.2), false, Color(cc.r, cc.g, cc.b, fade))
			c.draw_set_transform(Vector2.ZERO)
		elif CombatVfxRef._flare_tex != null:
			var fr := (7.0 + 5.0 * (1.0 - ph)) * shadow_scale * 0.8
			c.draw_texture_rect(CombatVfxRef._flare_tex, Rect2(ex - fr, ey - fr, fr * 2.0, fr * 2.0), false, Color(cc.r, cc.g, cc.b, fade * 0.85))
		else:
			var er := (1.0 - ph) * 3.0 + 1.0
			c.draw_circle(Vector2(ex, ey), er + 1.5, Color(ec.r, ec.g, ec.b, 0.32 * fade))
			c.draw_circle(Vector2(ex, ey), er * 0.60, Color(cc.r, cc.g, cc.b, 0.88 * fade))

func _draw() -> void:
	# Grounded contact shadow + faction/aggro ring (shrinks & softens dynamically when GameMaster levitates!)
	var lift := get_gm_lift_px()
	var alt_frac := clampf(lift / GM_FLY_ALTITUDE, 0.0, 1.0)
	var sh_mult := lerpf(1.0, 0.60, alt_frac)
	var sh_alpha := lerpf(0.38, 0.22, alt_frac)
	draw_set_transform(Vector2(0, -2), 0.0, Vector2(1, 0.36))
	draw_circle(Vector2.ZERO, 24.0 * shadow_scale * sh_mult, Color(0.02, 0.01, 0.01, sh_alpha))
	if actor_kind == "monster":
		if is_boss:
			var bt := Time.get_ticks_msec() / 1000.0
			var bp_s := 1.0 + sin(bt * (4.0 + float(boss_phase) * 1.6)) * 0.08
			var bpal := _boss_pal()
			var bmc: Color = bpal["main"]
			var bec: Color = bpal["edge"]
			var phase_col := bmc if boss_phase <= 1 else (bmc.lerp(bec, 0.45) if boss_phase == 2 else Color(1.0, 0.18, 0.14, 0.98))
			draw_circle(Vector2.ZERO, 48.0 * shadow_scale * bp_s, Color(phase_col.r, phase_col.g, phase_col.b, 0.18))
			draw_arc(Vector2.ZERO, 46.0 * shadow_scale * bp_s, 0.0, TAU, 40, Color(1.0, 0.86, 0.32, 0.94), 4.0)
			draw_arc(Vector2.ZERO, 36.0 * shadow_scale, 0.0, TAU, 32, Color(phase_col.r, phase_col.g, phase_col.b, 0.95), 3.0)
			for seg in 6:
				var ba := bt * (1.2 + float(boss_phase) * 0.5) + float(seg) * (TAU / 6.0)
				draw_arc(Vector2.ZERO, 54.0 * shadow_scale, ba, ba + 0.45, 8, Color(1.0, 0.92, 0.52, 0.86), 2.6)
		elif is_elite:
			var et := Time.get_ticks_msec() / 1000.0
			var ep := 1.0 + sin(et * 4.5) * 0.08
			draw_circle(Vector2.ZERO, 36.0 * shadow_scale * ep, Color(1.0, 0.34, 0.12, 0.22))
			draw_arc(Vector2.ZERO, 34.0 * shadow_scale * ep, 0.0, TAU, 32, Color(1.0, 0.80, 0.24, 0.92), 3.4)
			draw_arc(Vector2.ZERO, 26.0 * shadow_scale, 0.0, TAU, 24, Color(1.0, 0.22, 0.14, 0.85), 2.4)
		else:
			draw_arc(Vector2.ZERO, 26.0 * shadow_scale, 0.0, TAU, 24, Color(1.0, 0.25, 0.15, 0.62), 2.4)
	elif actor_kind == "animal" and hp_ratio < 0.999:
		draw_arc(Vector2.ZERO, 22.0 * shadow_scale, 0.0, TAU, 22, Color(1.0, 0.62, 0.20, 0.72), 2.2)
	elif actor_kind == "npc":
		draw_arc(Vector2.ZERO, 24.0 * shadow_scale, 0.0, TAU, 24, Color(0.28, 0.88, 1.0, 0.58), 2.0)
	elif is_hero:
		if is_gm_avatar:
			var gmt := Time.get_ticks_msec() / 1000.0
			var gmp := 1.0 + sin(gmt * 4.2) * 0.07
			draw_arc(Vector2.ZERO, 34.0 * shadow_scale * gmp, 0.0, TAU, 36, Color(1.0, 0.86, 0.34, 0.92), 3.2)
			draw_arc(Vector2.ZERO, 25.0 * shadow_scale, 0.0, TAU, 28, Color(0.42, 0.94, 1.0, 0.86), 2.4)
		else:
			if weapon_glow_tier > 0:
				var wt := Time.get_ticks_msec() / 1000.0
				var wcol := Color(0.32, 0.86, 1.0, 0.88) if weapon_glow_tier == 1 else (Color(0.84, 0.42, 1.0, 0.92) if weapon_glow_tier == 2 else Color(1.0, 0.84, 0.28, 0.96))
				var wr := (31.0 + float(weapon_glow_tier) * 3.0 + sin(wt * 5.0) * 2.2) * shadow_scale
				draw_circle(Vector2.ZERO, wr, Color(wcol.r, wcol.g, wcol.b, 0.14 + float(weapon_glow_tier) * 0.04))
				draw_arc(Vector2.ZERO, wr, 0.0, TAU, 32, wcol, 2.4 + float(weapon_glow_tier) * 0.6)
			draw_arc(Vector2.ZERO, 26.0 * shadow_scale, 0.0, TAU, 28, Color(1.0, 0.82, 0.32, 0.80), 2.5)
	if is_locked_target:
		var lt := Time.get_ticks_msec() / 1000.0
		var lp := 1.0 + sin(lt * 7.0) * 0.08
		draw_arc(Vector2.ZERO, 42.0 * shadow_scale * lp, 0.0, TAU, 36, Color(1.0, 0.88, 0.24, 0.96), 4.0)
		draw_arc(Vector2.ZERO, 36.0 * shadow_scale, 0.0, TAU, 32, Color(1.0, 0.32, 0.16, 0.90), 2.4)
	draw_set_transform(Vector2.ZERO)

	# Monster & Damaged Wildlife Animal HP bar (gilded wider bar for named Elites)
	if actor_kind == "monster" or (actor_kind == "animal" and hp_ratio < 0.999):
		var bw := 104.0 if is_elite else (72.0 if actor_kind == "monster" else 58.0)
		var bh := 10.0 if is_elite else 8.0
		var bp := Vector2(-bw * 0.5, -display.y - (14.0 if is_elite else 10.0))
		if is_elite:
			draw_rect(Rect2(bp - Vector2(2, 2), Vector2(bw + 4, bh + 4)), Color(1.0, 0.78, 0.24, 0.96), false, 2.0)
		draw_rect(Rect2(bp - Vector2(1, 1), Vector2(bw + 2, bh + 2)), Color(0.04, 0.02, 0.02, 0.94))
		draw_rect(Rect2(bp, Vector2(bw * clampf(hp_ratio, 0.0, 1.0), bh)), Color(0.96, 0.28, 0.14, 0.98) if is_elite else (Color(0.94, 0.22, 0.16, 0.98) if actor_kind == "monster" else Color(1.0, 0.64, 0.20, 0.98)))
		if not status_flags.is_empty():
			var st_cols := {
				"burn": Color(1.0, 0.44, 0.12),
				"stun": Color(1.0, 0.92, 0.28),
				"slow": Color(0.44, 0.78, 1.0),
				"marked": Color(0.18, 0.96, 0.98),
				"seal": Color(0.76, 0.48, 1.0),
			}
			var sx := bp.x + 6.0
			var sy := bp.y - 9.0
			for sk in ["burn", "stun", "slow", "marked", "seal"]:
				if bool(status_flags.get(sk, false)):
					draw_circle(Vector2(sx, sy), 5.5, Color(0.04, 0.02, 0.04, 0.92))
					draw_circle(Vector2(sx, sy), 4.0, st_cols[sk] as Color)
					sx += 13.0

	# NPC Quest Marker (! or ?)
	if actor_kind == "npc" and not quest_mark.is_empty():
		var bob := sin(Time.get_ticks_msec() / 220.0) * 3.5
		var qp := Vector2(0.0, -display.y - 68.0 + bob)
		var qcol := Color(1.0, 0.84, 0.22) if quest_mark == "!" else Color(0.32, 0.92, 1.0)
		draw_circle(qp, 15.0, Color(0.06, 0.04, 0.05, 0.94))
		draw_arc(qp, 15.0, 0.0, TAU, 20, qcol, 2.4)
		var f := ThemeDB.fallback_font
		draw_string(f, qp + Vector2(-5.0, 7.0), quest_mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, qcol)

	# Monster Aggro Alert Badge (!) when spotting the hero
	if alert_t > 0.0:
		var ap := clampf(1.0 - alert_t / maxf(alert_dur, 0.1), 0.0, 1.0)
		var pop := 1.0 + sin(minf(ap * 4.5, 1.0) * PI) * 0.35
		var a_alpha := 1.0 if ap < 0.72 else clampf((1.0 - ap) / 0.28, 0.0, 1.0)
		var apos := Vector2(0.0, -display.y - 54.0 - ap * 18.0)
		var ar := 16.0 * pop
		draw_circle(apos, ar + 4.0, Color(1.0, 0.26, 0.12, 0.26 * a_alpha))
		draw_circle(apos, ar, Color(0.10, 0.03, 0.03, 0.94 * a_alpha))
		draw_arc(apos, ar, 0.0, TAU, 22, Color(1.0, 0.82, 0.26, 0.98 * a_alpha), 2.8, true)
		var af := ThemeDB.fallback_font
		draw_string_outline(af, apos + Vector2(-5.5, 8.0), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 5, Color(0.04, 0.01, 0.01, 0.95 * a_alpha))
		draw_string(af, apos + Vector2(-5.5, 8.0), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1.0, 0.92, 0.42, a_alpha))

	# Ballistic Parabolic RPG Combat Numbers (pop-in scale punch + crisp outline, zero boxes!)
	if not float_nums.is_empty():
		var nf := ThemeDB.fallback_font
		for fn: Dictionary in float_nums:
			var age: float = float(fn["age"])
			var dur: float = float(fn["dur"])
			var p: float = clampf(age / maxf(dur, 0.1), 0.0, 1.0)
			var alpha: float = 1.0 if p < 0.62 else clampf((1.0 - p) / 0.38, 0.0, 1.0)
			var txt: String = str(fn["text"])
			var col: Color = fn["col"] as Color
			var base_sz: int = int(fn["size"])
			var is_c: bool = bool(fn.get("crit", false))
			var pop_s := 1.0 + (0.34 if is_c else 0.18) * sin(minf(p / 0.18, 1.0) * PI)
			var fsz := maxi(16, int(round(float(base_sz) * pop_s)))
			var ox: float = float(fn["ox"]) + float(fn.get("vx", 0.0)) * age
			var vy: float = float(fn.get("vy", -115.0))
			var oy: float = -display.y - 56.0 + vy * age + 82.0 * age * age
			var tw := nf.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
			var pos := Vector2(ox - tw * 0.5, oy)
			draw_string_outline(nf, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, 9, Color(0.02, 0.01, 0.01, 0.95 * alpha))
			draw_string(nf, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(col.r, col.g, col.b, alpha))

var float_nums: Array[Dictionary] = []
var alert_t := 0.0
var alert_dur := 0.95
var hit_flash_t := 0.0
var hit_flash_dur := 0.14
var hit_flash_col := Color(1.85, 1.65, 1.45, 1.0)

func show_aggro_alert(duration: float = 0.95) -> void:
	alert_dur = maxf(duration, 0.25)
	alert_t = alert_dur
	queue_redraw()

func trigger_hit_flash(tint: Color = Color(1.85, 1.75, 1.55, 1.0), duration: float = 0.13) -> void:
	hit_flash_col = tint
	hit_flash_dur = maxf(duration, 0.05)
	hit_flash_t = hit_flash_dur
	sprite.modulate = hit_flash_col

func show_damage_number(msg: String, col: Color = Color(1.0, 0.88, 0.34), is_crit: bool = false) -> void:
	float_nums.append({
		"text": msg,
		"col": col,
		"size": 42 if is_crit else 33,
		"crit": is_crit,
		"ox": randf_range(-18.0, 18.0),
		"vx": randf_range(-38.0, 38.0),
		"vy": -148.0 if is_crit else -118.0,
		"age": 0.0,
		"dur": 1.15 if is_crit else 0.92,
	})
	if float_nums.size() > 6:
		float_nums.pop_front()
	queue_redraw()

var bubble_panel: PanelContainer
var bubble_lbl: Label
var bubble_ttl := 0.0
var bubble_max_ttl := 4.0

func _ensure_bubble() -> void:
	if bubble_panel != null:
		return
	bubble_panel = PanelContainer.new()
	bubble_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_panel.z_index = 25
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.035, 0.035, 0.058, 0.34)
	st.border_color = Color(0.92, 0.78, 0.44, 0.46)
	st.set_border_width_all(1)
	st.set_corner_radius_all(10)
	st.content_margin_left = 11
	st.content_margin_right = 11
	st.content_margin_top = 6
	st.content_margin_bottom = 6
	bubble_panel.add_theme_stylebox_override("panel", st)
	bubble_lbl = Label.new()
	bubble_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bubble_lbl.custom_minimum_size = Vector2(215.0, 0.0)
	bubble_lbl.add_theme_font_size_override("font_size", 18)
	bubble_lbl.add_theme_color_override("font_color", Color(1.0, 0.98, 0.90, 0.98))
	bubble_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	bubble_lbl.add_theme_constant_override("outline_size", 5)
	bubble_panel.add_child(bubble_lbl)
	bubble_panel.visible = false
	add_child(bubble_panel)

func _position_bubble() -> void:
	if bubble_panel == null or not bubble_panel.visible:
		return
	var bsz := bubble_panel.get_combined_minimum_size()
	var bw := maxf(bsz.x, 224.0)
	var bh := maxf(bsz.y, 38.0)
	bubble_panel.size = Vector2(bw, bh)
	var anchor_y := minf(_base_label_y, -display.y - 36.0) - get_gm_lift_px()
	var extra_gap := 48.0 if not quest_mark.is_empty() else 14.0
	bubble_panel.position = Vector2(-bw * 0.5, anchor_y - bh - extra_gap)

func show_bubble(msg: String, duration: float = 4.2) -> void:
	_ensure_bubble()
	bubble_lbl.text = msg
	bubble_panel.size = Vector2.ZERO
	bubble_panel.modulate = Color(1, 1, 1, 1)
	bubble_panel.visible = true
	_position_bubble()
	_position_bubble.call_deferred()
	bubble_ttl = duration
	bubble_max_ttl = duration

func hide_bubble() -> void:
	bubble_ttl = 0.0
	if bubble_panel != null:
		bubble_panel.visible = false

func _update_boss_motion(delta: float) -> void:
	_boss_motion_time += delta
	var pose := Vector2(0.0, -2.0 * (1.0 + sin(_boss_motion_time * 2.6)))
	var remaining := one_shot_until - Time.get_ticks_msec() / 1000.0
	if _boss_action_duration > 0.0 and remaining > 0.0:
		var progress := clampf(1.0 - remaining / _boss_action_duration, 0.0, 1.0)
		var pulse := sin(progress * PI)
		var angle := float(DIRECTIONS.find(direction)) * PI / 4.0
		var forward := Vector2.from_angle(angle)
		if one_shot_clip.begins_with("attack") or one_shot_clip.begins_with("skill"):
			pose += forward * (16.0 * pulse)
		elif one_shot_clip.begins_with("hit"):
			pose -= forward * (8.0 * pulse)
		elif one_shot_clip == "death":
			pose.y += 22.0 * progress
	elif state == "walk" or state == "run":
		pose.y -= 5.0 * absf(sin(_boss_motion_time * 8.0))
	sprite.offset = pose

func _process(delta: float) -> void:
	if _boss_motion:
		_update_boss_motion(delta)
	if hit_flash_t > 0.0:
		hit_flash_t = maxf(0.0, hit_flash_t - delta)
		var ht := clampf(hit_flash_t / maxf(hit_flash_dur, 0.01), 0.0, 1.0)
		sprite.modulate = Color.WHITE.lerp(hit_flash_col, ht) if hit_flash_t > 0.0 else Color.WHITE
	elif flash > 0.0:
		flash = maxf(0.0, flash - delta)
		sprite.modulate = Color(1.55, 0.75, 0.70, 1.0) if flash > 0.0 else Color.WHITE
	if alert_t > 0.0:
		alert_t = maxf(0.0, alert_t - delta)
		queue_redraw()
	if is_gm_avatar:
		var want_t := 1.0 if gm_flying else 0.0
		var t_rate := 1.65 if gm_flying else 2.05
		_gm_fly_t = move_toward(_gm_fly_t, want_t, delta * t_rate)
		var eased_t := _gm_fly_t * _gm_fly_t * (3.0 - 2.0 * _gm_fly_t)
		gm_fly_height = GM_FLY_ALTITUDE * eased_t
		_gm_bank_rad = lerpf(_gm_bank_rad, _gm_bank_target, clampf(delta * 7.5, 0.0, 1.0))
		_apply_gm_lift_visuals()
		_queue_ki_redraw()
	if is_hero and (ki_mode_active or ki_aura_alpha > 0.005):
		var target_a := 1.0 if ki_mode_active else 0.0
		if ki_mode_active and ki_remaining_sec > 0.0 and ki_remaining_sec < 1.2:
			target_a = clampf(ki_remaining_sec / 1.2, 0.15, 1.0)
		var rate := 3.4 if target_a > ki_aura_alpha else 2.2
		ki_aura_alpha = move_toward(ki_aura_alpha, target_a, delta * rate)
		if ki_aura_back != null:
			ki_aura_back.queue_redraw()
		if ki_aura_front != null:
			ki_aura_front.queue_redraw()
	elif (is_boss and visible) or (is_hero and weapon_glow_tier > 0):
		if ki_aura_back != null:
			ki_aura_back.queue_redraw()
		if ki_aura_front != null:
			ki_aura_front.queue_redraw()
	if not float_nums.is_empty():
		var alive_nums: Array[Dictionary] = []
		for fn: Dictionary in float_nums:
			fn["age"] = float(fn["age"]) + delta
			if float(fn["age"]) < float(fn["dur"]):
				alive_nums.append(fn)
		float_nums = alive_nums
		queue_redraw()
	if bubble_ttl > 0.0 and bubble_panel != null and bubble_panel.visible:
		bubble_ttl -= delta
		if bubble_ttl <= 0.0:
			bubble_panel.visible = false
		elif bubble_ttl < 0.55:
			bubble_panel.modulate.a = clampf(bubble_ttl / 0.55, 0.0, 1.0)
