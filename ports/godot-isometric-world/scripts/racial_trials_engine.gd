extends RefCounted
## Canonical 48 Racial Trials (144 Tiers) progression & modifier engine for Ki Legends Godot/Android.
## Loaded directly from res://data/racial_trials.json (exported from src/game/development/).
## Strictly server-authoritative via world.dispatch_server_action with offline in-memory fallback.

const DATA_PATH := "res://data/racial_trials.json"
const TIER_REWARDS := [100, 150, 200]
const TIER_COINS := [25, 40, 60]
const TIER_ROMAN := ["0", "I", "II", "III"]

var loaded := false
var titles: Dictionary = {}
var domains_by_race: Dictionary = {}
var variants: Dictionary = {}
var modules: Dictionary = {}
var trials_list: Array = []
var trials_by_id: Dictionary = {}

# Runtime state (synced with server state.racialTrials)
var tiers: Dictionary = {} # trial_id -> int (1..3)
var practice := 0
var unlocked_variants: Array[String] = []
var active_variant_id := ""
var unlocked_modules: Array[String] = []
var equipped_module_ids: Array[String] = []
var master_title := ""
var chronicle: Array = [] # Array of {"trialId", "tier", "completedAt", "score"}

func _init() -> void:
	load_catalog()

func load_catalog() -> bool:
	if loaded:
		return true
	if not FileAccess.file_exists(DATA_PATH):
		return false
	var raw_text := FileAccess.get_file_as_string(DATA_PATH)
	var parsed: Variant = JSON.parse_string(raw_text)
	if not (parsed is Dictionary):
		return false
	var d: Dictionary = parsed
	titles = d.get("titles", {}) if d.get("titles") is Dictionary else {}
	domains_by_race = d.get("domains", {}) if d.get("domains") is Dictionary else {}
	variants = d.get("variants", {}) if d.get("variants") is Dictionary else {}
	modules = d.get("modules", {}) if d.get("modules") is Dictionary else {}
	trials_list = d.get("trials", []) if d.get("trials") is Array else []
	trials_by_id.clear()
	for entry: Variant in trials_list:
		if entry is Dictionary:
			var tid := str((entry as Dictionary).get("id", ""))
			if not tid.is_empty():
				trials_by_id[tid] = entry
	loaded = trials_by_id.size() > 0
	return loaded

func reset_state() -> void:
	tiers.clear()
	practice = 0
	unlocked_variants.clear()
	active_variant_id = ""
	unlocked_modules.clear()
	equipped_module_ids.clear()
	master_title = ""
	chronicle.clear()

func apply_server_state(rt_raw: Variant, race: String) -> void:
	reset_state()
	if not (rt_raw is Dictionary):
		return
	var rt: Dictionary = rt_raw
	var raw_tiers: Variant = rt.get("tiers", {})
	if raw_tiers is Dictionary:
		for k: Variant in (raw_tiers as Dictionary).keys():
			var tid := str(k)
			var def: Dictionary = get_trial(tid)
			if def.is_empty() or str(def.get("race", "")) != race:
				continue
			var tv := clampi(int((raw_tiers as Dictionary)[k]), 0, 3)
			if tv >= 1:
				tiers[tid] = tv
	practice = maxi(0, int(rt.get("practice", 0)))
	var uv: Variant = rt.get("unlockedVariants", [])
	if uv is Array:
		for v: Variant in (uv as Array):
			var vs := str(v)
			if not vs.is_empty() and not unlocked_variants.has(vs):
				unlocked_variants.append(vs)
	var av: Variant = rt.get("activeVariantId", null)
	if av != null and unlocked_variants.has(str(av)):
		active_variant_id = str(av)
	var um: Variant = rt.get("unlockedModules", [])
	if um is Array:
		for m: Variant in (um as Array):
			var ms := str(m)
			if not ms.is_empty() and not unlocked_modules.has(ms):
				unlocked_modules.append(ms)
	var em: Variant = rt.get("equippedModuleIds", [])
	if em is Array:
		for m2: Variant in (em as Array):
			var ms2 := str(m2)
			if unlocked_modules.has(ms2) and not equipped_module_ids.has(ms2):
				equipped_module_ids.append(ms2)
	var ch: Variant = rt.get("chronicle", [])
	if ch is Array:
		chronicle = (ch as Array).duplicate(true)
	_recompute_unlocks_and_title(race)
	var srv_title: Variant = rt.get("title", null)
	if srv_title != null and not str(srv_title).is_empty():
		master_title = str(srv_title)

func get_trial(trial_id: String) -> Dictionary:
	var t: Variant = trials_by_id.get(trial_id, null)
	return t if t is Dictionary else {}

func get_race_domains(race: String) -> Array:
	var arr: Variant = domains_by_race.get(race, [])
	return arr if arr is Array else []

func get_race_trials(race: String) -> Array:
	var out: Array = []
	for entry: Variant in trials_list:
		if entry is Dictionary and str((entry as Dictionary).get("race", "")) == race:
			out.append(entry)
	return out

func get_tier(trial_id: String) -> int:
	return clampi(int(tiers.get(trial_id, 0)), 0, 3)

func is_tier_available(trial_id: String, tier: int) -> bool:
	if tier < 1 or tier > 3:
		return false
	return get_tier(trial_id) >= tier - 1

func get_domain_rank(race: String, domain_id: String) -> int:
	var doms := get_race_domains(race)
	for d_var: Variant in doms:
		if not (d_var is Dictionary):
			continue
		var d: Dictionary = d_var
		if str(d.get("id", "")) != domain_id:
			continue
		var tids: Variant = d.get("trialIds", [])
		if not (tids is Array) or (tids as Array).size() != 3:
			return 0
		var r := 3
		for tid_var: Variant in (tids as Array):
			r = mini(r, get_tier(str(tid_var)))
		return r
	return 0

func get_total_tiers_completed(race: String) -> int:
	var total := 0
	for entry: Variant in get_race_trials(race):
		if entry is Dictionary:
			total += get_tier(str((entry as Dictionary).get("id", "")))
	return total

func get_completed_trial_count(race: String) -> int:
	var cnt := 0
	for entry: Variant in get_race_trials(race):
		if entry is Dictionary and get_tier(str((entry as Dictionary).get("id", ""))) >= 1:
			cnt += 1
	return cnt

func get_master_title_for_race(race: String) -> String:
	return str(titles.get(race, ""))

func get_equipped_module_energy() -> int:
	var total := 0
	for mid: String in equipped_module_ids:
		var mdef: Variant = modules.get(mid, null)
		if mdef is Dictionary:
			total += int((mdef as Dictionary).get("energy", 0))
	return total

func _recompute_unlocks_and_title(race: String) -> Dictionary:
	var newly_variants: Array[String] = []
	var newly_modules: Array[String] = []
	var doms := get_race_domains(race)
	for d_var: Variant in doms:
		if not (d_var is Dictionary):
			continue
		var d: Dictionary = d_var
		var rank := get_domain_rank(race, str(d.get("id", "")))
		if rank >= 2:
			var vid: Variant = d.get("variantId", null)
			if vid != null and not str(vid).is_empty():
				var vs := str(vid)
				if not unlocked_variants.has(vs):
					unlocked_variants.append(vs)
					newly_variants.append(vs)
			var mid: Variant = d.get("moduleId", null)
			if race == "android" and mid != null and not str(mid).is_empty():
				var ms := str(mid)
				if not unlocked_modules.has(ms):
					unlocked_modules.append(ms)
					newly_modules.append(ms)
	if race == "android" and get_tier("TN03") >= 2:
		if not unlocked_modules.has("mn-precision"):
			unlocked_modules.append("mn-precision")
			newly_modules.append("mn-precision")

	var prev_title := master_title
	var all_tier3 := true
	var race_trials := get_race_trials(race)
	if race_trials.size() != 12:
		all_tier3 = false
	else:
		for t_var: Variant in race_trials:
			if not (t_var is Dictionary) or get_tier(str((t_var as Dictionary).get("id", ""))) < 3:
				all_tier3 = false
				break
	if all_tier3:
		master_title = get_master_title_for_race(race)
	else:
		master_title = ""
	return {
		"new_variants": newly_variants,
		"new_modules": newly_modules,
		"new_title": master_title if (not master_title.is_empty() and master_title != prev_title) else "",
	}

func record_local_completion(race: String, trial_id: String, tier: int, score: int = 100, errors: int = 0) -> Dictionary:
	var def := get_trial(trial_id)
	if def.is_empty():
		return {"ok": false, "error": "Nieznana próba rasowa."}
	if str(def.get("race", "")) != race:
		return {"ok": false, "error": "Ta próba należy do innej rasy."}
	if tier < 1 or tier > 3:
		return {"ok": false, "error": "Nieprawidłowy stopień próby."}
	var prev_tier := get_tier(trial_id)
	if tier > prev_tier + 1:
		return {"ok": false, "error": "Najpierw ukończ poprzedni stopień tej próby."}
	var max_err := int(def.get("maxErrors", 0))
	if errors > max_err:
		return {"ok": false, "error": "Przekroczono limit błędów (%d/%d)." % [errors, max_err]}

	var is_new := tier > prev_tier
	var practice_gain := 0
	var coin_gain := 0
	if is_new:
		tiers[trial_id] = tier
		practice_gain = TIER_REWARDS[tier - 1]
		coin_gain = TIER_COINS[tier - 1]
		practice += practice_gain

	var unlocked := _recompute_unlocks_and_title(race)
	chronicle.push_front({
		"trialId": trial_id,
		"tier": tier,
		"completedAt": int(Time.get_unix_time_from_system() * 1000.0),
		"score": score,
	})
	if chronicle.size() > 60:
		chronicle.resize(60)
	return {
		"ok": true,
		"is_new": is_new,
		"practice_gain": practice_gain,
		"coin_gain": coin_gain,
		"new_variants": unlocked.get("new_variants", []),
		"new_modules": unlocked.get("new_modules", []),
		"new_title": unlocked.get("new_title", ""),
	}

func select_variant_local(race: String, variant_id: String) -> Dictionary:
	if variant_id.is_empty():
		active_variant_id = ""
		return {"ok": true, "active": ""}
	var vdef: Variant = variants.get(variant_id, null)
	if not (vdef is Dictionary) or str((vdef as Dictionary).get("race", "")) != race:
		return {"ok": false, "error": "Wariant należy do innej rasy."}
	if not unlocked_variants.has(variant_id):
		return {"ok": false, "error": "Wariant nie jest jeszcze odblokowany (wymagana Ranga Dziedziny II)."}
	active_variant_id = variant_id
	return {"ok": true, "active": variant_id}

func toggle_module_local(race: String, module_id: String) -> Dictionary:
	if race != "android":
		return {"ok": false, "error": "Moduły są dostępne wyłącznie dla Androidów."}
	if not unlocked_modules.has(module_id):
		return {"ok": false, "error": "Moduł nie jest jeszcze odblokowany."}
	if equipped_module_ids.has(module_id):
		equipped_module_ids.erase(module_id)
		return {"ok": true, "equipped": false}
	var mdef: Variant = modules.get(module_id, null)
	var cost := int((mdef as Dictionary).get("energy", 0)) if mdef is Dictionary else 99
	if equipped_module_ids.size() >= 3 or get_equipped_module_energy() + cost > 10:
		return {"ok": false, "error": "Limit modułów (maks. 3 i 10 energii)."}
	equipped_module_ids.append(module_id)
	return {"ok": true, "equipped": true}

## Returns canonical trade-off modifiers for the currently equipped Racial Skill Variant.
## Matches src/game/development/modifiers.ts 1:1.
func get_ability_variant_mods(ability: String) -> Dictionary:
	var out := {
		"variant_id": "",
		"damage_mult": 1.0,
		"ki_mult": 1.0,
		"range_mult": 1.0,
		"dash_mult": 1.0,
		"heal_mult": 1.0,
		"shield_mult": 1.0,
		"duration_mult": 1.0,
		"stun_mult": 1.0,
		"delay_mult": 1.0,
	}
	if active_variant_id.is_empty():
		return out
	var vdef: Variant = variants.get(active_variant_id, null)
	if not (vdef is Dictionary) or str((vdef as Dictionary).get("ability", "")) != ability:
		return out
	out["variant_id"] = active_variant_id
	match active_variant_id:
		"mv-trail":
			out["dash_mult"] = 1.20
			out["ki_mult"] = 1.25
		"mv-earth":
			out["range_mult"] = 1.20
			out["damage_mult"] = 0.90
		"mv-root":
			out["heal_mult"] = 1.10
			out["duration_mult"] = 1.50
		"ma-seal":
			out["delay_mult"] = 0.80
			out["ki_mult"] = 1.25
		"ma-barrier":
			out["duration_mult"] = 1.50
			out["shield_mult"] = 0.80
		"ma-focus":
			out["heal_mult"] = 1.20
			out["duration_mult"] = 1.50
		"mn-mark":
			out["duration_mult"] = 1.50
			out["ki_mult"] = 1.25
		"mn-barrier":
			out["shield_mult"] = 1.15
			out["duration_mult"] = 0.80
		"mn-discharge":
			out["range_mult"] = 1.25
			out["damage_mult"] = 0.90
		"mp-cuts":
			out["damage_mult"] = 1.10
			out["ki_mult"] = 1.25
		"mp-break":
			out["stun_mult"] = 1.25
			out["damage_mult"] = 0.90
		"mp-burst":
			out["range_mult"] = 1.20
			out["damage_mult"] = 0.90
	return out
