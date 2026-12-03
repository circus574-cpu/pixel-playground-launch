extends SceneTree

const ART_DIR := "/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/9c64d9d8-8bfe-42e3-b25e-aa99f93984dc"

func _initialize() -> void:
	run.call_deferred()

func _wait_frames(n: int) -> void:
	for _i in n:
		await process_frame

func _snap(filename: String) -> void:
	await _wait_frames(3)
	var img := root.get_texture().get_image()
	if img != null:
		var out := ART_DIR + "/" + filename
		img.save_png(out)
		print("SAVED: ", out, " (", img.get_width(), "x", img.get_height(), ")")

func _find_boss(world: Node, bid: String) -> Dictionary:
	for ag: Dictionary in world.live_agents:
		if bool(ag.get("is_boss", false)) and str(ag.get("boss_id", "")) == bid:
			return ag
	return {}

func _freeze_vfx_at(world: Node, step_sec: float) -> void:
	if world.combat_vfx != null:
		world.combat_vfx.set_process(false)
		world.combat_vfx._process(step_sec)
		world.combat_vfx.queue_redraw()

func run() -> void:
	DisplayServer.window_set_size(Vector2i(1600, 720))
	var world_scene: PackedScene = load("res://world.tscn")
	if world_scene == null:
		printerr("FAILED TO LOAD res://world.tscn")
		quit(1)
		return
	var world: Node = world_scene.instantiate()
	root.add_child(world)
	await _wait_frames(12)

	world.set_process(false)
	world.set_physics_process(false)

	# =========================================================================
	# SHOT 1: PYRA — Animated 3D Pyrrhax (Phase 3 Rage, mid-skill) vs Legend Ki-Mode
	#         + Transform Ki Pillar + Boss Phase Burst + Sky Lightning + Flame Slash!
	# =========================================================================
	world.switch_region("pyra")
	await _wait_frames(6)
	var pyrrhax := _find_boss(world, "pyrrhax")
	if not pyrrhax.is_empty():
		var bpos: Vector2 = pyrrhax["pos"]
		var bnode = pyrrhax["node"]
		world.hero_pos = bpos + Vector2(-28.0, 42.0)
		world.sync_hero(true)
		world.camera.position = (world.hero.position + bnode.position) * 0.5 + Vector2(0.0, -56.0)
		world.camera.zoom = Vector2(1.24, 1.24)
		pyrrhax["boss_phase"] = 3
		bnode.boss_phase = 3
		bnode.face(world.hero.position - bnode.position)
		bnode.play_action("skill", "attack", 2.0)
		bnode.sprite.frame = 3
		bnode.sprite.pause()
		world.hero.ki_race = "legend"
		world.hero.set_ki_mode(true, 20.0)
		world.hero.ki_aura_alpha = 1.0
		world.hero.face(bnode.position - world.hero.position)
		world.hero.play_action("kiattack", "attack", 2.0)
		world.hero._queue_ki_redraw()
		bnode._queue_ki_redraw()
		var mid: Vector2 = (world.hero.position + bnode.position) * 0.5
		world.combat_vfx.effects.clear()
		world.combat_vfx.spawn_transform_pillar(world.hero.position, "legend")
		world.combat_vfx.spawn_boss_phase_burst(bnode.position, "danger", 230.0)
		world.combat_vfx.spawn_lightning_strike(bnode.position + Vector2(16.0, -340.0), bnode.position + Vector2(0.0, -24.0), "legend", 4.8)
		world.combat_vfx.spawn_slash(world.hero.position, (bnode.position - world.hero.position).normalized(), "legend", 1.75, false)
		world.combat_vfx.spawn_impact(mid, "legend", true)
		_freeze_vfx_at(world, 0.11)
		await _snap("qa_v4_01_pyrrhax_skill_transform_lightning.png")

	# =========================================================================
	# SHOT 2: NEXUS — Animated 3D Arbiter-Zero (Hexagonal Shield Barrier + Phase 2)
	#         vs Android Ki-Mode firing Multi-Ribbon Beam + Sky Lightning + Bolt + Reticle!
	# =========================================================================
	world.switch_region("nexus")
	await _wait_frames(6)
	var arbiter := _find_boss(world, "arbiter-zero")
	if not arbiter.is_empty():
		var bpos2: Vector2 = arbiter["pos"]
		var bnode2 = arbiter["node"]
		world.hero_pos = bpos2 + Vector2(-42.0, -18.0)
		world.sync_hero(true)
		world.camera.position = (world.hero.position + bnode2.position) * 0.5 + Vector2(0.0, -46.0)
		world.camera.zoom = Vector2(1.24, 1.24)
		arbiter["boss_phase"] = 2
		arbiter["boss_shield_active"] = true
		bnode2.boss_phase = 2
		bnode2.boss_shield_active = true
		bnode2.face(world.hero.position - bnode2.position)
		bnode2.play_action("skill", "attack", 2.0)
		bnode2.sprite.frame = 4
		bnode2.sprite.pause()
		world.hero.ki_race = "android"
		world.hero.set_ki_mode(true, 20.0)
		world.hero.ki_aura_alpha = 1.0
		world.hero.face(bnode2.position - world.hero.position)
		world.hero._queue_ki_redraw()
		bnode2._queue_ki_redraw()
		world.combat_vfx.effects.clear()
		world.combat_vfx.spawn_beam(world.hero.position, bnode2.position, "android", 34.0, 0.90)
		world.combat_vfx.spawn_lightning_strike(bnode2.position + Vector2(-18.0, -340.0), bnode2.position + Vector2(0.0, -28.0), "android", 5.0)
		world.combat_vfx.spawn_target_reticle(bnode2.position, "android", 2.0)
		world.combat_vfx.spawn_bolt(world.hero.position + Vector2(0, -18), bnode2.position + Vector2(-18, -14), "android", 1.35)
		world.combat_vfx.spawn_ki_burst(bnode2.position, "android", 190.0)
		_freeze_vfx_at(world, 0.12)
		await _snap("qa_v4_02_arbiter_android_beam_lightning.png")

	# =========================================================================
	# SHOT 3: VERDANT — Animated 3D Ygdrasha (Emerald Spore Aura, Blooming Skill)
	#         vs Sage (+9 Weapon Glow + Hexagonal Shield Dome + Temple Rune Circle + Sky Lightning + Slash)!
	# =========================================================================
	world.switch_region("verdant")
	world.rebuild_hero("aether")
	await _wait_frames(6)
	var ygdrasha := _find_boss(world, "ygdrasha")
	if not ygdrasha.is_empty():
		var bpos3: Vector2 = ygdrasha["pos"]
		var bnode3 = ygdrasha["node"]
		world.hero_pos = bpos3 + Vector2(-38.0, 32.0)
		world.sync_hero(true)
		world.camera.position = (world.hero.position + bnode3.position) * 0.5 + Vector2(0.0, -52.0)
		world.camera.zoom = Vector2(1.24, 1.24)
		ygdrasha["boss_phase"] = 2
		bnode3.boss_phase = 2
		bnode3.face(world.hero.position - bnode3.position)
		bnode3.play_action("skill", "attack", 2.0)
		bnode3.sprite.frame = 3
		bnode3.sprite.pause()
		world.hero.ki_race = "sage"
		world.hero.set_ki_mode(false, 0.0)
		world.hero.ki_aura_alpha = 0.0
		world.hero.weapon_glow_tier = 3
		world.hero.face(bnode3.position - world.hero.position)
		world.hero._queue_ki_redraw()
		bnode3._queue_ki_redraw()
		world.combat_vfx.effects.clear()
		world.combat_vfx.spawn_light_circle(world.hero.position, 155.0, "sage", 6.0, "temple")
		world.combat_vfx.spawn_shield_dome(world.hero.position, "sage")
		world.combat_vfx.spawn_heal_aura(world.hero.position, Color(0.36, 0.98, 0.64))
		world.combat_vfx.spawn_lightning_strike(bnode3.position + Vector2(14.0, -340.0), bnode3.position + Vector2(0.0, -28.0), "sage", 4.8)
		world.combat_vfx.spawn_slash(world.hero.position, (bnode3.position - world.hero.position).normalized(), "sage", 1.65, false)
		world.combat_vfx.spawn_telegraph_ring(bnode3.position + Vector2(-46.0, 24.0), 115.0, 1.5, "poison")
		_freeze_vfx_at(world, 0.12)
		await _snap("qa_v4_03_ygdrasha_sage_shield_circle.png")

	world.queue_free()
	print("QA_V4_CAPTURE_DONE")
	quit(0)
