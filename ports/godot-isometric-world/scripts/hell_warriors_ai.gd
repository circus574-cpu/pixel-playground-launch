extends RefCounted
## Plug-and-play Player-Level Combat & AI Controller for the 10 Humanoid Hell Warriors
## ("Słudzy Boga Mroku i Piekła").
## Loads individual warrior configs from `res://data/hell_warriors/01_malphas.json` .. `10_samael.json`
## via `index.json`. Ready to bind directly to 3D/2D models & animation clips the moment assets drop in.

const INDEX_PATH := "res://data/hell_warriors/index.json"

var party_scaling: Dictionary = {
	"minPartySize": 1,
	"maxPartySize": 5,
	"hpPerExtraPlayer": 0.72,
	"atkPerExtraPlayer": 0.10,
	"defPerExtraPlayer": 0.05,
	"staggerPerExtraPlayer": 0.45,
	"xpBonusPerExtraPlayer": 0.12,
	"goldBonusPerExtraPlayer": 0.10,
}

var warriors_by_id: Dictionary = {} # warrior_id -> full per-warrior Dictionary
var warriors_by_arena: Dictionary = {} # arena_id -> warrior_id
var ordered_ids: Array[String] = []

func load_catalog() -> int:
	warriors_by_id.clear()
	warriors_by_arena.clear()
	ordered_ids.clear()
	if not FileAccess.file_exists(INDEX_PATH):
		return 0
	var idx_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(INDEX_PATH))
	if not (idx_parsed is Dictionary):
		return 0
	var idx_d: Dictionary = idx_parsed
	if idx_d.get("partyScaling") is Dictionary:
		party_scaling = (idx_d["partyScaling"] as Dictionary).duplicate(true)
	var list_v: Variant = idx_d.get("warriors", [])
	if not (list_v is Array):
		return 0
	for entry_v: Variant in (list_v as Array):
		if not (entry_v is Dictionary):
			continue
		var entry: Dictionary = entry_v
		var fpath := str(entry.get("file", ""))
		if fpath.is_empty() or not FileAccess.file_exists(fpath):
			continue
		var w_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(fpath))
		if not (w_parsed is Dictionary):
			continue
		var wd: Dictionary = w_parsed
		var wid := str(wd.get("id", ""))
		if wid.is_empty():
			continue
		warriors_by_id[wid] = wd
		ordered_ids.append(wid)
		var arenas_v: Variant = wd.get("arenaIds", [])
		if arenas_v is Array:
			for aid_v: Variant in (arenas_v as Array):
				warriors_by_arena[str(aid_v)] = wid
	return ordered_ids.size()

func get_warrior(warrior_id: String) -> Dictionary:
	return warriors_by_id.get(warrior_id, {})

func get_warrior_for_arena(arena_id: String) -> Dictionary:
	var wid := str(warriors_by_arena.get(arena_id, ""))
	return get_warrior(wid) if not wid.is_empty() else {}

func has_visual_assets(warrior_id: String) -> bool:
	var wd := get_warrior(warrior_id)
	if wd.is_empty():
		return false
	var assets: Dictionary = wd.get("assets", {}) if wd.get("assets") is Dictionary else {}
	if bool(assets.get("modelReady", false)):
		return true
	var dir_path := str(assets.get("assetDir", ""))
	if dir_path.is_empty():
		return false
	return FileAccess.file_exists(dir_path + "idle_dir0.webp") or FileAccess.file_exists(dir_path + str(assets.get("model3dPattern", "")))

func scale_for_party(wd: Dictionary, raw_party_size: int) -> Dictionary:
	var min_p := int(party_scaling.get("minPartySize", 1))
	var max_p := int(party_scaling.get("maxPartySize", 5))
	var party_n := clampi(raw_party_size, min_p, max_p)
	var extra := float(party_n - 1)
	var st: Dictionary = wd.get("stats", {}) if wd.get("stats") is Dictionary else {}
	return {
		"partySize": party_n,
		"hp": int(round(float(st.get("hp", 10000)) * (1.0 + float(party_scaling.get("hpPerExtraPlayer", 0.72)) * extra))),
		"atk": int(round(float(st.get("atk", 150)) * (1.0 + float(party_scaling.get("atkPerExtraPlayer", 0.10)) * extra))),
		"def": int(round(float(st.get("def", 50)) * (1.0 + float(party_scaling.get("defPerExtraPlayer", 0.05)) * extra))),
		"staggerThreshold": int(round(float(st.get("staggerThreshold", 900)) * (1.0 + float(party_scaling.get("staggerPerExtraPlayer", 0.45)) * extra))),
		"xpPerPlayer": int(round(float(st.get("xp", 500)) * (1.0 + float(party_scaling.get("xpBonusPerExtraPlayer", 0.12)) * extra))),
		"goldPerPlayer": int(round(float(st.get("gold", 400)) * (1.0 + float(party_scaling.get("goldBonusPerExtraPlayer", 0.10)) * extra))),
	}

func create_instance(warrior_id: String, home_pos: Vector2, party_size: int = 1) -> Dictionary:
	var wd := get_warrior(warrior_id)
	if wd.is_empty():
		return {}
	var scaled := scale_for_party(wd, party_size)
	var st: Dictionary = wd.get("stats", {})
	var res_cfg: Dictionary = wd.get("resource", {})
	var phases: Array = wd.get("phases", [])
	var skills: Array = wd.get("skills", [])
	var skill_cds: Dictionary = {}
	for sk_v: Variant in skills:
		if sk_v is Dictionary:
			skill_cds[str((sk_v as Dictionary).get("id", ""))] = 0.0
	return {
		"id": warrior_id,
		"tier": int(wd.get("tier", 1)),
		"name": str(wd.get("name", "Wojownik")),
		"title": str(wd.get("title", "")),
		"archetype": str(wd.get("archetype", "skirmisher")),
		"party_size": int(scaled["partySize"]),
		"pos": home_pos,
		"home": home_pos,
		"facing": Vector2(0.0, 1.0),
		"alive": true,
		"hp": int(scaled["hp"]),
		"max_hp": int(scaled["hp"]),
		"atk": int(scaled["atk"]),
		"def": int(scaled["def"]),
		"speed": float(st.get("speed", 1.0)),
		"crit_pct": float(st.get("critChancePercent", 15.0)),
		"attack_interval": float(st.get("attackIntervalMs", 750)) / 1000.0,
		"combat_range": float(st.get("combatRange", 120.0)),
		"aggro_range": float(st.get("aggroRange", 460.0)),
		"stagger_threshold": int(scaled["staggerThreshold"]),
		"stagger_meter": 0.0,
		"stagger_t": 0.0,
		"vuln_t": 0.0,
		"phase_index": 0,
		"phase_count": phases.size(),
		"resource": float(res_cfg.get("startValue", 0.0)),
		"resource_max": float(res_cfg.get("max", 100.0)),
		"resource_name": str(res_cfg.get("name", "Żar")),
		"overdrive_t": 0.0,
		"combo_step": 0,
		"attack_cd": 0.0,
		"active_defense_cd": 4.0,
		"active_defense_t": 0.0,
		"shield_hp": 0.0,
		"shield_interrupt_hits": 0,
		"stance_index": 0, # Samael 3-stance rotation: 0=Blade, 1=Void, 2=Eclipse
		"hits_taken_recent": 0,
		"skill_cds": skill_cds,
		"casting_skill": {},
		"cast_t": 0.0,
		"anim_clip": "idle",
		"xp_per_player": int(scaled["xpPerPlayer"]),
		"gold_per_player": int(scaled["goldPerPlayer"]),
		"visual_ready": has_visual_assets(warrior_id),
	}

func _current_phase(inst: Dictionary, wd: Dictionary) -> Dictionary:
	var phases: Array = wd.get("phases", [])
	if phases.is_empty():
		return {"atkMult": 1.0, "speedMult": 1.0, "damageTakenMult": 1.0, "unlockedSkills": []}
	var idx := clampi(int(inst.get("phase_index", 0)), 0, phases.size() - 1)
	return phases[idx] as Dictionary

func resolve_animation_clip(inst: Dictionary) -> String:
	if not bool(inst.get("alive", true)):
		return "death"
	if float(inst.get("stagger_t", 0.0)) > 0.05:
		return "stagger"
	if float(inst.get("active_defense_t", 0.0)) > 0.05:
		return "active_defense"
	var casting: Dictionary = inst.get("casting_skill", {})
	if not casting.is_empty():
		return str(casting.get("animationClip", "skill_1"))
	return str(inst.get("anim_clip", "idle"))

func apply_damage_to_warrior(
	inst: Dictionary,
	raw_damage: float,
	elements: Array[String] = [],
	is_melee: bool = true,
	from_behind: bool = false
) -> Dictionary:
	if not bool(inst.get("alive", true)):
		return {"damage": 0, "killed": false, "riposte_triggered": false, "shield_broken": false, "phase_shifted": false}
	var wid := str(inst.get("id", ""))
	var wd := get_warrior(wid)
	if wd.is_empty():
		return {"damage": 0, "killed": false, "riposte_triggered": false, "shield_broken": false, "phase_shifted": false}

	var arch := str(inst.get("archetype", ""))
	var def_active := float(inst.get("active_defense_t", 0.0)) > 0.05
	var riposte_triggered := false
	var shield_broken := false

	# Belial Riposte Stance punishes unrestrained melee hits, broken by Stun/KI
	if arch == "duelist" and def_active and is_melee and not ("stun" in elements) and not ("ki" in elements):
		riposte_triggered = true
		inst["active_defense_t"] = 0.0
		return {
			"damage": 0,
			"killed": false,
			"riposte_triggered": true,
			"riposte_damage": int(round(float(inst["atk"]) * 1.95)),
			"shield_broken": false,
			"phase_shifted": false,
		}
	if arch == "duelist" and def_active and (("stun" in elements) or ("ki" in elements)):
		inst["active_defense_t"] = 0.0
		inst["stagger_t"] = 1.6
		inst["vuln_t"] = 2.0
		shield_broken = true

	var phase := _current_phase(inst, wd)
	var mult := float(phase.get("damageTakenMult", 1.0))

	# Elemental weakness / resistance resolution
	var weak: Dictionary = wd.get("weaknesses", {}) if wd.get("weaknesses") is Dictionary else {}
	var res: Dictionary = wd.get("resistances", {}) if wd.get("resistances") is Dictionary else {}
	var best_el := 1.0
	for el: String in elements:
		if weak.has(el):
			best_el = maxf(best_el, float(weak[el]))
		elif res.has(el) and best_el <= 1.0:
			best_el = minf(best_el, float(res[el]))
	mult *= best_el

	# Active Defense directional / elemental rules
	if def_active:
		if arch == "juggernaut":
			mult *= 1.25 if from_behind else 0.40
		elif arch == "judge_paladin":
			mult *= 0.30
			if ("stun" in elements) or ("ki" in elements):
				inst["shield_interrupt_hits"] = int(inst.get("shield_interrupt_hits", 0)) + 1
				inst["shield_hp"] = maxf(0.0, float(inst.get("shield_hp", 0.0)) - raw_damage * 1.5)
				if int(inst["shield_interrupt_hits"]) >= 2 or float(inst["shield_hp"]) <= 0.0:
					inst["active_defense_t"] = 0.0
					inst["stagger_t"] = 3.0
					inst["vuln_t"] = 3.5
					shield_broken = true
		elif arch == "siege_titan":
			if ("electric" in elements) or ("ki" in elements):
				mult *= 1.40
			elif "physical" in elements:
				mult *= 0.55
		elif arch == "eclipse_archmaster":
			if elements.size() >= 2:
				inst["active_defense_t"] = 0.0
				inst["vuln_t"] = 2.5
				shield_broken = true
			else:
				mult *= 0.45

	if float(inst.get("vuln_t", 0.0)) > 0.05:
		mult *= 1.30
	if float(inst.get("overdrive_t", 0.0)) > 0.05 and arch == "berserker":
		mult *= 1.20 # Aeshma Blood Rage trades DEF for speed/ATK

	var eff_def := float(inst.get("def", 40)) * (1.15 if (arch == "eclipse_archmaster" and float(inst.get("overdrive_t", 0.0)) > 0.05) else 1.0)
	var final_dmg := maxi(4, int(round(maxf(4.0, raw_damage - eff_def * 0.42) * mult)))
	inst["hp"] = maxi(0, int(inst["hp"]) - final_dmg)
	inst["hits_taken_recent"] = int(inst.get("hits_taken_recent", 0)) + 1

	# Resource gain on damaged
	var res_cfg: Dictionary = wd.get("resource", {})
	inst["resource"] = minf(float(inst["resource_max"]), float(inst["resource"]) + float(res_cfg.get("gainOnDamaged", 6.0)))

	# Stagger buildup
	if float(inst.get("stagger_t", 0.0)) <= 0.05:
		var stag_gain := float(final_dmg) * (1.6 if ("stun" in elements) else 0.45)
		inst["stagger_meter"] = float(inst.get("stagger_meter", 0.0)) + stag_gain
		if float(inst["stagger_meter"]) >= float(inst.get("stagger_threshold", 900)):
			inst["stagger_meter"] = 0.0
			inst["stagger_t"] = 1.5
			inst["casting_skill"] = {}

	# Check Phase Transition
	var phase_shifted := false
	var hp_pct := (float(inst["hp"]) / maxf(1.0, float(inst["max_hp"]))) * 100.0
	var phases: Array = wd.get("phases", [])
	var cur_pi := int(inst.get("phase_index", 0))
	for pi in range(cur_pi + 1, phases.size()):
		var pd: Dictionary = phases[pi]
		if hp_pct <= float(pd.get("hpThresholdPercent", 50.0)):
			inst["phase_index"] = pi
			phase_shifted = true
			inst["anim_clip"] = "phase_shift"
			if arch == "judge_paladin":
				inst["active_defense_t"] = 5.5
				inst["shield_hp"] = 1800.0
				inst["shield_interrupt_hits"] = 0

	var killed := int(inst["hp"]) <= 0
	if killed:
		inst["alive"] = false
		inst["anim_clip"] = "death"
		inst["casting_skill"] = {}
	return {
		"damage": final_dmg,
		"killed": killed,
		"riposte_triggered": riposte_triggered,
		"shield_broken": shield_broken,
		"phase_shifted": phase_shifted,
	}

func step_warrior_ai(inst: Dictionary, target_pos: Vector2, delta: float) -> Dictionary:
	# Fixed-step deterministic warrior AI tick returning combat events:
	# {"event": "idle"|"move"|"combo_hit"|"telegraph_start"|"skill_fire"|"active_defense"|"overdrive"|"staggered", ...}
	if not bool(inst.get("alive", true)):
		return {"event": "dead", "clip": "death"}
	var wid := str(inst.get("id", ""))
	var wd := get_warrior(wid)
	if wd.is_empty():
		return {"event": "idle", "clip": "idle"}

	# Tick timers
	inst["attack_cd"] = maxf(0.0, float(inst.get("attack_cd", 0.0)) - delta)
	inst["active_defense_cd"] = maxf(0.0, float(inst.get("active_defense_cd", 0.0)) - delta)
	inst["active_defense_t"] = maxf(0.0, float(inst.get("active_defense_t", 0.0)) - delta)
	inst["stagger_t"] = maxf(0.0, float(inst.get("stagger_t", 0.0)) - delta)
	inst["vuln_t"] = maxf(0.0, float(inst.get("vuln_t", 0.0)) - delta)
	inst["overdrive_t"] = maxf(0.0, float(inst.get("overdrive_t", 0.0)) - delta)

	var cds: Dictionary = inst.get("skill_cds", {})
	for k: String in cds.keys():
		cds[k] = maxf(0.0, float(cds[k]) - delta)

	if float(inst["stagger_t"]) > 0.0:
		return {"event": "staggered", "clip": "stagger"}

	var phase := _current_phase(inst, wd)
	var arch := str(inst.get("archetype", ""))
	var hp_missing_pct := 1.0 - (float(inst["hp"]) / maxf(1.0, float(inst["max_hp"])))
	var berserk_spd: float = (1.0 + floorf(hp_missing_pct * 10.0) * 0.035) if arch == "berserker" else 1.0
	var over_atk: float = 1.25 if (float(inst["overdrive_t"]) > 0.0 and arch in ["eclipse_archmaster", "berserker"]) else 1.0
	var eff_atk: float = float(inst["atk"]) * float(phase.get("atkMult", 1.0)) * over_atk
	var eff_spd: float = float(inst["speed"]) * float(phase.get("speedMult", 1.0)) * berserk_spd

	# Trigger max-resource overdrive (KI Mroku / Blood Rage / Ash Step)
	if float(inst["resource"]) >= float(inst["resource_max"]) and float(inst["overdrive_t"]) <= 0.0:
		inst["resource"] = 0.0
		inst["overdrive_t"] = 10.0 if arch == "eclipse_archmaster" else 6.0
		if arch == "eclipse_archmaster":
			inst["stance_index"] = (int(inst["stance_index"]) + 1) % 3
		return {"event": "overdrive", "resource": str(inst["resource_name"]), "clip": "phase_shift"}

	# Resolve in-progress telegraphed skill cast
	var casting: Dictionary = inst.get("casting_skill", {})
	if not casting.is_empty():
		inst["cast_t"] = float(inst.get("cast_t", 0.0)) - delta
		if float(inst["cast_t"]) <= 0.0:
			inst["casting_skill"] = {}
			var sk_dmg := int(round(eff_atk * float(casting.get("damageMult", 1.5))))
			return {
				"event": "skill_fire",
				"skill_id": str(casting.get("id", "")),
				"skill_name": str(casting.get("name", "")),
				"damage": sk_dmg,
				"aoe_radius": float(casting.get("aoeRadius", 0.0)),
				"cone_deg": float(casting.get("coneDeg", 0.0)),
				"debuff": casting.get("debuff", {}),
				"vfx": str(casting.get("vfxPreset", "")),
				"clip": str(casting.get("animationClip", "skill_1")),
			}
		return {"event": "casting", "skill_id": str(casting.get("id", "")), "remaining": float(inst["cast_t"]), "clip": str(casting.get("animationClip", "skill_1"))}

	var pos: Vector2 = inst["pos"]
	var to_t := target_pos - pos
	var dist := to_t.length()
	if dist > 0.01:
		inst["facing"] = to_t / dist

	# Trigger Active Defense window when ready
	var ad_cfg: Dictionary = wd.get("activeDefense", {})
	var ad_cd_cfg := float(ad_cfg.get("cooldownSec", 12.0))
	if ad_cd_cfg > 0.0 and float(inst["active_defense_cd"]) <= 0.0 and dist <= float(inst["aggro_range"]):
		var should_def := int(inst.get("hits_taken_recent", 0)) >= 3 or (arch == "hunter" and dist < 95.0) or arch in ["duelist", "eclipse_archmaster", "siege_titan"]
		if should_def:
			inst["hits_taken_recent"] = 0
			inst["active_defense_t"] = float(ad_cfg.get("durationSec", 1.5))
			inst["active_defense_cd"] = ad_cd_cfg
			if arch == "eclipse_archmaster":
				inst["stance_index"] = (int(inst["stance_index"]) + 1) % 3
			if arch == "skirmisher" or arch == "hunter":
				var retreat_d := 140.0 if arch == "skirmisher" else 180.0
				inst["pos"] = pos - (inst["facing"] as Vector2) * retreat_d
			inst["anim_clip"] = "active_defense"
			return {"event": "active_defense", "name": str(ad_cfg.get("name", "")), "duration": float(inst["active_defense_t"]), "clip": "active_defense"}

	# Try starting an unlocked active skill
	var unlocked: Array = phase.get("unlockedSkills", [])
	var skills: Array = wd.get("skills", [])
	for sk_v: Variant in skills:
		if not (sk_v is Dictionary):
			continue
		var sk: Dictionary = sk_v
		var sid := str(sk.get("id", ""))
		if not (sid in unlocked):
			continue
		if float(cds.get(sid, 0.0)) > 0.0:
			continue
		if dist > float(sk.get("range", 200.0)):
			continue
		var cost := float(sk.get("resourceCost", 0.0))
		if float(inst["resource"]) < cost * 0.5:
			continue
		inst["resource"] = maxf(0.0, float(inst["resource"]) - cost * 0.5)
		cds[sid] = float(sk.get("cooldownSec", 8.0))
		inst["casting_skill"] = sk
		inst["cast_t"] = float(sk.get("telegraphSec", 1.0))
		inst["anim_clip"] = str(sk.get("animationClip", "skill_1"))
		return {
			"event": "telegraph_start",
			"skill_id": sid,
			"skill_name": str(sk.get("name", "")),
			"telegraph_sec": float(inst["cast_t"]),
			"vfx": str(sk.get("vfxPreset", "")),
			"clip": str(inst["anim_clip"]),
		}

	# Basic player-like combo attack when in combat range
	if dist <= float(inst["combat_range"]):
		if float(inst["attack_cd"]) <= 0.0:
			var combo_cfg: Dictionary = wd.get("combo", {})
			var mults: Array = combo_cfg.get("multipliers", [1.0, 1.1, 1.35])
			var step_i := int(inst.get("combo_step", 0)) % maxi(1, mults.size())
			var c_mult := float(mults[step_i])
			var is_finisher := step_i == mults.size() - 1
			inst["combo_step"] = (step_i + 1) % maxi(1, mults.size())
			inst["attack_cd"] = float(inst["attack_interval"]) / maxf(0.5, eff_spd)
			var res_cfg: Dictionary = wd.get("resource", {})
			inst["resource"] = minf(float(inst["resource_max"]), float(inst["resource"]) + float(res_cfg.get("gainOnHit", 14.0)))
			var clip_name := "combo_%d" % (step_i + 1)
			inst["anim_clip"] = clip_name
			return {
				"event": "combo_hit",
				"combo_step": step_i + 1,
				"is_finisher": is_finisher,
				"damage": int(round(eff_atk * c_mult)),
				"finisher_debuff": str(combo_cfg.get("finisherDebuff", "")) if is_finisher else "",
				"clip": clip_name,
			}
		inst["anim_clip"] = "idle"
		return {"event": "idle", "clip": "idle"}

	# Chase toward target within aggro radius
	if dist <= float(inst["aggro_range"]):
		var move_step := minf(dist - float(inst["combat_range"]) * 0.85, 165.0 * eff_spd * delta)
		if move_step > 0.0:
			inst["pos"] = pos + (inst["facing"] as Vector2) * move_step
		inst["anim_clip"] = "run"
		return {"event": "move", "clip": "run"}

	inst["anim_clip"] = "idle"
	return {"event": "idle", "clip": "idle"}
