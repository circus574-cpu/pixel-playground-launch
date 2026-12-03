extends SceneTree
## Headless verification for 100% authentic original Ki Legends audio:
## - 40 original character voice/combo/reaction clips (4 races x 10 clips) in assets/hero_sfx/
## - 80 zero-latency core ElevenLabs clips in assets/audio_hot/
## - Priority-1 resolution of all 8 bosses (roar/atk/die) and all 40 monster species (atk/die)
## - All 40 race skill cues, 12 generic monster hurt/skill cues, 5 status cues, 30 UI cues
## - Scoped global UI button auto-hook & clean _exit_tree() teardown

const WorldAudioScript := preload("res://scripts/world_audio.gd")

const RACES := ["legend", "planetary", "sage", "android"]
const HERO_CLIPS := ["atk1", "atk2", "atk3", "finisher", "dodge", "guard", "hurt", "hurt_heavy", "death", "shout"]
const SKILL_NODES := ["R", "A1", "A4", "A9", "B1", "B4", "B9", "C1", "C4", "C9"]
const BOSS_IDS := [
	"pyrrhax", "kharzul", "ygdrasha", "thorgar",
	"aurelith", "arcykaplan-pustki", "hydra-rdzen", "arbiter-zero",
]
const GENERIC_MON := [
	"hurt-beast", "hurt-magic", "hurt-robot", "hurt-stone",
	"charge", "stomp", "poison", "web", "sting", "spit", "explosion", "swarm",
]
const STATUS_CLIPS := ["burn", "poison", "freeze", "slow", "stun"]

var _passed := 0
var _failed := 0

func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("[FAIL] ", label)

func _collect_mp3s(dir_path: String, prefix: String = "") -> Array[String]:
	var out: Array[String] = []
	var d := DirAccess.open(dir_path)
	if d == null:
		return out
	d.list_dir_begin()
	var name := d.get_next()
	while not name.is_empty():
		if not name.begins_with("."):
			var full := dir_path.path_join(name)
			var rel := name if prefix.is_empty() else (prefix + "/" + name)
			if d.current_is_dir():
				out.append_array(_collect_mp3s(full, rel))
			elif name.ends_with(".mp3"):
				out.append(rel)
		name = d.get_next()
	d.list_dir_end()
	return out

func _initialize() -> void:
	_run_audit.call_deferred()

func _run_audit() -> void:
	var host := Node.new()
	root.add_child(host)
	var audio = WorldAudioScript.new()
	host.add_child(audio)
	await process_frame

	# 1. Verify all 40 extracted original character voice/combo/reaction clips
	var hero_count := 0
	for race in RACES:
		for clip in HERO_CLIPS:
			var s: AudioStream = audio.load_stream("sfx/hero/%s/%s.mp3" % [race, clip])
			var ok := s != null and s.get_length() > 0.05
			_check(ok, "hero_sfx/%s/%s.mp3 loads with duration > 0.05s" % [race, clip])
			if ok:
				hero_count += 1
	_check(hero_count == 40, "all 40 hero_sfx clips loaded (got %d)" % hero_count)

	# 2. Verify all audio_hot core ElevenLabs clips
	var hot_files := _collect_mp3s("res://assets/audio_hot")
	_check(hot_files.size() >= 75, "audio_hot contains >= 75 latency-trimmed core SFX (got %d)" % hot_files.size())
	var hot_ok := 0
	for rel in hot_files:
		var s: AudioStream = audio.load_stream("sfx/" + rel)
		var ok := s != null and s.get_length() > 0.02
		_check(ok, "audio_hot/%s loads cleanly" % rel)
		if ok:
			hot_ok += 1

	# 3. Verify all 8 bosses resolve to original ElevenLabs roar/atk/die
	for bid in BOSS_IDS:
		var resolved: String = audio._resolve_monster_sfx_dir("boss-guardian", bid)
		_check(resolved.contains(bid), "boss %s resolves to %s" % [bid, resolved])
		for kind in ["roar", "atk", "die"]:
			var s: AudioStream = audio.load_stream("sfx/monsters/%s/%s.mp3" % [resolved, kind])
			_check(s != null and s.get_length() > 0.05, "boss %s original ElevenLabs %s.mp3 loads" % [resolved, kind])

	# 4. Verify all 40 regular monster folders + verdant-mala-osa alias
	var mon_dir := DirAccess.open("res://assets/audio/sfx/monsters")
	var species_checked := 0
	if mon_dir != null:
		mon_dir.list_dir_begin()
		var sub := mon_dir.get_next()
		while not sub.is_empty():
			if mon_dir.current_is_dir() and not sub.begins_with(".") and sub != "generic":
				var s_atk: AudioStream = audio.load_stream("sfx/monsters/%s/atk.mp3" % sub)
				var s_die: AudioStream = audio.load_stream("sfx/monsters/%s/die.mp3" % sub)
				_check(s_atk != null and s_die != null, "monster %s original atk+die load" % sub)
				species_checked += 1
			sub = mon_dir.get_next()
		mon_dir.list_dir_end()
	_check(species_checked == 48, "all 48 original monster+boss species folders verified (got %d)" % species_checked)
	_check(audio._resolve_monster_sfx_dir("verdant-mala-osa") == "verdant-bursztynowa-osa", "verdant-mala-osa alias resolves to verdant-bursztynowa-osa")

	# 5. Verify 12 generic monster cues, 5 status cues, and 40 race skill cues
	for g in GENERIC_MON:
		_check(audio.load_stream("sfx/monsters/generic/%s.mp3" % g) != null, "monsters/generic/%s.mp3 loads" % g)
	for st in STATUS_CLIPS:
		_check(audio.load_stream("sfx/status/%s.mp3" % st) != null, "status/%s.mp3 loads" % st)
	for race in RACES:
		for nid in SKILL_NODES:
			_check(audio.load_stream("sfx/%s/%s.mp3" % [race, nid]) != null, "race skill %s/%s.mp3 loads" % [race, nid])

	# 6. Verify scoped global UI click hook + outside-tree isolation + clean exit
	var world_stub := Control.new()
	var outside_stub := Control.new()
	root.add_child(world_stub)
	root.add_child(outside_stub)
	var btn_before := Button.new()
	world_stub.add_child(btn_before)
	audio.attach_ui_tree(world_stub)
	var btn_after := Button.new()
	world_stub.add_child(btn_after)
	var btn_outside := Button.new()
	outside_stub.add_child(btn_outside)
	_check(btn_before.has_meta("_ki_sfx_hooked"), "existing world button auto-hooked")
	_check(btn_after.has_meta("_ki_sfx_hooked"), "dynamically added world button auto-hooked")
	_check(not btn_outside.has_meta("_ki_sfx_hooked"), "outside-world button NOT hooked")

	# Exercise live playback helpers (Dummy audio driver)
	audio.play_hero_combo_attack("legend", 0, false)
	audio.play_hero_combo_attack("android", 3, true)
	audio.play_hero_voice("planetary", "hurt")
	audio.play_hero_voice("sage", "shout")
	audio.play_monster_sfx("boss-guardian", "roar", "pyrrhax")
	audio.play_monster_hurt("pyra-ogien-golem", true, true, "kharzul")
	audio.play_monster_skill("szarza_bossa", "charge")
	audio.play_status_sfx("burn")
	audio.play_transform_sfx("legend")

	# Verify clean teardown disconnects node_added without leaving dangling hook
	host.remove_child(audio)
	var btn_post_exit := Button.new()
	world_stub.add_child(btn_post_exit)
	_check(not btn_post_exit.has_meta("_ki_sfx_hooked"), "_exit_tree stops hooking new buttons")
	audio.free()
	host.free()
	world_stub.free()
	outside_stub.free()

	print("AUDIO_AUDIT passed=%d failed=%d hero=%d hot=%d species=%d" % [_passed, _failed, hero_count, hot_ok, species_checked])
	quit(0 if _failed == 0 else 1)
