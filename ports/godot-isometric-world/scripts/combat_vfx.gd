extends Node2D
## AAA Anime ARPG Combat & Special VFX Engine for KI Legends.
## High-resolution procedural texture suite (Gaussian bloom, anamorphic lens flare,
## shockwave rings, painterly flame wisps, intricate magic rune sigils, soft energy mist,
## directional velocity sparks) + recursive forked lightning & distinct racial signatures.

const RACE_COLORS := {
	"legend": {
		"main": Color(1.0, 0.46, 0.12, 1.0),
		"core": Color(1.0, 0.96, 0.76, 1.0),
		"edge": Color(1.0, 0.16, 0.06, 1.0),
	},
	"planetary": {
		"main": Color(0.22, 0.96, 0.50, 1.0),
		"core": Color(0.88, 1.0, 0.82, 1.0),
		"edge": Color(0.98, 0.84, 0.22, 1.0),
	},
	"sage": {
		"main": Color(0.32, 0.86, 1.0, 1.0),
		"core": Color(0.92, 0.99, 1.0, 1.0),
		"edge": Color(0.62, 0.40, 1.0, 1.0),
	},
	"android": {
		"main": Color(0.10, 0.96, 1.0, 1.0),
		"core": Color(0.90, 0.99, 1.0, 1.0),
		"edge": Color(0.56, 0.28, 1.0, 1.0),
	},
	"gm": {
		"main": Color(0.36, 0.94, 1.0, 1.0),
		"core": Color(0.99, 0.99, 1.0, 1.0),
		"edge": Color(1.0, 0.82, 0.26, 1.0),
	},
}

static var _glow_tex: Texture2D
static var _wisp_tex: Texture2D
static var _flare_tex: Texture2D
static var _ring_tex: Texture2D
static var _rune_tex: Texture2D
static var _smoke_tex: Texture2D
static var _spark_tex: Texture2D

var effects: Array[Dictionary] = []

func _ready() -> void:
	z_index = 18
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = add_mat
	_ensure_textures()

static func ensure_shared_textures() -> Dictionary:
	_ensure_textures()
	return {
		"glow": _glow_tex,
		"wisp": _wisp_tex,
		"flare": _flare_tex,
		"ring": _ring_tex,
		"rune": _rune_tex,
		"smoke": _smoke_tex,
		"spark": _spark_tex,
	}

static func _ensure_textures() -> void:
	if _glow_tex == null:
		var sz := 96
		var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		var half := float(sz) * 0.5
		for y in sz:
			for x in sz:
				var dx := (float(x) + 0.5 - half) / half
				var dy := (float(y) + 0.5 - half) / half
				var r2 := dx * dx + dy * dy
				if r2 >= 1.0:
					img.set_pixel(x, y, Color(1, 1, 1, 0))
					continue
				var core := exp(-r2 * 10.5) * 0.65
				var halo := maxf(0.0, exp(-r2 * 3.6) - exp(-3.6)) * 0.68
				var a := clampf(core + halo, 0.0, 1.0)
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
		_glow_tex = ImageTexture.create_from_image(img)

	if _flare_tex == null:
		# 4-point anamorphic optical starburst flare with soft center
		var sz := 128
		var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		var half := float(sz) * 0.5
		for y in sz:
			var dy := (float(y) + 0.5 - half) / half
			for x in sz:
				var dx := (float(x) + 0.5 - half) / half
				var r := sqrt(dx * dx + dy * dy)
				if r >= 1.0:
					img.set_pixel(x, y, Color(1, 1, 1, 0))
					continue
				var radial := exp(-r * r * 14.0)
				var h_ray := exp(-absf(dy) * 18.0) * pow(maxf(0.0, 1.0 - absf(dx)), 1.6)
				var v_ray := exp(-absf(dx) * 20.0) * pow(maxf(0.0, 1.0 - absf(dy)), 1.9) * 0.82
				var d1 := (dx + dy) * 0.7071
				var d2 := (dx - dy) * 0.7071
				var diag := (exp(-absf(d1) * 26.0) + exp(-absf(d2) * 26.0)) * pow(maxf(0.0, 1.0 - r), 2.2) * 0.42
				var a := clampf(radial * 0.95 + h_ray * 0.85 + v_ray * 0.72 + diag, 0.0, 1.0)
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
		_flare_tex = ImageTexture.create_from_image(img)

	if _ring_tex == null:
		# Luminous shockwave ring with crisp hot outer edge and feathered trailing wake
		var sz := 128
		var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		var half := float(sz) * 0.5
		for y in sz:
			var dy := (float(y) + 0.5 - half) / half
			for x in sz:
				var dx := (float(x) + 0.5 - half) / half
				var r := sqrt(dx * dx + dy * dy)
				if r >= 1.0 or r < 0.35:
					img.set_pixel(x, y, Color(1, 1, 1, 0))
					continue
				var edge_d := absf(r - 0.86)
				var crisp := exp(-edge_d * edge_d * 240.0)
				var trail := clampf((r - 0.46) / 0.42, 0.0, 1.0)
				trail = pow(trail, 2.8) * (1.0 - smoothstep(0.86, 0.99, r)) * 0.55
				var a := clampf(crisp + trail, 0.0, 1.0)
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
		_ring_tex = ImageTexture.create_from_image(img)

	if _wisp_tex == null:
		# Painterly turbulent anime Ki flame tongue with hot white inner core
		var w := 64
		var h := 144
		var img2 := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			var ny := float(y) / float(h - 1) # 0 = tip (top), 1 = base (bottom)
			var profile := sin(pow(ny, 0.68) * PI)
			var sway := sin(ny * 8.5) * 0.12 * (1.0 - ny)
			for x in w:
				var nx := (float(x) + 0.5 - float(w) * 0.5) / (float(w) * 0.5) - sway
				var sw := maxf(profile * 0.90, 0.015)
				var dx := absf(nx) / sw
				if dx >= 1.0:
					img2.set_pixel(x, y, Color(1, 1, 1, 0))
					continue
				var turb := 0.84 + 0.16 * sin(ny * 17.0 + nx * 9.0)
				var a := clampf(pow(1.0 - dx, 1.85) * profile * (1.0 - (1.0 - ny) * 0.22) * turb, 0.0, 1.0)
				var core_hot := clampf(1.0 - dx * 1.65, 0.0, 1.0)
				img2.set_pixel(x, y, Color(1.0, 0.90 + 0.10 * core_hot, 0.72 + 0.28 * core_hot, a))
		_wisp_tex = ImageTexture.create_from_image(img2)

	if _smoke_tex == null:
		# Soft organic energy mist puff for explosions & elemental zones
		var sz := 96
		var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		var half := float(sz) * 0.5
		for y in sz:
			var dy := (float(y) + 0.5 - half) / half
			for x in sz:
				var dx := (float(x) + 0.5 - half) / half
				var r := sqrt(dx * dx + dy * dy)
				if r >= 1.0:
					img.set_pixel(x, y, Color(1, 1, 1, 0))
					continue
				var ang := atan2(dy, dx)
				var wave := 0.80 + 0.12 * sin(ang * 3.0 + r * 5.0) + 0.08 * cos(ang * 5.0 - r * 7.0)
				var a := clampf(pow(maxf(0.0, 1.0 - r), 1.6) * wave * 0.78, 0.0, 1.0)
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
		_smoke_tex = ImageTexture.create_from_image(img)

	if _spark_tex == null:
		# Elongated velocity streak spark (hot bright tip + tapered trail)
		var w := 48
		var h := 14
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			var dy := (float(y) + 0.5 - float(h) * 0.5) / (float(h) * 0.5)
			for x in w:
				var nx := float(x) / float(w - 1) # 0 = tail, 1 = hot head
				var thick := maxf(0.08, pow(nx, 0.55) * (1.0 - maxf(0.0, (nx - 0.84) / 0.16) * 0.75))
				var ay := exp(-pow(dy / thick, 2.0) * 3.8)
				var ax := pow(nx, 1.1) * (1.0 - smoothstep(0.92, 1.0, nx))
				var a := clampf(ax * ay * 1.15, 0.0, 1.0)
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
		_spark_tex = ImageTexture.create_from_image(img)

	if _rune_tex == null:
		# Intricate arcane Ki sigil (double outer ring, 12 tick glyphs, hexagram star, inner ring)
		var sz := 192
		var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		var half := float(sz) * 0.5
		for y in sz:
			var dy := (float(y) + 0.5 - half) / half
			for x in sz:
				var dx := (float(x) + 0.5 - half) / half
				var r := sqrt(dx * dx + dy * dy)
				if r >= 0.98:
					img.set_pixel(x, y, Color(1, 1, 1, 0))
					continue
				var ang := atan2(dy, dx)
				var a := 0.0
				# Outer double border rings
				a = maxf(a, exp(-pow((r - 0.91) * 46.0, 2.0)) * 0.95)
				a = maxf(a, exp(-pow((r - 0.77) * 52.0, 2.0)) * 0.78)
				a = maxf(a, exp(-pow((r - 0.52) * 54.0, 2.0)) * 0.62)
				# 12 runic radial ticks & diamond glyphs between 0.77 and 0.91
				if r > 0.76 and r < 0.92:
					var sector := fposmod((ang + PI) / (TAU / 12.0), 1.0)
					var glyph_bar := exp(-pow((sector - 0.5) * 14.0, 2.0)) * 0.72
					var glyph_mid := exp(-pow((r - 0.84) * 34.0, 2.0)) * exp(-pow((sector - 0.25) * 10.0, 2.0)) * 0.65
					a = maxf(a, maxf(glyph_bar, glyph_mid))
				# 6-point sacred star inscribed in r=0.76
				var p6a := fposmod(ang + PI, TAU / 3.0) - (PI / 3.0)
				var hex1 := 0.38 / maxf(0.18, cos(p6a))
				var p6b := fposmod(ang + PI + PI / 3.0, TAU / 3.0) - (PI / 3.0)
				var hex2 := 0.38 / maxf(0.18, cos(p6b))
				if r <= 0.78:
					a = maxf(a, exp(-pow((r - hex1) * 44.0, 2.0)) * 0.66)
					a = maxf(a, exp(-pow((r - hex2) * 44.0, 2.0)) * 0.66)
				# Subtle luminous radial wash
				a = maxf(a, exp(-r * r * 3.8) * 0.16)
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, clampf(a, 0.0, 1.0)))
		_rune_tex = ImageTexture.create_from_image(img)

static func _ensure_glow_tex() -> Texture2D:
	_ensure_textures()
	return _glow_tex

func _draw_glow(pos: Vector2, rx: float, ry: float, col: Color) -> void:
	if col.a <= 0.004:
		return
	_ensure_textures()
	draw_texture_rect(_glow_tex, Rect2(pos.x - rx, pos.y - ry, rx * 2.0, ry * 2.0), false, col)

func _draw_flare(pos: Vector2, rad: float, col: Color, rot: float = 0.0) -> void:
	if col.a <= 0.004 or rad < 2.0:
		return
	_ensure_textures()
	if absf(rot) > 0.001:
		draw_set_transform(pos, rot, Vector2.ONE)
		draw_texture_rect(_flare_tex, Rect2(-rad, -rad, rad * 2.0, rad * 2.0), false, col)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect(_flare_tex, Rect2(pos.x - rad, pos.y - rad, rad * 2.0, rad * 2.0), false, col)

func _draw_iso_ring(pos: Vector2, rad: float, col: Color, y_squash: float = 0.48) -> void:
	if col.a <= 0.004 or rad < 3.0:
		return
	_ensure_textures()
	var ry := rad * y_squash
	draw_texture_rect(_ring_tex, Rect2(pos.x - rad, pos.y - ry, rad * 2.0, ry * 2.0), false, col)

func _draw_iso_rune(pos: Vector2, rad: float, rot: float, col: Color, y_squash: float = 0.46) -> void:
	if col.a <= 0.004 or rad < 6.0:
		return
	_ensure_textures()
	draw_set_transform_matrix(Transform2D(0.0, Vector2(1.0, y_squash), 0.0, pos) * Transform2D(rot, Vector2.ZERO))
	draw_texture_rect(_rune_tex, Rect2(-rad, -rad, rad * 2.0, rad * 2.0), false, col)
	draw_set_transform(Vector2.ZERO)

func _draw_velocity_spark(pos: Vector2, dir: Vector2, length: float, thickness: float, edge_c: Color, core_c: Color, alpha: float) -> void:
	if alpha <= 0.01 or length < 3.0:
		return
	_ensure_textures()
	var ang := dir.angle()
	draw_set_transform(pos, ang, Vector2.ONE)
	draw_texture_rect(_spark_tex, Rect2(-length * 0.85, -thickness * 1.15, length, thickness * 2.3), false, Color(edge_c.r, edge_c.g, edge_c.b, alpha * 0.85))
	draw_texture_rect(_spark_tex, Rect2(-length * 0.65, -thickness * 0.55, length * 0.82, thickness * 1.1), false, Color(core_c.r, core_c.g, core_c.b, alpha))
	draw_set_transform(Vector2.ZERO)

static func _hash01(seed_v: int) -> float:
	return fposmod(sin(float(seed_v) * 12.9898 + 78.233) * 43758.5453, 1.0)

## Draws crisp, multi-layer forked electrical/Ki lightning between two points with 2-3 branches!
func _draw_forked_lightning(
	from_p: Vector2,
	to_p: Vector2,
	main_c: Color,
	core_c: Color,
	edge_c: Color,
	width: float,
	alpha: float,
	seed_v: int,
	segments: int = 7,
	jitter: float = 24.0,
	forks: int = 2
) -> void:
	if alpha <= 0.01 or from_p.distance_squared_to(to_p) < 16.0:
		return
	var diff := to_p - from_p
	var perp := diff.orthogonal().normalized()
	var pts := PackedVector2Array([from_p])
	for i in range(1, segments):
		var t := float(i) / float(segments)
		var env := sin(t * PI)
		var off := (_hash01(seed_v * 31 + i * 73) - 0.5) * 2.0 * jitter * env
		pts.append(from_p.lerp(to_p, t) + perp * off)
	pts.append(to_p)

	draw_polyline(pts, Color(edge_c.r, edge_c.g, edge_c.b, 0.42 * alpha), width * 2.8, true)
	draw_polyline(pts, Color(main_c.r, main_c.g, main_c.b, 0.86 * alpha), width * 1.45, true)
	draw_polyline(pts, Color(core_c.r, core_c.g, core_c.b, 0.98 * alpha), maxf(1.2, width * 0.62), true)

	# Secondary forked side branches!
	for fi in forks:
		var idx := clampi(1 + int(_hash01(seed_v * 17 + fi * 41) * float(segments - 2)), 1, segments - 1)
		var b_start := pts[idx]
		var side := -1.0 if (fi % 2 == 0) else 1.0
		var branch_dir := diff.normalized().rotated(side * (0.48 + 0.36 * _hash01(seed_v * 53 + fi * 19)))
		var b_len := diff.length() * (0.24 + 0.22 * _hash01(seed_v * 29 + fi * 67))
		var b_end := b_start + branch_dir * b_len
		var b_perp := branch_dir.orthogonal()
		var bpts := PackedVector2Array([b_start])
		for bi in range(1, 4):
			var bt := float(bi) / 4.0
			var boff := (_hash01(seed_v * 89 + fi * 113 + bi * 37) - 0.5) * jitter * 0.85 * sin(bt * PI)
			bpts.append(b_start.lerp(b_end, bt) + b_perp * boff)
		bpts.append(b_end)
		draw_polyline(bpts, Color(main_c.r, main_c.g, main_c.b, 0.62 * alpha), maxf(1.4, width * 0.92), true)
		draw_polyline(bpts, Color(core_c.r, core_c.g, core_c.b, 0.86 * alpha), maxf(0.9, width * 0.40), true)

func _draw_tapered_ray(center: Vector2, ang: float, length: float, half_w: float, col: Color, y_squash: float = 0.78) -> void:
	if length < 2.0 or half_w < 0.35 or col.a <= 0.005:
		return
	var dir := Vector2(cos(ang), sin(ang) * y_squash)
	var perp := Vector2(-sin(ang), cos(ang) * y_squash).normalized()
	var poly := PackedVector2Array([
		center - dir * (length * 0.08),
		center + dir * (length * 0.14) + perp * half_w,
		center + dir * length,
		center + dir * (length * 0.14) - perp * half_w,
	])
	draw_colored_polygon(poly, col)

func _pal(race_k: String) -> Dictionary:
	return RACE_COLORS.get(race_k, RACE_COLORS["legend"])

# ==============================================================================
# PUBLIC SPAWNERS (100% backwards-compatible + new Lightning & Boss Phase bursts)
# ==============================================================================
func spawn_slash(pos: Vector2, dir: Vector2, race_k: String, scale_mult: float = 1.0, flip_sweep: bool = false) -> void:
	var ang := dir.angle() if dir.length_squared() > 0.01 else 0.0
	var pal := _pal(race_k)
	var sparks: Array[Dictionary] = []
	for i in 14:
		var sa := ang + randf_range(-1.18, 1.18)
		sparks.append({
			"dir": Vector2(cos(sa), sin(sa) * 0.62).normalized(),
			"spd": randf_range(120.0, 265.0) * scale_mult,
			"len": randf_range(16.0, 34.0) * scale_mult,
			"th": randf_range(2.6, 5.0),
		})
	effects.append({
		"kind": "slash",
		"race": race_k,
		"pos": pos + Vector2(0.0, -34.0),
		"ang": ang,
		"flip": flip_sweep,
		"scale": scale_mult,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"sparks": sparks,
		"seed": randi() % 9999,
		"age": 0.0,
		"dur": 0.38,
	})
	queue_redraw()

func spawn_bolt(from_pos: Vector2, to_pos: Vector2, race_k: String, scale_mult: float = 1.0) -> void:
	var pal := _pal(race_k)
	effects.append({
		"kind": "bolt",
		"from": from_pos + Vector2(0.0, -38.0),
		"to": to_pos + Vector2(0.0, -34.0),
		"scale": scale_mult,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"race": race_k,
		"seed": randi() % 9999,
		"impacted": false,
		"age": 0.0,
		"dur": 0.30,
	})
	queue_redraw()

func spawn_lightning_strike(from_pos: Vector2, to_pos: Vector2, race_k: String = "android", width: float = 3.8) -> void:
	var pal := _pal(race_k)
	effects.append({
		"kind": "lightning",
		"from": from_pos,
		"to": to_pos,
		"width": width,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"seed": randi() % 9999,
		"age": 0.0,
		"dur": 0.42,
	})
	spawn_impact(to_pos, race_k, true)
	queue_redraw()

func spawn_shield_dome(pos: Vector2, race_k: String) -> void:
	var pal := _pal(race_k)
	effects.append({
		"kind": "shield",
		"pos": pos + Vector2(0.0, -34.0),
		"ground": pos,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"age": 0.0,
		"dur": 0.92,
	})
	queue_redraw()

func spawn_ki_burst(pos: Vector2, race_k: String, radius: float = 155.0) -> void:
	var pal := _pal(race_k)
	var sparks: Array[Dictionary] = []
	for i in 28:
		var sa := (float(i) / 28.0) * TAU + randf_range(-0.12, 0.12)
		sparks.append({
			"dir": Vector2(cos(sa), sin(sa) * 0.56).normalized(),
			"spd": randf_range(radius * 1.10, radius * 2.45),
			"len": randf_range(18.0, 40.0),
			"th": randf_range(2.8, 5.2),
		})
	var cracks: Array[PackedVector2Array] = []
	for ci in 10:
		var ca := (float(ci) / 10.0) * TAU + randf_range(-0.16, 0.16)
		var pts := PackedVector2Array([Vector2.ZERO])
		for seg in range(1, 5):
			var frac := float(seg) / 4.0
			var jitter := randf_range(-0.18, 0.18)
			var r_c := radius * frac * 0.96
			pts.append(Vector2(cos(ca + jitter) * r_c, sin(ca + jitter) * r_c * 0.52))
		cracks.append(pts)
	effects.append({
		"kind": "burst",
		"race": race_k,
		"pos": pos,
		"radius": radius,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"sparks": sparks,
		"cracks": cracks,
		"seed": randi() % 9999,
		"age": 0.0,
		"dur": 0.72,
	})
	queue_redraw()

func spawn_boss_phase_burst(pos: Vector2, theme_kind: String = "danger", radius: float = 210.0) -> void:
	var pal := _telegraph_colors(theme_kind)
	var sparks: Array[Dictionary] = []
	for i in 34:
		var sa := (float(i) / 34.0) * TAU + randf_range(-0.10, 0.10)
		sparks.append({
			"dir": Vector2(cos(sa), sin(sa) * 0.52).normalized(),
			"spd": randf_range(radius * 1.0, radius * 2.3),
			"len": randf_range(22.0, 48.0),
			"th": randf_range(3.2, 5.8),
		})
	var cracks: Array[PackedVector2Array] = []
	for ci in 12:
		var ca := (float(ci) / 12.0) * TAU + randf_range(-0.14, 0.14)
		var pts := PackedVector2Array([Vector2.ZERO])
		for seg in range(1, 6):
			var frac := float(seg) / 5.0
			var r_c := radius * frac
			pts.append(Vector2(cos(ca + randf_range(-0.16, 0.16)) * r_c, sin(ca + randf_range(-0.16, 0.16)) * r_c * 0.50))
		cracks.append(pts)
	effects.append({
		"kind": "burst",
		"race": "android" if theme_kind in ["electric", "laser", "void"] else "legend",
		"pos": pos,
		"radius": radius,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"sparks": sparks,
		"cracks": cracks,
		"seed": randi() % 9999,
		"age": 0.0,
		"dur": 0.92,
	})
	queue_redraw()

func spawn_teleport_flash(pos: Vector2, race_k: String = "sage") -> void:
	var pal := _pal(race_k)
	var motes: Array[Dictionary] = []
	for i in 22:
		motes.append({
			"ang": (float(i) / 22.0) * TAU,
			"rad": randf_range(18.0, 66.0),
			"rise": randf_range(125.0, 260.0),
			"sz": randf_range(3.0, 6.2),
		})
	effects.append({
		"kind": "teleport",
		"pos": pos,
		"main": Color(0.34, 0.94, 1.0, 1.0),
		"core": Color(0.96, 1.0, 1.0, 1.0),
		"edge": pal["main"],
		"motes": motes,
		"age": 0.0,
		"dur": 0.78,
	})
	queue_redraw()

func spawn_transform_pillar(pos: Vector2, race_k: String) -> void:
	var pal := _pal(race_k)
	var bolts: Array[Dictionary] = []
	for i in 14:
		var bx := randf_range(-96.0, 96.0)
		var bh := randf_range(240.0, 470.0)
		bolts.append({
			"bx": bx,
			"bh": bh,
			"ground_ang": (float(i) / 14.0) * TAU + randf_range(-0.18, 0.18),
			"ground_r": randf_range(76.0, 195.0),
			"is_ground": (i >= 7),
			"seed": i * 37 + 11,
		})
	var rocks: Array[Dictionary] = []
	for ri in 20:
		var ra := (float(ri) / 20.0) * TAU + randf_range(-0.18, 0.18)
		rocks.append({
			"ang": ra,
			"rad": randf_range(38.0, 155.0),
			"rise": randf_range(100.0, 255.0),
			"sz": randf_range(4.5, 9.5),
			"rot": randf_range(0.0, TAU),
			"spin": randf_range(-4.5, 4.5),
			"delay": randf_range(0.08, 0.34),
		})
	var embers: Array[Dictionary] = []
	for ei in 48:
		embers.append({
			"ang": randf_range(0.0, TAU),
			"rad": randf_range(18.0, 140.0),
			"rise": randf_range(190.0, 470.0),
			"sz": randf_range(3.0, 6.8),
			"swirl": randf_range(2.8, 6.8) * (-1.0 if ei % 2 == 0 else 1.0),
			"delay": randf_range(0.0, 0.32),
		})
	var cracks: Array[PackedVector2Array] = []
	for ci in 14:
		var ca := (float(ci) / 14.0) * TAU + randf_range(-0.14, 0.14)
		var pts := PackedVector2Array([Vector2.ZERO])
		for seg in range(1, 6):
			var frac := float(seg) / 5.0
			var jitter := randf_range(-0.20, 0.20)
			var r_c := 250.0 * frac
			pts.append(Vector2(cos(ca + jitter) * r_c, sin(ca + jitter) * r_c * 0.50))
		cracks.append(pts)
	effects.append({
		"kind": "pillar",
		"pos": pos,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"bolts": bolts,
		"rocks": rocks,
		"embers": embers,
		"cracks": cracks,
		"age": 0.0,
		"dur": 1.75,
	})
	spawn_ki_burst(pos, race_k, 255.0)
	queue_redraw()

func spawn_impact(pos: Vector2, race_k: String, is_crit: bool = false) -> void:
	var pal := _pal(race_k)
	var sparks: Array[Dictionary] = []
	var cnt := 20 if is_crit else 12
	for i in cnt:
		var sa := (float(i) / float(cnt)) * TAU + randf_range(-0.22, 0.22)
		sparks.append({
			"dir": Vector2(cos(sa), sin(sa)).normalized(),
			"spd": randf_range(85.0, 245.0 if is_crit else 165.0),
			"len": randf_range(16.0, 38.0 if is_crit else 24.0),
			"th": randf_range(2.6, 5.2 if is_crit else 3.8),
		})
	effects.append({
		"kind": "impact",
		"pos": pos + Vector2(0.0, -34.0),
		"crit": is_crit,
		"main": Color(1.0, 0.86, 0.22) if is_crit else pal["main"],
		"core": Color(1.0, 0.99, 0.90),
		"edge": Color(1.0, 0.42, 0.08) if is_crit else pal["edge"],
		"sparks": sparks,
		"seed": randi() % 9999,
		"age": 0.0,
		"dur": 0.48 if is_crit else 0.34,
	})
	queue_redraw()

func spawn_heal_aura(pos: Vector2, col: Color = Color(0.32, 0.98, 0.62)) -> void:
	var motes: Array[Dictionary] = []
	for i in 22:
		motes.append({
			"ox": randf_range(-48.0, 48.0),
			"oy": randf_range(-14.0, 12.0),
			"rise": randf_range(90.0, 175.0),
			"sz": randf_range(3.2, 6.8),
			"ph": randf_range(0.0, TAU),
		})
	effects.append({
		"kind": "heal",
		"pos": pos,
		"main": col,
		"core": Color(0.94, 1.0, 0.90),
		"motes": motes,
		"age": 0.0,
		"dur": 1.05,
	})
	queue_redraw()

func spawn_beam(from_pos: Vector2, to_pos: Vector2, race_k: String, width: float = 26.0, dur: float = 0.56) -> void:
	var pal := _pal(race_k)
	effects.append({
		"kind": "beam",
		"race": race_k,
		"from": from_pos + Vector2(0.0, -38.0),
		"to": to_pos + Vector2(0.0, -34.0),
		"width": clampf(width, 12.0, 48.0),
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"seed": randi() % 9999,
		"age": 0.0,
		"dur": maxf(dur, 0.30),
	})
	queue_redraw()

func spawn_light_circle(pos: Vector2, radius: float, race_k: String, dur: float = 4.5, circle_kind: String = "light") -> void:
	var pal := _pal(race_k)
	var main_c: Color = pal["main"]
	var edge_c: Color = pal["edge"]
	if circle_kind == "slow":
		main_c = Color(0.42, 0.66, 1.0, 1.0)
		edge_c = Color(0.72, 0.38, 1.0, 1.0)
	elif circle_kind == "temple":
		main_c = Color(1.0, 0.90, 0.44, 1.0)
		edge_c = Color(0.36, 0.94, 1.0, 1.0)
	elif circle_kind == "burn":
		main_c = Color(1.0, 0.46, 0.14, 1.0)
		edge_c = Color(1.0, 0.20, 0.06, 1.0)
	effects.append({
		"kind": "light_circle",
		"pos": pos,
		"radius": radius,
		"main": main_c,
		"core": pal["core"],
		"edge": edge_c,
		"age": 0.0,
		"dur": maxf(dur, 1.0),
	})
	queue_redraw()

func spawn_dash_afterimage(from_pos: Vector2, to_pos: Vector2, race_k: String) -> void:
	var pal := _pal(race_k)
	effects.append({
		"kind": "dash",
		"from": from_pos + Vector2(0.0, -28.0),
		"to": to_pos + Vector2(0.0, -28.0),
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"age": 0.0,
		"dur": 0.42,
	})
	queue_redraw()

func spawn_target_reticle(pos: Vector2, race_k: String, dur: float = 1.1) -> void:
	var pal := _pal(race_k)
	effects.append({
		"kind": "reticle",
		"pos": pos + Vector2(0.0, -36.0),
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"age": 0.0,
		"dur": maxf(dur, 0.4),
	})
	queue_redraw()

func spawn_channel_ring(pos: Vector2, race_k: String, dur: float = 1.6) -> void:
	var pal := _pal(race_k)
	effects.append({
		"kind": "channel",
		"pos": pos,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"age": 0.0,
		"dur": maxf(dur, 0.5),
	})
	queue_redraw()

func spawn_gm_liftoff(pos: Vector2) -> void:
	var pal := _pal("gm")
	var motes: Array[Dictionary] = []
	for i in 30:
		var ang := (float(i) / 30.0) * TAU + randf_range(-0.12, 0.12)
		motes.append({
			"ang": ang,
			"rad": randf_range(24.0, 108.0),
			"rise": randf_range(130.0, 280.0),
			"sz": randf_range(3.2, 6.4),
			"swirl": randf_range(2.4, 5.4) * (-1.0 if i % 2 == 0 else 1.0),
		})
	effects.append({
		"kind": "gm_liftoff",
		"pos": pos,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"motes": motes,
		"age": 0.0,
		"dur": 1.0,
	})
	queue_redraw()

func spawn_gm_land(pos: Vector2) -> void:
	var pal := _pal("gm")
	var sparks: Array[Dictionary] = []
	for i in 26:
		var ang := (float(i) / 26.0) * TAU + randf_range(-0.14, 0.14)
		sparks.append({
			"dir": Vector2(cos(ang), sin(ang) * 0.48).normalized(),
			"spd": randf_range(135.0, 290.0),
			"len": randf_range(18.0, 38.0),
			"th": randf_range(2.8, 5.2),
		})
	effects.append({
		"kind": "gm_land",
		"pos": pos,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"sparks": sparks,
		"age": 0.0,
		"dur": 0.68,
	})
	queue_redraw()

func spawn_gm_boost_burst(pos: Vector2, lift_px: float = 0.0) -> void:
	var pal := _pal("gm")
	effects.append({
		"kind": "gm_boost_burst",
		"pos": pos + Vector2(0.0, -34.0 - lift_px),
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"age": 0.0,
		"dur": 0.60,
	})
	queue_redraw()

func spawn_gm_flight_trail(from_pos: Vector2, to_pos: Vector2, lift_px: float = 0.0, boosted: bool = false) -> void:
	if from_pos.distance_squared_to(to_pos) < 4.0:
		return
	var pal := _pal("gm")
	effects.append({
		"kind": "gm_trail",
		"from": from_pos + Vector2(0.0, -24.0 - lift_px),
		"to": to_pos + Vector2(0.0, -24.0 - lift_px),
		"boost": boosted,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"age": 0.0,
		"dur": 0.45 if boosted else 0.34,
	})
	queue_redraw()

func spawn_gm_heavy_strike(pos: Vector2, dir: Vector2) -> void:
	var strike_pos := pos + dir.normalized() * 44.0
	spawn_ki_burst(strike_pos, "gm", 240.0)
	spawn_slash(pos, dir, "gm", 1.60, false)
	spawn_gm_land(strike_pos)

func spawn_gm_ki_blast(from_pos: Vector2, to_pos: Vector2, lift_px: float = 0.0) -> void:
	var cast_origin := from_pos + Vector2(0.0, -lift_px)
	spawn_beam(cast_origin, to_pos, "gm", 38.0, 0.70)
	spawn_ki_burst(to_pos, "gm", 205.0)
	spawn_gm_boost_burst(from_pos, lift_px)

func _telegraph_colors(kind: String) -> Dictionary:
	match kind:
		"poison":
			return {"main": Color(0.24, 0.98, 0.38), "core": Color(0.80, 1.0, 0.68), "edge": Color(0.12, 0.74, 0.24)}
		"void", "shadow":
			return {"main": Color(0.76, 0.26, 1.0), "core": Color(0.96, 0.80, 1.0), "edge": Color(0.48, 0.12, 0.92)}
		"electric", "laser":
			return {"main": Color(0.16, 0.92, 1.0), "core": Color(0.90, 0.99, 1.0), "edge": Color(0.14, 0.46, 1.0)}
		"frost", "ice":
			return {"main": Color(0.46, 0.88, 1.0), "core": Color(0.94, 0.99, 1.0), "edge": Color(0.22, 0.56, 0.96)}
		"safe", "heal":
			return {"main": Color(0.22, 0.98, 0.56), "core": Color(0.86, 1.0, 0.90), "edge": Color(0.10, 0.78, 0.40)}
		_:
			return {"main": Color(1.0, 0.26, 0.12), "core": Color(1.0, 0.84, 0.46), "edge": Color(0.96, 0.08, 0.06)}

func spawn_telegraph_ring(pos: Vector2, radius: float, dur: float = 1.0, t_kind: String = "danger") -> void:
	var pal := _telegraph_colors(t_kind)
	effects.append({
		"kind": "telegraph",
		"pos": pos,
		"radius": maxf(radius, 28.0),
		"t_kind": t_kind,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"age": 0.0,
		"dur": maxf(dur, 0.25),
	})
	queue_redraw()

func spawn_hazard_zone(pos: Vector2, radius: float, dur: float = 4.0, h_kind: String = "poison") -> void:
	var pal := _telegraph_colors(h_kind)
	effects.append({
		"kind": "hazard_zone",
		"pos": pos,
		"radius": maxf(radius, 30.0),
		"h_kind": h_kind,
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"seed": randi() % 9999,
		"age": 0.0,
		"dur": maxf(dur, 0.5),
	})
	queue_redraw()

func spawn_enemy_projectile(from_pos: Vector2, to_pos: Vector2, p_kind: String = "danger", dur: float = 0.42) -> void:
	var pal := _telegraph_colors(p_kind)
	effects.append({
		"kind": "enemy_proj",
		"p_kind": p_kind,
		"from": from_pos + Vector2(0.0, -34.0),
		"to": to_pos + Vector2(0.0, -30.0),
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"seed": randi() % 9999,
		"age": 0.0,
		"dur": maxf(dur, 0.16),
	})
	queue_redraw()

func spawn_charge_line(from_pos: Vector2, to_pos: Vector2, width: float = 44.0, dur: float = 0.90, c_kind: String = "danger") -> void:
	var pal := _telegraph_colors(c_kind)
	effects.append({
		"kind": "charge_line",
		"from": from_pos,
		"to": to_pos,
		"width": maxf(width, 20.0),
		"main": pal["main"],
		"core": pal["core"],
		"edge": pal["edge"],
		"age": 0.0,
		"dur": maxf(dur, 0.25),
	})
	queue_redraw()

func _process(delta: float) -> void:
	if effects.is_empty():
		return
	var kept: Array[Dictionary] = []
	for fx: Dictionary in effects:
		fx["age"] = float(fx["age"]) + delta
		if str(fx["kind"]) == "bolt" and not bool(fx["impacted"]) and float(fx["age"]) >= float(fx["dur"]) * 0.78:
			fx["impacted"] = true
			spawn_impact(fx["to"] as Vector2 - Vector2(0.0, -34.0), str(fx.get("race", "sage")), false)
		if float(fx["age"]) < float(fx["dur"]):
			kept.append(fx)
	effects = kept
	queue_redraw()

# ==============================================================================
# AAA MULTI-LAYERED RENDERER
# ==============================================================================
func _draw() -> void:
	if effects.is_empty():
		return
	_ensure_textures()
	for fx: Dictionary in effects:
		var kind := str(fx["kind"])
		var age := float(fx["age"])
		var dur := maxf(float(fx["dur"]), 0.05)
		var p := clampf(age / dur, 0.0, 1.0)
		var fade := pow(1.0 - p, 1.32)
		var main_c: Color = fx["main"]
		var core_c: Color = fx["core"]

		if kind == "slash":
			var pos: Vector2 = fx["pos"]
			var ang: float = float(fx["ang"])
			var sc: float = float(fx["scale"])
			var flip_s: bool = bool(fx["flip"])
			var edge_c: Color = fx["edge"]
			var race_k := str(fx.get("race", "legend"))
			var sweep_dir := -1.0 if flip_s else 1.0
			var head_a := ang + sweep_dir * lerpf(-1.32, 1.42, clampf(p * 1.48, 0.0, 1.0))
			var tail_a := ang + sweep_dir * lerpf(-1.38, 0.62, clampf(p * 1.08, 0.0, 1.0))
			var outer_r := (88.0 + p * 42.0) * sc
			var inner_r := (44.0 + p * 28.0) * sc
			var steps := 18

			# Outer heat-aura crescent + razor main crescent
			var poly_outer := PackedVector2Array()
			var poly_core := PackedVector2Array()
			for i in steps + 1:
				var t := float(i) / float(steps)
				var a := lerpf(tail_a, head_a, t)
				var taper := sin(pow(t, 0.8) * PI)
				var r_o := lerpf(inner_r, outer_r, 0.25 + 0.75 * taper)
				var r_c := lerpf(inner_r + (outer_r - inner_r) * 0.45, outer_r, 0.45 + 0.55 * taper)
				poly_outer.append(pos + Vector2(cos(a) * r_o, sin(a) * r_o * 0.62))
				poly_core.append(pos + Vector2(cos(a) * r_c, sin(a) * r_c * 0.62))
			for i in range(steps, -1, -1):
				var t := float(i) / float(steps)
				var a := lerpf(tail_a, head_a, t)
				var r_i := lerpf(inner_r, outer_r, 0.10 * (1.0 - t))
				var r_ci := lerpf(inner_r, outer_r, 0.58)
				poly_outer.append(pos + Vector2(cos(a) * r_i, sin(a) * r_i * 0.62))
				poly_core.append(pos + Vector2(cos(a) * r_ci, sin(a) * r_ci * 0.62))

			var head_p := pos + Vector2(cos(head_a) * outer_r * 0.90, sin(head_a) * outer_r * 0.56)
			_draw_glow(head_p, 76.0 * sc, 56.0 * sc, Color(edge_c.r, edge_c.g, edge_c.b, 0.56 * fade))
			draw_colored_polygon(poly_outer, Color(edge_c.r, edge_c.g, edge_c.b, 0.46 * fade))
			draw_colored_polygon(poly_core, Color(main_c.r, main_c.g, main_c.b, 0.78 * fade))

			var arc_pts := PackedVector2Array()
			var inner_pts := PackedVector2Array()
			for i in steps + 1:
				var a := lerpf(tail_a, head_a, float(i) / float(steps))
				arc_pts.append(pos + Vector2(cos(a) * outer_r, sin(a) * outer_r * 0.62))
				inner_pts.append(pos + Vector2(cos(a) * lerpf(inner_r, outer_r, 0.72), sin(a) * lerpf(inner_r, outer_r, 0.72) * 0.62))
			draw_polyline(arc_pts, Color(edge_c.r, edge_c.g, edge_c.b, 0.88 * fade), 9.0 * sc, true)
			draw_polyline(arc_pts, Color(core_c.r, core_c.g, core_c.b, 0.98 * fade), 3.6 * sc, true)
			draw_polyline(inner_pts, Color(main_c.r, main_c.g, main_c.b, 0.64 * fade), 2.2 * sc, true)

			# Anamorphic starburst flare right on the blade tip!
			_draw_flare(head_p, 52.0 * sc * (0.65 + 0.55 * (1.0 - p)), Color(core_c.r, core_c.g, core_c.b, 0.92 * fade), head_a)

			# Crackling arc along blade for electric / sage / gm slashes
			if race_k in ["android", "sage", "gm"] and p < 0.65:
				var tail_p := pos + Vector2(cos(tail_a) * outer_r * 0.85, sin(tail_a) * outer_r * 0.54)
				_draw_forked_lightning(tail_p, head_p, main_c, core_c, edge_c, 2.2 * sc, fade * 0.90, int(fx["seed"]) + int(age * 20.0), 5, 16.0, 1)

			for sp: Dictionary in fx["sparks"]:
				var sdir: Vector2 = sp["dir"]
				var sp_p := pos + sdir * (float(sp["spd"]) * age)
				_draw_velocity_spark(sp_p, sdir, float(sp["len"]) * (1.0 - p * 0.35), float(sp["th"]) * (1.0 - p * 0.45), edge_c, core_c, 0.95 * fade)

		elif kind == "bolt":
			var from_p: Vector2 = fx["from"]
			var to_p: Vector2 = fx["to"]
			var sc: float = float(fx["scale"])
			var edge_c: Color = fx["edge"]
			var race_k := str(fx.get("race", "sage"))
			var head := from_p.lerp(to_p, clampf(p * 1.18, 0.0, 1.0))
			var tail := from_p.lerp(to_p, clampf(p * 1.18 - 0.55, 0.0, 1.0))
			var dir_v := (to_p - from_p)
			var perp := dir_v.orthogonal().normalized() if dir_v.length_squared() > 1.0 else Vector2(0, 1)

			# Tapered plasma ribbon comet tail
			var rpoly := PackedVector2Array([
				tail,
				head + perp * (11.0 * sc),
				head + dir_v.normalized() * (14.0 * sc),
				head - perp * (11.0 * sc),
			])
			draw_colored_polygon(rpoly, Color(edge_c.r, edge_c.g, edge_c.b, 0.55 * fade))
			draw_line(tail, head, Color(main_c.r, main_c.g, main_c.b, 0.94 * fade), 9.5 * sc, true)
			draw_line(tail.lerp(head, 0.25), head, Color(core_c.r, core_c.g, core_c.b, 0.98 * fade), 4.4 * sc, true)

			# Crackling micro-bolts spiralling around Android/Sage/GM projectiles!
			if race_k in ["android", "sage", "gm"]:
				_draw_forked_lightning(tail, head, main_c, core_c, edge_c, 2.0 * sc, fade * 0.92, int(fx["seed"]) + int(age * 24.0), 5, 14.0 * sc, 2)

			_draw_glow(head, 52.0 * sc, 52.0 * sc, Color(edge_c.r, edge_c.g, edge_c.b, 0.78 * fade))
			_draw_flare(head, 44.0 * sc, Color(core_c.r, core_c.g, core_c.b, 0.96 * fade), dir_v.angle())
			draw_circle(head, 8.5 * sc, Color(core_c.r, core_c.g, core_c.b, 0.98 * fade))

		elif kind == "lightning":
			var from_p: Vector2 = fx["from"]
			var to_p: Vector2 = fx["to"]
			var edge_c: Color = fx["edge"]
			var lw: float = float(fx.get("width", 3.8))
			var tick_l := int(age * 22.0)
			var lfade := pow(1.0 - p, 0.9)
			_draw_forked_lightning(from_p, to_p, main_c, core_c, edge_c, lw * (1.2 - p * 0.5), lfade, int(fx["seed"]) + tick_l, 9, 30.0, 3)
			_draw_forked_lightning(from_p, to_p, edge_c, core_c, main_c, lw * 0.65, lfade * 0.72, int(fx["seed"]) + tick_l + 99, 7, 22.0, 2)
			_draw_glow(to_p, 78.0 * lfade, 56.0 * lfade, Color(main_c.r, main_c.g, main_c.b, 0.78 * lfade))
			_draw_flare(to_p, 68.0 * lfade, Color(core_c.r, core_c.g, core_c.b, 0.96 * lfade), age * 2.4)
			_draw_iso_ring(to_p + Vector2(0.0, 18.0), lerpf(18.0, 96.0, p), Color(main_c.r, main_c.g, main_c.b, 0.85 * lfade), 0.48)

		elif kind == "shield":
			var pos: Vector2 = fx["pos"]
			var ground_p: Vector2 = fx.get("ground", pos + Vector2(0.0, 34.0))
			var edge_c: Color = fx["edge"]
			var rad := lerpf(30.0, 82.0, minf(p * 3.2, 1.0)) + sin(p * 16.0) * 2.4
			var sfade := sin(minf(p * 4.5, 1.0) * PI * 0.5) * pow(1.0 - p, 0.85)
			_draw_iso_rune(ground_p, rad * 0.92, age * 1.4, Color(main_c.r, main_c.g, main_c.b, 0.72 * sfade), 0.44)
			_draw_glow(pos, rad * 1.38, rad * 1.20, Color(edge_c.r, edge_c.g, edge_c.b, 0.38 * sfade))
			var hex := PackedVector2Array()
			for i in 7:
				var a := (float(i) / 6.0) * TAU + age * 0.65
				hex.append(pos + Vector2(cos(a) * rad, sin(a) * rad * 0.86))
			draw_colored_polygon(hex, Color(main_c.r * 0.55, main_c.g * 0.72, main_c.b, 0.24 * sfade))
			# Internal hexagonal energy lattice spokes
			for i in 6:
				draw_line(pos, hex[i], Color(core_c.r, core_c.g, core_c.b, 0.26 * sfade), 1.6, true)
			draw_polyline(hex, Color(edge_c.r, edge_c.g, edge_c.b, 0.92 * sfade), 6.2, true)
			draw_polyline(hex, Color(core_c.r, core_c.g, core_c.b, 0.96 * sfade), 2.4, true)
			draw_arc(pos, rad * 0.72, 0.0, TAU, 32, Color(main_c.r, main_c.g, main_c.b, 0.72 * sfade), 2.6, true)
			_draw_flare(pos + Vector2(0.0, -rad * 0.76), 34.0 * sfade, Color(core_c.r, core_c.g, core_c.b, 0.86 * sfade), age * 1.5)

		elif kind == "burst":
			var pos: Vector2 = fx["pos"]
			var edge_c: Color = fx["edge"]
			var race_k := str(fx.get("race", "legend"))
			var max_r: float = float(fx["radius"])
			var cur_r := lerpf(24.0, max_r, 1.0 - pow(1.0 - p, 2.35))
			var cur_r2 := lerpf(16.0, max_r * 0.76, 1.0 - pow(1.0 - p, 1.75))

			# Rotating sacred ground sigil + soft energy mist core
			_draw_iso_rune(pos, max_r * (0.45 + 0.45 * minf(p * 2.2, 1.0)), age * 1.9, Color(main_c.r, main_c.g, main_c.b, 0.68 * fade), 0.48)
			draw_texture_rect(_smoke_tex, Rect2(pos.x - cur_r * 0.92, pos.y - cur_r * 0.56, cur_r * 1.84, cur_r * 1.12), false, Color(edge_c.r, edge_c.g, edge_c.b, 0.42 * fade))
			_draw_glow(pos, cur_r * 1.15, cur_r * 0.72, Color(main_c.r, main_c.g, main_c.b, 0.56 * fade))

			# Radiant ground cracks
			var cracks: Array = fx.get("cracks", [])
			for cr_pts: PackedVector2Array in cracks:
				var shifted := PackedVector2Array()
				for pt: Vector2 in cr_pts:
					shifted.append(pos + pt * clampf(p * 2.4, 0.22, 1.0))
				draw_polyline(shifted, Color(edge_c.r, edge_c.g, edge_c.b, 0.78 * fade), 4.6 * fade + 1.0, true)
				draw_polyline(shifted, Color(core_c.r, core_c.g, core_c.b, 0.94 * fade), 1.9 * fade + 0.6, true)

			# Textured twin shockwave rings!
			_draw_iso_ring(pos, cur_r, Color(edge_c.r, edge_c.g, edge_c.b, 0.94 * fade), 0.50)
			_draw_iso_ring(pos, cur_r * 0.96, Color(core_c.r, core_c.g, core_c.b, 0.85 * fade), 0.50)
			_draw_iso_ring(pos, cur_r2, Color(main_c.r, main_c.g, main_c.b, 0.82 * fade), 0.50)

			# Upward erupting anime flame/energy wisps around blast rim!
			for wi in 10:
				var wa := (float(wi) / 10.0) * TAU + float(int(fx.get("seed", 1)) % 7) * 0.3
				var wr := cur_r * (0.42 + 0.35 * _hash01(wi * 17 + int(fx.get("seed", 1))))
				var wx := pos.x + cos(wa) * wr
				var wy := pos.y + sin(wa) * wr * 0.48 - p * 42.0
				var ww := (34.0 + 18.0 * _hash01(wi * 31)) * (1.0 - p * 0.35)
				var wh := (76.0 + 42.0 * _hash01(wi * 47)) * sin(clampf(p * 1.4, 0.0, 1.0) * PI)
				if wh > 4.0:
					draw_texture_rect(_wisp_tex, Rect2(wx - ww * 0.5, wy - wh * 0.82, ww, wh), false, Color(main_c.r, main_c.g, main_c.b, 0.62 * fade))

			# 4 Forked radial electrical discharges on burst!
			if p < 0.72:
				var btick := int(age * 20.0)
				var bcnt := 5 if race_k in ["android", "sage", "gm"] else 3
				for li in bcnt:
					var la := (float(li) / float(bcnt)) * TAU + float(btick) * 0.55
					var l_end := pos + Vector2(cos(la) * cur_r * 0.92, sin(la) * cur_r * 0.46)
					_draw_forked_lightning(pos + Vector2(0.0, -24.0), l_end, main_c, core_c, edge_c, 2.5, fade * 0.90, int(fx.get("seed", 7)) + li * 43 + btick, 6, 18.0, 2)

			# Center optical starburst flash at peak
			if p < 0.42:
				var fl_a := sin((p / 0.42) * PI)
				_draw_flare(pos + Vector2(0.0, -24.0), max_r * 0.72 * (0.6 + p), Color(core_c.r, core_c.g, core_c.b, 0.94 * fl_a), age * 1.2)

			# Directional velocity sparks!
			for sp: Dictionary in fx["sparks"]:
				var sdir: Vector2 = sp["dir"]
				var sp_p := pos + sdir * (float(sp["spd"]) * age) + Vector2(0.0, -26.0 * p)
				_draw_velocity_spark(sp_p, sdir, float(sp["len"]) * (1.0 - p * 0.40), float(sp["th"]) * (1.0 - p * 0.45), edge_c, core_c, 0.94 * fade)

		elif kind == "teleport":
			var pos: Vector2 = fx["pos"]
			var edge_c: Color = fx["edge"]
			var bw := lerpf(46.0, 12.0, p)
			var bh := 290.0 * (1.0 - p * 0.22)
			_draw_iso_rune(pos, lerpf(32.0, 108.0, 1.0 - pow(1.0 - p, 2.0)), age * 2.8, Color(main_c.r, main_c.g, main_c.b, 0.86 * fade), 0.46)
			_draw_iso_rune(pos, lerpf(24.0, 74.0, p), -age * 3.6, Color(core_c.r, core_c.g, core_c.b, 0.78 * fade), 0.46)
			_draw_glow(pos + Vector2(0.0, -bh * 0.42), bw * 2.4, bh * 0.62, Color(main_c.r, main_c.g, main_c.b, 0.58 * fade))
			_draw_glow(pos + Vector2(0.0, -bh * 0.38), bw * 0.85, bh * 0.56, Color(core_c.r, core_c.g, core_c.b, 0.92 * fade))
			_draw_iso_ring(pos, lerpf(18.0, 108.0, 1.0 - pow(1.0 - p, 2.0)), Color(core_c.r, core_c.g, core_c.b, 0.90 * fade), 0.46)
			_draw_flare(pos + Vector2(0.0, -48.0), 76.0 * fade, Color(core_c.r, core_c.g, core_c.b, 0.90 * fade), age * 2.0)
			for m: Dictionary in fx["motes"]:
				var a := float(m["ang"]) + p * 4.6
				var r := float(m["rad"]) * (1.0 - p * 0.45)
				var mp := pos + Vector2(cos(a) * r, sin(a) * r * 0.46 - float(m["rise"]) * p)
				_draw_velocity_spark(mp, Vector2(0.0, -1.0), 22.0 * (1.0 - p * 0.4), float(m["sz"]) * 0.85, main_c, core_c, 0.92 * fade)

		elif kind == "pillar":
			var pos: Vector2 = fx["pos"]
			var edge_c: Color = fx["edge"]
			# Stage 1 (p < 0.24): Inward Ki Convergence Implosion + Rotating Rune Seal
			if p < 0.24:
				var imp := p / 0.24
				var imp_r := lerpf(225.0, 24.0, imp * imp)
				_draw_iso_rune(pos, imp_r * 0.85, -age * 4.5, Color(main_c.r, main_c.g, main_c.b, 0.84), 0.48)
				_draw_iso_ring(pos, imp_r, Color(core_c.r, core_c.g, core_c.b, 0.88), 0.48)
				for si in 16:
					var sa := (float(si) / 16.0) * TAU + imp * 1.6
					_draw_tapered_ray(pos + Vector2(cos(sa) * imp_r * 0.45, sin(sa) * imp_r * 0.22 - 30.0), sa, imp_r * 0.75, 4.0, Color(core_c.r, core_c.g, core_c.b, 0.68), 0.52)

			# Stage 2 & 3: Towering Anime Plasma Pillar, 22 Flame Wisps, Double Helix, 14 Forked Lightning Bolts, Starburst & Rocks
			var beam_p := clampf((p - 0.06) / 0.94, 0.0, 1.0)
			var beam_fade := pow(1.0 - beam_p, 1.22)
			var grow := sin(minf(beam_p * 3.4, 1.0) * PI * 0.5)

			var cracks: Array = fx.get("cracks", [])
			for cr_pts: PackedVector2Array in cracks:
				var shifted := PackedVector2Array()
				for pt: Vector2 in cr_pts:
					shifted.append(pos + pt * clampf(beam_p * 3.2, 0.20, 1.0))
				draw_polyline(shifted, Color(edge_c.r, edge_c.g, edge_c.b, 0.64 * beam_fade), 3.6 * beam_fade + 0.8, true)
				draw_polyline(shifted, Color(core_c.r, core_c.g, core_c.b, 0.84 * beam_fade), 1.5 * beam_fade + 0.4, true)

			var cr_r1 := lerpf(32.0, 285.0, 1.0 - pow(1.0 - beam_p, 2.5))
			var cr_r2 := lerpf(20.0, 210.0, 1.0 - pow(1.0 - beam_p, 1.9))
			_draw_iso_rune(pos, 118.0 * grow + 24.0, age * 2.2, Color(main_c.r, main_c.g, main_c.b, 0.82 * beam_fade), 0.48)
			_draw_iso_ring(pos, cr_r1, Color(edge_c.r, edge_c.g, edge_c.b, 0.86 * beam_fade), 0.48)
			_draw_iso_ring(pos, cr_r2, Color(core_c.r, core_c.g, core_c.b, 0.90 * beam_fade), 0.48)

			var pw := lerpf(34.0, 114.0, grow) * (1.0 - beam_p * 0.42) * (1.0 + sin(age * 28.0) * 0.08)
			var ph := 470.0 * clampf(beam_p * 4.5, 0.35, 1.0)
			_draw_glow(pos + Vector2(0.0, -ph * 0.46), pw * 2.1, ph * 0.62, Color(edge_c.r, edge_c.g, edge_c.b, 0.38 * beam_fade))
			_draw_glow(pos + Vector2(0.0, -ph * 0.44), pw * 1.12, ph * 0.56, Color(main_c.r, main_c.g, main_c.b, 0.46 * beam_fade))
			_draw_glow(pos + Vector2(0.0, -ph * 0.40), pw * 0.44, ph * 0.48, Color(core_c.r, core_c.g, core_c.b, 0.58 * beam_fade))

			# 22 Roaring feathered plasma flame wisps shooting skyward
			for wi in 22:
				var h0 := _hash01(wi * 83 + 17)
				var h1 := _hash01(wi * 173 + 29)
				var wph := fposmod(beam_p * (1.65 + 0.95 * h0) + h1 * 0.55, 1.0)
				var side_f := (h0 - 0.5) * 2.0
				var wx := pos.x + side_f * (pw * (0.32 + 0.86 * (1.0 - wph * 0.42))) + sin(wph * 9.5 + float(wi)) * 12.0
				var wy := pos.y - 12.0 - wph * (ph * 0.80)
				var ww := (1.0 - wph * 0.40) * (38.0 + 26.0 * h1)
				var wh := (1.0 - wph * 0.25) * (98.0 + 62.0 * h0)
				var wcol := edge_c.lerp(main_c, wph * 0.68)
				wcol.a = sin(wph * PI) * 0.54 * beam_fade
				draw_texture_rect(_wisp_tex, Rect2(wx - ww * 0.5, wy - wh * 0.75, ww, wh), false, wcol)

			# Anamorphic starburst lens flare at detonation peak
			if beam_p < 0.50:
				var fl_a := sin((beam_p / 0.50) * PI)
				var fc := pos + Vector2(0.0, -52.0)
				_draw_flare(fc, 220.0 * (0.65 + beam_p * 0.7), Color(core_c.r, core_c.g, core_c.b, 0.82 * fl_a), age * 0.9)
				_draw_flare(fc, 165.0 * (0.65 + beam_p * 0.7), Color(main_c.r, main_c.g, main_c.b, 0.65 * fl_a), -age * 1.2 + 0.78)

			# Twin luminous plasma helix ribbons
			for strand in 2:
				var hpts := PackedVector2Array()
				for hi in 36:
					var frac := float(hi) / 35.0
					var ha := frac * 14.0 - age * 16.0 + float(strand) * PI
					var hrad := lerpf(pw * 1.08, pw * 0.34, frac)
					hpts.append(pos + Vector2(cos(ha) * hrad, -10.0 - frac * ph))
				draw_polyline(hpts, Color(edge_c.r, edge_c.g, edge_c.b, 0.42 * beam_fade), 6.2 * beam_fade + 1.2, true)
				draw_polyline(hpts, Color(main_c.r, main_c.g, main_c.b, 0.68 * beam_fade), 3.4 * beam_fade + 0.8, true)
				draw_polyline(hpts, Color(core_c.r, core_c.g, core_c.b, 0.90 * beam_fade), 1.5 * beam_fade + 0.4, true)

			# 14 Forked live-crackling Ki lightning arcs (vertical + ground snaps with branches!)
			var tick := int(age * 18.0)
			for bd: Dictionary in fx["bolts"]:
				var bseed := int(bd["seed"]) + tick * 7
				if bool(bd.get("is_ground", false)):
					var ga := float(bd["ground_ang"]) + sin(age * 3.0 + float(bseed)) * 0.14
					var gr := float(bd["ground_r"]) * (0.45 + 0.68 * grow)
					var g_end := pos + Vector2(cos(ga) * gr, sin(ga) * gr * 0.48)
					var g_start := pos + Vector2(cos(ga) * 20.0, -56.0)
					_draw_forked_lightning(g_start, g_end, main_c, core_c, edge_c, 2.4 * beam_fade + 0.7, beam_fade, bseed, 6, 22.0, 2)
				else:
					var bx := float(bd["bx"]) * (0.55 + 0.55 * grow)
					var bh := float(bd["bh"])
					_draw_forked_lightning(pos + Vector2(bx, -8.0), pos + Vector2(bx * 0.82, -bh), main_c, core_c, edge_c, 2.6 * beam_fade + 0.8, beam_fade, bseed, 8, 28.0, 2)

			# Levitating glowing rock shards
			for rk: Dictionary in fx.get("rocks", []):
				var rp := clampf((p - float(rk["delay"])) / maxf(1.0 - float(rk["delay"]), 0.1), 0.0, 1.0)
				if rp <= 0.0:
					continue
				var r_fade := sin(rp * PI)
				var ra := float(rk["ang"]) + rp * 0.7
				var rrad := float(rk["rad"]) * (0.82 + rp * 0.34)
				var rpos := pos + Vector2(cos(ra) * rrad, sin(ra) * rrad * 0.50 - float(rk["rise"]) * pow(rp, 0.80))
				var rsz := float(rk["sz"]) * (1.0 - rp * 0.25)
				var rrot := float(rk["rot"]) + float(rk["spin"]) * age
				var poly := PackedVector2Array()
				for v in 5:
					var va := rrot + float(v) * (TAU / 5.0)
					var vr := rsz * (1.0 if v % 2 == 0 else 0.68)
					poly.append(rpos + Vector2(cos(va) * vr, sin(va) * vr))
				_draw_glow(rpos, rsz * 2.4, rsz * 2.4, Color(edge_c.r, edge_c.g, edge_c.b, 0.44 * r_fade))
				draw_colored_polygon(poly, Color(edge_c.r * 0.65, edge_c.g * 0.55, edge_c.b * 0.45, 0.75 * r_fade))
				poly.append(poly[0])
				draw_polyline(poly, Color(core_c.r, core_c.g, core_c.b, 0.92 * r_fade), 1.6, true)

			# 48 Spiraling velocity flame embers
			for em: Dictionary in fx.get("embers", []):
				var ep := clampf((p - float(em["delay"])) / maxf(1.0 - float(em["delay"]), 0.1), 0.0, 1.0)
				if ep <= 0.0:
					continue
				var efade := pow(1.0 - ep, 1.15)
				var ea := float(em["ang"]) + float(em["swirl"]) * ep
				var erad := float(em["rad"]) * (1.0 - ep * 0.35)
				var epos := pos + Vector2(cos(ea) * erad, sin(ea) * erad * 0.48 - float(em["rise"]) * ep)
				var esz := float(em["sz"]) * (1.0 - ep * 0.45)
				_draw_velocity_spark(epos, Vector2(-sin(ea) * 0.35, -1.0).normalized(), esz * 4.2, esz * 0.85, main_c, core_c, 0.90 * efade)

		elif kind == "impact":
			var pos: Vector2 = fx["pos"]
			var is_c: bool = bool(fx["crit"])
			var edge_c: Color = fx.get("edge", main_c) as Color
			var rad := (82.0 if is_c else 52.0) * (0.58 + p * 0.82)
			_draw_glow(pos, rad * 1.15, rad * 1.15, Color(edge_c.r, edge_c.g, edge_c.b, 0.72 * fade))
			_draw_iso_ring(pos, rad * 0.88, Color(main_c.r, main_c.g, main_c.b, 0.92 * fade), 0.88)
			_draw_flare(pos, rad * (1.28 if is_c else 0.92), Color(core_c.r, core_c.g, core_c.b, 0.96 * fade), 0.35 if is_c else 0.0)
			if is_c and p < 0.65:
				_draw_forked_lightning(pos + Vector2(-rad * 0.75, -rad * 0.4), pos + Vector2(rad * 0.75, rad * 0.4), main_c, core_c, edge_c, 2.2, fade, int(fx.get("seed", 3)) + int(age * 20.0), 5, 16.0, 1)
			for sp: Dictionary in fx["sparks"]:
				var sdir: Vector2 = sp["dir"]
				var sp_p := pos + sdir * (float(sp["spd"]) * age)
				_draw_velocity_spark(sp_p, sdir, float(sp["len"]) * (1.0 - p * 0.42), float(sp["th"]) * (1.0 - p * 0.45), main_c, core_c, 0.95 * fade)

		elif kind == "heal":
			var pos: Vector2 = fx["pos"]
			_draw_iso_rune(pos, lerpf(36.0, 80.0, minf(p * 1.8, 1.0)), age * 1.5, Color(main_c.r, main_c.g, main_c.b, 0.82 * fade), 0.45)
			_draw_iso_ring(pos, lerpf(20.0, 82.0, p), Color(core_c.r, core_c.g, core_c.b, 0.86 * fade), 0.45)
			_draw_glow(pos + Vector2(0.0, -44.0), 66.0, 88.0, Color(main_c.r, main_c.g, main_c.b, 0.44 * fade))
			for m: Dictionary in fx["motes"]:
				var mx := pos.x + float(m["ox"]) + sin(p * 6.5 + float(m["ph"])) * 10.0
				var my := pos.y + float(m["oy"]) - float(m["rise"]) * p
				var msz := float(m["sz"]) * (1.0 - p * 0.40)
				_draw_flare(Vector2(mx, my), msz * 3.4, Color(main_c.r, main_c.g, main_c.b, 0.78 * fade), age * 2.0)
				draw_circle(Vector2(mx, my), maxf(1.5, msz * 0.55), Color(core_c.r, core_c.g, core_c.b, 0.98 * fade))

		elif kind == "beam":
			var from_p: Vector2 = fx["from"]
			var to_p: Vector2 = fx["to"]
			var e_col: Color = fx.get("edge", main_c) as Color
			var bw: float = float(fx.get("width", 28.0))
			var pulse_b := 0.84 + 0.16 * sin(age * 48.0)
			var bfade := clampf((1.0 - p) * 2.2, 0.0, 1.0)
			var bdir := (to_p - from_p)
			var blen := maxf(bdir.length(), 1.0)
			var bnorm := bdir / blen
			var bperp := bnorm.orthogonal()

			# 3-layer pulsing plasma beam core
			draw_line(from_p, to_p, Color(e_col.r, e_col.g, e_col.b, 0.46 * bfade), bw * 1.38 * pulse_b * bfade, true)
			draw_line(from_p, to_p, Color(main_c.r, main_c.g, main_c.b, 0.86 * bfade), bw * 0.62 * pulse_b * bfade, true)
			draw_line(from_p, to_p, Color(core_c.r, core_c.g, core_c.b, 0.98 * bfade), maxf(4.2, bw * 0.24) * pulse_b * bfade, true)

			# Twin spiraling energy ribbons wrapping around the beam!
			for st in 2:
				var hpts := PackedVector2Array()
				for hi in 24:
					var t := float(hi) / 23.0
					var wave := sin(t * 15.0 - age * 26.0 + float(st) * PI) * (bw * 0.55 * bfade)
					hpts.append(from_p.lerp(to_p, t) + bperp * wave)
				draw_polyline(hpts, Color(core_c.r, core_c.g, core_c.b, 0.72 * bfade), 2.2 * bfade, true)

			# 2 Forked electrical discharges crackling along the beam!
			var btick := int(age * 22.0)
			_draw_forked_lightning(from_p, to_p, main_c, core_c, e_col, 2.4 * bfade, bfade * 0.92, int(fx.get("seed", 5)) + btick, 8, bw * 0.85, 2)

			# Charge flare at emitter + detonation shockwave & flare at target!
			_draw_glow(from_p, 52.0 * bfade, 52.0 * bfade, Color(main_c.r, main_c.g, main_c.b, 0.86 * bfade))
			_draw_flare(from_p, 58.0 * bfade, Color(core_c.r, core_c.g, core_c.b, 0.96 * bfade), age * 3.0)
			_draw_glow(to_p, 82.0 * pulse_b * bfade, 68.0 * pulse_b * bfade, Color(e_col.r, e_col.g, e_col.b, 0.88 * bfade))
			_draw_flare(to_p, 88.0 * pulse_b * bfade, Color(core_c.r, core_c.g, core_c.b, 0.98 * bfade), -age * 2.5)
			_draw_iso_ring(to_p + Vector2(0.0, 18.0), lerpf(24.0, 118.0, p), Color(main_c.r, main_c.g, main_c.b, 0.88 * bfade), 0.50)

		elif kind == "light_circle":
			var pos: Vector2 = fx["pos"]
			var rad: float = float(fx["radius"])
			var e_col: Color = fx.get("edge", main_c) as Color
			var lfade := clampf(minf(p * 6.0, (1.0 - p) * 4.0), 0.0, 1.0)
			_draw_iso_rune(pos, rad, age * 0.85, Color(main_c.r, main_c.g, main_c.b, 0.86 * lfade), 0.46)
			_draw_iso_rune(pos, rad * 0.64, -age * 1.25, Color(e_col.r, e_col.g, e_col.b, 0.65 * lfade), 0.46)
			_draw_glow(pos, rad * 0.85, rad * 0.42, Color(main_c.r, main_c.g, main_c.b, 0.24 * lfade))
			for mi in 8:
				var ma := age * 1.1 + float(mi) * (TAU / 8.0)
				var mph := fposmod(age * 0.9 + float(mi) * 0.13, 1.0)
				var mp := pos + Vector2(cos(ma) * rad * 0.78, sin(ma) * rad * 0.36 - mph * 56.0)
				_draw_flare(mp, 14.0 * sin(mph * PI), Color(core_c.r, core_c.g, core_c.b, 0.84 * lfade), age * 2.0)

		elif kind == "dash":
			var from_p: Vector2 = fx["from"]
			var to_p: Vector2 = fx["to"]
			var e_col: Color = fx.get("edge", main_c) as Color
			var ddir := (to_p - from_p)
			draw_line(from_p, to_p, Color(e_col.r, e_col.g, e_col.b, 0.48 * fade), 28.0 * fade, true)
			draw_line(from_p, to_p, Color(main_c.r, main_c.g, main_c.b, 0.84 * fade), 13.0 * fade, true)
			draw_line(from_p, to_p, Color(core_c.r, core_c.g, core_c.b, 0.96 * fade), 4.2 * fade, true)
			for ghost_i in 5:
				var gpos := from_p.lerp(to_p, float(ghost_i) / 4.0)
				_draw_glow(gpos, 34.0 * fade, 52.0 * fade, Color(main_c.r, main_c.g, main_c.b, 0.44 * fade))
			_draw_flare(from_p, 46.0 * fade, Color(core_c.r, core_c.g, core_c.b, 0.88 * fade), ddir.angle())

		elif kind == "reticle":
			var pos: Vector2 = fx["pos"]
			var r_rot := age * 3.4
			var rad := lerpf(58.0, 28.0, clampf(p * 3.0, 0.0, 1.0))
			var rfade := clampf((1.0 - p) * 2.5, 0.0, 1.0)
			_draw_iso_rune(pos, rad * 1.15, r_rot, Color(main_c.r, main_c.g, main_c.b, 0.78 * rfade), 1.0)
			for ti in 4:
				var ta := r_rot + float(ti) * (PI * 0.5)
				var d := Vector2(cos(ta), sin(ta))
				draw_line(pos + d * (rad * 0.52), pos + d * (rad * 1.38), Color(core_c.r, core_c.g, core_c.b, 0.96 * rfade), 2.6, true)

		elif kind == "channel":
			var pos: Vector2 = fx["pos"]
			var cfade := sin(p * PI)
			_draw_iso_rune(pos, 86.0, age * 2.0, Color(main_c.r, main_c.g, main_c.b, 0.78 * cfade), 0.45)
			for ring_i in 3:
				var rph := fposmod(age * 1.5 + float(ring_i) * 0.33, 1.0)
				var rad := lerpf(104.0, 14.0, rph)
				_draw_iso_ring(pos, rad, Color(core_c.r, core_c.g, core_c.b, rph * 0.84 * cfade), 0.45)
			_draw_glow(pos + Vector2(0.0, -36.0), 72.0 * cfade, 96.0 * cfade, Color(core_c.r, core_c.g, core_c.b, 0.44 * cfade))

		elif kind == "telegraph":
			var pos: Vector2 = fx["pos"]
			var rad: float = float(fx["radius"])
			var e_col: Color = fx.get("edge", main_c) as Color
			var pulse_t := 0.74 + 0.26 * sin(age * 18.0)
			var fill_r := maxf(8.0, rad * clampf(p, 0.0, 1.0))
			_draw_iso_rune(pos, rad, age * 1.1, Color(main_c.r, main_c.g, main_c.b, 0.76 * pulse_t), 0.48)
			draw_set_transform(pos, 0.0, Vector2(1.0, 0.48))
			draw_circle(Vector2.ZERO, rad, Color(e_col.r, e_col.g, e_col.b, 0.14 * pulse_t))
			draw_circle(Vector2.ZERO, fill_r, Color(main_c.r, main_c.g, main_c.b, 0.22 + 0.24 * p))
			draw_arc(Vector2.ZERO, rad, 0.0, TAU, 48, Color(main_c.r, main_c.g, main_c.b, 0.96), 4.4, true)
			draw_arc(Vector2.ZERO, fill_r, 0.0, TAU, 36, Color(core_c.r, core_c.g, core_c.b, 0.95), 3.0, true)
			draw_set_transform(Vector2.ZERO)

		elif kind == "hazard_zone":
			var pos: Vector2 = fx["pos"]
			var rad: float = float(fx["radius"])
			var e_col: Color = fx.get("edge", main_c) as Color
			var h_kind := str(fx.get("h_kind", "poison"))
			var hfade := clampf(minf(p * 8.0, (1.0 - p) * 5.0), 0.0, 1.0)
			var hpulse := 0.85 + 0.15 * sin(age * 7.5)
			draw_texture_rect(_smoke_tex, Rect2(pos.x - rad, pos.y - rad * 0.48, rad * 2.0, rad * 0.96), false, Color(e_col.r, e_col.g, e_col.b, 0.38 * hfade * hpulse))
			_draw_iso_rune(pos, rad, age * 0.9, Color(main_c.r, main_c.g, main_c.b, 0.78 * hfade), 0.48)
			# Rising elemental wisps / sparks inside hazard zone
			for wi in 6:
				var wph := fposmod(age * 1.15 + float(wi) * 0.17, 1.0)
				var wa := float(wi) * (TAU / 6.0) + age * 0.45
				var wr := rad * (0.28 + 0.48 * _hash01(wi * 29 + int(fx.get("seed", 1))))
				var wp := pos + Vector2(cos(wa) * wr, sin(wa) * wr * 0.48 - wph * 48.0)
				var wsz := 24.0 * sin(wph * PI)
				if wsz > 2.0:
					draw_texture_rect(_wisp_tex, Rect2(wp.x - wsz * 0.5, wp.y - wsz * 1.4, wsz, wsz * 1.9), false, Color(main_c.r, main_c.g, main_c.b, 0.62 * hfade))
			if h_kind in ["electric", "laser", "void"]:
				var ht := int(age * 14.0)
				var a1 := _hash01(ht * 13) * TAU
				var a2 := a1 + 2.2
				_draw_forked_lightning(pos + Vector2(cos(a1) * rad * 0.6, sin(a1) * rad * 0.28), pos + Vector2(cos(a2) * rad * 0.6, sin(a2) * rad * 0.28), main_c, core_c, e_col, 2.0, 0.75 * hfade, ht, 5, 14.0, 1)

		elif kind == "enemy_proj":
			var from_p: Vector2 = fx["from"]
			var to_p: Vector2 = fx["to"]
			var e_col: Color = fx.get("edge", main_c) as Color
			var head := from_p.lerp(to_p, clampf(p, 0.0, 1.0))
			var tail := from_p.lerp(to_p, clampf(p - 0.42, 0.0, 1.0))
			draw_line(tail, head, Color(e_col.r, e_col.g, e_col.b, 0.76), 14.0, true)
			draw_line(tail, head, Color(main_c.r, main_c.g, main_c.b, 0.94), 8.0, true)
			draw_line(tail.lerp(head, 0.35), head, Color(core_c.r, core_c.g, core_c.b, 0.98), 3.6, true)
			_draw_glow(head, 38.0, 38.0, Color(main_c.r, main_c.g, main_c.b, 0.84))
			_draw_flare(head, 34.0, Color(core_c.r, core_c.g, core_c.b, 0.96), (to_p - from_p).angle())

		elif kind == "charge_line":
			var from_p: Vector2 = fx["from"]
			var to_p: Vector2 = fx["to"]
			var w: float = float(fx.get("width", 42.0))
			var e_col: Color = fx.get("edge", main_c) as Color
			var dir := (to_p - from_p)
			if dir.length_squared() > 4.0:
				var perp := dir.orthogonal().normalized() * (w * 0.5)
				var poly := PackedVector2Array([from_p + perp, to_p + perp, to_p - perp, from_p - perp])
				var fill_to := from_p.lerp(to_p, clampf(p, 0.0, 1.0))
				var poly_fill := PackedVector2Array([from_p + perp * 0.86, fill_to + perp * 0.86, fill_to - perp * 0.86, from_p - perp * 0.86])
				draw_colored_polygon(poly, Color(e_col.r, e_col.g, e_col.b, 0.18))
				draw_colored_polygon(poly_fill, Color(main_c.r, main_c.g, main_c.b, 0.34 + 0.22 * p))
				poly.append(poly[0])
				draw_polyline(poly, Color(main_c.r, main_c.g, main_c.b, 0.94), 3.6, true)
				draw_line(from_p, fill_to, Color(core_c.r, core_c.g, core_c.b, 0.90), 3.0, true)
				_draw_flare(fill_to, 32.0, Color(core_c.r, core_c.g, core_c.b, 0.92), dir.angle())

		elif kind == "gm_liftoff":
			var pos: Vector2 = fx["pos"]
			var e_col: Color = fx.get("edge", main_c) as Color
			_draw_iso_rune(pos, lerpf(44.0, 148.0, pow(p, 0.55)), age * 2.2, Color(e_col.r, e_col.g, e_col.b, 0.74 * fade), 0.42)
			_draw_iso_ring(pos, lerpf(28.0, 198.0, pow(p, 0.60)), Color(main_c.r, main_c.g, main_c.b, 0.84 * fade), 0.42)
			_draw_glow(pos + Vector2(0.0, -42.0), 58.0 * (1.0 - p * 0.25), 115.0, Color(main_c.r, main_c.g, main_c.b, 0.18 * fade))
			for ri in 2:
				var rph := clampf(p * 1.38 - float(ri) * 0.26, 0.0, 1.0)
				if rph > 0.0 and rph < 1.0:
					var ry := -rph * 118.0
					var rr := lerpf(86.0, 28.0, rph)
					var ra := sin(rph * PI) * 0.72
					_draw_iso_ring(pos + Vector2(0.0, ry), rr, Color(main_c.r, main_c.g, main_c.b, ra), 0.36)
			for m: Dictionary in fx.get("motes", []):
				var ma := float(m["ang"]) + float(m["swirl"]) * p
				var mrad := float(m["rad"]) * (1.0 - p * 0.38)
				var mpos := pos + Vector2(cos(ma) * mrad, sin(ma) * mrad * 0.42 - float(m["rise"]) * p)
				var msz := float(m["sz"]) * (1.0 - p * 0.45)
				_draw_velocity_spark(mpos, Vector2(0.0, -1.0), msz * 4.0, msz * 0.85, e_col, core_c, 0.86 * fade)

		elif kind == "gm_land":
			var pos: Vector2 = fx["pos"]
			var e_col: Color = fx.get("edge", main_c) as Color
			var lr := lerpf(22.0, 184.0, pow(p, 0.56))
			_draw_iso_rune(pos, lr * 0.78, -age * 2.0, Color(e_col.r, e_col.g, e_col.b, 0.80 * fade), 0.43)
			_draw_iso_ring(pos, lr, Color(e_col.r, e_col.g, e_col.b, 0.90 * fade), 0.43)
			_draw_iso_ring(pos, lr * 0.72, Color(main_c.r, main_c.g, main_c.b, 0.82 * fade), 0.43)
			for sp: Dictionary in fx.get("sparks", []):
				var sdir: Vector2 = sp["dir"]
				var sp_p := pos + sdir * (float(sp["spd"]) * age)
				_draw_velocity_spark(sp_p, sdir, float(sp["len"]) * (1.0 - p * 0.45), float(sp["th"]) * (1.0 - p * 0.45), e_col, core_c, 0.90 * fade)

		elif kind == "gm_boost_burst":
			var pos: Vector2 = fx["pos"]
			var e_col: Color = fx.get("edge", main_c) as Color
			var br := lerpf(42.0, 178.0, pow(p, 0.52))
			_draw_iso_ring(pos + Vector2(0.0, 18.0), br, Color(e_col.r, e_col.g, e_col.b, 0.78 * fade), 0.44)
			_draw_iso_ring(pos + Vector2(0.0, 18.0), br * 0.76, Color(main_c.r, main_c.g, main_c.b, 0.82 * fade), 0.44)

		elif kind == "gm_trail":
			var from_p: Vector2 = fx["from"]
			var to_p: Vector2 = fx["to"]
			var boosted: bool = bool(fx.get("boost", false))
			var e_col: Color = fx.get("edge", main_c) as Color
			var dir_v := (to_p - from_p)
			var perp := dir_v.orthogonal().normalized() if dir_v.length_squared() > 1.0 else Vector2(0.0, 1.0)
			var spread := 24.0 if boosted else 15.0
			var w0 := (9.5 if boosted else 5.5) * fade
			var w1 := (2.2 if boosted else 1.2) * fade
			var mid_poly := PackedVector2Array([
				from_p + perp * w1,
				to_p + perp * w0,
				to_p - perp * w0,
				from_p - perp * w1,
			])
			draw_colored_polygon(mid_poly, Color(main_c.r, main_c.g, main_c.b, (0.28 if boosted else 0.18) * fade))
			draw_line(from_p, to_p, Color(core_c.r, core_c.g, core_c.b, (0.48 if boosted else 0.30) * fade), (2.6 if boosted else 1.6) * fade, true)
			draw_line(from_p + perp * (spread * 0.58), to_p + perp * spread, Color(e_col.r, e_col.g, e_col.b, (0.56 if boosted else 0.34) * fade), (2.8 if boosted else 1.7) * fade, true)
			draw_line(from_p - perp * (spread * 0.58), to_p - perp * spread, Color(e_col.r, e_col.g, e_col.b, (0.56 if boosted else 0.34) * fade), (2.8 if boosted else 1.7) * fade, true)

		elif kind == "footstep_water":
			var pos: Vector2 = fx["pos"]
			var big: bool = bool(fx.get("dodge", false))
			var max_r := 52.0 if big else 32.0
			var r1 := lerpf(6.0, max_r, pow(p, 0.62))
			var r2 := lerpf(3.0, max_r * 0.66, pow(p, 0.78))
			_draw_iso_ring(pos, r1, Color(0.56, 0.94, 1.0, 0.62 * fade), 0.44)
			if p > 0.14:
				_draw_iso_ring(pos, r2, Color(0.86, 0.98, 1.0, 0.48 * fade), 0.44)
			for sp: Dictionary in fx.get("drops", []):
				var dpos := pos + (sp["vel"] as Vector2) * age + Vector2(0.0, 140.0 * age * age)
				draw_circle(dpos, float(sp["sz"]) * (1.0 - p * 0.45), Color(0.76, 0.96, 1.0, 0.72 * fade))

		elif kind == "footstep_dust":
			var pos: Vector2 = fx["pos"]
			var e_col: Color = fx.get("edge", main_c) as Color
			for pf: Dictionary in fx.get("puffs", []):
				var ppos := pos + (pf["vel"] as Vector2) * age
				var rad := lerpf(float(pf["r0"]), float(pf["r1"]), p)
				if _smoke_tex != null:
					draw_set_transform(ppos, float(pf["rot"]) + age * 1.6, Vector2.ONE)
					draw_texture_rect(_smoke_tex, Rect2(-rad, -rad, rad * 2.0, rad * 2.0), false, Color(main_c.r, main_c.g, main_c.b, float(pf["a"]) * fade))
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				else:
					_draw_glow(ppos, rad, rad * 0.75, Color(main_c.r, main_c.g, main_c.b, float(pf["a"]) * fade))
				if bool(pf.get("spark", false)):
					draw_circle(ppos, 2.2 * (1.0 - p * 0.5), Color(e_col.r, e_col.g, e_col.b, 0.78 * fade))

func spawn_footstep_fx(world_iso_pos: Vector2, land: String, in_water: bool, is_dodge: bool = false) -> void:
	if effects.size() > 72:
		return
	if in_water:
		var drops: Array[Dictionary] = []
		var cnt := 6 if is_dodge else 3
		for _i in cnt:
			var ang := randf() * TAU
			var spd := randf_range(22.0, 56.0 if is_dodge else 38.0)
			drops.append({
				"vel": Vector2(cos(ang) * spd, -randf_range(34.0, 68.0)),
				"sz": randf_range(1.8, 3.2),
			})
		effects.append({
			"kind": "footstep_water",
			"pos": world_iso_pos + Vector2(0.0, 4.0),
			"age": 0.0,
			"dur": 0.58 if is_dodge else 0.46,
			"dodge": is_dodge,
			"drops": drops,
			"main": Color(0.50, 0.92, 1.0),
			"core": Color(0.92, 0.99, 1.0),
		})
	else:
		var dust_c := Color(0.56, 0.40, 0.30)
		var spark_c := Color(1.0, 0.58, 0.18)
		match land:
			"verdant":
				dust_c = Color(0.46, 0.64, 0.36)
				spark_c = Color(0.92, 0.96, 0.54)
			"aether":
				dust_c = Color(0.76, 0.88, 0.98)
				spark_c = Color(0.68, 0.94, 1.0)
			"nexus":
				dust_c = Color(0.32, 0.68, 0.78)
				spark_c = Color(0.24, 0.96, 1.0)
		var puffs: Array[Dictionary] = []
		var cnt := 5 if is_dodge else 2
		for i in cnt:
			var ang := randf() * TAU
			var spd := randf_range(12.0, 44.0 if is_dodge else 22.0)
			puffs.append({
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd * 0.45 - randf_range(6.0, 18.0)),
				"r0": randf_range(7.0, 12.0) * (1.35 if is_dodge else 1.0),
				"r1": randf_range(18.0, 28.0) * (1.45 if is_dodge else 1.0),
				"rot": randf() * TAU,
				"a": 0.34 if is_dodge else 0.24,
				"spark": (i == 0 and (land == "pyra" or land == "nexus" or is_dodge)),
			})
		effects.append({
			"kind": "footstep_dust",
			"pos": world_iso_pos + Vector2(0.0, 4.0),
			"age": 0.0,
			"dur": 0.48 if is_dodge else 0.34,
			"puffs": puffs,
			"main": dust_c,
			"edge": spark_c,
			"core": spark_c,
		})
	queue_redraw()
