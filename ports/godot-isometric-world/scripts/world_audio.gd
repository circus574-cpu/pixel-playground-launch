extends Node
## Sound of the isometric world: continent soundtracks (crossfading), city/world ambience beds,
## 40 original character voice/combo/reaction clips (hero_sfx), 48 original ElevenLabs monster
## & boss species sets (atk/die/roar + generic hurt/skill), 40 race skill SFX, 30 UI SFX with
## automatic button click hooking, status & crafting cues, footsteps & dungeon audio.
## Priority: zero-latency core audio_hot/ & hero_sfx/ -> OTA world-audio -> host APK audio.

const MUSIC := {
	"pyra": "pyra",
	"verdant": "verdantia",
	"aether": "aetheria",
	"nexus": "nexus",
	"hell-realm": "pyra",
	"loading": "loading_theme",
	"menu": "menu",
}
const BOSS_SFX_DIR := {
	"ygdrasha": "verdant-ygdrasha",
	"thorgar": "verdant-thorgar",
	"arcykaplan-pustki": "aether-arcykaplan-pustki",
	"aurelith": "aether-aurelith",
	"arbiter-zero": "nexus-arbiter-zero",
	"hydra-rdzen": "nexus-hydra-rdzen",
	"kharzul": "pyra-kharzul",
	"pyrrhax": "pyra-pyrrhax",
}
const HOST_ROOT := "res:" + "//assets/audio/"
const HOST_HOT_ROOT := "res:" + "//assets/audio_hot/"
const HOST_HERO_ROOT := "res:" + "//assets/hero_sfx/"
const HOST_GM_ROOT := "res:" + "//assets/gm/sfx/"
const HOST_PREMIUM_ROOT := "res:" + "//assets/premium_sfx/"
const FADE := 1.4
const STEP_INTERVAL := 0.44
const POOL := 24

var music_volume := 0.45
var ambience_volume := 0.55
var sfx_volume := 0.85
var muted := false
var music_a := AudioStreamPlayer.new()
var music_b := AudioStreamPlayer.new()
var ambience := AudioStreamPlayer.new()
var gm_flight_loop := AudioStreamPlayer.new()
var gm_flight_gain := 0.0
var gm_flight_target := 0.0
var gm_flight_pitch := 1.0
var gm_flight_pitch_target := 1.0
var pool: Array[AudioStreamPlayer] = []
var cache: Dictionary = {}
var last_played: Dictionary = {}
var active_music := ""
var active_ambience := ""
var fading_in: AudioStreamPlayer
var fading_out: AudioStreamPlayer
var fade_t := 1.0
var step_clock := 0.0
var _step_alt := false
var _mon_atk_alt := false
var _last_mon_atk_ms := -1000
var _last_mon_hurt_ms := -1000
var _last_mon_skill_ms := -1000
var _ui_tree_attached := false
var _ui_tree_root: Node = null
var _last_explicit_ui_ms := -1000

func _exit_tree() -> void:
	if _ui_tree_attached and get_tree() != null and get_tree().node_added.is_connected(_on_tree_node_added):
		get_tree().node_added.disconnect(_on_tree_node_added)
	_ui_tree_attached = false
	_ui_tree_root = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for p in [music_a, music_b, ambience, gm_flight_loop]:
		add_child(p)
	for i in POOL:
		var s := AudioStreamPlayer.new()
		add_child(s)
		pool.append(s)

func set_volumes(music_v: float, sfx_v: float, amb_v: float = -1.0) -> void:
	music_volume = clampf(music_v, 0.0, 1.0)
	sfx_volume = clampf(sfx_v, 0.0, 1.0)
	if amb_v >= 0.0:
		ambience_volume = clampf(amb_v, 0.0, 1.0)
	var mdb := music_db()
	if fading_in != null and fading_in.playing:
		fading_in.volume_db = mdb
	if ambience.playing:
		ambience.volume_db = ambience_db()
	if gm_flight_loop.playing:
		gm_flight_loop.volume_db = _gm_flight_db()

func set_muted(on: bool) -> void:
	muted = on
	if fading_in != null and fading_in.playing:
		fading_in.volume_db = music_db()
	if ambience.playing:
		ambience.volume_db = ambience_db()
	if gm_flight_loop.playing:
		gm_flight_loop.volume_db = _gm_flight_db()

func _gm_flight_db() -> float:
	if muted or sfx_volume <= 0.01 or gm_flight_gain <= 0.002:
		return -80.0
	return linear_to_db(maxf(sfx_volume * gm_flight_gain, 0.0001))

func _load_from(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		var s := load(path)
		if s is AudioStream:
			return s as AudioStream
	if FileAccess.file_exists(path) and path.ends_with(".mp3"):
		var bytes := FileAccess.get_file_as_bytes(path)
		if not bytes.is_empty():
			var mp3 := AudioStreamMP3.new()
			mp3.data = bytes
			return mp3
	return null

func load_stream(rel_path: String) -> AudioStream:
	if cache.has(rel_path):
		return cache[rel_path] as AudioStream
	# Original character voices, combo impacts & reactions extracted from owner videos (ships in core-c101)
	if rel_path.begins_with("sfx/hero/"):
		var hf := rel_path.trim_prefix("sfx/hero/")
		for hp in ["res://assets/hero_sfx/" + hf, HOST_HERO_ROOT + hf]:
			var hs := _load_from(hp)
			if hs != null:
				cache[rel_path] = hs
				return hs
		return null
	# Bespoke GameMaster SFX live in assets/gm/sfx/ (ships in core-c101)
	if rel_path.begins_with("sfx/gm/"):
		var gm_file := rel_path.trim_prefix("sfx/gm/")
		for gp in ["res://assets/gm/sfx/" + gm_file, HOST_GM_ROOT + gm_file]:
			var gs := _load_from(gp)
			if gs != null:
				cache[rel_path] = gs
				return gs
		return null
	# Premium mastered monster fallback & dungeon soundtracks/SFX (ships in core-c101)
	if rel_path.begins_with("sfx/premium_mon/"):
		var mf := rel_path.trim_prefix("sfx/premium_mon/")
		for mp in ["res://assets/premium_sfx/monsters/" + mf, HOST_PREMIUM_ROOT + "monsters/" + mf]:
			var ms := _load_from(mp)
			if ms != null:
				cache[rel_path] = ms
				return ms
		return null
	if rel_path.begins_with("sfx/premium_dun/"):
		var df := rel_path.trim_prefix("sfx/premium_dun/")
		for dp in ["res://assets/premium_sfx/dungeon/" + df, HOST_PREMIUM_ROOT + "dungeon/" + df]:
			var ds := _load_from(dp)
			if ds != null:
				cache[rel_path] = ds
				return ds
		return null
	# Zero-latency, mobile-balanced core ElevenLabs SFX in assets/audio_hot/ (ships in core-c101)
	if rel_path.begins_with("sfx/"):
		var sub := rel_path.trim_prefix("sfx/")
		for hot_p in ["res://assets/audio_hot/" + sub, HOST_HOT_ROOT + sub]:
			var hots := _load_from(hot_p)
			if hots != null:
				cache[rel_path] = hots
				return hots
	# Full ElevenLabs SFX & music library in OTA world-audio, then host APK fallback
	for p in ["res://assets/audio/" + rel_path, HOST_ROOT + rel_path]:
		var s := _load_from(p)
		if s != null:
			cache[rel_path] = s
			return s
	return null

func is_ours(n: Node) -> bool:
	return n == self or is_ancestor_of(n)

func music_db() -> float:
	if muted or music_volume <= 0.01:
		return -80.0
	# Balanced so crisp SFX, voices, monster roars and UI clicks cut cleanly through music on phone speakers
	return linear_to_db(maxf(music_volume * 0.66, 0.0001))

func ambience_db() -> float:
	if muted or ambience_volume <= 0.01:
		return -80.0
	var bed_mult := 0.80 if active_ambience == "city" else 1.0
	return linear_to_db(maxf(ambience_volume * 0.44 * bed_mult, 0.0001))

func play_music(key: String) -> void:
	if not MUSIC.has(key) or key == active_music:
		return
	var s := load_stream("music/%s.mp3" % MUSIC[key])
	if s == null:
		return
	if s is AudioStreamMP3:
		(s as AudioStreamMP3).loop = true
	var next := music_b if fading_in == music_a else music_a
	fading_out = fading_in
	fading_in = next
	active_music = key
	next.stream = s
	next.pitch_scale = 0.78 if key == "hell-realm" else 1.0
	next.volume_db = -60.0
	next.play()
	fade_t = 0.0

func play_ambience(land: String, safe: bool) -> void:
	var is_hell := land == "hell-realm"
	var bed_file := "pyra" if is_hell else ("city" if safe else str(MUSIC.get(land, "")))
	var amb_key := "hell-realm" if is_hell else bed_file
	if amb_key == active_ambience:
		return
	active_ambience = amb_key
	var bed := load_stream("sfx/ambience/%s.mp3" % bed_file)
	if bed == null:
		ambience.stop()
		return
	if bed is AudioStreamMP3:
		(bed as AudioStreamMP3).loop = true
	ambience.stream = bed
	ambience.pitch_scale = 0.74 if is_hell else 1.0
	ambience.volume_db = ambience_db()
	ambience.play()

func sfx(name: String, gain: float = 1.0, pitch_jitter: float = 0.06, pitch_base: float = 1.0) -> void:
	if muted or sfx_volume <= 0.01:
		return
	var now := Time.get_ticks_msec() / 1000.0
	var min_gap := 0.032 if name.begins_with("ui/") else 0.045
	if now - float(last_played.get(name, -10.0)) < min_gap:
		return
	var s := load_stream("sfx/%s.mp3" % name)
	if s == null:
		return
	last_played[name] = now
	if name.begins_with("ui/") or name in ["crafting/craft", "development/forge", "development/training-start", "development/dummy-hit", "common/potion", "common/gold", "common/respawn", "common/no-energy"]:
		_last_explicit_ui_ms = Time.get_ticks_msec()
	if pool.is_empty():
		return
	for p in pool:
		if not p.playing:
			p.stream = s
			p.pitch_scale = pitch_base * (randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter) if pitch_jitter > 0.0 else 1.0)
			p.volume_db = linear_to_db(maxf(sfx_volume * gain, 0.0001))
			p.play()
			return
	# Pool saturated: recycle oldest active player so critical strikes & clicks never drop
	var p0 := pool[0]
	p0.stream = s
	p0.pitch_scale = pitch_base * (randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter) if pitch_jitter > 0.0 else 1.0)
	p0.volume_db = linear_to_db(maxf(sfx_volume * gain, 0.0001))
	p0.play()

# ==============================================================================
# GLOBAL UI CLICK AUTO-HOOKING (ensures EVERY button in every modal clicks!)
# ==============================================================================
func play_ui(kind: String = "click", gain: float = 0.92, pitch_jitter: float = 0.03) -> void:
	sfx("ui/" + kind, gain, pitch_jitter)

func attach_ui_tree(root_node: Node) -> void:
	if root_node == null:
		return
	_ui_tree_root = root_node
	_hook_buttons_recursive(root_node)
	var tree: SceneTree = get_tree() if is_inside_tree() else (root_node.get_tree() if root_node.is_inside_tree() else null)
	if not _ui_tree_attached and tree != null:
		_ui_tree_attached = true
		tree.node_added.connect(_on_tree_node_added)

func _on_tree_node_added(node: Node) -> void:
	if node is BaseButton and _ui_tree_root != null and is_instance_valid(_ui_tree_root):
		if _ui_tree_root == node or _ui_tree_root.is_ancestor_of(node):
			_hook_single_button(node as BaseButton)

func _hook_buttons_recursive(node: Node) -> void:
	if node is BaseButton:
		_hook_single_button(node as BaseButton)
	for ch in node.get_children():
		_hook_buttons_recursive(ch)

func _play_auto_ui_click(btn: BaseButton, press_ms: int) -> void:
	if not is_instance_valid(btn) or btn.has_meta("custom_sfx") or btn.has_meta("no_ui_sfx"):
		return
	# If the button's own pressed handler already fired a semantic SFX (buy/craft/equip/close/etc.), skip fallback click
	if _last_explicit_ui_ms >= press_ms:
		return
	var txt := ""
	if btn is Button:
		txt = (btn as Button).text.strip_edges().to_lower()
	if btn.has_meta("ui_tab"):
		play_ui("tab", 0.84, 0.03)
	elif txt in ["✕", "x", "zamknij", "anuluj", "wstecz"] or txt.begins_with("←"):
		play_ui("close", 0.86, 0.03)
	elif btn is CheckButton or btn is CheckBox:
		play_ui("toggle-on" if btn.button_pressed else "toggle-off", 0.88, 0.02)
	else:
		play_ui("click", 0.88, 0.04)

func _hook_single_button(btn: BaseButton) -> void:
	if btn == null or btn.has_meta("_ki_sfx_hooked"):
		return
	btn.set_meta("_ki_sfx_hooked", true)
	btn.pressed.connect(func() -> void:
		if not is_instance_valid(btn) or btn.has_meta("custom_sfx") or btn.has_meta("no_ui_sfx"):
			return
		var press_ms := Time.get_ticks_msec()
		_play_auto_ui_click.call_deferred(btn, press_ms)
	)

# ==============================================================================
# CHARACTER VOICES, 4-HIT COMBO STRIKES, DODGE, GUARD, HURT, DEATH & SHOUTS
# ==============================================================================
func play_hero_voice(race: String, kind: String, gain: float = 0.96, pitch_jitter: float = 0.04) -> void:
	var rk := race if race in ["legend", "planetary", "sage", "android"] else "legend"
	var key := "hero/%s/%s" % [rk, kind]
	if load_stream("sfx/%s.mp3" % key) != null:
		sfx(key, gain, pitch_jitter)

func play_hero_combo_attack(race: String, combo_step: int, ki_active: bool = false) -> void:
	var rk := race if race in ["legend", "planetary", "sage", "android"] else "legend"
	var clip := "atk1"
	var pitch := 1.0
	match combo_step % 4:
		0:
			clip = "atk1"
			pitch = 1.02
		1:
			clip = "atk2"
			pitch = 0.98
		2:
			clip = "atk3"
			pitch = 1.04
		_:
			clip = "finisher"
			pitch = 0.96
	play_hero_voice(rk, clip, 1.02 if clip == "finisher" else 0.94, 0.04)
	if ki_active or clip == "finisher":
		sfx("%s/R" % rk, 0.72 if ki_active else 0.56, 0.05, pitch)

func play_race_skill(race: String, node_id: String, gain: float = 0.98) -> void:
	var rk := race if race in ["legend", "planetary", "sage", "android"] else "legend"
	var clean_id := node_id if node_id in ["R", "A1", "A4", "A9", "B1", "B4", "B9", "C1", "C4", "C9"] else "R"
	var path := "%s/%s" % [rk, clean_id]
	if load_stream("sfx/%s.mp3" % path) != null:
		sfx(path, gain, 0.05)
	else:
		sfx("common/hit", gain * 0.92, 0.08)
	# Layer authentic character vocal effort on major offensive/ultimate abilities
	if clean_id in ["A9", "B9", "C9"]:
		play_hero_voice(rk, "shout", 0.88, 0.03)
	elif clean_id in ["A1", "A4", "B1", "C4"]:
		play_hero_voice(rk, "atk3" if clean_id in ["A4", "C4"] else "atk1", 0.68, 0.05)
	elif clean_id in ["B4"]:
		play_hero_voice(rk, "guard", 0.78, 0.04)

func play_transform_sfx(race: String) -> void:
	var rk := race if race in ["legend", "planetary", "sage", "android"] else "legend"
	var ki_pitch := 1.12 if rk == "sage" else (1.04 if rk == "android" else 1.0)
	sfx("development/ki-charge", 0.90, 0.02, ki_pitch)
	if rk == "sage":
		# Female Sage: play shout if present, otherwise layer ethereal astral voice/chime
		var sage_played := false
		for key in ["hero/sage/shout", "sage/C9", "hero/sage/atk3", "sage/R", "hero/sage/atk1"]:
			if load_stream("sfx/%s.mp3" % key) != null:
				sfx(key, 0.96, 0.03, 1.02)
				sage_played = true
				break
		sfx("development/ki-source", 0.88 if not sage_played else 0.76, 0.02, 1.12)
	else:
		play_hero_voice(rk, "shout", 1.02, 0.02)
		sfx("development/ki-source", 0.72, 0.02, ki_pitch)

func play_status_sfx(status_kind: String, gain: float = 0.84) -> void:
	var sk := status_kind.to_lower()
	if sk == "root":
		sk = "slow"
	if sk in ["burn", "poison", "freeze", "slow", "stun"]:
		sfx("status/" + sk, gain, 0.06)

# ==============================================================================
# ORIGINAL ELEVENLABS MONSTER & BOSS AUDIO (40 SPECIES + 8 BOSSES + GENERIC)
# ==============================================================================
func _monster_archetype(actor_id: String) -> String:
	var k := actor_id.to_lower()
	if k.contains("boss") or k.contains("arbiter") or k.contains("arcykaplan") or k.contains("hydra") or k.contains("aurelith") or k.contains("kustosz") or k.contains("egzekutor") or k.contains("pyrrhax") or k.contains("kharzul") or k.contains("ygdrasha") or k.contains("thorgar"):
		return "boss_colossus"
	if k.contains("golem") or k.contains("skalny") or k.contains("ruin") or k.contains("bazalt") or k.contains("tytan"):
		return "stone_golem"
	if k.contains("smok") or k.contains("plomien") or k.contains("zar") or k.contains("magm") or k.contains("ognist") or k.contains("wegiel") or k.contains("kalder"):
		return "fire_dragon"
	if k.contains("pajak") or k.contains("skorpion") or k.contains("osa") or k.contains("skarabeusz") or k.contains("motyl") or k.contains("roj") or k.contains("krab") or k.contains("gasienic"):
		return "insect_spider"
	if k.contains("waz") or k.contains("szlam") or k.contains("pelzacz") or k.contains("galaret"):
		return "serpent_slime"
	if k.contains("krysztal") or k.contains("lod") or k.contains("mroz") or k.contains("swietlik") or k.contains("mgiel"):
		return "frost_crystal"
	if k.contains("duch") or k.contains("oko") or k.contains("marionet") or k.contains("bibliotek") or k.contains("pergamin") or k.contains("astrolab") or k.contains("pieczec") or k.contains("pustk"):
		return "arcane_spirit"
	if k.contains("nexus") or k.contains("dron") or k.contains("wiezycz") or k.contains("mech") or k.contains("plazm") or k.contains("skaner") or k.contains("rdzen") or k.contains("danych") or k.contains("spawal"):
		return "mech_cyber"
	if k.contains("korzen") or k.contains("lisciak") or k.contains("grzyb") or k.contains("mchow") or k.contains("lotos") or k.contains("druid"):
		return "plant_druid"
	if k.contains("wilk") or k.contains("byk") or k.contains("lew") or k.contains("pies") or k.contains("jelen") or k.contains("puchacz") or k.contains("nietoperz") or k.contains("kruk") or k.contains("zuraw"):
		return "beast"
	if k.begins_with("pyra"):
		return "fire_dragon"
	if k.begins_with("verdant"):
		return "plant_druid"
	if k.begins_with("aether"):
		return "frost_crystal"
	return "beast"

func _resolve_monster_sfx_dir(actor_id: String, boss_id: String = "") -> String:
	var clean_b := boss_id.trim_prefix("boss:").to_lower()
	if not clean_b.is_empty() and BOSS_SFX_DIR.has(clean_b):
		return str(BOSS_SFX_DIR[clean_b])
	var clean_a := actor_id.trim_prefix("boss:").to_lower()
	if BOSS_SFX_DIR.has(clean_a):
		return str(BOSS_SFX_DIR[clean_a])
	if actor_id == "verdant-mala-osa":
		return "verdant-bursztynowa-osa"
	return actor_id

func play_monster_sfx(actor_id: String, kind: String, boss_id: String = "") -> void:
	var now_ms := Time.get_ticks_msec()
	var is_boss := not boss_id.is_empty() or _monster_archetype(actor_id) == "boss_colossus"
	# Throttle normal monster attacks so multi-mob packs never create jarring overlapping noise
	if kind == "atk" and not is_boss:
		if now_ms - _last_mon_atk_ms < 280:
			return
		_last_mon_atk_ms = now_ms
	var target_dir := _resolve_monster_sfx_dir(actor_id, boss_id)
	var arch := _monster_archetype(target_dir)
	var orig_path := "monsters/%s/%s" % [target_dir, kind]
	# For normal monster attacks, prefer clean mastered premium_mon archetype clips first if available
	# (avoids overly loud/harsh raw species loops while keeping boss roars & species deaths authentic)
	if kind == "atk" and not is_boss:
		_mon_atk_alt = not _mon_atk_alt
		var prem_atk := "premium_mon/%s_%s" % [arch, "atk1" if _mon_atk_alt else "atk2"]
		if load_stream("sfx/%s.mp3" % prem_atk) != null:
			sfx(prem_atk, 0.66, 0.08)
			return
	# Authentic per-species & per-boss recordings (40 monsters + 8 bosses)
	if load_stream("sfx/%s.mp3" % orig_path) != null:
		var g := 0.94 if kind == "roar" else (0.86 if kind == "die" else (0.78 if is_boss else 0.64))
		sfx(orig_path, g, 0.06)
		return
	# Mastered archetype fallback
	var track_kind := kind
	if kind == "atk":
		_mon_atk_alt = not _mon_atk_alt
		track_kind = "atk1" if _mon_atk_alt else "atk2"
	elif kind != "roar" and kind != "die":
		track_kind = "atk1"
	var prem_key := "premium_mon/%s_%s" % [arch, track_kind]
	if load_stream("sfx/%s.mp3" % prem_key) != null:
		sfx(prem_key, 0.72 if kind == "atk" else 0.82, 0.07)
		return
	if kind == "die":
		sfx("common/monster-death", 0.86, 0.08)
	elif kind == "atk":
		sfx("common/hit", 0.54, 0.09)
	elif kind == "roar":
		sfx("common/boss-warning", 0.80, 0.05)

func play_monster_hurt(actor_id: String, is_boss: bool = false, shielded: bool = false, boss_id: String = "") -> void:
	var now_ms := Time.get_ticks_msec()
	if not is_boss and now_ms - _last_mon_hurt_ms < 150:
		return
	_last_mon_hurt_ms = now_ms
	var target_dir := _resolve_monster_sfx_dir(actor_id, boss_id)
	var arch := _monster_archetype(target_dir)
	if shielded or arch in ["stone_golem", "mech_cyber"]:
		sfx("common/hit-armor", 0.76 if shielded else 0.64, 0.08)
	var hurt_cat := "beast"
	if arch in ["mech_cyber"]:
		hurt_cat = "robot"
	elif arch in ["stone_golem", "frost_crystal"]:
		hurt_cat = "stone"
	elif arch in ["arcane_spirit"]:
		hurt_cat = "magic"
	var g := 0.78 if is_boss else 0.66
	sfx("monsters/generic/hurt-" + hurt_cat, g, 0.08)

func play_monster_skill(skill_id: String, mode: String = "burst") -> void:
	var now_ms := Time.get_ticks_msec()
	if now_ms - _last_mon_skill_ms < 240:
		return
	_last_mon_skill_ms = now_ms
	var s := skill_id.to_lower()
	var cue := "stomp"
	if mode == "charge" or mode == "leap" or "szarz" in s or "skok" in s:
		cue = "charge"
	elif "siec" in s or "pajec" in s or "korzen" in s or "oplat" in s:
		cue = "web"
	elif "truc" in s or "zarod" in s or "jad" in s or "chmur" in s:
		cue = "poison"
	elif "zadl" in s or "kolec" in s or "kluc" in s:
		cue = "sting"
	elif "plu" in s or "kwas" in s or "oddech" in s or "wiaz" in s or mode == "ranged":
		cue = "spit"
	elif "roj" in s or "przywol" in s or "stad" in s:
		cue = "swarm"
	elif "wybuch" in s or "erupcj" in s or "przeciaz" in s or "bomba" in s or "explod" in s:
		cue = "explosion"
	sfx("monsters/generic/" + cue, 0.78, 0.06)

func play_dungeon_music(theme: String) -> void:
	var tk := theme if theme in ["pyra", "verdant", "aether", "nexus"] else "pyra"
	var mkey := "dungeon_" + tk
	if mkey == active_music:
		return
	var s := load_stream("sfx/premium_dun/lab_%s.mp3" % tk)
	if s == null:
		return
	if s is AudioStreamMP3:
		(s as AudioStreamMP3).loop = true
	var next := music_b if fading_in == music_a else music_a
	fading_out = fading_in
	fading_in = next
	active_music = mkey
	next.stream = s
	next.volume_db = -60.0
	next.play()
	fade_t = 0.0
	ambience.stop()
	active_ambience = ""

func play_dungeon_sfx(key: String, gain: float = 0.90, pitch_jitter: float = 0.04) -> void:
	sfx("premium_dun/" + key, gain, pitch_jitter)

func play_gm_sfx(key: String, gain: float = 0.92, pitch_jitter: float = 0.03, pitch_base: float = 1.0) -> void:
	sfx("gm/" + key, gain, pitch_jitter, pitch_base)

func set_gm_flight_audio(active: bool, boosted: bool, moving: bool) -> void:
	if not active:
		gm_flight_target = 0.0
		gm_flight_pitch_target = 0.96
		return
	gm_flight_target = 0.62 if (boosted and moving) else (0.44 if moving else (0.38 if boosted else 0.28))
	gm_flight_pitch_target = 1.18 if (boosted and moving) else (1.06 if moving else (1.08 if boosted else 0.95))
	if not gm_flight_loop.playing:
		var loop_s := load_stream("sfx/gm/gm_flight_loop.mp3")
		if loop_s != null:
			if loop_s is AudioStreamMP3:
				(loop_s as AudioStreamMP3).loop = true
			gm_flight_loop.stream = loop_s
			gm_flight_loop.volume_db = _gm_flight_db()
			gm_flight_loop.pitch_scale = gm_flight_pitch
			gm_flight_loop.play()

func play_test_chime(race: String = "legend") -> void:
	play_race_skill(race, "A1")

func step(delta: float, moving: bool, land: String, interior: bool, running: bool = true, in_water: bool = false, in_city: bool = false) -> void:
	if not moving:
		step_clock = 0.14
		return
	step_clock -= delta
	if step_clock > 0.0:
		return
	step_clock = STEP_INTERVAL if running else (STEP_INTERVAL * 1.46)
	_step_alt = not _step_alt
	var surface: String = "water" if in_water else str({"verdant": "grass", "aether": "snow", "nexus": "metal", "pyra": "ash", "hell-realm": "ash"}.get(land, "dirt"))
	if interior:
		surface = "metal" if land == "nexus" else "wood"
	elif in_city and not in_water and land != "hell-realm":
		surface = "metal" if land == "nexus" else "stone"
	var lr_pitch := 1.04 if _step_alt else 0.95
	var run_boost := 1.03 if running else 0.96
	var hell_pitch := 0.88 if land == "hell-realm" else 1.0
	sfx("steps/" + surface, 0.36 if running else 0.24, 0.04, lr_pitch * run_boost * hell_pitch)

func _process(delta: float) -> void:
	if gm_flight_loop.playing or gm_flight_target > 0.001:
		var rate := 1.9 if gm_flight_target > gm_flight_gain else 2.6
		gm_flight_gain = move_toward(gm_flight_gain, gm_flight_target, delta * rate)
		gm_flight_pitch = lerpf(gm_flight_pitch, gm_flight_pitch_target, clampf(delta * 4.5, 0.0, 1.0))
		if gm_flight_loop.playing:
			gm_flight_loop.volume_db = _gm_flight_db()
			gm_flight_loop.pitch_scale = gm_flight_pitch
			if gm_flight_gain <= 0.002 and gm_flight_target <= 0.001:
				gm_flight_loop.stop()
	if fade_t >= 1.0:
		return
	fade_t = minf(1.0, fade_t + delta / FADE)
	var target := music_db()
	if fading_in != null:
		fading_in.volume_db = lerpf(-60.0, target, fade_t)
	if fading_out != null:
		fading_out.volume_db = lerpf(target, -60.0, fade_t)
		if fade_t >= 1.0:
			fading_out.stop()

func stop_all() -> void:
	for p in [music_a, music_b, ambience, gm_flight_loop]:
		p.stop()
	gm_flight_gain = 0.0
	gm_flight_target = 0.0
	active_music = ""
	active_ambience = ""
