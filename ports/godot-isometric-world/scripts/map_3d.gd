extends SubViewportContainer
## Rotatable & Zoomable AAA 3D Continent Relief Map for KI Legends ([M] Mapa 3D).
## Uses studio-grade painted heraldic medallions (ZERO primitive cones/pyramids!) draped onto 3D relief:
## - Overview: Canonical painted relief island, Royal Capital Citadel Starburst medallion, Heraldic Town Shields,
##   live Hero Portrait medallion & all planar trunk highways.
## - Medium Zoom: ALL real in-game roads (highways, city streets, footpaths) & single-span Bridge badges sharpen.
## - Close / Street Zoom: Painted service medallions for EVERY enterable utility building + building titles & rooftops.

const MapStyle := preload("res://scripts/map_style.gd")

var world: Node2D
var vp := SubViewport.new()
var root := Node3D.new()
var terrain_node := MeshInstance3D.new()
var ocean_node := MeshInstance3D.new()
var world_env := WorldEnvironment.new()
var cam := Camera3D.new()
var relief_heights := PackedFloat32Array()
var relief_grid := 256
var terrain_mat: ShaderMaterial
var icon_cache: Dictionary = {}

var yaw := -0.42
var pitch := 0.72
var distance := 780.0
var focus_offset := Vector2.ZERO
var dragging := false
var panning := false
const STEP := 2

func _ws() -> float:
	if world == null:
		return 1024.0
	return maxf(float(world.world_size), 256.0)

func _ws_scale() -> float:
	return maxf(_ws() / 1024.0, 1.0)

func _min_dist() -> float:
	return 145.0 if _ws_scale() <= 1.2 else 240.0

func _max_dist() -> float:
	return _ws() * 1.42

func _ready() -> void:
	stretch = true
	vp.own_world_3d = true
	vp.transparent_bg = false
	vp.msaa_3d = Viewport.MSAA_2X
	vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(vp)
	vp.add_child(root)

	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.078, 0.196, 0.322, 1.0)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.86, 0.90, 0.96)
	e.ambient_light_energy = 0.85
	e.fog_enabled = true
	e.fog_light_color = Color(0.078, 0.196, 0.322)
	e.fog_density = 0.00038
	world_env.environment = e
	root.add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, -35.0, 0.0)
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.light_energy = 1.15
	root.add_child(sun)

	var ocean_mesh := PlaneMesh.new()
	ocean_mesh.size = Vector2(9000.0, 9000.0)
	var ocean_mat := StandardMaterial3D.new()
	ocean_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	ocean_mat.albedo_color = Color(0.078, 0.196, 0.322, 1.0)
	ocean_mat.roughness = 0.22
	ocean_mat.metallic = 0.06
	ocean_node.mesh = ocean_mesh
	ocean_node.material_override = ocean_mat
	ocean_node.position = Vector3(0.0, -0.35, 0.0)
	root.add_child(ocean_node)

	root.add_child(terrain_node)

	cam.fov = 36.0
	cam.near = 4.0
	cam.far = 18000.0
	root.add_child(cam)
	_build_mobile_buttons()
	resized.connect(_layout_mobile_buttons)
	_layout_mobile_buttons()
	rebuild_for_region()

var btn_close_3d := Button.new()
var btn_tab_continent := Button.new()
var btn_tab_globe := Button.new()
var btn_tab_atlas := Button.new()
var btn_zin_3d := Button.new()
var btn_zout_3d := Button.new()

func _style_3d_btn(btn: Button, bg: Color, border: Color, fsz: int = 16) -> void:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	btn.add_theme_stylebox_override("normal", st)
	var sth := st.duplicate()
	sth.bg_color = bg.lightened(0.15)
	btn.add_theme_stylebox_override("hover", sth)
	btn.add_theme_font_override("font", MapStyle.body_font())
	btn.add_theme_font_size_override("font_size", fsz)
	btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.80))

func _build_mobile_buttons() -> void:
	btn_tab_continent.text = "◆ KONTYNENT"
	_style_3d_btn(btn_tab_continent, Color(0.28, 0.18, 0.06, 0.96), Color(1.0, 0.80, 0.30, 0.98), 15)
	add_child(btn_tab_continent)

	btn_tab_globe.text = "GLOBUS 3D"
	_style_3d_btn(btn_tab_globe, Color(0.10, 0.12, 0.18, 0.94), Color(0.76, 0.60, 0.32, 0.94), 15)
	btn_tab_globe.pressed.connect(func() -> void:
		if world != null:
			if world.atlas_overlay != null:
				world.atlas_overlay.set_mode("globe")
			world.toggle_atlas(true)
	)
	add_child(btn_tab_globe)

	btn_tab_atlas.text = "MAPA 2D"
	_style_3d_btn(btn_tab_atlas, Color(0.10, 0.12, 0.18, 0.94), Color(0.76, 0.60, 0.32, 0.94), 15)
	btn_tab_atlas.pressed.connect(func() -> void:
		if world != null:
			if world.atlas_overlay != null:
				world.atlas_overlay.set_mode("atlas")
			world.toggle_atlas(true)
	)
	add_child(btn_tab_atlas)

	btn_close_3d.text = "✕ ZAMKNIJ"
	_style_3d_btn(btn_close_3d, Color(0.32, 0.10, 0.10, 0.96), Color(0.98, 0.56, 0.36, 0.98), 16)
	btn_close_3d.pressed.connect(func() -> void:
		if world != null:
			world.toggle_map()
	)
	add_child(btn_close_3d)

	btn_zin_3d.text = "+"
	_style_3d_btn(btn_zin_3d, Color(0.14, 0.10, 0.06, 0.94), Color(0.88, 0.70, 0.36, 0.96), 22)
	btn_zin_3d.pressed.connect(func() -> void:
		distance = clampf(distance * 0.76, _min_dist(), _max_dist())
		queue_redraw()
	)
	add_child(btn_zin_3d)

	btn_zout_3d.text = "−"
	_style_3d_btn(btn_zout_3d, Color(0.14, 0.10, 0.06, 0.94), Color(0.88, 0.70, 0.36, 0.96), 22)
	btn_zout_3d.pressed.connect(func() -> void:
		distance = clampf(distance * 1.32, _min_dist(), _max_dist())
		queue_redraw()
	)
	add_child(btn_zout_3d)

func _layout_mobile_buttons() -> void:
	var w := maxf(size.x, 320.0)
	var h := maxf(size.y, 240.0)
	btn_close_3d.position = Vector2(w - 150.0, 8.0)
	btn_close_3d.size = Vector2(138.0, 46.0)
	btn_tab_atlas.position = Vector2(w - 284.0, 8.0)
	btn_tab_atlas.size = Vector2(126.0, 46.0)
	btn_tab_globe.position = Vector2(w - 426.0, 8.0)
	btn_tab_globe.size = Vector2(134.0, 46.0)
	btn_tab_continent.position = Vector2(w - 580.0, 8.0)
	btn_tab_continent.size = Vector2(146.0, 46.0)
	btn_zin_3d.position = Vector2(w - 64.0, h * 0.5 - 60.0)
	btn_zin_3d.size = Vector2(52.0, 52.0)
	btn_zout_3d.position = Vector2(w - 64.0, h * 0.5 + 4.0)
	btn_zout_3d.size = Vector2(52.0, 52.0)

func _pin_tex(key: String) -> Texture2D:
	if icon_cache.has(key):
		return icon_cache[key] as Texture2D
	var path := "res://assets/ui/map_icons/pin_%s.webp" % key
	var tex: Texture2D = world.load_tex(path) if (world != null and world.has_method("load_tex")) else null
	if tex == null:
		var abs_p := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(abs_p):
			var img := Image.new()
			if img.load(abs_p) == OK:
				tex = ImageTexture.create_from_image(img)
	icon_cache[key] = tex
	return tex

func _draw_pin(key: String, pos: Vector2, dia: float) -> void:
	var tex := _pin_tex(key)
	if tex != null:
		draw_circle(pos + Vector2(0.0, 2.0), dia * 0.42, Color(0.02, 0.02, 0.03, 0.50))
		draw_texture_rect(tex, Rect2(pos - Vector2(dia * 0.5, dia * 0.5), Vector2(dia, dia)), false)

func _relief_at_grid(gx: int, gz: int) -> float:
	if relief_heights.is_empty():
		return 0.0
	var cx := clampi(gx, 0, relief_grid - 1)
	var cz := clampi(gz, 0, relief_grid - 1)
	return relief_heights[cz * relief_grid + cx]

func relief_at_world(wx: float, wz: float) -> float:
	if world == null or relief_heights.is_empty():
		return 10.0
	var ws: float = float(world.world_size)
	var gx := clampi(int(round(wx / ws * float(relief_grid - 1))), 0, relief_grid - 1)
	var gz := clampi(int(round(wz / ws * float(relief_grid - 1))), 0, relief_grid - 1)
	return _relief_at_grid(gx, gz)

func zoom_detail_level() -> float:
	var ws := _ws()
	return clampf((ws * 0.86 - distance) / maxf(ws * 0.72, 200.0), 0.0, 1.0)

func focus_on_capital_close(dist_m: float = 480.0) -> void:
	if world == null:
		return
	var half: float = float(world.world_size) * 0.5
	var cap_p: Vector2 = world.capital_center
	focus_offset = Vector2(cap_p.x - half, cap_p.y - half)
	distance = clampf(dist_m, _min_dist(), _max_dist())
	pitch = 0.88
	yaw = -0.35

func reset_overview() -> void:
	if world == null:
		return
	focus_offset = Vector2.ZERO
	distance = float(world.world_size) * 0.90
	pitch = 0.72
	yaw = -0.42

func rebuild_for_region() -> void:
	if world == null:
		return
	var land: String = str(world.current_land)
	var is_hell: bool = world.has_method("is_hell_realm") and bool(world.is_hell_realm(land))
	var theme_land: String = world.get_theme_land(land) if world.has_method("get_theme_land") else land
	var rdir := "res://regions/" + theme_land
	var relief_path := ("res://regions/" + land + "/relief_3d.r32")
	if not is_hell and FileAccess.file_exists(relief_path):
		relief_heights = FileAccess.get_file_as_bytes(relief_path).to_float32_array()
		relief_grid = int(round(sqrt(float(relief_heights.size()))))
	else:
		relief_heights = world.heights
		relief_grid = int(world.grid_size)

	var ws: float = float(world.world_size)
	var ws_s := _ws_scale()
	cam.far = maxf(3600.0, ws * 4.8)
	cam.near = maxf(2.0, 2.0 * ws_s)
	if ocean_node.mesh is PlaneMesh:
		(ocean_node.mesh as PlaneMesh).size = Vector2(ws * 9.0, ws * 9.0)
	ocean_node.position = Vector3(0.0, (-14.0 if is_hell else -1.2) * ws_s, 0.0)
	if ocean_node.material_override is StandardMaterial3D:
		var omat := ocean_node.material_override as StandardMaterial3D
		omat.albedo_color = Color(0.020, 0.008, 0.042, 1.0) if is_hell else Color(0.078, 0.196, 0.322, 1.0)
		omat.roughness = 0.90 if is_hell else 0.22
	if world_env.environment != null:
		var bg_c := Color(0.020, 0.008, 0.042, 1.0) if is_hell else Color(0.078, 0.196, 0.322, 1.0)
		world_env.environment.background_color = bg_c
		world_env.environment.fog_light_color = bg_c
		world_env.environment.fog_density = (0.00018 if is_hell else 0.00045) / ws_s
		world_env.environment.ambient_light_color = Color(0.84, 0.62, 0.78) if is_hell else Color(0.86, 0.90, 0.96)
	btn_tab_continent.text = "🌀 WYMIAR" if is_hell else "◆ KONTYNENT"
	distance = ws * 0.90
	focus_offset = Vector2.ZERO

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for gz in range(0, relief_grid - STEP, STEP):
		for gx in range(0, relief_grid - STEP, STEP):
			var p00 := cell(gx, gz, ws)
			var p10 := cell(gx + STEP, gz, ws)
			var p11 := cell(gx + STEP, gz + STEP, ws)
			var p01 := cell(gx, gz + STEP, ws)
			tri(st, p00, p10, p11)
			tri(st, p00, p11, p01)
	st.generate_normals()
	terrain_node.mesh = st.commit()

	terrain_mat = ShaderMaterial.new()
	terrain_mat.shader = load("res://shaders/map_3d.gdshader")
	var art_tex: Texture2D = null
	var surf_tex: Texture2D = null
	if is_hell and world.get("_hell_minimap_tex") is Texture2D:
		art_tex = world.get("_hell_minimap_tex") as Texture2D
		surf_tex = world.get("_island_surface_tex") as Texture2D
	else:
		art_tex = world.load_tex("%s/map_art.png" % rdir)
		if art_tex == null:
			art_tex = world.load_tex("%s/minimap_hq.png" % rdir)
		surf_tex = world.load_tex("%s/surface.png" % rdir)
		if world.has_method("is_island_land") and bool(world.is_island_land(land)) and world.get("surface_img") is Image:
			surf_tex = ImageTexture.create_from_image(world.surface_img as Image)
	terrain_mat.set_shader_parameter("map_art_tex", art_tex)
	terrain_mat.set_shader_parameter("surface_tex", surf_tex)
	terrain_mat.set_shader_parameter("has_surface", 1.0 if surf_tex != null else 0.0)
	terrain_mat.set_shader_parameter("zoom_detail", zoom_detail_level())
	terrain_mat.set_shader_parameter("is_pyra", 1.0 if theme_land == "pyra" else 0.0)
	terrain_mat.set_shader_parameter("is_aether", 1.0 if theme_land == "aether" else 0.0)
	terrain_mat.set_shader_parameter("is_hell", 1.0 if is_hell else 0.0)
	terrain_node.material_override = terrain_mat

func cell(gx: int, gz: int, ws: float) -> Dictionary:
	var half := ws * 0.5
	var ws_s := maxf(ws / 1024.0, 1.0)
	var u := float(gx) / float(relief_grid - 1)
	var v := float(gz) / float(relief_grid - 1)
	var wx := u * ws
	var wz := v * ws
	var h := _relief_at_grid(gx, gz)
	var sx := _relief_at_grid(gx + 2, gz) - _relief_at_grid(gx - 2, gz)
	var sz := _relief_at_grid(gx, gz + 2) - _relief_at_grid(gx, gz - 2)
	var n := Vector3(-sx, 3.2, -sz).normalized()
	var shade := clampf(0.68 + 0.44 * n.dot(Vector3(-0.55, 0.72, -0.42).normalized()), 0.46, 1.18)
	var c := Color(shade, shade * 0.99, shade * 0.97, 1.0)
	return {"p": Vector3(wx - half, h * 1.45 * ws_s, wz - half), "c": c, "uv": Vector2(u, v)}

func tri(st: SurfaceTool, a: Dictionary, b: Dictionary, c: Dictionary) -> void:
	for v: Dictionary in [a, b, c]:
		st.set_color(v.c)
		st.set_uv(v.uv)
		st.add_vertex(v.p)

func _process(_d: float) -> void:
	if not visible or world == null:
		return
	var ws: float = float(world.world_size)
	var half := ws * 0.5
	var ws_s := _ws_scale()
	if terrain_mat != null:
		terrain_mat.set_shader_parameter("zoom_detail", zoom_detail_level())

	var ty := relief_at_world(focus_offset.x + half, focus_offset.y + half) * 1.45 * ws_s + 12.0 * ws_s
	var target := Vector3(focus_offset.x, ty, focus_offset.y)
	var dir := Vector3(cos(pitch) * sin(yaw), sin(pitch), cos(pitch) * cos(yaw))
	cam.look_at_from_position(target + dir * distance, target, Vector3.UP)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			dragging = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			panning = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			var ws := _ws()
			distance = clampf(distance * 0.84, _min_dist(), _max_dist())
			if world != null and distance < ws * 0.45 and focus_offset.length() < 4.0:
				var half: float = ws * 0.5
				focus_offset = focus_offset.lerp(world.capital_center - Vector2(half, half), 0.35)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			var ws := _ws()
			distance = clampf(distance / 0.84, _min_dist(), _max_dist())
			if distance > ws * 0.76:
				focus_offset = focus_offset.lerp(Vector2.ZERO, 0.35)
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		if dragging:
			if Input.is_key_pressed(KEY_SHIFT):
				pan_map(mm.relative)
			else:
				orbit(mm.relative)
		elif panning:
			pan_map(mm.relative)

func orbit(rel: Vector2) -> void:
	yaw -= rel.x * 0.009
	pitch = clampf(pitch + rel.y * 0.007, 0.32, 1.38)

func pan_map(rel: Vector2) -> void:
	var scale_p := distance * 0.0014
	var right_v := Vector2(cos(yaw), -sin(yaw))
	var fwd_v := Vector2(-sin(yaw), -cos(yaw))
	focus_offset += (-right_v * rel.x + fwd_v * rel.y) * scale_p
	var lim := _ws() * 0.45
	focus_offset.x = clampf(focus_offset.x, -lim, lim)
	focus_offset.y = clampf(focus_offset.y, -lim, lim)

func _project(wx: float, wz: float, h_bias: float = 0.0) -> Variant:
	var ws: float = float(world.world_size)
	var half := ws * 0.5
	var ws_s := _ws_scale()
	var vp_s := Vector2(vp.size)
	if vp_s.x <= 1.0 or vp_s.y <= 1.0:
		return null
	var p3 := Vector3(wx - half, relief_at_world(wx, wz) * 1.45 * ws_s + h_bias * ws_s, wz - half)
	if cam.is_position_behind(p3):
		return null
	return cam.unproject_position(p3) * (size / vp_s)

func _role_pin_key(role: String) -> String:
	if role in ["hall", "smithy", "inn", "shop", "arena", "depot", "landmark"]:
		return role
	return "landmark"

func _clip_seg_to_rect(a: Vector2, b: Vector2, r: Rect2) -> PackedVector2Array:
	var x0 := a.x
	var y0 := a.y
	var dx := b.x - a.x
	var dy := b.y - a.y
	var t0 := 0.0
	var t1 := 1.0
	var ps := [-dx, dx, -dy, dy]
	var qs := [x0 - r.position.x, r.end.x - x0, y0 - r.position.y, r.end.y - y0]
	for k in 4:
		var p: float = ps[k]
		var q: float = qs[k]
		if absf(p) < 1e-6:
			if q < 0.0:
				return PackedVector2Array()
		else:
			var t := q / p
			if p < 0.0:
				if t > t1:
					return PackedVector2Array()
				if t > t0:
					t0 = t
			else:
				if t < t0:
					return PackedVector2Array()
				if t < t1:
					t1 = t
	return PackedVector2Array([a + Vector2(dx, dy) * t0, a + Vector2(dx, dy) * t1])

func _draw() -> void:
	var f: Font = MapStyle.body_font()
	var ft: Font = MapStyle.font()
	var rect := Rect2(Vector2.ZERO, size)
	if world == null:
		return
	var detail := zoom_detail_level()
	var zoom_x := clampf((_ws() * 0.90) / maxf(distance, 120.0), 0.7, 16.0)
	var inner_rect := Rect2(10.0, 52.0, size.x - 20.0, size.y - 96.0)

	# 1. ALL 50-80 REAL PLANAR IN-GAME ROADS draped cleanly on 3D relief with Liang-Barsky clipping & 4-tier hierarchy!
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
				var proj_pts: Array = []
				for pt: Array in raw_pts:
					proj_pts.append(_project(float(pt[0]), float(pt[1]), 2.0))
				var w_out := lerpf(2.0, 3.8, detail) if tier == "highway" else (
					lerpf(1.5, 3.0, detail) if tier in ["city", "regional"] else lerpf(1.0, 2.2, detail)
				)
				var alpha := lerpf(0.76, 0.96, detail) if tier == "highway" else (
					lerpf(0.58, 0.92, detail) if tier in ["regional", "city"] else lerpf(0.42, 0.84, detail)
				)
				var core_col := Color(0.98, 0.89, 0.64, alpha) if tier == "highway" else (
					Color(0.95, 0.87, 0.68, alpha) if tier == "city" else (
						Color(0.90, 0.80, 0.58, alpha) if tier == "regional" else Color(0.80, 0.70, 0.52, alpha)
					)
				)
				var casing_col := Color(0.08, 0.05, 0.03, alpha * 0.85)
				for k in range(proj_pts.size() - 1):
					if proj_pts[k] == null or proj_pts[k + 1] == null:
						continue
					var seg := _clip_seg_to_rect(proj_pts[k] as Vector2, proj_pts[k + 1] as Vector2, inner_rect)
					if seg.size() == 2:
						draw_line(seg[0], seg[1], casing_col, w_out + 1.5, true)
				for k in range(proj_pts.size() - 1):
					if proj_pts[k] == null or proj_pts[k + 1] == null:
						continue
					var seg := _clip_seg_to_rect(proj_pts[k] as Vector2, proj_pts[k + 1] as Vector2, inner_rect)
					if seg.size() == 2:
						draw_line(seg[0], seg[1], core_col, w_out, true)

	# 2. Painted Heraldic Map Medallions (Capital Citadel Starburst, Town Shields, Bridge Badges & Service Medallions!)
	var placed_labels: Array[Rect2] = []
	for b: Dictionary in world.buildings:
		var role := str(b.get("role", ""))
		var mk := str(b.get("map_kind", ""))
		var is_ent := bool(b.get("enterable", false))
		var bx := float(b.get("x", 512.0))
		var bz := float(b.get("z", 512.0))
		var sp_v: Variant = _project(bx, bz, 6.0)
		if sp_v == null:
			continue
		var sp: Vector2 = sp_v
		if not inner_rect.has_point(sp):
			continue

		if role == "bridge" and detail >= 0.12:
			_draw_pin("bridge", sp, lerpf(18.0, 26.0, detail))
		elif mk == "capital":
			var cap_d := lerpf(32.0, 42.0, detail)
			_draw_pin("capital", sp, cap_d)
			var cname := "STOLICA"
			var tw := ft.get_string_size(cname, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
			var lp := Vector2(clampf(sp.x - tw * 0.5, 18.0, size.x - tw - 18.0), clampf(sp.y - cap_d * 0.55, 66.0, size.y - 48.0))
			draw_string_outline(ft, lp, cname, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 5, Color(0.03, 0.02, 0.02, 0.96))
			draw_string(ft, lp, cname, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.90, 0.46))
		elif mk == "town":
			var td := lerpf(24.0, 32.0, detail)
			_draw_pin("town", sp, td)
			var tname := str(b.get("title", ""))
			var tw := f.get_string_size(tname, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			var lp := Vector2(clampf(sp.x - tw * 0.5, 18.0, size.x - tw - 18.0), clampf(sp.y - td * 0.55, 66.0, size.y - 48.0))
			var box := Rect2(lp.x - 3.0, lp.y - 12.0, tw + 6.0, 15.0)
			var collides := false
			for prev: Rect2 in placed_labels:
				if box.intersects(prev):
					collides = true
					break
			if not collides:
				placed_labels.append(box)
				draw_string_outline(f, lp, tname, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color(0.03, 0.04, 0.06, 0.96))
				draw_string(f, lp, tname, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.86, 0.94, 1.0))
		elif is_ent and detail >= 0.14:
			var sd := lerpf(15.0, 24.0, detail)
			_draw_pin(_role_pin_key(role), sp, sd)
			if detail >= 0.56:
				var btitle := str(b.get("title", ""))
				var tw := f.get_string_size(btitle, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
				var lx := clampf(sp.x - tw * 0.5, 18.0, size.x - tw - 18.0)
				var ly := clampf(sp.y - sd * 0.55, 66.0, size.y - 50.0)
				var box := Rect2(lx - 3.0, ly - 11.0, tw + 6.0, 14.0)
				var collides := false
				for prev: Rect2 in placed_labels:
					if box.intersects(prev):
						collides = true
						break
				if not collides:
					placed_labels.append(box)
					draw_string_outline(f, Vector2(lx, ly), btitle, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 4, Color(0.03, 0.02, 0.02, 0.96))
					draw_string(f, Vector2(lx, ly), btitle, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.94, 0.78))
		elif role in ["house", "gate", "tower"] and detail >= 0.52:
			var hr := lerpf(2.4, 4.0, detail)
			draw_rect(Rect2(sp - Vector2(hr, hr), Vector2(hr * 2.0, hr * 2.0)), Color(0.56, 0.50, 0.44, 0.84))
			draw_rect(Rect2(sp - Vector2(hr, hr), Vector2(hr * 2.0, hr * 2.0)), Color(0.08, 0.06, 0.05, 0.94), false, 1.1)

	# 2b. Labyrinth Entrances (violet-gold diamonds) & Unopened Treasures (gold dots) on 3D Relief
	if "labyrinths_data" in world:
		for lab: Dictionary in world.labyrinths_data:
			var lp_v: Variant = _project(float(lab.get("x", 0.0)), float(lab.get("z", 0.0)), 8.0)
			if lp_v == null:
				continue
			var lp: Vector2 = lp_v
			if not inner_rect.has_point(lp):
				continue
			var r := lerpf(7.5, 11.0, detail)
			var dia := PackedVector2Array([lp + Vector2(0, -r), lp + Vector2(r, 0), lp + Vector2(0, r), lp + Vector2(-r, 0)])
			draw_colored_polygon(dia, Color(0.76, 0.34, 1.0, 0.96))
			dia.append(dia[0])
			draw_polyline(dia, Color(1.0, 0.88, 0.42, 0.98), 2.0, true)
			var lname := "⚔ %s" % str(lab.get("title", "Labirynt"))
			var ltw := f.get_string_size(lname, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			var tx := clampf(lp.x - ltw * 0.5, 18.0, size.x - ltw - 18.0)
			var ty := clampf(lp.y - r - 6.0, 66.0, size.y - 50.0)
			draw_string_outline(f, Vector2(tx, ty), lname, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 4, Color(0.04, 0.01, 0.06, 0.96))
			draw_string(f, Vector2(tx, ty), lname, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.96, 0.68, 1.0))

	# 2c. Piekielny Wymiar: 18 Prepared Warrior Arenas + Return Portal Beacon in Spacetime Void!
	var is_hell_draw: bool = world.has_method("is_hell_realm") and bool(world.is_hell_realm(str(world.current_land)))
	if is_hell_draw:
		# Subtle cosmic starfield accents around the floating shard
		var t_now := Time.get_ticks_msec() * 0.001
		for si: int in range(36):
			var sx := fposmod(float(si) * 197.3 + 43.0, maxf(size.x - 40.0, 200.0)) + 20.0
			var sy := fposmod(float(si) * 113.7 + 72.0, maxf(size.y - 120.0, 160.0)) + 56.0
			var twk := 0.25 + 0.45 * (0.5 + 0.5 * sin(t_now * 2.2 + float(si) * 1.7))
			draw_circle(Vector2(sx, sy), 1.5 if si % 3 != 0 else 2.2, Color(0.92, 0.72, 1.0, twk))
		if "hell_warrior_spawns" in world:
			for wz: Dictionary in world.hell_warrior_spawns:
				var zp_v: Variant = _project(float(wz.get("x", 0.0)), float(wz.get("z", 0.0)), 8.0)
				if zp_v == null:
					continue
				var zp: Vector2 = zp_v
				if not inner_rect.has_point(zp):
					continue
				var ar := lerpf(6.5, 11.5, detail)
				draw_circle(zp, ar, Color(0.95, 0.16, 0.08, 0.28))
				draw_arc(zp, ar, 0.0, TAU, 20, Color(1.0, 0.42, 0.16, 0.94), 1.8, true)
				draw_circle(zp, 2.4, Color(1.0, 0.86, 0.36, 0.98))
		var rpos: Vector2 = world.hell_return_portal_pos if "hell_return_portal_pos" in world else (world.capital_center + Vector2(-28.0, 18.0))
		var rpt_v: Variant = _project(rpos.x, rpos.y, 10.0)
		if rpt_v != null and inner_rect.has_point(rpt_v as Vector2):
			var rpt: Vector2 = rpt_v
			var p_rad := 12.0 + 3.5 * sin(t_now * 3.4)
			draw_circle(rpt, 10.0, Color(0.66, 0.14, 0.96, 0.42))
			draw_arc(rpt, p_rad, 0.0, TAU, 28, Color(1.0, 0.40, 0.72, 0.98), 2.4, true)
			draw_circle(rpt, 4.0, Color(1.0, 0.90, 0.98, 1.0))
			var plbl := "🌀 PORTAL POWROTNY"
			var ptw := ft.get_string_size(plbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			draw_string_outline(ft, Vector2(rpt.x - ptw * 0.5, rpt.y - 16.0), plbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, Color(0.04, 0.01, 0.06, 0.98))
			draw_string(ft, Vector2(rpt.x - ptw * 0.5, rpt.y - 16.0), plbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.72, 0.94))

	# 3. Live Hero Portrait Medallion (replaces the old blue cone!)
	var pin_land: String = str(world.hero_race_land) if (str(world.get("hero_race_land")) != "") else (world.get_theme_land(str(world.current_land)) if world.has_method("get_theme_land") else str(world.current_land))
	var hp_s_v: Variant = _project(world.hero_pos.x, world.hero_pos.y, 12.0)
	if hp_s_v != null:
		var hs: Vector2 = hp_s_v
		if inner_rect.has_point(hs):
			var hd := lerpf(28.0, 34.0, detail)
			_draw_pin("hero_" + pin_land, hs, hd)

	# 4. Top Header Plaque & Bottom Painted Medallion Legend Bar
	var frame_col := Color(0.84, 0.24, 0.62, 0.92) if is_hell_draw else Color(0.86, 0.68, 0.36, 0.90)
	draw_rect(rect, frame_col, false, 3.0)
	draw_rect(Rect2(12, 10, size.x - 24, 38), Color(0.05, 0.015, 0.08, 0.92) if is_hell_draw else Color(0.03, 0.04, 0.06, 0.88))
	draw_rect(Rect2(12, 10, size.x - 24, 38), frame_col * Color(1, 1, 1, 0.72), false, 1.5)
	var title: String = "🌀 PIEKIELNY WYMIAR • CZASOPRZESTRZEŃ" if is_hell_draw else str(world.region_title)
	draw_string(f, Vector2(24, 34), "%s  •  Zoom %.1f×" % [title, zoom_x], HORIZONTAL_ALIGNMENT_LEFT, maxf(size.x - 620.0, 220.0), 14, Color(1.0, 0.76, 0.92) if is_hell_draw else Color(0.98, 0.90, 0.72))

	var leg := Rect2(12, size.y - 40, size.x - 24, 30)
	draw_rect(leg, Color(0.05, 0.015, 0.08, 0.92) if is_hell_draw else Color(0.03, 0.04, 0.06, 0.88))
	draw_rect(leg, frame_col * Color(1, 1, 1, 0.68), false, 1.2)
	var lx_pos := leg.position.x + 24.0
	var ly_mid := leg.position.y + 15.0
	if is_hell_draw:
		draw_circle(Vector2(lx_pos, ly_mid), 6.0, Color(0.82, 0.26, 1.0, 0.95))
		draw_string(f, Vector2(lx_pos + 14, ly_mid + 4), "Portal Powrotny na Superior", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.78, 0.96))
		lx_pos += 206.0
		draw_arc(Vector2(lx_pos, ly_mid), 6.0, 0.0, TAU, 16, Color(1.0, 0.42, 0.16, 0.96), 2.0, true)
		draw_string(f, Vector2(lx_pos + 14, ly_mid + 4), "18 Aren Wojowników", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.76, 0.56))
		lx_pos += 168.0
		draw_circle(Vector2(lx_pos, ly_mid), 5.5, Color(0.95, 0.24, 0.06, 0.95))
		draw_string(f, Vector2(lx_pos + 14, ly_mid + 4), "Jeziora i rzeki lawy", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.64, 0.48))
		lx_pos += 162.0
		draw_circle(Vector2(lx_pos, ly_mid), 5.5, Color(0.18, 0.05, 0.28, 0.96))
		draw_arc(Vector2(lx_pos, ly_mid), 5.5, 0.0, TAU, 14, Color(0.76, 0.34, 1.0, 0.85), 1.4, true)
		draw_string(f, Vector2(lx_pos + 14, ly_mid + 4), "Otchłań Czasoprzestrzeni (3× Pyra)", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.86, 0.76, 1.0))
		lx_pos += 238.0
		_draw_pin("hero_" + pin_land, Vector2(lx_pos, ly_mid), 20.0)
		draw_string(f, Vector2(lx_pos + 14, ly_mid + 4), "Twoja pozycja", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.46, 0.96, 1.0))
	else:
		_draw_pin("capital", Vector2(lx_pos, ly_mid), 22.0)
		draw_string(f, Vector2(lx_pos + 15, ly_mid + 4), "Stolica", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.90, 0.58))
		lx_pos += 96.0
		_draw_pin("town", Vector2(lx_pos, ly_mid), 20.0)
		draw_string(f, Vector2(lx_pos + 14, ly_mid + 4), "Miasto / Warownia", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.84, 0.92, 1.0))
		lx_pos += 168.0
		_draw_pin("smithy", Vector2(lx_pos, ly_mid), 18.0)
		draw_string(f, Vector2(lx_pos + 13, ly_mid + 4), "Budynek użytkowy (wejście)", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.88, 0.94, 0.86))
		lx_pos += 218.0
		_draw_pin("bridge", Vector2(lx_pos, ly_mid), 18.0)
		draw_string(f, Vector2(lx_pos + 13, ly_mid + 4), "Mosty", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.94, 0.88, 0.74))
		lx_pos += 92.0
		draw_line(Vector2(lx_pos - 6, ly_mid), Vector2(lx_pos + 16, ly_mid), Color(0.96, 0.86, 0.60, 0.95), 3.0, true)
		draw_string(f, Vector2(lx_pos + 22, ly_mid + 4), "Wszystkie drogi", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.94, 0.88, 0.74))
		lx_pos += 144.0
		_draw_pin("hero_" + pin_land, Vector2(lx_pos, ly_mid), 20.0)
		draw_string(f, Vector2(lx_pos + 14, ly_mid + 4), "Twoja pozycja", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.46, 0.96, 1.0))
