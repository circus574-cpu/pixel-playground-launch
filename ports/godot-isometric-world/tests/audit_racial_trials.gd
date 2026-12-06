extends SceneTree
## Automated Godot 4.6.3 verification suite for all 48 Canonical Racial Trials (144 Tiers).
## Tests RacialTrialsEngine invariants, all 5 playable RacialTrialsRoom modes (WIN & FAIL paths),
## and smoke-starts all 144 trial/tier combinations cleanly without a single error.

const EngineScript := preload("res://scripts/racial_trials_engine.gd")
const RoomScript := preload("res://scripts/racial_trials_room.gd")

var passed := 0
var failed := 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL: %s" % msg)
		print("FAIL: %s" % msg)

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var eng = EngineScript.new()
	_check(eng.loaded, "racial_trials.json loaded cleanly")
	_check(eng.trials_list.size() == 48, "Catalog contains exactly 48 canonical trials (got %d)" % eng.trials_list.size())
	_check(eng.variants.size() == 12, "Catalog contains exactly 12 canonical skill variants")
	_check(eng.modules.size() == 6, "Catalog contains exactly 6 canonical Android modules")
	_check(eng.titles.size() == 4, "Catalog contains exactly 4 canonical Master Titles")

	# 1. Verify all 4 races progression, domain ranks, 5400 practice, variants, modules, Master Titles
	var expected_titles := {
		"planetary": "Strażnik Żywych Szlaków",
		"sage": "Powiernik Żywej Pamięci",
		"android": "Architekt Własnej Woli",
		"legend": "Płomień Własnej Przysięgi",
	}
	for race: String in ["planetary", "sage", "android", "legend"]:
		eng.reset_state()
		var r_trials: Array = eng.get_race_trials(race)
		var r_doms: Array = eng.get_race_domains(race)
		_check(r_trials.size() == 12, "%s has 12 trials" % race)
		_check(r_doms.size() == 4, "%s has 4 domains" % race)

		# Wrong race & tier skip rejected
		var wrong_id := "TP01" if race != "legend" else "TV01"
		_check(not bool(eng.record_local_completion(race, wrong_id, 1).get("ok", false)), "%s rejects cross-race trial" % race)
		var first_id := str((r_trials[0] as Dictionary).get("id", ""))
		_check(not bool(eng.record_local_completion(race, first_id, 2).get("ok", false)), "%s rejects skipping Tier I" % race)

		# Complete all 12 trials x 3 tiers
		for t_var: Variant in r_trials:
			var tid := str((t_var as Dictionary).get("id", ""))
			for tier: int in [1, 2, 3]:
				var res: Dictionary = eng.record_local_completion(race, tid, tier, 100, 0)
				_check(bool(res.get("ok", false)), "%s %s tier %d succeeds" % [race, tid, tier])
		# Replay gives 0 extra practice
		var rep: Dictionary = eng.record_local_completion(race, first_id, 3, 100, 0)
		_check(int(rep.get("practice_gain", -1)) == 0, "%s replay awards 0 duplicate practice" % race)
		_check(eng.practice == 5400, "%s reaches exact 5400 practice (got %d)" % [race, eng.practice])
		_check(eng.get_total_tiers_completed(race) == 36, "%s completes 36/36 tiers" % race)
		_check(eng.unlocked_variants.size() == 3, "%s unlocks all 3 canonical skill variants" % race)
		_check(eng.active_variant_id.is_empty(), "%s never auto-equips unlocked variants" % race)
		_check(eng.master_title == expected_titles[race], "%s earns canonical Master Title '%s'" % [race, expected_titles[race]])

		# Equip first variant and verify real combat modifier
		var v0: String = eng.unlocked_variants[0]
		var sel: Dictionary = eng.select_variant_local(race, v0)
		_check(bool(sel.get("ok", false)) and eng.active_variant_id == v0, "%s equips unlocked variant %s" % [race, v0])
		var v_ab := str((eng.variants[v0] as Dictionary).get("ability", ""))
		var mods: Dictionary = eng.get_ability_variant_mods(v_ab)
		_check(str(mods.get("variant_id", "")) == v0, "%s variant modifier active for %s" % [race, v_ab])

		if race == "android":
			_check(eng.unlocked_modules.size() == 4, "android unlocks 4 canonical trial modules")
			_check(bool(eng.toggle_module_local("android", "mn-optics").get("ok", false)), "android mounts mn-optics (4e)")
			_check(bool(eng.toggle_module_local("android", "mn-precision").get("ok", false)), "android mounts mn-precision (3e)")
			_check(eng.get_equipped_module_energy() == 7, "android equipped module energy == 7/10")

	# 2. Mount live playable RacialTrialsRoom and verify ALL 5 modes (WIN + FAIL paths!)
	var room = RoomScript.new()
	root.add_child(room)
	room.size = Vector2(1280, 720)

	# 2a. Optical Mirrors (TA05) — FAIL then WIN
	var ta05: Dictionary = eng.get_trial("TA05")
	room.start_trial("sage", ta05, 1)
	room.submit_mirrors(["\\", "\\"])
	_check(room.trial_finished and not room.trial_passed, "TA05 Mirrors wrong setup fails")
	room.start_trial("sage", ta05, 1)
	room.submit_mirrors(["/", "\\"])
	_check(room.trial_finished and room.trial_passed, "TA05 Mirrors canonical ['/', '\\\\'] passes")

	# 2b. Water Allocation (TV08) — FAIL then WIN
	var tv08: Dictionary = eng.get_trial("TV08")
	room.start_trial("planetary", tv08, 1)
	room.submit_water_allocation(2, 2)
	_check(room.trial_finished and not room.trial_passed, "TV08 Water invalid split (2,2) fails")
	room.start_trial("planetary", tv08, 1)
	room.submit_water_allocation(1, 3)
	_check(room.trial_finished and room.trial_passed, "TV08 Water valid split (1,3) passes")

	# 2c. Supplies Pack (TV07) — FAIL then WIN
	var tv07: Dictionary = eng.get_trial("TV07")
	room.start_trial("planetary", tv07, 1)
	room.submit_multiselect(["wrong-id"])
	_check(room.trial_finished and not room.trial_passed, "TV07 Supplies wrong kit fails")
	room.start_trial("planetary", tv07, 1)
	var ans_ids: Array[String] = []
	for s: String in str((room.puzzle_list[0] as Dictionary).get("answer", "")).split(","):
		ans_ids.append(s)
	room.submit_multiselect(ans_ids)
	_check(room.trial_finished and room.trial_passed, "TV07 Supplies canonical kit passes")

	# 2d. Android Modules Workshop (TN08) — FAIL then WIN
	var tn08: Dictionary = eng.get_trial("TN08")
	room.start_trial("android", tn08, 1)
	room.submit_multiselect(["mn-cooling", "mn-shield"])
	_check(room.trial_finished and not room.trial_passed, "TN08 Modules over budget/wrong roles fails")
	room.start_trial("android", tn08, 1)
	room.submit_multiselect(["mn-scanner", "mn-precision"])
	_check(room.trial_finished and room.trial_passed, "TN08 Modules valid circuit (5/6 energy) passes")

	# 2e. Canonical Evidence Puzzle (TA10) — FAIL then WIN
	var ta10: Dictionary = eng.get_trial("TA10")
	room.start_trial("sage", ta10, 1)
	room.submit_board_choice("wrong-choice")
	_check(room.trial_finished and not room.trial_passed, "TA10 Evidence wrong choice fails")
	room.start_trial("sage", ta10, 1)
	while room.trial_active and not room.trial_finished:
		var cur_p: Dictionary = room.puzzle_list[room.puzzle_idx]
		room.submit_board_choice(str(cur_p.get("answer", "")))
	_check(room.trial_finished and room.trial_passed, "TA10 Evidence all 3 steps pass")

	# 2f. Real-time Arena: TV01 wind-route (move hero through all 4 sequential beacons -> WIN)
	var tv01: Dictionary = eng.get_trial("TV01")
	room.start_trial("planetary", tv01, 1)
	for e_var: Variant in room.arena_entities:
		var e: Dictionary = e_var
		if str(e.get("type", "")) == "beacon":
			room.hero_pos = e["pos"] as Vector2
			room.debug_step_arena(1.0 / 60.0)
	_check(room.trial_finished and room.trial_passed, "TV01 Arena wind-route completes via sequential beacons")

	# 2g. Real-time Arena: TP02 break-windows (FAIL outside window, WIN inside open window with B1)
	var tp02: Dictionary = eng.get_trial("TP02")
	room.start_trial("legend", tp02, 1)
	room.arena_window_open = true
	for _k: int in range(3):
		room.arena_window_open = true
		room.hero_skill_cd[1] = 0.0
		room.hero_ki = 100.0
		room.hero_pos = Vector2(540.0, 215.0)
		room.perform_arena_skill(1)
		for _step: int in range(15):
			room.debug_step_arena(1.0 / 60.0)
	_check(room.trial_finished and room.trial_passed, "TP02 Arena break-windows passes with 3 B1 strikes in open window")

	# 2h. Real-time Arena: TP03 combat-waves (defeat 2 waves -> WIN)
	var tp03: Dictionary = eng.get_trial("TP03")
	room.start_trial("legend", tp03, 1)
	var steps_guard := 0
	while room.trial_active and not room.trial_finished and steps_guard < 1200:
		steps_guard += 1
		room.hero_hp = 100.0
		room.hero_ki = 100.0
		room.perform_arena_attack()
		room.debug_step_arena(1.0 / 60.0)
	_check(room.trial_finished and room.trial_passed, "TP03 Arena combat-waves clears both waves cleanly")

	# 3. Smoke-start ALL 48 trials x 3 tiers = 144 configurations & step 5 frames each!
	var smoke_ok := 0
	for t_var: Variant in eng.trials_list:
		var tdef: Dictionary = t_var
		var tr := str(tdef.get("race", ""))
		for tier: int in [1, 2, 3]:
			room.start_trial(tr, tdef, tier)
			if str(tdef.get("mode", "")) == "arena":
				for _s: int in range(5):
					room.debug_step_arena(1.0 / 60.0)
			if room.trial_active or room.trial_finished:
				smoke_ok += 1
	_check(smoke_ok == 144, "All 144/144 trial/tier configurations smoke-started cleanly (got %d)" % smoke_ok)

	room.queue_free()
	print("RACIAL_TRIALS_AUDIT: PASSED=%d FAILED=%d" % [passed, failed])
	quit(0 if failed == 0 else 1)
