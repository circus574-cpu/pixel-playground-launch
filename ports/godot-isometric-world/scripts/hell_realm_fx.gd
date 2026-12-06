extends Node2D
## World-space ground & atmospheric VFX layer exclusively for Piekielny Wymiar ("hell-realm").
## Renders frustum-culled glowing magma fissures, drifting low-ground ash/dust bands,
## etched crimson battle runes for all 18 prepared Warrior Spawn Arenas, and the rotating
## Return Portal sanctuary sigil while keeping 60 FPS across the 12288x12288 expanse.

var world: Node2D
var _t := 0.0
var _acc := 0.0

func _process(delta: float) -> void:
	if world == null or not world.has_method("is_hell_realm") or not bool(world.is_hell_realm(str(world.current_land))):
		visible = false
		return
	visible = true
	_t += delta
	_acc += delta
	if _acc >= 0.045:
		_acc = 0.0
		queue_redraw()

func _iso_ground_ellipse(wx: float, wz: float, radius_m: float, steps: int = 36) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var h := float(world.height_at(wx, wz))
	for i in range(steps + 1):
		var a := TAU * float(i) / float(steps)
		var px := wx + cos(a) * radius_m
		var pz := wz + sin(a) * radius_m
		pts.append(world.iso(px, pz, h + 0.04))
	return pts

func _draw() -> void:
	if world == null or not world.has_method("is_hell_realm") or not bool(world.is_hell_realm(str(world.current_land))):
		return
	var hp: Vector2 = world.hero_pos
	var pulse := 0.5 + 0.5 * sin(_t * 2.8)
	var fast_pulse := 0.5 + 0.5 * sin(_t * 5.6)

	# 1) Grand Return Portal Floor Sigil at Arrival Sanctuary
	var rp: Vector2 = world.hell_return_portal_pos if "hell_return_portal_pos" in world else (world.capital_center + Vector2(-28.0, 18.0))
	if hp.distance_to(rp) <= 520.0:
		var outer := _iso_ground_ellipse(rp.x, rp.y, 44.0, 40)
		var inner := _iso_ground_ellipse(rp.x, rp.y, 26.0, 32)
		var core := _iso_ground_ellipse(rp.x, rp.y, 13.0, 24)
		draw_colored_polygon(inner, Color(0.45, 0.05, 0.24, 0.22 + 0.10 * pulse))
		draw_polyline(outer, Color(1.0, 0.28, 0.42, 0.72 + 0.20 * pulse), 3.0, true)
		draw_polyline(inner, Color(0.76, 0.26, 1.0, 0.78 + 0.18 * fast_pulse), 2.4, true)
		draw_polyline(core, Color(1.0, 0.72, 0.48, 0.85), 2.0, true)
		var rh := float(world.height_at(rp.x, rp.y)) + 0.06
		for ri in 8:
			var ang := _t * 0.55 + float(ri) * (TAU / 8.0)
			var p0: Vector2 = world.iso(rp.x + cos(ang) * 26.0, rp.y + sin(ang) * 26.0, rh)
			var p1: Vector2 = world.iso(rp.x + cos(ang) * 44.0, rp.y + sin(ang) * 44.0, rh)
			draw_line(p0, p1, Color(1.0, 0.42, 0.62, 0.65), 2.0, true)

	# 1b) 5% Safe Sanctuary Perimeter Rune Ring (r = safe_city_radius = 1280m around Portal)
	var cap: Vector2 = world.capital_center
	var sanc_r: float = float(world.safe_city_radius) if "safe_city_radius" in world else 1280.0
	var hero_dist_cap := hp.distance_to(cap)
	if absf(hero_dist_cap - sanc_r) <= 460.0:
		var base_ang := atan2(hp.y - cap.y, hp.x - cap.x)
		var arc_pts := PackedVector2Array()
		var inner_pts := PackedVector2Array()
		var segs := 36
		var span := 0.34
		for si in range(segs + 1):
			var a := base_ang - span + (span * 2.0) * (float(si) / float(segs))
			var wx := cap.x + cos(a) * sanc_r
			var wz := cap.y + sin(a) * sanc_r
			var wh := float(world.height_at(wx, wz)) + 0.06
			arc_pts.append(world.iso(wx, wz, wh))
			var ix := cap.x + cos(a) * (sanc_r - 14.0)
			var iz := cap.y + sin(a) * (sanc_r - 14.0)
			inner_pts.append(world.iso(ix, iz, float(world.height_at(ix, iz)) + 0.06))
		draw_polyline(arc_pts, Color(0.68, 0.36, 1.0, 0.34 + 0.16 * pulse), 10.0, true)
		draw_polyline(arc_pts, Color(1.0, 0.84, 0.44, 0.78 + 0.20 * fast_pulse), 2.8, true)
		draw_polyline(inner_pts, Color(0.54, 0.24, 0.92, 0.42 + 0.14 * pulse), 1.8, true)

	# 2) Prepared Warrior Spawn Arena Runes (frustum-culled to nearby sectors)
	if "hell_warrior_spawns" in world:
		for zone: Dictionary in world.hell_warrior_spawns:
			var zx := float(zone.get("x", 0.0))
			var zz := float(zone.get("z", 0.0))
			var zr := float(zone.get("radius", 240.0))
			if hp.distance_to(Vector2(zx, zz)) > zr + 420.0:
				continue
			# Tightened battleground colosseum ring visible inside combat view
			var arena_ring := _iso_ground_ellipse(zx, zz, 72.0, 40)
			draw_polyline(arena_ring, Color(0.98, 0.24, 0.08, 0.42 + 0.18 * pulse), 3.0, true)
			# Center summoning glyph (etched fiery seal)
			var center_ring := _iso_ground_ellipse(zx, zz, 24.0, 24)
			draw_colored_polygon(center_ring, Color(0.85, 0.12, 0.06, 0.14 + 0.08 * pulse))
			draw_polyline(center_ring, Color(1.0, 0.46, 0.14, 0.62 + 0.20 * pulse), 2.2, true)
			# Individual warrior spawn anchor runes (subtle glowing floor seals)
			var anchors: Array = zone.get("anchors", [])
			for anc in anchors:
				if not (anc is Dictionary):
					continue
				var ax := float((anc as Dictionary).get("x", zx))
				var az := float((anc as Dictionary).get("z", zz))
				if hp.distance_to(Vector2(ax, az)) > 480.0:
					continue
				var aring := _iso_ground_ellipse(ax, az, 11.5, 18)
				draw_colored_polygon(aring, Color(0.95, 0.18, 0.06, 0.16 + 0.10 * fast_pulse))
				draw_polyline(aring, Color(1.0, 0.52, 0.18, 0.62 + 0.24 * pulse), 1.8, true)

	# 3) Glowing Ground Magma Fissures & Drifting Ash/Dust Bands near the camera
	var cell_size := 175.0
	var base_cx := int(floor(hp.x / cell_size))
	var base_cz := int(floor(hp.y / cell_size))
	for dz in range(-2, 3):
		for dx in range(-2, 3):
			var cx := base_cx + dx
			var cz := base_cz + dz
			var h_seed := int(abs((cx * 73856093) ^ (cz * 19349663))) % 1000
			if h_seed > 560:
				continue
			var fx := (float(cx) + 0.16 + float(h_seed % 68) / 100.0) * cell_size
			var fz := (float(cz) + 0.16 + float((h_seed / 17) % 68) / 100.0) * cell_size
			if fx < 480.0 or fz < 480.0 or fx > float(world.world_size) - 480.0 or fz > float(world.world_size) - 480.0:
				continue
			if not bool(world.is_walkable(fx, fz)):
				continue
			var fh := float(world.height_at(fx, fz)) + 0.05
			var ang := float(h_seed % 360) * 0.01745
			var dir_x := cos(ang)
			var dir_z := sin(ang)
			var perp_x := -dir_z
			var perp_z := dir_x
			var seg_len := 14.0 + float(h_seed % 18)
			var pts := PackedVector2Array()
			for ki in 7:
				var u := (float(ki) / 6.0) * 2.0 - 1.0
				var zig := sin(float(ki) * 2.35 + float(h_seed) * 0.37) * 4.8 * (1.0 - absf(u) * 0.55)
				var px := fx + dir_x * (u * seg_len) + perp_x * zig
				var pz := fz + dir_z * (u * seg_len) + perp_z * zig
				pts.append(world.iso(px, pz, fh))
			var f_glow := 0.52 + 0.48 * sin(_t * 2.2 + float(h_seed) * 0.13)
			draw_polyline(pts, Color(0.06, 0.01, 0.01, 0.55), 11.0, true)
			draw_polyline(pts, Color(0.95, 0.20, 0.03, 0.34 * f_glow), 6.2, true)
			draw_polyline(pts, Color(1.0, 0.68, 0.18, 0.72 * f_glow), 2.0, true)

	# 4) Low-ground sweeping volcanic dust & pale ash trails around the hero
	var hero_h := float(world.height_at(hp.x, hp.y)) + 0.12
	for wi in 7:
		var phase := fposmod(_t * 0.22 + float(wi) * 0.143, 1.0)
		var ox := lerpf(-240.0, 240.0, phase)
		var oz := (float(wi) - 3.0) * 62.0 + sin(_t * 0.9 + float(wi) * 1.4) * 26.0
		var s0: Vector2 = world.iso(hp.x + ox - 58.0, hp.y + oz - 16.0, hero_h)
		var s1: Vector2 = world.iso(hp.x + ox + 58.0, hp.y + oz + 16.0, hero_h)
		var fade := sin(phase * PI)
		draw_line(s0, s1, Color(0.42, 0.32, 0.30, 0.18 * fade), 18.0, true)
		draw_line(s0, s1, Color(0.68, 0.44, 0.34, 0.15 * fade), 6.0, true)
