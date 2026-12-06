extends Control
## Living Atmospheric World Layer:
## Drifting FBM cloud shadows, 4-phase Time-of-Day cycle ([T]: Dzień / Złota Godzina / Zmierzch / Noc),
## rich biome-specific weather particles (Pyra ash & glowing embers, Verdantia golden fireflies & leaves,
## Aetheria sakura petals & snow flurries, Nexus-9 holographic rain & cyan sparks), plus drifting sky birds/wisps!

const AmbientFXRef := preload("res://scripts/ambient_fx.gd")

const TIME_MODES := [
	{"id": "day", "label": "Dzień", "tint": Color(1.0, 0.98, 0.92, 0.0), "cloud": 0.10, "night": 0.06},
	{"id": "golden", "label": "Złota Godzina", "tint": Color(1.0, 0.62, 0.24, 0.14), "cloud": 0.12, "night": 0.36},
	{"id": "dusk", "label": "Zmierzch", "tint": Color(0.24, 0.16, 0.42, 0.22), "cloud": 0.14, "night": 0.74},
	{"id": "night", "label": "Noc", "tint": Color(0.04, 0.07, 0.18, 0.34), "cloud": 0.07, "night": 1.0},
]

var world: Node2D
var cloud_rect := ColorRect.new()
var cloud_mat := ShaderMaterial.new()
var time_idx := 0
var land_id := "pyra"
var particles: Array[Dictionary] = []
var flyers: Array[Dictionary] = []
var _redraw_acc := 0.0
var _low_hp_intensity := 0.0
var _pulse_t := 0.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	cloud_mat.shader = load("res://shaders/cloud_shadows.gdshader")
	cloud_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	cloud_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cloud_rect.material = cloud_mat
	add_child(cloud_rect)

	_seed_particles()
	apply_time_mode()

func _seed_particles() -> void:
	particles.clear()
	flyers.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261122
	for i in 36:
		particles.append({
			"x": rng.randf(),
			"y": rng.randf(),
			"vx": rng.randf_range(-0.026, 0.032),
			"vy": rng.randf_range(0.020, 0.072),
			"sz": rng.randf_range(2.4, 5.4),
			"ph": rng.randf_range(0.0, TAU),
			"kind": i % 3,
		})
	for j in 5:
		flyers.append({
			"x": rng.randf(),
			"y": rng.randf_range(0.10, 0.78),
			"vx": rng.randf_range(0.034, 0.074) * (1.0 if j % 2 == 0 else -1.0),
			"vy": rng.randf_range(-0.008, 0.008),
			"wing": rng.randf_range(0.0, TAU),
			"sz": rng.randf_range(6.8, 11.2),
		})

func set_region(new_land: String) -> void:
	land_id = new_land
	apply_time_mode()
	queue_redraw()

func set_low_hp_ratio(hp_frac: float) -> void:
	if hp_frac > 0.001 and hp_frac <= 0.25:
		_low_hp_intensity = clampf((0.25 - hp_frac) / 0.22, 0.18, 1.0)
	else:
		_low_hp_intensity = 0.0

func set_time_mode(idx: int) -> String:
	time_idx = posmod(idx, TIME_MODES.size())
	apply_time_mode()
	return str(TIME_MODES[time_idx]["label"])

func cycle_time_mode() -> String:
	return set_time_mode(time_idx + 1)

func current_time_label() -> String:
	if land_id == "hell-realm":
		return "Wieczny Mrok"
	return str(TIME_MODES[time_idx]["label"])

func apply_time_mode() -> void:
	if land_id == "hell-realm":
		cloud_mat.set_shader_parameter("tint_color", Color(0.055, 0.016, 0.024, 0.44))
		cloud_mat.set_shader_parameter("intensity", 0.24)
		AmbientFXRef.night = 1.0
		queue_redraw()
		return
	var tm: Dictionary = TIME_MODES[time_idx]
	cloud_mat.set_shader_parameter("tint_color", tm["tint"])
	cloud_mat.set_shader_parameter("intensity", float(tm["cloud"]))
	AmbientFXRef.night = float(tm.get("night", 0.15))
	queue_redraw()

func _process(delta: float) -> void:
	if not visible:
		return
	_pulse_t += delta
	_redraw_acc += delta
	if _redraw_acc < 0.042:
		return
	var step := _redraw_acc
	_redraw_acc = 0.0
	var is_hell := land_id == "hell-realm"
	var dir_y := -1.0 if land_id == "pyra" else 1.0
	for p: Dictionary in particles:
		var k := int(p["kind"])
		var vx := float(p["vx"])
		var vy := float(p["vy"])
		if is_hell:
			# Embers (k==0) rise hot from magma fissures; ash (k==1) & volcanic dust (k==2) blow darkly across the wasteland
			var h_dir_y := -1.25 if k == 0 else (0.72 if k == 1 else 0.18)
			var wind_x := 0.048 if k == 2 else (0.022 if k == 1 else 0.010)
			p["x"] = fposmod(float(p["x"]) + (vx + wind_x) * step + 1.0, 1.0)
			p["y"] = fposmod(float(p["y"]) + vy * h_dir_y * step + 1.0, 1.0)
		else:
			p["x"] = fposmod(float(p["x"]) + vx * step + 1.0, 1.0)
			p["y"] = fposmod(float(p["y"]) + vy * dir_y * step + 1.0, 1.0)
		p["ph"] = float(p["ph"]) + step * 2.6
	for fl: Dictionary in flyers:
		fl["x"] = fposmod(float(fl["x"]) + float(fl["vx"]) * step + 1.0, 1.0)
		fl["y"] = clampf(float(fl["y"]) + sin(float(fl["wing"]) * 0.45) * 0.012 * step, 0.08, 0.84)
		fl["wing"] = float(fl["wing"]) + step * 7.8
	queue_redraw()

func _draw() -> void:
	var s := size
	if s.x < 10.0 or s.y < 10.0:
		return
	if land_id == "hell-realm":
		# Brooding abyssal darkness vignette & volcanic haze around viewport edges
		var vband := clampf(minf(s.x, s.y) * 0.17, 56.0, 132.0)
		for step_i in 5:
			var frac := float(step_i) / 5.0
			var th := vband * (1.0 - frac * 0.72)
			var a := pow(1.0 - frac, 1.65) * 0.28
			var dark_c := Color(0.03, 0.008, 0.014, a)
			draw_rect(Rect2(0.0, 0.0, s.x, th), dark_c)
			draw_rect(Rect2(0.0, s.y - th, s.x, th), Color(0.08, 0.016, 0.012, a * 1.15))
			draw_rect(Rect2(0.0, th, th, maxf(0.0, s.y - th * 2.0)), dark_c)
			draw_rect(Rect2(s.x - th, th, th, maxf(0.0, s.y - th * 2.0)), dark_c)

	for p: Dictionary in particles:
		var px := float(p["x"]) * s.x
		var py := float(p["y"]) * s.y
		var ph := float(p["ph"])
		var sz := float(p["sz"])
		var k := int(p["kind"])
		var pulse := 0.46 + 0.54 * sin(ph)
		var pos := Vector2(px + sin(ph * 0.75) * 12.0, py)

		match land_id:
			"hell-realm":
				if k == 0:
					# Intense crimson-gold hellfire ember rising through the dark wasteland
					var tail := pos + Vector2(-float(p["vx"]) * 150.0 - 8.0, sz * 3.8)
					draw_line(tail, pos, Color(1.0, 0.24, 0.04, 0.52 * pulse), sz * 0.75, true)
					draw_circle(pos, sz * 3.2, Color(1.0, 0.20, 0.03, 0.22 * pulse))
					draw_circle(pos, sz * 1.45, Color(1.0, 0.48, 0.10, 0.62 * pulse))
					draw_circle(pos, sz * 0.62, Color(1.0, 0.92, 0.54, 0.96 * pulse))
				elif k == 1:
					# Heavy falling dark volcanic ash flake
					var ang := ph * 0.80
					var rot_v := Vector2(cos(ang), sin(ang)) * (sz * 1.55)
					var perp_v := Vector2(-rot_v.y, rot_v.x) * 0.52
					draw_colored_polygon(PackedVector2Array([pos - rot_v, pos + perp_v, pos + rot_v, pos - perp_v]), Color(0.18, 0.14, 0.15, 0.62 * pulse))
					draw_circle(pos, sz * 0.55, Color(0.46, 0.34, 0.30, 0.30 * pulse))
				else:
					# Sweeping volcanic dust & cinder gust streak
					var gust := Vector2(sz * 14.0, sz * 2.2)
					draw_line(pos - gust, pos + gust, Color(0.38, 0.24, 0.20, 0.22 * pulse), sz * 1.6, true)
					draw_line(pos - gust * 0.5, pos + gust * 0.5, Color(0.68, 0.32, 0.18, 0.26 * pulse), sz * 0.55, true)
			"pyra":
				if k == 0:
					# Glowing rising magma ember with luminous tail
					var tail := pos + Vector2(-float(p["vx"]) * 130.0, sz * 3.0)
					draw_line(tail, pos, Color(1.0, 0.36, 0.08, 0.36 * pulse), sz * 0.65, true)
					draw_circle(pos, sz * 2.5, Color(1.0, 0.30, 0.04, 0.16 * pulse))
					draw_circle(pos, sz * 1.25, Color(1.0, 0.58, 0.14, 0.44 * pulse))
					draw_circle(pos, sz * 0.58, Color(1.0, 0.94, 0.62, 0.92 * pulse))
				else:
					var ang := ph * 0.65
					var rot_v := Vector2(cos(ang), sin(ang)) * sz
					var perp_v := Vector2(-rot_v.y, rot_v.x) * 0.45
					draw_colored_polygon(PackedVector2Array([pos - rot_v, pos + perp_v, pos + rot_v, pos - perp_v]), Color(0.24, 0.17, 0.15, 0.36 * pulse))
			"verdant":
				if k == 0:
					# Luminous firefly with drifting golden-emerald tail
					var tpos := pos + Vector2(-cos(ph) * 6.5, 4.5)
					draw_line(tpos, pos, Color(0.76, 1.0, 0.42, 0.28 * pulse), 2.0, true)
					draw_circle(pos, sz * 2.8, Color(0.58, 1.0, 0.36, 0.15 * pulse))
					draw_circle(pos, sz * 1.35, Color(0.88, 1.0, 0.52, 0.44 * pulse))
					draw_circle(pos, sz * 0.55, Color(1.0, 0.99, 0.78, 0.94 * pulse))
				else:
					# Tumbling painterly leaf diamond
					var ang := ph * 0.95
					var dv := Vector2(cos(ang), sin(ang)) * (sz * 1.35)
					var pv := Vector2(-dv.y, dv.x) * 0.42
					draw_colored_polygon(PackedVector2Array([pos - dv, pos + pv, pos + dv, pos - pv]), Color(0.42, 0.84, 0.34, 0.56 * pulse))
			"aether":
				if k == 0:
					# Floating sakura / crystalline petal polygon
					var ang := ph * 0.85
					var dv := Vector2(cos(ang), sin(ang)) * (sz * 1.3)
					var pv := Vector2(-dv.y, dv.x) * 0.52
					draw_colored_polygon(PackedVector2Array([pos - dv, pos + pv, pos + dv, pos - pv]), Color(1.0, 0.76, 0.88, 0.68 * pulse))
				else:
					# Soft glowing ice crystal flake
					draw_circle(pos, sz * 1.9, Color(0.72, 0.92, 1.0, 0.16 * pulse))
					draw_circle(pos, sz * 0.68, Color(0.96, 0.99, 1.0, 0.84 * pulse))
			"nexus":
				if k == 0:
					# Angled holographic cyan rain streak
					var streak := Vector2(-4.5, sz * 4.2)
					draw_line(pos - streak, pos, Color(0.18, 0.94, 1.0, 0.48 * pulse), 1.6, true)
					draw_circle(pos, sz * 0.7, Color(0.76, 0.99, 1.0, 0.78 * pulse))
				else:
					draw_circle(pos, sz * 2.2, Color(0.12, 0.86, 1.0, 0.16 * pulse))
					var dp := sz * 0.75
					draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -dp), pos + Vector2(dp, 0), pos + Vector2(0, dp), pos + Vector2(-dp, 0)]), Color(0.56, 0.98, 1.0, 0.82 * pulse))

	# Ambient sky wildlife (gliding birds / glowing butterflies / micro-drones / hell ash-wraiths)
	for fl: Dictionary in flyers:
		var fx := float(fl["x"]) * s.x
		var fy := float(fl["y"]) * s.y
		var w := float(fl["sz"])
		var flap := sin(float(fl["wing"])) * w * 0.56
		var fpos := Vector2(fx, fy)
		match land_id:
			"hell-realm":
				var col := Color(0.12, 0.04, 0.06, 0.78)
				draw_polyline(PackedVector2Array([fpos + Vector2(-w * 1.35, -flap), fpos + Vector2(-w * 0.5, -flap * 0.35), fpos, fpos + Vector2(w * 0.5, -flap * 0.35), fpos + Vector2(w * 1.35, -flap)]), col, 2.8, true)
				draw_circle(fpos, 2.6, Color(1.0, 0.24, 0.08, 0.62))
			"pyra":
				var col := Color(0.18, 0.10, 0.08, 0.60)
				draw_polyline(PackedVector2Array([fpos + Vector2(-w * 1.15, -flap), fpos + Vector2(-w * 0.45, -flap * 0.35), fpos, fpos + Vector2(w * 0.45, -flap * 0.35), fpos + Vector2(w * 1.15, -flap)]), col, 2.2, true)
			"verdant":
				var col := Color(1.0, 0.88, 0.36, 0.76)
				draw_circle(fpos + Vector2(-w * 0.36, -flap * 0.38), w * 0.34, col)
				draw_circle(fpos + Vector2(w * 0.36, -flap * 0.38), w * 0.34, col)
				draw_circle(fpos, w * 0.16, Color(0.32, 0.24, 0.10, 0.80))
			"aether":
				var col := Color(0.86, 0.96, 1.0, 0.66)
				draw_polyline(PackedVector2Array([fpos + Vector2(-w * 1.2, -flap), fpos + Vector2(-w * 0.5, -flap * 0.3), fpos, fpos + Vector2(w * 0.5, -flap * 0.3), fpos + Vector2(w * 1.2, -flap)]), col, 2.0, true)
			"nexus":
				draw_circle(fpos, w * 0.62, Color(0.16, 0.92, 1.0, 0.22))
				draw_circle(fpos, 2.5, Color(0.76, 0.99, 1.0, 0.88))

	# Pulsing Crimson Low-HP Edge Vignette (active when Hero HP <= 25%)
	if _low_hp_intensity > 0.01:
		var heart := 0.55 + 0.45 * sin(_pulse_t * 5.2)
		var base_a := _low_hp_intensity * heart * 0.42
		var band := clampf(minf(s.x, s.y) * 0.12, 42.0, 96.0)
		for step_i in 4:
			var frac := float(step_i) / 4.0
			var thickness := band * (1.0 - frac * 0.72)
			var a := base_a * pow(1.0 - frac, 1.7) * 0.45
			var vc := Color(0.88, 0.06, 0.08, a)
			draw_rect(Rect2(0.0, 0.0, s.x, thickness), vc)
			draw_rect(Rect2(0.0, s.y - thickness, s.x, thickness), vc)
			draw_rect(Rect2(0.0, thickness, thickness, maxf(0.0, s.y - thickness * 2.0)), vc)
			draw_rect(Rect2(s.x - thickness, thickness, thickness, maxf(0.0, s.y - thickness * 2.0)), vc)
