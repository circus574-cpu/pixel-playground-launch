extends Node2D
## Life on the scenery: flames and smoke over fires and braziers, mist over springs and vents, embers over lava rock, glints on
## crystals and energy pylons, warm halos around lamps.

static var night := 0.15

const RULES := [
	["lava-rocks", "ember"], ["sulfur-vent", "steam"], ["geyser", "steam"], ["spring", "steam"], ["fountain", "steam"], ["waterfall", "steam"],
	["bonfire", "fire"], ["brazier", "fire"], ["forge", "fire"], ["-fire", "fire"], ["camp", "fire"],
	["lantern", "lamp"], ["-lamp", "lamp"], ["pylon", "spark"], ["reactor", "spark"], ["crystal", "spark"], ["terminal", "spark"],
]

var kind := "fire"
var tone := Color(1.0, 0.6, 0.25)
var age := randf() * 10.0
var seed_value := randf() * 100.0
var geyser_period := 6.5
var geyser_phase := 0.0
var geyser_intensity := 1.0

static func kind_for(path: String) -> String:
	var name := path.get_file().to_lower()
	for rule: Array in RULES:
		if name.contains(str(rule[0])):
			return str(rule[1])
	return ""

static func create(effect: String, at: Vector2, source_path: String) -> Node2D:
	var self_script: GDScript = load("res://scripts/ambient_fx.gd")
	var fx = self_script.new()
	fx.kind = effect
	fx.position = at
	var name := source_path.to_lower()
	match effect:
		"fire":
			fx.tone = Color(1.0, 0.55, 0.2)
		"lamp":
			fx.tone = Color(1.0, 0.82, 0.45)
		"steam":
			fx.tone = Color(0.92, 0.96, 1.0)
		"ember":
			fx.tone = Color(1.0, 0.4, 0.12)
		"hell_geyser":
			fx.tone = Color(1.0, 0.34, 0.08)
		"hell_portal":
			fx.tone = Color(0.95, 0.18, 0.38)
		"hell_arena_brazier":
			fx.tone = Color(1.0, 0.26, 0.08)
		"spark":
			if name.contains("nexus") or name.contains("pylon") or name.contains("reactor") or name.contains("terminal"):
				fx.tone = Color(0.35, 0.92, 1.0)
			elif name.contains("aether"):
				fx.tone = Color(0.75, 0.72, 1.0)
			else:
				fx.tone = Color(0.7, 0.95, 1.0)
	var enabler := VisibleOnScreenEnabler2D.new()
	if effect == "hell_geyser":
		enabler.rect = Rect2(-260, -440, 520, 520)
	elif effect == "hell_portal":
		enabler.rect = Rect2(-320, -400, 640, 560)
	else:
		enabler.rect = Rect2(-180, -280, 360, 360)
	fx.add_child(enabler)
	return fx

var _fx_acc := 0.0

func _process(delta: float) -> void:
	age += delta
	_fx_acc += delta
	if _fx_acc >= 0.045:
		_fx_acc = 0.0
		queue_redraw()

static var soft_texture: Texture2D

static func soft() -> Texture2D:
	if soft_texture == null:
		var radial := GradientTexture2D.new()
		radial.fill = GradientTexture2D.FILL_RADIAL
		radial.fill_from = Vector2(0.5, 0.5)
		radial.fill_to = Vector2(1.0, 0.5)
		radial.width = 64
		radial.height = 64
		var gradient := Gradient.new()
		gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
		gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		radial.gradient = gradient
		soft_texture = radial
	return soft_texture

func blob(at: Vector2, radius: float, color: Color) -> void:
	draw_texture_rect(soft(), Rect2(at - Vector2(radius, radius), Vector2(radius, radius) * 2.0), false, color)

func ground_pool(at: Vector2, rx: float, color: Color) -> void:
	var ry := rx * 0.48
	draw_texture_rect(soft(), Rect2(at - Vector2(rx, ry), Vector2(rx * 2.0, ry * 2.0)), false, color)

func _draw() -> void:
	var glow_boost := 1.0 + night * 1.15
	var pool_alpha := 0.14 + night * 0.26
	match kind:
		"fire":
			var flicker := 0.78 + 0.22 * sin(age * 11.0 + seed_value) + 0.09 * sin(age * 23.0)
			ground_pool(Vector2(0, 6), 118.0 * flicker, Color(tone.r, tone.g, tone.b * 0.7, pool_alpha))
			blob(Vector2(0, -24), 78.0 * flicker, Color(tone.r, tone.g, tone.b, 0.34 * glow_boost))
			# Three dancing flame tongues
			for ti in 3:
				var foff := float(ti - 1) * 9.0 + sin(age * (9.5 + float(ti) * 2.2) + seed_value) * 3.5
				var fh := (28.0 - absf(float(ti - 1)) * 7.0) * flicker
				blob(Vector2(foff, -24.0 - fh * 0.45), fh * 0.65, Color(1.0, 0.68, 0.22, 0.56 * glow_boost))
			blob(Vector2(0, -26), 24.0 * flicker, Color(1.0, 0.92, 0.64, 0.64 * glow_boost))
			for i in 4:
				var t := fposmod(age * 0.7 + float(i) / 4.0 + seed_value, 1.0)
				var drift := sin(age * 2.0 + float(i) * 1.7) * 11.0 * t
				blob(Vector2(drift, -34.0 - 122.0 * t), 12.0 + 25.0 * t, Color(0.28, 0.27, 0.29, 0.26 * (1.0 - t)))
			for i in 3:
				var t2 := fposmod(age * 1.25 + float(i) * 0.33 + seed_value, 1.0)
				blob(Vector2(sin(age * 3.2 + float(i) * 1.9) * 10.0, -28.0 - 74.0 * t2), 4.6, Color(1.0, 0.74, 0.30, 0.96 * (1.0 - t2)))
		"lamp":
			var glow := 0.88 + 0.12 * sin(age * 4.0 + seed_value)
			ground_pool(Vector2(0, 8), 112.0 * glow, Color(tone.r, tone.g, tone.b * 0.72, pool_alpha * 1.05))
			blob(Vector2(0, -58), 84.0 * glow, Color(tone.r, tone.g, tone.b, 0.30 * glow_boost))
			blob(Vector2(0, -58), 24.0, Color(1.0, 0.95, 0.78, 0.58 * glow_boost))
		"steam":
			for i in 3:
				var t := fposmod(age * 0.35 + float(i) / 3.0 + seed_value, 1.0)
				var sway := sin(age * 1.4 + float(i) * 2.1) * 14.0 * t
				blob(Vector2(sway, -10.0 - 115.0 * t), 18.0 + 32.0 * t, Color(tone.r, tone.g, tone.b, 0.34 * (1.0 - t)))
		"ember":
			ground_pool(Vector2(0, 4), 86.0, Color(tone.r, tone.g * 0.7, tone.b, pool_alpha * 0.85))
			blob(Vector2(0, -12), 62.0, Color(tone.r, tone.g, tone.b, 0.30 * glow_boost))
			for i in 3:
				var t := fposmod(age * 0.5 + float(i) * 0.31 + seed_value, 1.0)
				blob(Vector2(sin(age + float(i) * 2.4) * 18.0, -10.0 - 95.0 * t), 5.0, Color(1.0, 0.62, 0.25, 0.98 * (1.0 - t)))
		"spark":
			var pulse := 0.5 + 0.5 * sin(age * 2.2 + seed_value)
			ground_pool(Vector2(0, 6), 92.0 * (0.9 + 0.15 * pulse), Color(tone.r, tone.g, tone.b, pool_alpha * 0.9))
			blob(Vector2(0, -36), 68.0, Color(tone.r, tone.g, tone.b, (0.16 + 0.22 * pulse) * glow_boost))
			for i in 3:
				var t := fposmod(age * 0.82 + float(i) * 0.33 + seed_value, 1.0)
				blob(Vector2(sin(seed_value + float(i) * 2.0) * 22.0, -20.0 - 78.0 * t), 5.2, Color(1.0, 1.0, 1.0, 0.90 * (1.0 - t)))
		"hell_geyser":
			# Cyclic superheated wasteland geyser: simmering magma vent -> sudden boiling steam + lava jet!
			var period := maxf(geyser_period, 3.0)
			var cyc := fposmod((age + geyser_phase * period) / period, 1.0)
			var erupt := 0.0
			if cyc >= 0.56 and cyc < 0.86:
				var u := (cyc - 0.56) / 0.30
				erupt = sin(u * PI)
			elif cyc >= 0.44 and cyc < 0.56:
				erupt = ((cyc - 0.44) / 0.12) * 0.28
			var inten := clampf(geyser_intensity, 0.65, 1.65)
			var shimmer := 0.86 + 0.14 * sin(age * 14.0 + seed_value)
			# Scorching ground magma halo around the geyser mouth
			ground_pool(Vector2(0, 6), (92.0 + 72.0 * erupt) * inten, Color(1.0, 0.24 + 0.24 * erupt, 0.05, (0.28 + 0.34 * erupt) * glow_boost * 0.52))
			ground_pool(Vector2(0, 4), (44.0 + 28.0 * erupt) * inten, Color(1.0, 0.62, 0.16, 0.42 + 0.36 * erupt))
			# Constant bubbling steam & sulfurous ash
			for si in 4:
				var st := fposmod(age * (0.48 + erupt * 0.95) + float(si) * 0.25 + seed_value, 1.0)
				var sway := sin(age * 2.4 + float(si) * 1.9 + seed_value) * (12.0 + 20.0 * st)
				var rise := (86.0 + 185.0 * erupt) * inten * st
				var rad := (16.0 + 28.0 * st) * (0.85 + 0.55 * erupt) * inten
				blob(Vector2(sway, -8.0 - rise), rad, Color(0.86, 0.54, 0.38, (0.24 + 0.26 * erupt) * (1.0 - st)))
			# Erupting incandescent lava + superheated steam jet!
			if erupt > 0.08:
				var jet_h := (240.0 * erupt * inten) * shimmer
				for ji in 6:
					var jt := float(ji) / 5.0
					var jx := sin(age * 16.0 + jt * 4.5 + seed_value) * (4.0 + 10.0 * jt)
					var jy := -10.0 - jet_h * jt
					var jr := lerpf(28.0, 12.0, jt) * (0.7 + 0.5 * erupt) * inten
					blob(Vector2(jx, jy), jr * 1.55, Color(1.0, 0.32, 0.06, 0.42 * erupt * (1.0 - jt * 0.35)))
					blob(Vector2(jx, jy), jr * 0.72, Color(1.0, 0.88, 0.48, 0.72 * erupt * (1.0 - jt * 0.45)))
				# Crown steam & ash cloud at apex of eruption
				blob(Vector2(0.0, -jet_h - 14.0), 48.0 * erupt * inten, Color(0.96, 0.78, 0.64, 0.34 * erupt))
				blob(Vector2(sin(age * 3.0) * 14.0, -jet_h - 36.0), 62.0 * erupt * inten, Color(0.24, 0.16, 0.16, 0.30 * erupt))
				# Arcing glowing magma droplets
				for di in 5:
					var dt := fposmod(age * 1.35 + float(di) * 0.21 + seed_value, 1.0)
					var ang_dir := -1.0 if (di % 2 == 0) else 1.0
					var dx := ang_dir * (18.0 + float(di) * 13.0) * dt * inten
					var dy := -jet_h * (0.45 + 0.55 * sin(dt * PI)) + 68.0 * dt * dt
					draw_circle(Vector2(dx, dy), 3.4 * (1.0 - dt * 0.4), Color(1.0, 0.76, 0.24, 0.92 * erupt * (1.0 - dt)))
		"hell_portal":
			# Swirling crimson-violet off-planet dimensional portal vortex
			var pulse := 0.86 + 0.14 * sin(age * 4.2 + seed_value)
			ground_pool(Vector2(0, 12), 185.0 * pulse, Color(0.92, 0.12, 0.32, 0.36 * glow_boost * 0.55))
			ground_pool(Vector2(0, 10), 108.0 * pulse, Color(0.68, 0.18, 0.96, 0.30 * glow_boost * 0.55))
			var center := Vector2(0.0, -74.0)
			blob(center, 118.0 * pulse, Color(0.88, 0.10, 0.28, 0.30 * glow_boost * 0.60))
			blob(center, 74.0 * pulse, Color(0.58, 0.14, 0.92, 0.42 * glow_boost * 0.65))
			blob(center, 36.0 * pulse, Color(1.0, 0.78, 0.88, 0.62))
			# Counter-rotating dimensional rift arcs
			for ring_i in 3:
				var r_rad := 34.0 + float(ring_i) * 20.0
				var rot := age * (2.2 if ring_i % 2 == 0 else -1.6) + float(ring_i) * 1.4
				var rcol := Color(1.0, 0.32, 0.48, 0.78) if ring_i == 0 else (Color(0.76, 0.30, 1.0, 0.64) if ring_i == 1 else Color(1.0, 0.62, 0.24, 0.48))
				for seg in 3:
					var a0 := rot + float(seg) * (TAU / 3.0)
					draw_arc(center, r_rad, a0, a0 + 1.15, 14, rcol, 3.0 - float(ring_i) * 0.6, true)
			# Ascending rift embers & void sparks
			for pi in 8:
				var pt := fposmod(age * 0.85 + float(pi) * 0.125 + seed_value, 1.0)
				var ang := age * 2.8 + float(pi) * 0.9
				var sp_r := (58.0 * (1.0 - pt * 0.55))
				var spos := center + Vector2(cos(ang) * sp_r, sin(ang) * sp_r * 0.62 - pt * 82.0)
				draw_circle(spos, 3.2 * (1.0 - pt * 0.4), Color(1.0, 0.48, 0.72, 0.92 * (1.0 - pt)))
		"hell_arena_brazier":
			# Ominous crimson-hellfire brazier marking prepared Warrior Spawn Arenas
			var fl := 0.80 + 0.20 * sin(age * 10.5 + seed_value) + 0.08 * sin(age * 19.0)
			ground_pool(Vector2(0, 6), 124.0 * fl, Color(1.0, 0.18, 0.06, 0.30 * glow_boost * 0.52))
			blob(Vector2(0, -28), 72.0 * fl, Color(1.0, 0.24, 0.08, 0.40 * glow_boost * 0.62))
			blob(Vector2(0, -34), 30.0 * fl, Color(1.0, 0.76, 0.28, 0.70))
			for sm in 4:
				var t := fposmod(age * 0.55 + float(sm) * 0.25 + seed_value, 1.0)
				var dr := sin(age * 1.9 + float(sm) * 1.7) * 16.0 * t
				blob(Vector2(dr, -36.0 - 138.0 * t), 16.0 + 30.0 * t, Color(0.14, 0.10, 0.12, 0.34 * (1.0 - t)))
			for em in 4:
				var t2 := fposmod(age * 1.15 + float(em) * 0.25 + seed_value, 1.0)
				draw_circle(Vector2(sin(age * 3.5 + float(em) * 2.1) * 14.0, -30.0 - 94.0 * t2), 3.0, Color(1.0, 0.46, 0.16, 0.94 * (1.0 - t2)))

