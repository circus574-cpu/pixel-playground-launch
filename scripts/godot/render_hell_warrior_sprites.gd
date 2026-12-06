extends SceneTree
## Renders all Meshy animated GLBs for a single Hell Warrior into 5-direction transparent PNG frames
## (down, down-right, right, up-right, up; left directions are mirrored by build_hell_warrior_sheets.py).
##
## Usage:
##   xvfb-run -a -s '-screen 0 960x720x24' godot --audio-driver Dummy \
##     --path ports/godot-isometric-world --rendering-driver opengl3 \
##     --script ../../scripts/godot/render_hell_warrior_sprites.gd -- \
##     --dir /path/to/extracted/01_malphas --out /path/to/frames/01_malphas [--size 384] [--pitch 24]

const DIRS := ["down", "down-right", "right", "up-right", "up"]
const YAW := {
	"down": 0.0,
	"down-right": 45.0,
	"right": 90.0,
	"up-right": 135.0,
	"up": 180.0,
}

func _initialize() -> void:
	run.call_deferred()

func _arg(name: String, fallback: String) -> String:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == name and i + 1 < args.size():
			return args[i + 1]
	return fallback

func _load_glb(path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(path, state) != OK:
		return null
	return doc.generate_scene(state) as Node3D

func _skeleton_y_bounds(skeleton: Skeleton3D, model: Node3D, unit_scale: float) -> Vector2:
	var low := 1.0e9
	var high := -1.0e9
	var to_model := model.global_transform.affine_inverse() * skeleton.global_transform
	for b in skeleton.get_bone_count():
		var p: Vector3 = (to_model * skeleton.get_bone_global_pose(b).origin) * unit_scale
		low = minf(low, p.y)
		high = maxf(high, p.y)
	return Vector2(low, high)

func _discover_clips(src_dir: String) -> Dictionary:
	var out: Dictionary = {} # clip_key -> {"path": String, "n": int, "loop": bool}
	var extras: Array[String] = []
	var da := DirAccess.open(src_dir)
	if da == null:
		return out
	var files: Array[String] = []
	da.list_dir_begin()
	while true:
		var fn := da.get_next()
		if fn.is_empty():
			break
		if not da.current_is_dir() and fn.to_lower().ends_with(".glb"):
			files.append(fn)
	da.list_dir_end()
	files.sort()

	for fn: String in files:
		var fl := fn.to_lower()
		var full := src_dir.path_join(fn)
		if fl.ends_with("-rig.glb") or fl == "rig.glb":
			continue
		elif "idle" in fl:
			out["idle"] = {"path": full, "n": 6, "loop": true}
		elif "walk" in fl and not ("aim" in fl):
			out["walk"] = {"path": full, "n": 10, "loop": true}
		elif "run" in fl:
			out["run"] = {"path": full, "n": 10, "loop": true}
		elif "dodge" in fl or "roll" in fl or "block" in fl or "guard" in fl:
			out["dodge"] = {"path": full, "n": 8, "loop": false}
		elif "hit" in fl or "hurt" in fl or "react" in fl:
			out["hit"] = {"path": full, "n": 6, "loop": false}
		elif "death" in fl or "die" in fl:
			out["death"] = {"path": full, "n": 10, "loop": false}
		else:
			extras.append(full)

	# Assign the warrior's 2 signature attack/skill clips deterministically
	if extras.size() == 1:
		out["attack"] = {"path": extras[0], "n": 10, "loop": false}
		out["skill"] = {"path": extras[0], "n": 12, "loop": false}
	elif extras.size() >= 2:
		var primary := ""
		var secondary := ""
		for ep: String in extras:
			var el := ep.get_file().to_lower()
			if ("charged" in el or "spin" in el or "heavy" in el or "right" in el or "aim" in el or "ult" in el or "slam" in el or "beam" in el) and secondary.is_empty():
				secondary = ep
			elif primary.is_empty():
				primary = ep
			elif secondary.is_empty():
				secondary = ep
		if primary.is_empty():
			primary = extras[0]
		if secondary.is_empty():
			secondary = extras[1] if extras[1] != primary else extras[0]
		out["attack"] = {"path": primary, "n": 10, "loop": false}
		out["skill"] = {"path": secondary, "n": 12, "loop": false}
	return out

func _prep_model_materials(model: Node3D) -> void:
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mi.extra_cull_margin = 16384.0
		for si in mi.get_surface_override_material_count():
			var mat := mi.get_active_material(si)
			if mat is BaseMaterial3D:
				var bm := mat as BaseMaterial3D
				if bm.emission_enabled:
					bm.emission_energy_multiplier = maxf(bm.emission_energy_multiplier, 3.2)

func run() -> void:
	var src_dir := _arg("--dir", "")
	var out_dir := _arg("--out", "/tmp/hell_frames")
	var size := int(_arg("--size", "384"))
	var pitch := float(_arg("--pitch", "24"))

	if src_dir.is_empty():
		printerr("Missing --dir")
		quit(2)
		return

	var clips := _discover_clips(src_dir)
	if clips.is_empty() or not clips.has("idle"):
		printerr("No valid animated GLBs (with idle) found in: ", src_dir)
		quit(3)
		return

	var viewport := SubViewport.new()
	viewport.size = Vector2i(size, size)
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_2X
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	var pivot := Node3D.new()
	viewport.add_child(pivot)

	# Crisp dark-fantasy studio lighting: warm fiery key + crimson-violet infernal rim + clean fill
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42, -26, 0)
	key.light_color = Color("#fff0dc")
	key.light_energy = 1.65
	viewport.add_child(key)

	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-20, 142, 0)
	rim.light_color = Color("#ff8a6b")
	rim.light_energy = 1.05
	viewport.add_child(rim)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-24, 38, 0)
	fill.light_color = Color("#d8c8ff")
	fill.light_energy = 0.65
	viewport.add_child(fill)

	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.95, 0.90, 0.92)
	env.environment.ambient_light_energy = 0.78
	viewport.add_child(env)

	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 0.05
	camera.far = 80.0
	viewport.add_child(camera)

	# Step 1: Measure canonical scale & ground line on idle GLB
	var idle_model := _load_glb(str((clips["idle"] as Dictionary)["path"]))
	if idle_model == null:
		printerr("Failed to load idle GLB")
		quit(4)
		return
	pivot.add_child(idle_model)
	var i_players := idle_model.find_children("*", "AnimationPlayer", true, false)
	var i_skels := idle_model.find_children("*", "Skeleton3D", true, false)
	if i_players.is_empty() or i_skels.is_empty():
		printerr("Idle GLB missing AnimationPlayer/Skeleton3D")
		quit(5)
		return
	var ip := i_players[0] as AnimationPlayer
	var isk := i_skels[0] as Skeleton3D
	ip.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var i_anims := ip.get_animation_list()
	if not i_anims.is_empty():
		ip.play(i_anims[0])
		ip.seek(0.0, true)
		isk.force_update_all_bone_transforms()
	var rest_bounds := _skeleton_y_bounds(isk, idle_model, 1.0)
	var span := maxf(rest_bounds.y - rest_bounds.x, 0.5)
	var feet_raw := rest_bounds.x - span * 0.05
	var top_raw := rest_bounds.y + span * 0.18
	var height := 1.9
	var unit_scale := height / (top_raw - feet_raw)
	var base_y := -feet_raw * unit_scale
	idle_model.queue_free()
	await process_frame

	camera.size = height * 1.66
	var dist := height * 4.5
	var p_rad := deg_to_rad(pitch)
	camera.position = Vector3(0.0, height * 0.52 + sin(p_rad) * dist, cos(p_rad) * dist)
	camera.look_at(Vector3(0.0, height * 0.52, 0.0), Vector3.UP)
	print("HELL_RENDER_SETUP dir=", src_dir.get_file(), " scale=", snappedf(unit_scale, 0.001), " clips=", clips.keys())

	# Step 2: Render every discovered clip cleanly
	for clip_key: String in clips.keys():
		var spec: Dictionary = clips[clip_key]
		var glb_p := str(spec["path"])
		var n := int(spec["n"])
		var is_loop := bool(spec["loop"])
		var model := _load_glb(glb_p)
		if model == null:
			printerr("Failed to load clip GLB: ", glb_p)
			continue
		pivot.add_child(model)
		_prep_model_materials(model)
		model.scale = Vector3.ONE * unit_scale
		model.position = Vector3(0.0, base_y, 0.0)

		var players := model.find_children("*", "AnimationPlayer", true, false)
		var skels := model.find_children("*", "Skeleton3D", true, false)
		if players.is_empty() or skels.is_empty():
			model.queue_free()
			await process_frame
			continue
		var player := players[0] as AnimationPlayer
		var skeleton := skels[0] as Skeleton3D
		player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		var anims := player.get_animation_list()
		if anims.is_empty():
			model.queue_free()
			await process_frame
			continue
		var anim_name := anims[0]
		var anim := player.get_animation(anim_name)
		var dur := maxf(anim.length, 0.1)

		var hips := skeleton.find_bone("Hips")
		if hips < 0:
			hips = 0
		var to_model_rest := model.global_transform.affine_inverse() * skeleton.global_transform

		var times: Array[float] = []
		for i in n:
			var frac := float(i) / float(n) if is_loop else float(i) / float(maxi(1, n - 1))
			times.append(dur * frac)

		player.play(anim_name)
		player.pause()

		var hips_path: Array[Vector3] = []
		for i in n:
			player.seek(times[i], true)
			skeleton.force_update_all_bone_transforms()
			hips_path.append((to_model_rest * skeleton.get_bone_global_pose(hips).origin) * unit_scale)

		DirAccess.make_dir_recursive_absolute("%s/%s" % [out_dir, clip_key])
		for f in n:
			player.seek(times[f], true)
			skeleton.force_update_all_bone_transforms()
			model.position = Vector3(-hips_path[f].x, base_y, -hips_path[f].z)
			for d: String in DIRS:
				pivot.rotation_degrees.y = float(YAW[d])
				await process_frame
				await RenderingServer.frame_post_draw
				var img := viewport.get_texture().get_image()
				img.save_png("%s/%s/%s_%02d.png" % [out_dir, clip_key, d, f])
		print("HELL_RENDER_CLIP ", src_dir.get_file(), "/", clip_key, " frames=", n, " src=", glb_p.get_file())
		model.queue_free()
		await process_frame

	print("HELL_RENDER_DONE ", src_dir.get_file())
	quit(0)
