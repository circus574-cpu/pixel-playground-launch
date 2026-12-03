extends SceneTree
## Comprehensive OpenGL3 Visual + Gameplay E2E QA for Stages 2, 3 & 4:
## - Seamless 3D Globe, 2D Atlas, 3D Continent Map (zero borders/seams)
## - Running, Footstep Dust/Water Ripples, Camera Look-ahead
## - NPC Proximity Facing, Fauna Scatter/Fleeing
## - Monster Pack Aggro (!) Alert, Flocking Separation (zero stacking), Knockback, Hit-Flash, Hit-Stop, Parabolic Damage Numbers
## - Ki Transform Zoom Pulse, Dusk/Night Ground Light Pools, Low-HP Crimson Vignette, Smooth Scene Transition Veil

const ART_DIR := "/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/9c64d9d8-8bfe-42e3-b25e-aa99f93984dc"
const AmbientFXRef := preload("res://scripts/ambient_fx.gd")

var fails: Array[String] = []

func _check(cond: bool, msg: String) -> void:
	if not cond:
		fails.append(msg)
		push_error("QA_FAIL: " + msg)
	else:
		print("QA_OK: " + msg)

func _snap(filename: String) -> void:
	for _i in 8:
		await process_frame
	var img := root.get_texture().get_image()
	if img != null:
		img.save_png("%s/%s" % [ART_DIR, filename])
		print("SNAP: %s (%dx%d)" % [filename, img.get_width(), img.get_height()])

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	var world_scene := load("res://world.tscn")
	var world: Node2D = world_scene.instantiate()
	root.add_child(world)
	for _i in 30:
		await process_frame

	# Ensure boot overlay finishes
	var wait_f := 0
	while bool(world.is_booting) and wait_f < 180:
		await process_frame
		wait_f += 1
	_check(not bool(world.is_booting), "World finished booting cleanly")

	# =====================================================================
	# STAGE 2 QA: SEAMLESS 3D GLOBE, 2D ATLAS & 3D CONTINENT MAP
	# =====================================================================
	world.toggle_atlas(true)
	world.atlas_overlay.set_mode("globe")
	for _i in 14:
		await process_frame
	_check(world.atlas_overlay.globe != null and not world.atlas_overlay.globe.outlines.visible, "3D Globe hides harsh permanent wireframe outlines")
	# Focus around the Pacific/Meridian area to prove zero meridian seam!
	world.atlas_overlay.globe.focus_on(Vector2(-155.0, -10.0))
	for _i in 10:
		await process_frame
	await _snap("qa_v5_04_globe_seamless.png")

	world.atlas_overlay.set_mode("atlas")
	for _i in 10:
		await process_frame
	await _snap("qa_v5_05_atlas_2d_seamless.png")
	world.toggle_atlas(false)
	await process_frame

	world.toggle_map()
	for _i in 14:
		await process_frame
	await _snap("qa_v5_06_map3d_pyra_seamless.png")
	world.toggle_map()
	for _i in 6:
		await process_frame

	# =====================================================================
	# STAGE 3 + 4 QA: MOVEMENT, FOOTSTEP FX, CAMERA LOOK-AHEAD, NPC FACING
	# =====================================================================
	var start_pos: Vector2 = world.hero_pos
	# Simulate running via virtual stick motion
	world.move_pointer = 1
	world.motion = Vector2(1.0, 0.35).normalized()
	var saw_footstep := false
	for _i in 35:
		world.step_world(0.033)
		if world.combat_vfx != null:
			for fx: Dictionary in world.combat_vfx.effects:
				if str(fx.get("kind", "")) in ["footstep_dust", "footstep_water"]:
					saw_footstep = true
		await process_frame
	world.move_pointer = -1
	world.motion = Vector2.ZERO
	_check(world.hero_pos.distance_to(start_pos) > 8.0, "Hero moved smoothly on ground (dist=%.1f)" % world.hero_pos.distance_to(start_pos))
	_check((world._cam_lookahead as Vector2).length() > 4.0, "Cinematic camera look-ahead engaged (len=%.1f)" % (world._cam_lookahead as Vector2).length())
	_check(saw_footstep, "Biome footstep dust / water ripple FX emitted during run")

	# NPC proximity facing check
	var npc_ag: Dictionary = {}
	for ag: Dictionary in world.live_agents:
		if str(ag.get("kind", "")) == "npc" and bool(ag.get("alive", true)):
			npc_ag = ag
			break
	if not npc_ag.is_empty():
		var np: Vector2 = npc_ag["pos"]
		world.hero_pos = np + Vector2(22.0, 0.0)
		world.sync_hero(true)
		var nnode = npc_ag["node"]
		npc_ag["ai_state"] = "idle"
		npc_ag["ai_timer"] = 5.0
		nnode.direction = "up"
		world.step_world(0.033)
		_check(str(nnode.direction) != "up", "City NPC smoothly turned to face nearby hero (dir=%s)" % str(nnode.direction))

	# Fauna scatter on dodge check
	var anim_ag: Dictionary = {}
	for ag: Dictionary in world.live_agents:
		if str(ag.get("kind", "")) == "animal" and bool(ag.get("alive", true)):
			anim_ag = ag
			break
	if not anim_ag.is_empty():
		var ap: Vector2 = anim_ag["pos"]
		world.hero_pos = ap + Vector2(26.0, 0.0)
		world.sync_hero(true)
		anim_ag["flee_t"] = 0.0
		world.perform_dodge(false)
		_check(float(anim_ag.get("flee_t", 0.0)) > 1.0, "Fauna startled and fled on hero dodge (flee_t=%.1f)" % float(anim_ag.get("flee_t", 0.0)))

	# =====================================================================
	# STAGE 3 QA: MONSTER PACK AGGRO (!), FLOCKING SEPARATION, KNOCKBACK, HIT-FLASH, HIT-STOP
	# =====================================================================
	# Find 3 live non-boss monsters outside safe city and cluster them to test separation + aggro!
	var pack: Array[Dictionary] = []
	var pack_idx: Array[int] = []
	for i in world.live_agents.size():
		var ag: Dictionary = world.live_agents[i]
		if str(ag.get("kind", "")) == "monster" and not bool(ag.get("is_boss", false)) and bool(ag.get("alive", true)):
			var mp: Vector2 = ag["pos"]
			if mp.distance_to(world.capital_center) > float(world.safe_city_radius) + 60.0 and float(ag.get("chase_speed", 0.0)) > 5.0:
				pack.append(ag)
				pack_idx.append(i)
				if pack.size() >= 3:
					break
	_check(pack.size() >= 3, "Found 3 live wilderness monsters for pack AI QA (found=%d)" % pack.size())

	if pack.size() >= 3:
		var anchor: Vector2 = pack[0]["home"]
		world.hero_pos = anchor + Vector2(46.0, 12.0)
		# Place all 3 close together initially to prove flocking separation spreads them cleanly!
		for k in 3:
			pack[k]["home"] = anchor
			pack[k]["pos"] = anchor + Vector2(float(k) * 3.0, float(k) * 2.0)
			pack[k]["was_aggro"] = false
			pack[k]["roared"] = false
			pack[k]["cur_hp"] = int(pack[k]["max_hp"])
		world.sync_hero(true)

		# First frame triggers aggro (!) alert
		world.step_world(0.033)
		var alerted_cnt := 0
		for k in 3:
			var nd = pack[k]["node"]
			if bool(pack[k].get("was_aggro", false)) and is_instance_valid(nd) and float(nd.alert_t) > 0.1:
				alerted_cnt += 1
		_check(alerted_cnt >= 2, "Monsters displayed aggro (!) alert badge on spotting hero (%d/3)" % alerted_cnt)

		# Step 45 frames (~1.5s) so monsters approach and separate into flanking slots
		for _f in 45:
			if world.rpg_hud != null:
				world.rpg_hud.hero_hp = float(world.rpg_hud.hero_max_hp)
			world.step_world(0.033)
			await process_frame

		var min_pair_d := 9999.0
		for a in 3:
			for b in range(a + 1, 3):
				var pd: float = (pack[a]["pos"] as Vector2).distance_to(pack[b]["pos"] as Vector2)
				min_pair_d = minf(min_pair_d, pd)
		_check(min_pair_d >= 12.0, "Monster pack separated cleanly without blob stacking (min_pair_dist=%.1fm)" % min_pair_d)

		# Strike first monster with a non-lethal crit to verify hit-stop, knockback, hit-flash & parabolic damage numbers!
		var pre_hp := int(pack[0]["cur_hp"])
		var hit_dmg := maxi(10, mini(35, pre_hp / 3))
		world._apply_damage_to_agent(pack_idx[0], hit_dmg, true, "legend", 0.0)
		var nd0 = pack[0]["node"]
		_check(int(pack[0]["cur_hp"]) < pre_hp, "Monster took combat damage (%d -> %d)" % [pre_hp, int(pack[0]["cur_hp"])])
		_check(float(world._hitstop_t) > 0.01, "Hit-stop freeze triggered on crit (%.3fs)" % float(world._hitstop_t))
		_check((pack[0].get("kb_vel", Vector2.ZERO) as Vector2).length() > 30.0, "Physical knockback impulse applied (%.1f)" % (pack[0].get("kb_vel", Vector2.ZERO) as Vector2).length())
		_check(is_instance_valid(nd0) and float(nd0.hit_flash_t) > 0.05, "Sprite hit-flash triggered on strike")
		_check(is_instance_valid(nd0) and (nd0.float_nums as Array).size() > 0, "Ballistic parabolic damage number spawned")
		# Trigger skill VFX too for crisp action screenshot
		world.perform_combat_attack(1, 1.0)
		for _f in 4:
			await process_frame
		await _snap("qa_v5_07_combat_pack_vfx.png")

	# =====================================================================
	# STAGE 4 QA: KI TRANSFORM ZOOM PULSE, NIGHT GROUND POOLS, LOW-HP VIGNETTE
	# =====================================================================
	world.teleport_to_capital()
	for _f in 6:
		await process_frame
	world._transition_t = 0.0
	if world._transition_veil != null:
		world._transition_veil.visible = false
	world.atmosphere.set_time_mode(3) # Noc -> activates warm ground light pools
	_check(AmbientFXRef.night >= 0.9, "Night time-of-day synchronized AmbientFX.night=%.2f" % AmbientFXRef.night)
	world.last_combat_time = world.world_time
	if world.rpg_hud != null:
		world.rpg_hud.hero_hp = maxf(10.0, float(world.rpg_hud.hero_max_hp) * 0.14)
		world.rpg_hud._sync_bar_uniforms()
		world.rpg_hud._refresh_visuals()
	world._activate_ki_mode_visuals("legend", 20.0)
	_check(float(world._cam_zoom_kick_t) > 0.2, "Ki Transform triggered cinematic camera zoom pulse")
	world._hitstop_t = 0.0
	for _f in 12:
		world.step_world(0.033)
		await process_frame
	_check(float(world.atmosphere._low_hp_intensity) > 0.25, "Low-HP crimson edge vignette activated (intensity=%.2f)" % float(world.atmosphere._low_hp_intensity))
	await _snap("qa_v5_08_night_lowhp_ki_vfx.png")

	# =====================================================================
	# STAGE 4 QA: SMOOTH KI-PORTAL SCENE TRANSITION VEIL
	# =====================================================================
	var ent_bldg: Dictionary = {}
	for b: Dictionary in world.buildings:
		if bool(b.get("enterable", false)) and str(b.get("role", "")) != "labyrinth":
			ent_bldg = b
			break
	_check(not ent_bldg.is_empty(), "Found enterable building for scene transition QA")
	if not ent_bldg.is_empty():
		world.enter_building(ent_bldg)
		_check(bool(world.in_interior), "Entered building interior cleanly")
		_check(float(world._transition_t) > 0.1 and world._transition_veil != null and world._transition_veil.visible, "Ki-portal scene transition veil triggered on interior entry")
		for _f in 6:
			await process_frame
		await _snap("qa_v5_09_scene_transition.png")
		world.exit_building()
		_check(not bool(world.in_interior), "Exited building interior cleanly")

	if fails.is_empty():
		print("QA_GAMEPLAY_V5_ALL_PASSED")
		quit(0)
	else:
		print("QA_GAMEPLAY_V5_FAILED: %d errors" % fails.size())
		quit(1)
