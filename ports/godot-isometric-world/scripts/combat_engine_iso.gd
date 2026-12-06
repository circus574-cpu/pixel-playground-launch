extends RefCounted
## Active Action-RPG Combat Engine (Stages 1-4) for KI Legends.
## Provides FPS-independent fixed-timestep math, directional melee arc/cone hitboxes,
## swept ranged hero projectiles, 4-hit combo scaling & KI generation, Perfect Dodge helpers,
## and Group AI Attack-Token pacing. Damage is strictly geometry/timer-driven — never animation-driven.

const SIM_DT := 1.0 / 60.0
const MAX_FRAME_DT := 0.10
const MAX_SUBSTEPS := 6
const ATTACK_BUFFER_SEC := 0.18
const PERFECT_DODGE_COOLDOWN := 2.2
const PERFECT_DODGE_KI_PCT := 0.15
const PERFECT_DODGE_EMP_MULT := 1.25
const PERFECT_DODGE_EMP_SEC := 4.0

const COMBO_DMG_MULT: Array[float] = [1.00, 1.08, 1.18, 1.38]
const COMBO_ARC_DEG: Array[float] = [56.0, 62.0, 72.0, 92.0]
const COMBO_LUNGE_U: Array[float] = [0.0, 0.0, 7.0, 14.0]
const COMBO_KI_GAIN: Array[float] = [3.0, 3.5, 4.5, 6.5]
const COMBO_KB_VEL: Array[float] = [46.0, 54.0, 66.0, 112.0]
const COMBO_STAGGER_S: Array[float] = [0.0, 0.0, 0.14, 0.36]

static func combo_damage_mult(step_idx: int) -> float:
	return COMBO_DMG_MULT[clampi(step_idx % 4, 0, 3)]

static func combo_arc_half_rad(step_idx: int) -> float:
	return deg_to_rad(COMBO_ARC_DEG[clampi(step_idx % 4, 0, 3)])

static func combo_lunge_dist(step_idx: int) -> float:
	return COMBO_LUNGE_U[clampi(step_idx % 4, 0, 3)]

static func combo_ki_gain(step_idx: int) -> float:
	return COMBO_KI_GAIN[clampi(step_idx % 4, 0, 3)]

static func combo_knockback(step_idx: int, is_crit: bool) -> float:
	var base_kb := COMBO_KB_VEL[clampi(step_idx % 4, 0, 3)]
	return base_kb * 1.28 if is_crit else base_kb

static func combo_stagger_sec(step_idx: int, is_crit: bool) -> float:
	var base_st := COMBO_STAGGER_S[clampi(step_idx % 4, 0, 3)]
	return maxf(base_st, 0.22) if is_crit else base_st

static func world_dir_to_iso_screen(wdir: Vector2) -> Vector2:
	if wdir.length_squared() < 0.0001:
		return Vector2(0.7071, 0.7071)
	var s := Vector2(wdir.x - wdir.y, (wdir.x + wdir.y) * 0.5)
	return s.normalized() if s.length_squared() > 0.0001 else Vector2(0.7071, 0.7071)

static func iso_screen_to_world_dir(sdir: Vector2) -> Vector2:
	if sdir.length_squared() < 0.0001:
		return Vector2(1.0, 0.0)
	var w := Vector2(sdir.x + sdir.y, sdir.y - sdir.x)
	return w.normalized() if w.length_squared() > 0.0001 else Vector2(1.0, 0.0)

static func resolve_aim_world_dir(
	manual_input_world: Vector2,
	last_aim_world: Vector2,
	hero_pos: Vector2,
	locked_pos: Vector2,
	has_lock: bool
) -> Vector2:
	if manual_input_world.length_squared() > 0.01:
		return manual_input_world.normalized()
	if has_lock:
		var to_lock := locked_pos - hero_pos
		if to_lock.length_squared() > 0.25:
			return to_lock.normalized()
	if last_aim_world.length_squared() > 0.01:
		return last_aim_world.normalized()
	return Vector2(1.0, 0.0)

## Real geometric melee cone/arc hitbox query.
## Returns alive hostile agents inside directional arc (or within close point-blank ring),
## sorted closest-first so primary target takes 100% and cleaved targets take cleave damage.
static func query_melee_arc_targets(
	hero_pos: Vector2,
	aim_world_dir: Vector2,
	reach: float,
	half_angle_rad: float,
	live_agents: Array,
	point_blank_r: float = 30.0
) -> Array[Dictionary]:
	var aim := aim_world_dir.normalized() if aim_world_dir.length_squared() > 0.001 else Vector2(1.0, 0.0)
	var cos_lim := cos(clampf(half_angle_rad, 0.15, PI))
	var hits: Array[Dictionary] = []
	for idx in live_agents.size():
		var ag: Dictionary = live_agents[idx]
		var ag_k := str(ag.get("kind", ""))
		if (ag_k != "monster" and ag_k != "animal") or not bool(ag.get("alive", true)):
			continue
		var diff: Vector2 = (ag["pos"] as Vector2) - hero_pos
		var dist := diff.length()
		var body_pad := 16.0 if bool(ag.get("is_boss", false)) else (11.0 if bool(ag.get("is_elite", false)) else 8.0)
		if dist > reach + body_pad:
			continue
		var in_arc := dist <= point_blank_r + body_pad
		if not in_arc and dist > 0.001:
			in_arc = aim.dot(diff / dist) >= cos_lim
		if in_arc:
			hits.append({"idx": idx, "dist": dist, "is_primary": false})
	hits.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))
	if not hits.is_empty():
		hits[0]["is_primary"] = true
	return hits

## Swept line-segment vs circle hit test (prevents tunneling at any FPS).
static func segment_hits_circle(seg_a: Vector2, seg_b: Vector2, center: Vector2, radius: float) -> bool:
	var ab := seg_b - seg_a
	var ab_len2 := ab.length_squared()
	var closest := seg_a
	if ab_len2 > 0.00001:
		var t := clampf((center - seg_a).dot(ab) / ab_len2, 0.0, 1.0)
		closest = seg_a + ab * t
	return closest.distance_squared_to(center) <= radius * radius

## Optional soft aim-assist inside a narrow front cone for ranged mobile play without overriding manual aim.
static func soft_aim_ranged_dir(
	hero_pos: Vector2,
	manual_aim_dir: Vector2,
	max_range: float,
	live_agents: Array,
	locked_idx: int = -1,
	assist_cone_deg: float = 28.0
) -> Vector2:
	var aim := manual_aim_dir.normalized() if manual_aim_dir.length_squared() > 0.001 else Vector2(1.0, 0.0)
	if locked_idx >= 0 and locked_idx < live_agents.size():
		var lag: Dictionary = live_agents[locked_idx]
		if bool(lag.get("alive", true)):
			var to_l: Vector2 = (lag["pos"] as Vector2) - hero_pos
			if to_l.length() <= max_range * 1.15 and to_l.length_squared() > 1.0:
				return to_l.normalized()
	var cos_lim := cos(deg_to_rad(assist_cone_deg))
	var best_score := 1e9
	var best_dir := aim
	for ag: Dictionary in live_agents:
		var ak := str(ag.get("kind", ""))
		if (ak != "monster" and ak != "animal") or not bool(ag.get("alive", true)):
			continue
		var diff: Vector2 = (ag["pos"] as Vector2) - hero_pos
		var d := diff.length()
		if d < 1.0 or d > max_range:
			continue
		var dir_n := diff / d
		var dot_v := aim.dot(dir_n)
		if dot_v >= cos_lim:
			var score := d * (1.25 - dot_v)
			if score < best_score:
				best_score = score
				best_dir = dir_n
	return best_dir

## Group AI Attack-Token Director: allows at most `max_holders` non-boss monsters
## to actively execute attacks concurrently while packmates encircle and wait their opening.
static func select_attack_token_holders(
	hero_pos: Vector2,
	live_agents: Array,
	max_holders: int = 2,
	max_range: float = 175.0
) -> Dictionary:
	var cands: Array[Dictionary] = []
	for idx in live_agents.size():
		var ag: Dictionary = live_agents[idx]
		if str(ag.get("kind", "")) != "monster" or not bool(ag.get("alive", true)):
			continue
		if bool(ag.get("is_boss", false)):
			continue
		if not bool(ag.get("was_aggro", false)):
			continue
		if float(ag.get("stun_t", 0.0)) > 0.05:
			continue
		var d := hero_pos.distance_to(ag["pos"] as Vector2)
		if d > max_range:
			continue
		# Prefer monsters already mid-windup or closest to hero
		var prio := d - (45.0 if float(ag.get("windup_t", 0.0)) > 0.0 else 0.0)
		cands.append({"idx": idx, "prio": prio})
	cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["prio"]) < float(b["prio"]))
	var holders: Dictionary = {}
	var count := mini(max_holders, cands.size())
	for i in count:
		holders[int(cands[i]["idx"])] = true
	return holders
