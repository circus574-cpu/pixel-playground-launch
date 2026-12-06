extends SceneTree

const HellWarriorsAI := preload("res://scripts/hell_warriors_ai.gd")

var _passed := 0
var _failed := 0

func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", label)

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var ai := HellWarriorsAI.new()
	var count := ai.load_catalog()
	_check(count == 10, "Loaded exactly 10 individual warrior JSON files (got %d)" % count)

	# 1. Verify all 18 arenas map cleanly & all 10 warriors instantiate across party sizes 1..5
	var prev_hp := 0
	var prev_atk := 0
	for wid: String in ai.ordered_ids:
		var wd := ai.get_warrior(wid)
		var inst1 := ai.create_instance(wid, Vector2(6144, 6144), 1)
		var inst4 := ai.create_instance(wid, Vector2(6144, 6144), 4)
		var inst5 := ai.create_instance(wid, Vector2(6144, 6144), 5)
		_check(not inst1.is_empty(), "%s instantiated cleanly" % wid)
		_check(int(inst1["max_hp"]) > prev_hp, "%s HP strictly increases (%d > %d)" % [wid, int(inst1["max_hp"]), prev_hp])
		_check(int(inst1["atk"]) > prev_atk, "%s ATK strictly increases (%d > %d)" % [wid, int(inst1["atk"]), prev_atk])
		_check(int(inst4["max_hp"]) > int(inst1["max_hp"]) * 3, "%s 4-player HP scales >3x" % wid)
		_check(int(inst5["max_hp"]) > int(inst4["max_hp"]), "%s 5-player HP > 4-player HP" % wid)
		prev_hp = int(inst1["max_hp"])
		prev_atk = int(inst1["atk"])
		var assets: Dictionary = wd.get("assets", {})
		var anims: Array = assets.get("animations", [])
		_check(anims.size() >= 13, "%s animation drop-in contract has >=13 clips (%d)" % [wid, anims.size()])

	_check(ai.warriors_by_arena.size() == 18, "All 18 Hell Realm arenas mapped (got %d)" % ai.warriors_by_arena.size())
	_check(str(ai.get_warrior_for_arena("hell_spawn_01").get("name", "")) == "Malphas", "Arena 01 -> Malphas")
	_check(str(ai.get_warrior_for_arena("hell_spawn_18").get("name", "")) == "Samael", "Arena 18 -> Samael")

	# 2. Simulate Belial Riposte punishment + Stun/KI break
	var belial := ai.create_instance("hell-warrior-04-belial", Vector2(0, 0), 2)
	belial["active_defense_t"] = 1.6
	var riposte_res := ai.apply_damage_to_warrior(belial, 300.0, ["physical"], true, false)
	_check(bool(riposte_res.get("riposte_triggered", false)), "Belial riposte triggers on careless melee hit")
	_check(int(riposte_res.get("riposte_damage", 0)) > 500, "Belial riposte returns heavy counter damage")
	belial["active_defense_t"] = 1.6
	var break_res := ai.apply_damage_to_warrior(belial, 300.0, ["stun"], true, false)
	_check(bool(break_res.get("shield_broken", false)), "Belial riposte stance broken by Stun/KI")

	# 3. Simulate Yama Phase Transition -> Karmic Shield -> Coordinated Interrupt
	var yama := ai.create_instance("hell-warrior-07-yama", Vector2(0, 0), 3)
	var ph_res := ai.apply_damage_to_warrior(yama, float(yama["max_hp"]) * 0.42, ["ki"], false, false)
	_check(bool(ph_res.get("phase_shifted", false)), "Yama transitions to Phase 2 below 65% HP")
	_check(float(yama["active_defense_t"]) > 1.0, "Yama activates Karmic Shield on phase shift")
	var _s1 := ai.apply_damage_to_warrior(yama, 250.0, ["stun"], true, false)
	var s2 := ai.apply_damage_to_warrior(yama, 250.0, ["ki"], false, false)
	_check(bool(s2.get("shield_broken", false)), "Yama Karmic Shield broken by 2 coordinated Stun/KI hits")

	# 4. Simulate 60 Hz combat loop on Samael (4p raid) — combo, skill telegraph, skill fire, overdrive KI Mroku
	var samael := ai.create_instance("hell-warrior-10-samael", Vector2(0, 0), 4)
	var saw_combo := false
	var saw_telegraph := false
	var saw_skill_fire := false
	var saw_overdrive := false
	for _tick in range(720): # 12 seconds @ 60 Hz
		var ev := ai.step_warrior_ai(samael, Vector2(95, 0), 1.0 / 60.0)
		var kind := str(ev.get("event", ""))
		if kind == "combo_hit": saw_combo = true
		elif kind == "telegraph_start": saw_telegraph = true
		elif kind == "skill_fire": saw_skill_fire = true
		elif kind == "overdrive": saw_overdrive = true
		if _tick % 45 == 0:
			ai.apply_damage_to_warrior(samael, 1800.0, ["ki", "electric"], false, false)
	_check(saw_combo, "Samael executes player-level combo hits at 60 Hz")
	_check(saw_telegraph, "Samael telegraphs active skills")
	_check(saw_skill_fire, "Samael fires telegraphed skills")
	_check(saw_overdrive, "Samael reaches 100 Moc Zaćmienia and enters Tryb KI Mroku")
	_check(ai.resolve_animation_clip(samael) != "", "Animation clip resolves cleanly")

	print("HELL_WARRIORS_GODOT_AUDIT: PASSED=%d FAILED=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
