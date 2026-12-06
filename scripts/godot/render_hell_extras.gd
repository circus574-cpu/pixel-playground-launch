extends SceneTree
## Renders Meshy/Blender GLBs for NPC Kharven (Oddech + Spacer) and Czarci Struś (Bieg + Atak_Dziobem)
## into 5-direction transparent PNG frames ready for build_hell_extras_sheets.py.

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

func _mesh_y_bounds(model: Node3D) -> Vector2:
	var low := 1.0e9
	var high := -1.0e9
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var ab := mi.get_aabb()
		var xf := model.global_transform.affine_inverse() * mi.global_transform
		for i in 8:
			var c := Vector3(
				ab.position.x + (ab.size.x if (i & 1) != 0 else 0.0),
				ab.position.y + (ab.size.y if (i & 2) != 0 else 0.0),
				ab.position.z + (ab.size.z if (i & 4) != 0 else 0.0),
			)
			var p := xf * c
			low = minf(low, p.y)
			high = maxf(high, p.y)
	if low > high:
		return Vector2(0.0, 1.8)
	return Vector2(low, high)

func _prep_materials(model: Node3D) -> void:
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mi.extra_cull_margin = 16384.0
		for si in mi.get_surface_override_material_count():
			var mat := mi.get_active_material(si)
			if mat is BaseMaterial3D:
				var bm := mat as BaseMaterial3D
				if bm.emission_enabled:
					bm.emission_energy_multiplier = maxf(bm.emission_energy_multiplier, 3.0)

func _pick_anim(player: AnimationPlayer, preferred: String) -> String:
	var anims := player.get_animation_list()
	if anims.is_empty():
		return ""
	if preferred.is_empty():
		return anims[0]
	for a: String in anims:
		if preferred.to_lower() in a.to_lower():
			return a
	return anims[0]

func run() -> void:
	var mode := _arg("--mode", "kharven")
	var src_dir := _arg("--dir", "")
	var out_dir := _arg("--out", "/tmp/hell_extra_frames")
	var size := int(_arg("--size", "384"))
	var pitch := float(_arg("--pitch", "24"))

	var jobs: Array[Dictionary] = []
	if mode == "kharven":
		jobs = [
			{"clip": "idle", "glb": src_dir.path_join("Kharven_Oddech.glb"), "anim": "", "n": 6, "loop": true, "t0": 0.0, "t1": 1.0},
			{"clip": "walk", "glb": src_dir.path_join("Kharven_Spacer.glb"), "anim": "", "n": 10, "loop": true, "t0": 0.0, "t1": 1.0},
		]
	else:
		var strus_glb := src_dir.path_join("Czarci_Strus_Rig.glb")
		jobs = [
			{"clip": "idle", "glb": strus_glb, "anim": "Atak", "n": 6, "loop": true, "t0": 0.0, "t1": 0.14},
			{"clip": "walk", "glb": strus_glb, "anim": "Bieg", "n": 10, "loop": true, "t0": 0.0, "t1": 1.0},
			{"clip": "attack", "glb": strus_glb, "anim": "Atak", "n": 10, "loop": false, "t0": 0.0, "t1": 1.0},
		]

	var viewport := SubViewport.new()
	viewport.size = Vector2i(size, size)
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_2X
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	var pivot := Node3D.new()
	viewport.add_child(pivot)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42, -26, 0)
	key.light_color = Color("#fff2e0")
	key.light_energy = 1.75
	viewport.add_child(key)

	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-20, 142, 0)
	rim.light_color = Color("#ff8a6b")
	rim.light_energy = 1.1
	viewport.add_child(rim)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-24, 38, 0)
	fill.light_color = Color("#d8c8ff")
	fill.light_energy = 0.72
	viewport.add_child(fill)

	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.95, 0.90, 0.92)
	env.environment.ambient_light_energy = 0.82
	viewport.add_child(env)

	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 0.05
	camera.far = 80.0
	viewport.add_child(camera)

	# Measure canonical scale on first job
	var ref_m := _load_glb(str(jobs[0]["glb"]))
	if ref_m == null:
		printerr("Failed to load ref GLB: ", jobs[0]["glb"])
		quit(3)
		return
	pivot.add_child(ref_m)
	await process_frame
	var bounds := _mesh_y_bounds(ref_m)
	var span := maxf(bounds.y - bounds.x, 0.4)
	var height := 1.85
	var unit_scale := height / span
	var base_y := -bounds.x * unit_scale
	ref_m.queue_free()
	await process_frame

	camera.size = height * (1.85 if mode == "strus" else 1.62)
	var dist := height * 4.5
	var p_rad := deg_to_rad(pitch)
	camera.position = Vector3(0.0, height * 0.50 + sin(p_rad) * dist, cos(p_rad) * dist)
	camera.look_at(Vector3(0.0, height * 0.50, 0.0), Vector3.UP)
	print("EXTRA_RENDER_SETUP mode=", mode, " scale=", snappedf(unit_scale, 0.001), " bounds=", bounds)

	for job: Dictionary in jobs:
		var clip_key := str(job["clip"])
		var glb_p := str(job["glb"])
		var pref_anim := str(job["anim"])
		var n := int(job["n"])
		var is_loop := bool(job["loop"])
		var t0 := float(job["t0"])
		var t1 := float(job["t1"])

		var model := _load_glb(glb_p)
		if model == null:
			printerr("Failed to load GLB: ", glb_p)
			continue
		pivot.add_child(model)
		_prep_materials(model)
		model.scale = Vector3.ONE * unit_scale
		model.position = Vector3(0.0, base_y, 0.0)

		var players := model.find_children("*", "AnimationPlayer", true, false)
		var skels := model.find_children("*", "Skeleton3D", true, false)
		var player: AnimationPlayer = players[0] as AnimationPlayer if not players.is_empty() else null
		var skeleton: Skeleton3D = skels[0] as Skeleton3D if not skels.is_empty() else null
		var anim_name := ""
		var dur := 1.0
		if player != null:
			player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			anim_name = _pick_anim(player, pref_anim)
			if not anim_name.is_empty():
				dur = maxf(player.get_animation(anim_name).length, 0.1)
				player.play(anim_name)
				player.pause()
				print("  CLIP ", clip_key, " -> anim=", anim_name, " dur=", snappedf(dur, 0.01), " all=", player.get_animation_list())

		var hips := -1
		if skeleton != null:
			hips = skeleton.find_bone("Hips")
			if hips < 0:
				hips = 0
		var to_model_rest := Transform3D.IDENTITY
		if skeleton != null:
			to_model_rest = model.global_transform.affine_inverse() * skeleton.global_transform

		var times: Array[float] = []
		for i in n:
			var frac := float(i) / float(n) if is_loop else float(i) / float(maxi(1, n - 1))
			times.append(dur * lerpf(t0, t1, frac))

		var hips_path: Array[Vector3] = []
		for i in n:
			if player != null and not anim_name.is_empty():
				player.seek(times[i], true)
			if skeleton != null:
				skeleton.force_update_all_bone_transforms()
				hips_path.append((to_model_rest * skeleton.get_bone_global_pose(hips).origin) * unit_scale)
			else:
				hips_path.append(Vector3.ZERO)

		DirAccess.make_dir_recursive_absolute("%s/%s" % [out_dir, clip_key])
		for f in n:
			if player != null and not anim_name.is_empty():
				player.seek(times[f], true)
			if skeleton != null:
				skeleton.force_update_all_bone_transforms()
			model.position = Vector3(-hips_path[f].x, base_y, -hips_path[f].z)
			for d: String in DIRS:
				pivot.rotation_degrees.y = float(YAW[d])
				await process_frame
				await RenderingServer.frame_post_draw
				var img := viewport.get_texture().get_image()
				img.save_png("%s/%s/%s_%02d.png" % [out_dir, clip_key, d, f])
		print("EXTRA_RENDER_CLIP ", mode, "/", clip_key, " frames=", n)
		model.queue_free()
		await process_frame

	print("EXTRA_RENDER_DONE ", mode)
	quit(0)
