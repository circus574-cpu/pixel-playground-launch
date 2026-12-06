extends Control
## Dynamic Rotating & Following Cartographic Minimap for KI Legends.
## - Hero chevron stays PERMANENTLY centered at MAP_CENTER pointing forward (UP in rotating mode).
## - The entire terrain, real roads, bridges, building footprints, capital/town crests,
##   enterable utility building dots, NPCs, monsters, and compass ring smoothly ROTATE & TRANSLATE
##   as the hero walks through the world!

const MapStyle := preload("res://scripts/map_style.gd")

const MAP_DIAMETER := 224.0
const MAP_RADIUS := 112.0
const MAP_CENTER := Vector2(138.0, 126.0)
const WIDGET_SIZE := Vector2(276.0, 256.0)
const ZOOM_BASE_LEVELS := [2.80, 1.10, 1.05]
const ISO_ALIGN_ROT := -PI * 0.25 # Exact 1:1 match with iso(x,z) camera: NW=UP, NE=RIGHT, SE=DOWN, SW=LEFT!

var world: Node2D
var map_tex_rect := TextureRect.new()
var map_mat := ShaderMaterial.new()
var overlay_canvas := Control.new()

var zoom_idx := 0
var current_zoom := 3.20
var rotate_with_hero := false
var hero_heading := Vector2(-0.7071, -0.7071)
var map_rotation := ISO_ALIGN_ROT
var target_rotation := ISO_ALIGN_ROT
var last_hero_pos := Vector2(512.0, 512.0)

func _ws_scale() -> float:
	if world == null:
		return 1.0
	return maxf(float(world.world_size) / 1024.0, 1.0)

func _zoom_for_idx(idx: int) -> float:
	var ws_s := _ws_scale()
	if idx == 0:
		return float(ZOOM_BASE_LEVELS[0]) * ws_s
	elif idx == 1:
		return float(ZOOM_BASE_LEVELS[1]) * ws_s
	return float(ZOOM_BASE_LEVELS[2])

func _ready() -> void:
	custom_minimum_size = WIDGET_SIZE
	size = WIDGET_SIZE
	mouse_filter = Control.MOUSE_FILTER_PASS

	map_mat.shader = load("res://shaders/minimap_circle.gdshader")
	map_mat.set_shader_parameter("center_uv", Vector2(0.5, 0.5))
	map_mat.set_shader_parameter("zoom", current_zoom)
	map_mat.set_shader_parameter("rotation_rad", ISO_ALIGN_ROT)

	map_tex_rect.position = MAP_CENTER - Vector2(MAP_RADIUS, MAP_RADIUS)
	map_tex_rect.size = Vector2(MAP_DIAMETER, MAP_DIAMETER)
	map_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_tex_rect.stretch_mode = TextureRect.STRETCH_SCALE
	map_tex_rect.material = map_mat
	map_tex_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	map_tex_rect.gui_input.connect(_on_radar_input)
	add_child(map_tex_rect)

	overlay_canvas.position = Vector2.ZERO
	overlay_canvas.size = WIDGET_SIZE
	overlay_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_canvas.draw.connect(_draw_overlay)
	add_child(overlay_canvas)

func load_region_texture(land: String) -> void:
	if world == null:
		return
	current_zoom = _zoom_for_idx(zoom_idx)
	var hq_path := "res://regions/%s/minimap_hq.png" % land
	var fallback_path := "res://regions/%s/map_art.png" % land
	var tex: Texture2D = null
	if FileAccess.file_exists(hq_path):
		tex = world.load_tex(hq_path)
	elif FileAccess.file_exists(fallback_path):
		tex = world.load_tex(fallback_path)
	if tex != null:
		map_tex_rect.texture = tex
	var surf: Texture2D = world.load_tex("res://regions/%s/surface.png" % land)
	map_mat.set_shader_parameter("surface_tex", surf)
	map_mat.set_shader_parameter("has_surface", 1.0 if surf != null else 0.0)
	map_mat.set_shader_parameter("is_aether", 1.0 if land == "aether" else 0.0)
	map_mat.set_shader_parameter("is_pyra", 1.0 if land == "pyra" else 0.0)
	map_mat.set_shader_parameter("is_hell", 0.0)
	last_hero_pos = world.hero_pos
	hero_heading = Vector2(-0.7071, -0.7071)
	map_rotation = ISO_ALIGN_ROT
	target_rotation = ISO_ALIGN_ROT
	refresh()

func set_custom_region_texture(tex: Texture2D, surf: Texture2D = null, is_pyra_mode: bool = true) -> void:
	if world == null:
		return
	current_zoom = _zoom_for_idx(zoom_idx)
	if tex != null:
		map_tex_rect.texture = tex
	map_mat.set_shader_parameter("surface_tex", surf)
	map_mat.set_shader_parameter("has_surface", 1.0 if surf != null else 0.0)
	map_mat.set_shader_parameter("is_aether", 0.0)
	map_mat.set_shader_parameter("is_pyra", 1.0 if is_pyra_mode else 0.0)
	var is_hell_now: bool = world.has_method("is_hell_realm") and bool(world.is_hell_realm(str(world.current_land)))
	map_mat.set_shader_parameter("is_hell", 1.0 if is_hell_now else 0.0)
	last_hero_pos = world.hero_pos
	hero_heading = Vector2(-0.7071, -0.7071)
	map_rotation = ISO_ALIGN_ROT
	target_rotation = ISO_ALIGN_ROT
	refresh()

func toggle_zoom_mode() -> void:
	zoom_idx = (zoom_idx + 1) % ZOOM_BASE_LEVELS.size()
	current_zoom = _zoom_for_idx(zoom_idx)
	refresh()

func toggle_rotate_mode() -> void:
	rotate_with_hero = not rotate_with_hero
	if not rotate_with_hero:
		target_rotation = ISO_ALIGN_ROT
	refresh()

func _on_radar_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var mb: InputEventMouseButton = event
		var local_c: Vector2 = mb.position - Vector2(MAP_RADIUS, MAP_RADIUS)
		if local_c.length() > MAP_RADIUS:
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if world != null:
				if world.has_method("open_world_map_on_hero"):
					world.open_world_map_on_hero()
				else:
					world.toggle_atlas(true)
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			toggle_zoom_mode()

func _hero_uv() -> Vector2:
	if world == null:
		return Vector2(0.5, 0.5)
	var ws: float = maxf(float(world.world_size), 1.0)
	var hp: Vector2 = world.hero_pos
	# NEVER clamp hero_uv — player ALWAYS stays dead-center while the world moves & rotates beneath!
	return Vector2(hp.x / ws, hp.y / ws)

func _world_to_radar(wx: float, wz: float, center_uv: Vector2) -> Vector2:
	var ws: float = maxf(float(world.world_size), 1.0)
	var uv := Vector2(wx / ws, wz / ws)
	var rel := (uv - center_uv).rotated(-map_rotation) * current_zoom
	return MAP_CENTER + rel * MAP_DIAMETER

func set_heading_immediate(dir: Vector2) -> void:
	if dir.length_squared() > 0.001:
		hero_heading = dir.normalized()
		if rotate_with_hero:
			# Angle so that hero_heading points straight UP (0, -1) on radar!
			target_rotation = hero_heading.angle() + PI * 0.5
			map_rotation = target_rotation
		else:
			target_rotation = ISO_ALIGN_ROT
			map_rotation = ISO_ALIGN_ROT

var _last_radar_ms := 0
var _last_drawn_uv := Vector2(-99.0, -99.0)
var _last_drawn_rot := -99.0

func refresh(_nearest_name: String = "", _in_safe: bool = true) -> void:
	if world == null:
		return
	var hp: Vector2 = world.hero_pos
	var delta_h: Vector2 = hp - last_hero_pos
	var moved := delta_h.length_squared() > 0.01
	if moved:
		hero_heading = delta_h.normalized()
		last_hero_pos = hp
		if rotate_with_hero:
			target_rotation = hero_heading.angle() + PI * 0.5
	if not rotate_with_hero:
		target_rotation = ISO_ALIGN_ROT
	map_rotation = lerp_angle(map_rotation, target_rotation, 0.22)

	var center_uv := _hero_uv()
	var now_ms := Time.get_ticks_msec()
	var uv_changed := center_uv.distance_squared_to(_last_drawn_uv) > 0.0000005
	var rot_changed := absf(map_rotation - _last_drawn_rot) > 0.004
	if uv_changed or rot_changed:
		map_mat.set_shader_parameter("center_uv", center_uv)
		map_mat.set_shader_parameter("zoom", current_zoom)
		map_mat.set_shader_parameter("rotation_rad", map_rotation)
	if uv_changed or rot_changed or (now_ms - _last_radar_ms >= 180):
		_last_radar_ms = now_ms
		_last_drawn_uv = center_uv
		_last_drawn_rot = map_rotation
		overlay_canvas.queue_redraw()

var pin_cache: Dictionary = {}

func _pin_tex(key: String) -> Texture2D:
	if pin_cache.has(key):
		return pin_cache[key] as Texture2D
	var path := "res://assets/ui/map_icons/pin_%s.webp" % key
	var tex: Texture2D = world.load_tex(path) if (world != null and world.has_method("load_tex")) else null
	if tex == null:
		var abs_p := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(abs_p):
			var img := Image.new()
			if img.load(abs_p) == OK:
				tex = ImageTexture.create_from_image(img)
	pin_cache[key] = tex
	return tex

func _draw_pin(key: String, pos: Vector2, dia: float) -> void:
	var tex := _pin_tex(key)
	if tex != null:
		overlay_canvas.draw_circle(pos + Vector2(0.0, 1.0), dia * 0.40, Color(0.02, 0.02, 0.03, 0.45))
		overlay_canvas.draw_texture_rect(tex, Rect2(pos - Vector2(dia * 0.5, dia * 0.5), Vector2(dia, dia)), false)

func _role_pin_key(role: String) -> String:
	if role in ["hall", "smithy", "inn", "shop", "arena", "depot", "landmark"]:
		return role
	return "landmark"

func _draw_clipped_polyline(pts: PackedVector2Array, clip_r: float, col: Color, width: float) -> void:
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var da := a.distance_to(MAP_CENTER)
		var db := b.distance_to(MAP_CENTER)
		if da > clip_r and db > clip_r:
			continue
		if da > clip_r:
			a = MAP_CENTER + (a - MAP_CENTER).normalized() * clip_r
		if db > clip_r:
			b = MAP_CENTER + (b - MAP_CENTER).normalized() * clip_r
		overlay_canvas.draw_line(a, b, col, width, true)

func _draw_overlay() -> void:
	if world == null:
		return
	var f: Font = MapStyle.font()
	var center_uv := _hero_uv()
	var clip_r := MAP_RADIUS - 4.0
	var pulse: float = 0.5 + 0.5 * sin(float(world.world_time) * 4.5)
	var ws: float = maxf(float(world.world_size), 1.0)
	var px_per_m := (MAP_DIAMETER * current_zoom) / ws

	# 1. ALL REAL PLANAR IN-GAME VECTOR ROADS (4-tier cartographic hierarchy rotated smoothly with the hero!)
	if "roads" in world:
		var tier_order := ["footpath", "regional", "city", "highway"]
		for want_tier: String in tier_order:
			for rd: Dictionary in world.roads:
				var tier := str(rd.get("tier", "footpath"))
				if tier != want_tier:
					continue
				var raw_pts: Array = rd.get("pts", [])
				if raw_pts.size() < 2:
					continue
				var spts := PackedVector2Array()
				for pt: Array in raw_pts:
					spts.append(_world_to_radar(float(pt[0]), float(pt[1]), center_uv))
				var base_w := 3.0 if tier == "highway" else (2.4 if tier == "city" else (2.0 if tier == "regional" else 1.4))
				var norm_zoom := current_zoom / _ws_scale()
				var rw := clampf(base_w * (norm_zoom / 2.2), 1.0, 4.2)
				_draw_clipped_polyline(spts, clip_r, Color(0.08, 0.05, 0.03, 0.76), rw + 1.4)
				var rcol := Color(0.98, 0.89, 0.64, 0.92) if tier == "highway" else (
					Color(0.95, 0.87, 0.68, 0.88) if tier == "city" else (
						Color(0.88, 0.78, 0.56, 0.82) if tier == "regional" else Color(0.78, 0.68, 0.50, 0.72)
					)
				)
				_draw_clipped_polyline(spts, clip_r, rcol, rw)

	# 2. Safe Capital perimeter ring (strictly clipped inside circular radar bezel!)
	var cap_c: Vector2 = world.capital_center if "capital_center" in world else Vector2(ws * 0.5, ws * 0.5)
	var cap_pt := _world_to_radar(cap_c.x, cap_c.y, center_uv)
	var cap_r: float = float(world.safe_city_radius) * px_per_m
	if cap_pt.distance_to(MAP_CENTER) < clip_r + cap_r and cap_r > 4.0:
		var ring_pts := PackedVector2Array()
		for ri in 49:
			var ang := TAU * float(ri) / 48.0
			ring_pts.append(cap_pt + Vector2(cos(ang), sin(ang)) * cap_r)
		_draw_clipped_polyline(ring_pts, clip_r, Color(0.38, 0.94, 0.62, 0.34), 1.3)

	# 3. REAL BUILDING FOOTPRINTS & BRIDGES (shows actual city layout directly on radar!)
	var norm_z := current_zoom / _ws_scale()
	for b: Dictionary in world.buildings:
		var role := str(b.get("role", ""))
		if role == "prop":
			continue
		var bp := _world_to_radar(float(b.get("x", 512.0)), float(b.get("z", 512.0)), center_uv)
		if bp.distance_to(MAP_CENTER) > clip_r - 4.0:
			continue
		if role == "bridge":
			_draw_pin("bridge", bp, 16.0 if norm_z >= 1.5 else 12.0)
		else:
			var foot_m := float(b.get("footprint_r", 20.0))
			var fr := clampf(foot_m * px_per_m * 0.65, 2.4, 14.0)
			if norm_z >= 0.9:
				var half_s := Vector2(fr, fr * 0.82)
				var corners := PackedVector2Array([
					bp + Vector2(-half_s.x, -half_s.y).rotated(-map_rotation),
					bp + Vector2(half_s.x, -half_s.y).rotated(-map_rotation),
					bp + Vector2(half_s.x, half_s.y).rotated(-map_rotation),
					bp + Vector2(-half_s.x, half_s.y).rotated(-map_rotation),
				])
				var roof_col := Color(0.36, 0.30, 0.28, 0.84) if role == "house" else (Color(0.46, 0.42, 0.38, 0.86) if role in ["gate", "tower"] else Color(0.56, 0.40, 0.24, 0.88))
				overlay_canvas.draw_colored_polygon(corners, roof_col)
				corners.append(corners[0])
				overlay_canvas.draw_polyline(corners, Color(0.06, 0.04, 0.03, 0.94), 1.3, true)

	# 4. Live Peaceful Wildlife Fauna, Monsters & Capital/Wilderness NPCs
	for ag: Dictionary in world.live_agents:
		var node = ag.get("node")
		if node == null or not is_instance_valid(node) or not node.visible:
			continue
		var ap: Vector2 = ag.get("pos", Vector2.ZERO)
		var rp := _world_to_radar(ap.x, ap.y, center_uv)
		if rp.distance_to(MAP_CENTER) > clip_r - 2.0:
			continue
		var kind := str(ag.get("kind", ""))
		if kind.is_empty() and "actor_kind" in node:
			kind = str(node.get("actor_kind"))
		if kind == "monster":
			overlay_canvas.draw_circle(rp, 2.8, Color(1.0, 0.24, 0.22, 0.94))
		elif kind == "animal":
			overlay_canvas.draw_circle(rp, 2.0, Color(0.56, 0.92, 0.58, 0.78))
		elif kind == "npc":
			overlay_canvas.draw_circle(rp, 2.6, Color(1.0, 0.90, 0.44, 0.96))

	# 4b. Unopened Hidden World Treasures (gold dots) & Labyrinth Entrances (violet-gold diamonds)
	if "treasures_data" in world:
		for tr: Dictionary in world.treasures_data:
			if world.has_method("is_treasure_opened") and bool(world.is_treasure_opened(str(tr.get("id", "")))):
				continue
			var tp := _world_to_radar(float(tr.get("x", 0.0)), float(tr.get("z", 0.0)), center_uv)
			if tp.distance_to(MAP_CENTER) <= clip_r - 3.0:
				overlay_canvas.draw_circle(tp, 3.8, Color(1.0, 0.86, 0.22, 0.96))
				overlay_canvas.draw_arc(tp, 3.8, 0.0, TAU, 12, Color(0.10, 0.06, 0.02, 0.95), 1.2, true)
	if "labyrinths_data" in world:
		for lab: Dictionary in world.labyrinths_data:
			var lp := _world_to_radar(float(lab.get("x", 0.0)), float(lab.get("z", 0.0)), center_uv)
			if lp.distance_to(MAP_CENTER) <= clip_r - 4.0:
				var dia := PackedVector2Array([
					lp + Vector2(0, -6.5), lp + Vector2(6.5, 0), lp + Vector2(0, 6.5), lp + Vector2(-6.5, 0)
				])
				overlay_canvas.draw_colored_polygon(dia, Color(0.76, 0.34, 1.0, 0.96))
				dia.append(dia[0])
				overlay_canvas.draw_polyline(dia, Color(1.0, 0.88, 0.42, 0.98), 1.6, true)

	# 4c. Piekielny Wymiar: 5% Safe Sanctuary ring, Prepared Warrior Spawn Arenas & Return Portal beacon
	if world.has_method("is_hell_realm") and bool(world.is_hell_realm(str(world.current_land))):
		var hell_cap_w: Vector2 = world.capital_center
		var hell_cap_pt: Vector2 = _world_to_radar(hell_cap_w.x, hell_cap_w.y, center_uv)
		var sanc_rad_px: float = float(world.safe_city_radius) * px_per_m
		if sanc_rad_px >= 6.0 and hell_cap_pt.distance_to(MAP_CENTER) - sanc_rad_px <= clip_r:
			overlay_canvas.draw_arc(hell_cap_pt, sanc_rad_px, 0.0, TAU, 48, Color(0.76, 0.54, 1.0, 0.72), 1.8, true)
		if "hell_warrior_spawns" in world:
			for wz: Dictionary in world.hell_warrior_spawns:
				var zp := _world_to_radar(float(wz.get("x", 0.0)), float(wz.get("z", 0.0)), center_uv)
				if zp.distance_to(MAP_CENTER) <= clip_r - 3.0:
					var rr := clampf(float(wz.get("radius", 240.0)) * px_per_m * 0.55, 4.0, 16.0)
					overlay_canvas.draw_circle(zp, rr, Color(0.95, 0.16, 0.08, 0.24))
					overlay_canvas.draw_arc(zp, rr, 0.0, TAU, 18, Color(1.0, 0.42, 0.16, 0.92), 1.6, true)
					overlay_canvas.draw_circle(zp, 2.2, Color(1.0, 0.82, 0.34, 0.95))
		var rpos: Vector2 = world.hell_return_portal_pos if "hell_return_portal_pos" in world else (world.capital_center + Vector2(-28.0, 18.0))
		var rpt := _world_to_radar(rpos.x, rpos.y, center_uv)
		if rpt.distance_to(MAP_CENTER) <= clip_r - 4.0:
			overlay_canvas.draw_circle(rpt, 6.2, Color(0.68, 0.18, 0.98, 0.42))
			overlay_canvas.draw_arc(rpt, 5.2 + pulse * 2.2, 0.0, TAU, 18, Color(1.0, 0.42, 0.68, 0.96), 2.0, true)
			overlay_canvas.draw_circle(rpt, 2.6, Color(1.0, 0.88, 0.96, 1.0))

	# 5. Painted Heraldic Medallions: Capital Starburst, Town Shields & Enterable Service Medallions!
	for b: Dictionary in world.buildings:
		var mk := str(b.get("map_kind", ""))
		var is_ent := bool(b.get("enterable", false))
		var role := str(b.get("role", ""))
		if mk != "capital" and mk != "town" and not is_ent:
			continue
		var bp := _world_to_radar(float(b.get("x", 512.0)), float(b.get("z", 512.0)), center_uv)
		var dist_c := bp.distance_to(MAP_CENTER)
		if dist_c <= clip_r - 5.0:
			if mk == "capital":
				_draw_pin("capital", bp, 22.0)
			elif mk == "town":
				_draw_pin("town", bp, 18.0)
			elif is_ent:
				_draw_pin(_role_pin_key(role), bp, 14.0 if current_zoom >= 2.0 else 11.0)
		elif mk == "town":
			# Subtle directional compass hint on radar rim for distant strongholds/towns
			var dir := (bp - MAP_CENTER).normalized()
			var edge_p := MAP_CENTER + dir * (clip_r - 2.0)
			overlay_canvas.draw_circle(edge_p, 2.6, Color(0.76, 0.90, 1.0, 0.85))

	# 5b. Active Tracked Quest Objective Waypoint Beacon (pulsing gold star + rim arrow if outside radar!)
	if world.get("quest_engine") != null and world.quest_engine.has_method("get_active_waypoint"):
		var wp: Dictionary = world.quest_engine.get_active_waypoint(world.current_land)
		if bool(wp.get("valid", false)):
			var wpos: Vector2 = wp["pos"] as Vector2
			var wrp := _world_to_radar(wpos.x, wpos.y, center_uv)
			var wdist := wrp.distance_to(MAP_CENTER)
			var wcol := Color(0.36, 0.98, 0.68, 0.98) if str(wp.get("kind", "")) == "turn_in" else Color(1.0, 0.86, 0.22, 0.98)
			if wdist <= clip_r - 5.0:
				overlay_canvas.draw_arc(wrp, 6.5 + pulse * 3.5, 0.0, TAU, 20, Color(wcol.r, wcol.g, wcol.b, 0.68 - pulse * 0.25), 1.8, true)
				var star := PackedVector2Array([
					wrp + Vector2(0, -6.2), wrp + Vector2(2.2, -2.0), wrp + Vector2(6.2, 0), wrp + Vector2(2.2, 2.0),
					wrp + Vector2(0, 6.2), wrp + Vector2(-2.2, 2.0), wrp + Vector2(-6.2, 0), wrp + Vector2(-2.2, -2.0),
				])
				overlay_canvas.draw_colored_polygon(star, wcol)
			else:
				var wdir := (wrp - MAP_CENTER).normalized()
				var wright := Vector2(-wdir.y, wdir.x)
				var tip := MAP_CENTER + wdir * (clip_r - 1.5)
				var base := tip - wdir * 10.0
				var tri := PackedVector2Array([tip, base + wright * 5.2, base - wright * 5.2])
				overlay_canvas.draw_colored_polygon(tri, wcol)
				tri.append(tri[0])
				overlay_canvas.draw_polyline(tri, Color(0.06, 0.04, 0.02, 0.95), 1.5, true)

	# 6. Hero Permanently Centered at MAP_CENTER! (Points straight UP in OBR mode, or exact screen-space heading in ISO mode)
	var hp := MAP_CENTER
	overlay_canvas.draw_arc(hp, 9.5 + pulse * 3.0, 0.0, TAU, 24, Color(0.32, 0.96, 1.0, 0.52 - pulse * 0.22), 1.6, true)
	var fwd := Vector2(0.0, -1.0) if rotate_with_hero else hero_heading.normalized().rotated(-map_rotation)
	var right := Vector2(-fwd.y, fwd.x)
	var arrow := PackedVector2Array([
		hp + fwd * 9.0,
		hp - fwd * 5.8 + right * 5.8,
		hp - fwd * 2.4,
		hp - fwd * 5.8 - right * 5.8,
	])
	overlay_canvas.draw_colored_polygon(arrow, Color(0.24, 0.98, 1.0, 1.0))
	var arrow_out := PackedVector2Array([arrow[0], arrow[1], arrow[2], arrow[3], arrow[0]])
	overlay_canvas.draw_polyline(arrow_out, Color(0.03, 0.06, 0.10, 0.98), 1.9, true)

	# 8. Owner Volcanic Obsidian Cracked-Lava & 4-Star Molten-Gold Minimap Bezel
	var ring_t: Texture2D = world.load_tex("res://assets/ui/obsidian/ring_star.webp") if world != null else null
	if ring_t != null:
		var br := MAP_RADIUS + 20.0
		overlay_canvas.draw_texture_rect(ring_t, Rect2(MAP_CENTER - Vector2(br, br), Vector2(br * 2.0, br * 2.0)), false)
	else:
		overlay_canvas.draw_arc(MAP_CENTER, MAP_RADIUS + 7.0, 0.0, TAU, 80, Color(0.03, 0.02, 0.03, 0.82), 6.0, true)
		overlay_canvas.draw_arc(MAP_CENTER, MAP_RADIUS + 4.5, 0.0, TAU, 80, Color(0.58, 0.42, 0.18, 0.96), 3.6, true)
		overlay_canvas.draw_arc(MAP_CENTER, MAP_RADIUS + 2.2, 0.0, TAU, 80, Color(0.92, 0.76, 0.42, 0.98), 2.4, true)
		overlay_canvas.draw_arc(MAP_CENTER, MAP_RADIUS - 0.5, 0.0, TAU, 80, Color(0.10, 0.08, 0.06, 0.95), 2.2, true)

	for deg in range(0, 360, 10):
		var rad := deg_to_rad(float(deg)) - map_rotation
		var is_major := (deg % 30 == 0)
		var r0 := MAP_RADIUS - (5.0 if is_major else 2.5)
		var r1 := MAP_RADIUS + 1.0
		var p0 := MAP_CENTER + Vector2(cos(rad), sin(rad)) * r0
		var p1 := MAP_CENTER + Vector2(cos(rad), sin(rad)) * r1
		overlay_canvas.draw_line(p0, p1, Color(0.95, 0.80, 0.46, 0.82 if is_major else 0.45), 1.4 if is_major else 1.0, true)

	# 9. Rotating Cardinal Compass Rose Badges (N, E, S, W rotate with the world!)
	var cardinals := [
		{"txt": "N", "ang": -PI * 0.5, "col": Color(1.0, 0.42, 0.28)},
		{"txt": "E", "ang": 0.0, "col": Color(0.96, 0.84, 0.54)},
		{"txt": "S", "ang": PI * 0.5, "col": Color(0.96, 0.84, 0.54)},
		{"txt": "W", "ang": PI, "col": Color(0.96, 0.84, 0.54)},
	]
	for c: Dictionary in cardinals:
		var ang: float = float(c["ang"]) - map_rotation
		var cp := MAP_CENTER + Vector2(cos(ang), sin(ang)) * (MAP_RADIUS + 3.5)
		overlay_canvas.draw_circle(cp, 10.0, Color(0.07, 0.05, 0.06, 0.96))
		overlay_canvas.draw_arc(cp, 10.0, 0.0, TAU, 20, Color(0.88, 0.70, 0.36, 0.96), 1.8, true)
		var txt := str(c["txt"])
		var col: Color = c["col"]
		overlay_canvas.draw_string(f, cp + Vector2(-4.5, 4.5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, col)

	# 10. Interdimensional Spacetime Rift Rim & Plaque when outside Planet Superior (Hell Realm)
	if world != null and world.has_method("is_hell_realm") and bool(world.is_hell_realm(str(world.current_land))):
		overlay_canvas.draw_arc(MAP_CENTER, MAP_RADIUS + 2.5, 0.0, TAU, 72, Color(0.74, 0.16, 0.96, 0.72 + 0.20 * pulse), 2.8, true)
		overlay_canvas.draw_arc(MAP_CENTER, MAP_RADIUS + 6.5, 0.0, TAU, 72, Color(1.0, 0.24, 0.34, 0.56 + 0.22 * pulse), 1.8, true)
		var dim_txt := "🌀 CZASOPRZESTRZEŃ"
		var dtw := f.get_string_size(dim_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var dbox := Rect2(MAP_CENTER.x - dtw * 0.5 - 10.0, WIDGET_SIZE.y - 21.0, dtw + 20.0, 19.0)
		overlay_canvas.draw_rect(dbox, Color(0.08, 0.015, 0.12, 0.94), true)
		overlay_canvas.draw_rect(dbox, Color(0.92, 0.28, 0.64, 0.92), false, 1.4)
		overlay_canvas.draw_string(f, Vector2(dbox.position.x + 10.0, dbox.position.y + 13.5), dim_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.76, 0.94))
