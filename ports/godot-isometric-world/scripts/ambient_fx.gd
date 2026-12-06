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
		"spark":
			if name.contains("nexus") or name.contains("pylon") or name.contains("reactor") or name.contains("terminal"):
				fx.tone = Color(0.35, 0.92, 1.0)
			elif name.contains("aether"):
				fx.tone = Color(0.75, 0.72, 1.0)
			else:
				fx.tone = Color(0.7, 0.95, 1.0)
	var enabler := VisibleOnScreenEnabler2D.new()
	enabler.rect = Rect2(-180, -280, 360, 360)
	fx.add_child(enabler)
	return fx

var _fx_acc := 0.0

func _process(delta: float) -> void:
	age += delta
	_fx_acc += delta
	if _fx_acc >= 0.05:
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
