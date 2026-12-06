extends SceneTree
## Automated Verification Suite for:
## 1) Active Combat Overhaul (Stages 1-4): manual aim, geometric melee arc cleave,
##    swept ranged projectiles + piercing finisher, 4-hit combo scaling & KI-on-hit,
##    Perfect Dodge rewards, Group AI Attack-Token Director, Visual Melee Windup Telegraphs,
##    Mobile VFX budget cap, and FPS-Independence (60 FPS vs 15 FPS invariance!).
## 2) Full 110-Quest Feasibility + Fixed Item Deliveries + Walkable Discover/Visit Coords +
##    Quest Waypoint Compass + World Events anti-skip & coins rewards + All 4 Continents!

const WorldScript := preload("res://scripts/world.gd")
const CombatEngine := preload("res://scripts/combat_engine_iso.gd")
const CombatVfxScript := preload("res://scripts/combat_vfx.gd")
const BossAiScript := preload("res://scripts/boss_ai_iso.gd")
const QuestEngineScript := preload("res://scripts/quest_engine_iso.gd")
const WorldEventsScript := preload("res://scripts/world_events_iso.gd")

var passed := 0
var failed := 0

func expect(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		printerr("FAIL: " + msg)

class MockHud extends Control:
	var hero_level := 20
	var hero_gold := 500
	var hero_hp := 600.0
	var hero_max_hp := 600.0
	var hero_ki := 40.0
	var hero_max_ki := 120.0
	var hero_res := 0.0
	var hero_res_ratio := 0.0
	var hero_res_label := ""
	var hero_shield_hp := 0.0
	var hero_shield_timer := 0.0
	var show_talents := false
	var show_character := false
	var hud_edit_mode := false
	var race_key := "legend"
	var granted_xp := 0

	func _race_key() -> String: return race_key
	func get_total_attack() -> int: return 60
	func get_total_crit() -> float: return 0.0
	func get_total_ki_regen() -> float: return 6.0
	func get_hotbar_node(i: int) -> String: return "R" if i == 0 else "A1"
	func get_talent_passives() -> Dictionary: return {}
	func get_skill_spec(_nid: String) -> Dictionary: return {"radius": 180.0, "mult": 1.6}
	func has_talent(_nid: String) -> bool: return false
	func is_perf_hud_enabled() -> bool: return false
	func _refresh_visuals() -> void: pass
	func grant_local_xp(amount: int) -> bool:
		granted_xp += amount
		return false

class TestWorld extends "res://scripts/world.gd":
	func _ready() -> void:
		set_process(false)
		for nd: Node in [ocean_skirt, terrain_mesh, ysort, camera, hud, btn_enter_bldg, btn_talk_npc, btn_open_treasure, btn_gather, btn_event_interact, combat_toast_lbl, stick_layer]:
			add_child(nd)
		combat_vfx = CombatVfxScript.new()
		add_child(combat_vfx)
		rpg_hud = MockHud.new()
		hud.add_child(rpg_hud)
		load_databases()
	func sync_hero(_force_scan: bool = false) -> void: pass
	func layout_minimap() -> void: pass
	func is_server_authoritative() -> bool: return false
	func can_hero_cast_skill(_nid: String) -> bool: return true

func _initialize() -> void:
	_run.call_deferred()

func _make_monster(id: String, pos: Vector2, hp: int = 500) -> Dictionary:
	return {
		"kind": "monster",
		"id": id,
		"actor_id": "pyra-wegielek",
		"name": "TestMob",
		"level": 5,
		"is_elite": false,
		"is_boss": false,
		"max_hp": hp,
		"cur_hp": hp,
		"atk": 25,
		"atk_cd": 0.0,
		"atk_cd_base": 1.2,
		"aggro_windup": 0.0,
		"was_aggro": true,
		"alive": true,
		"basic": "melee",
		"atk_range": 56.0,
		"chase_speed": 18.0,
		"aggro_range": 140.0,
		"home": pos,
		"pos": pos,
		"node": null,
		"radius": 20.0,
		"speed": 12.0,
		"skills": [],
		"traits": {},
	}

func _run() -> void:
	print("=== AUDIT: ACTIVE COMBAT (STAGES 1-4) + FPS INVARIANCE + 110 QUESTS + WORLD ===")
	var w := TestWorld.new()
	root.add_child(w)
	w.current_land = "pyra"
	w.load_terrain("pyra")
	w.hero_pos = w.capital_center + Vector2(0.0, 20.0)

	# ------------------------------------------------------------------
	# 1) STAGE 1: REAL GEOMETRIC MELEE CONE/ARC CLEAVE HITBOX
	# ------------------------------------------------------------------
	w.live_agents.clear()
	w.rpg_hud.race_key = "legend"
	w.rpg_hud.hero_ki = 20.0
	w.aim_world_dir = Vector2(1.0, 0.0) # Facing +X
	w.locked_target_id = ""
	var m_front_1 := _make_monster("m_front_1", w.hero_pos + Vector2(65.0, 0.0), 500)
	var m_front_2 := _make_monster("m_front_2", w.hero_pos + Vector2(72.0, 28.0), 500)
	var m_behind := _make_monster("m_behind", w.hero_pos + Vector2(-75.0, 0.0), 500)
	w.live_agents = [m_front_1, m_front_2, m_behind]
	w.combo_step = 0
	w.perform_combat_attack(0)
	expect(int(m_front_1["cur_hp"]) < 500, "Melee arc hits primary enemy in front")
	expect(int(m_front_2["cur_hp"]) < 500, "Melee arc cleaves secondary enemy inside front cone")
	expect(int(m_behind["cur_hp"]) == 500, "Melee arc does NOT hit enemy directly behind hero (manual direction respected!)")
	expect(w.rpg_hud.hero_ki > 20.0, "Landing melee hit generates KI (+%.1f)" % (w.rpg_hud.hero_ki - 20.0))

	# ------------------------------------------------------------------
	# 2) STAGE 2: 4-HIT COMBO SCALING & FINISHER STAGGER
	# ------------------------------------------------------------------
	expect(CombatEngine.combo_damage_mult(3) > CombatEngine.combo_damage_mult(0), "Combo Hit 4 Finisher deals higher multiplier than Hit 1")
	expect(CombatEngine.combo_ki_gain(3) > CombatEngine.combo_ki_gain(0), "Combo Hit 4 Finisher grants more KI than Hit 1")
	w.combo_step = 3
	m_front_1["cur_hp"] = 500
	m_front_1["stun_t"] = 0.0
	w.perform_combat_attack(0)
	expect(float(m_front_1.get("stun_t", 0.0)) >= 0.30, "Combo Hit 4 Finisher applies non-boss micro-stagger (got %.2fs)" % float(m_front_1.get("stun_t", 0.0)))

	# ------------------------------------------------------------------
	# 3) STAGE 1+2: RANGED SWEPT HERO PROJECTILES & PIERCING FINISHER
	# ------------------------------------------------------------------
	w.rpg_hud.race_key = "sage"
	w.hero_pos = w.capital_center + Vector2(0.0, 20.0)
	w.aim_world_dir = Vector2(1.0, 0.0)
	w.active_hero_projectiles.clear()
	var r_mob_1 := _make_monster("r_mob_1", w.hero_pos + Vector2(85.0, 0.0), 500)
	var r_mob_2 := _make_monster("r_mob_2", w.hero_pos + Vector2(150.0, 0.0), 500)
	w.live_agents = [r_mob_1, r_mob_2]
	w.combo_step = 3 # Finisher pierces 2 enemies!
	w.perform_combat_attack(0)
	expect(w.active_hero_projectiles.size() == 1, "Ranged basic attack spawns moving directional hero projectile")
	for _s in 30:
		w.step_simulation_fixed(CombatEngine.SIM_DT)
	expect(int(r_mob_1["cur_hp"]) < 500 and int(r_mob_2["cur_hp"]) < 500, "Piercing ranged Finisher sweeps through both lined-up targets")

	# ------------------------------------------------------------------
	# 4) STAGE 3: GROUP AI ATTACK TOKENS + VISUAL MELEE WINDUP + PERFECT DODGE
	# ------------------------------------------------------------------
	w.rpg_hud.race_key = "legend"
	w.hero_pos = w.capital_center + Vector2(420.0, 0.0)
	# Ensure walkable wilderness spot outside safe city
	var wild_p := Vector2(float(w.exp_zones[0]["x"]), float(w.exp_zones[0]["z"]))
	w.hero_pos = wild_p
	var pack: Array[Dictionary] = []
	for pi in 5:
		var ang := float(pi) * (TAU / 5.0)
		var mp := wild_p + Vector2(cos(ang), sin(ang)) * 34.0
		pack.append(_make_monster("pack_%d" % pi, mp, 500))
	w.live_agents = pack
	var holders := CombatEngine.select_attack_token_holders(w.hero_pos, w.live_agents, 2, 175.0)
	expect(holders.size() == 2, "Group AI Attack-Token Director caps concurrent regular attackers at 2 (got %d)" % holders.size())

	# Trigger monster melee windup telegraph -> verify hero does NOT take instant damage, then Perfect Dodge!
	var hp_before: float = w.rpg_hud.hero_hp
	w.boss_ai.step_global_timers(CombatEngine.SIM_DT, false)
	for pi in 5:
		w.boss_ai.step_monster_ai(pi, w.live_agents[pi], CombatEngine.SIM_DT, false, false)
	var windups_started := 0
	for pi in 5:
		if float(w.live_agents[pi].get("windup_t", 0.0)) > 0.0:
			windups_started += 1
	expect(windups_started >= 1 and windups_started <= 2, "1-2 token holders enter visual melee windup telegraph (got %d)" % windups_started)
	expect(w.rpg_hud.hero_hp == hp_before, "Melee telegraph gives readable windup window before dealing damage")
	expect(w.boss_ai.is_hero_in_imminent_danger(), "Imminent danger detector sees active melee windup")

	w.perfect_dodge_cd = 0.0
	var ki_pre: float = w.rpg_hud.hero_ki
	w.perform_dodge(false)
	expect(w.rpg_hud.hero_ki > ki_pre + 10.0, "Perfect Dodge during melee windup grants +15%% KI (%.1f -> %.1f)" % [ki_pre, w.rpg_hud.hero_ki])
	expect(float(w.hero_buffs.get("perfect_dodge_emp_t", 0.0)) >= 3.5, "Perfect Dodge grants +25%% empowered next strike buff")

	# ------------------------------------------------------------------
	# 5) CRITICAL TECHNICAL RULE: FPS INVARIANCE (60 FPS vs 15 FPS)
	# ------------------------------------------------------------------
	# Run identical 0.25s dash at 60 FPS (15 frames of 1/60s) vs 15 FPS (4 frames of 1/16s)
	w.live_agents.clear()
	w.active_hero_projectiles.clear()
	var start_dash := w.capital_center + Vector2(-40.0, 10.0)
	# 60 FPS run
	w.hero_pos = start_dash
	w._sim_acc = 0.0
	w.dodge_dash_dir = Vector2(1.0, 0.0)
	w.dodge_dash_t = 0.25
	for _f in 15:
		w.step_simulation_fixed(1.0 / 60.0)
	var dist_60 := w.hero_pos.distance_to(start_dash)
	# 15 FPS run (same total 0.25s = 4 frames of 0.0625s)
	w.hero_pos = start_dash
	w._sim_acc = 0.0
	w.dodge_dash_dir = Vector2(1.0, 0.0)
	w.dodge_dash_t = 0.25
	for _f in 4:
		w.step_simulation_fixed(0.0625)
	var dist_15 := w.hero_pos.distance_to(start_dash)
	expect(dist_60 > 12.0 and absf(dist_60 - dist_15) < 0.8, "FPS Invariance: 60 FPS dash (%.2fu) == 15 FPS dash (%.2fu)" % [dist_60, dist_15])

	# ------------------------------------------------------------------
	# 6) STAGE 4: MOBILE VFX BUDGET CAP
	# ------------------------------------------------------------------
	for _vi in 100:
		w.combat_vfx.spawn_perfect_dodge_ring(Vector2(100, 100), "legend")
	expect(w.combat_vfx.effects.size() <= CombatVfxScript.MAX_ACTIVE_VFX + 4, "Mobile VFX budget keeps active effects capped (got %d)" % w.combat_vfx.effects.size())

	# ------------------------------------------------------------------
	# 7) QUEST FEASIBILITY (ALL 110 PLAYABLE QUESTS + DELIVERIES + DISCOVER + REWARDS)
	# ------------------------------------------------------------------
	var qe = w.quest_engine
	expect(qe.playable_quests.size() == 110, "All 110 playable quests loaded (got %d)" % qe.playable_quests.size())

	# Verify ALL 7 previously-broken item-deliveries now match giver NPC & complete!
	var broken_deliver_ids := ["O-A02", "O-A05", "S-A06", "S-A11", "O-N02", "O-N05", "S-N03"]
	for bqid in broken_deliver_ids:
		var q: Dictionary = qe.quests_by_id.get(bqid, {})
		expect(not q.is_empty(), "Deliver quest %s exists" % bqid)
		var found_del := false
		for st: Dictionary in q.get("stages", []):
			for ob: Dictionary in st.get("objectives", []):
				if str(ob.get("type", "")) == "deliver":
					found_del = true
					var resolved_npc: String = qe._objective_npc_target(q, ob)
					expect(resolved_npc == str(q.get("giverNpcId", "")), "Deliver objective in %s resolves to giver %s (got %s)" % [bqid, str(q.get("giverNpcId", "")), resolved_npc])
		expect(found_del, "Verified deliver objective in %s" % bqid)

	# Verify ALL discover/visit objectives across ALL 4 continents resolve to REAL WALKABLE ground!
	var disc_total := 0
	var disc_walkable := 0
	var mon_total := 0
	var mon_walkable := 0
	for land in ["pyra", "verdant", "aether", "nexus"]:
		w.current_land = land
		w.load_terrain(land)
		for m: Dictionary in w.monsters_data:
			mon_total += 1
			if w.is_walkable(float(m["x"]), float(m["z"])):
				mon_walkable += 1
			else:
				printerr("UNWALKABLE MONSTER: %s %s" % [land, str(m.get("id", ""))])
		for q: Dictionary in qe.playable_quests:
			for st: Dictionary in q.get("stages", []):
				for ob: Dictionary in st.get("objectives", []):
					var ot := str(ob.get("type", ""))
					var oc := str(ob.get("continent", q.get("continent", "")))
					if ot in ["discover", "visit"] and oc == land:
						disc_total += 1
						var rp: Vector2 = qe._resolve_objective_world_pos(ob, land)
						if w.is_walkable(rp.x, rp.y):
							disc_walkable += 1
						else:
							printerr("UNWALKABLE DISCOVER: %s/%s (%s) -> %s" % [str(q["id"]), str(ob["id"]), land, str(rp)])
	expect(mon_total > 400 and mon_walkable == mon_total, "All monsters on all 4 continents spawn on walkable ground (%d/%d)" % [mon_walkable, mon_total])
	expect(disc_total >= 40 and disc_walkable == disc_total, "All discover/visit quest objectives resolve to walkable ground (%d/%d)" % [disc_walkable, disc_total])

	# Verify Quest Waypoint Compass + Canonical Reward Parsing (reward.xp & reward.coins, NOT hardcoded 120/55!)
	w.current_land = "verdant"
	w.load_terrain("verdant")
	w.build_world_objects_and_actors()
	w.rpg_hud.hero_gold = 0
	w.rpg_hud.granted_xp = 0
	qe.active_quests.clear()
	qe.completed_quests.clear()
	expect(qe.accept_quest("O-V01"), "Accept O-V01 on Verdantia")
	var wp: Dictionary = qe.get_active_waypoint("verdant")
	expect(bool(wp.get("valid", false)) and w.is_walkable((wp["pos"] as Vector2).x, (wp["pos"] as Vector2).y), "Quest Waypoint Compass returns valid walkable objective on Verdantia")
	expect(qe.complete_quest("O-V01"), "Complete O-V01")
	expect(w.rpg_hud.hero_gold == 48 and w.rpg_hud.granted_xp == 20, "Canonical quest reward pays exact coins=48 & xp=20 (got gold=%d xp=%d)" % [w.rpg_hud.hero_gold, w.rpg_hud.granted_xp])

	# Verify World Events anti-skip guard check + canonical coins reward
	w.world_events.build_for_region("verdant")
	var ev_interact: Dictionary = {}
	for re: Dictionary in w.world_events.region_events:
		if str((re["mech"] as Dictionary).get("mode", "")) == "interact":
			ev_interact = re
			break
	expect(not ev_interact.is_empty(), "Found interact world event on Verdantia")
	if not ev_interact.is_empty():
		var skipped: bool = w.world_events.interact_with_event(ev_interact)
		expect(not skipped, "Interact world event blocks skipping alive event guards!")
		(ev_interact["spawned_ids"] as Array).clear()
		w.rpg_hud.hero_gold = 0
		var completed: bool = w.world_events.interact_with_event(ev_interact)
		var expected_coins := int(((ev_interact["data"] as Dictionary).get("reward", {}) as Dictionary).get("coins", 65))
		expect(completed and w.rpg_hud.hero_gold == expected_coins, "World event completes after clearing guards & pays canonical coins=%d (got %d)" % [expected_coins, w.rpg_hud.hero_gold])

	w.free()
	print("=== AUDIT RESULT: %d passed, %d failed ===" % [passed, failed])
	quit(1 if failed > 0 else 0)
