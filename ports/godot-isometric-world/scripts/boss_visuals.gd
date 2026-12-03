extends RefCounted
## Multi-clip 3D animated boss sprites baked from Meshy GLBs for the isometric renderer.
## Supports 6 full directional animation clips (idle, walk, attack, skill, hit, death)
## via boss_clips.json, with automatic fallback to single-sheet directional sprites.

const CELL := 256
const SHEET_DIR := "res://assets/monsters/boss-premium/"
const MANIFEST_PATH := "res://assets/monsters/boss-premium/boss_clips.json"
const DIRECTIONS := ["down", "down-left", "left", "up-left", "up", "up-right", "right", "down-right"]

static var _manifest_loaded := false
static var _manifest_data: Dictionary = {}

static func _load_manifest() -> Dictionary:
	if _manifest_loaded:
		return _manifest_data
	_manifest_loaded = true
	if FileAccess.file_exists(MANIFEST_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
		if parsed is Dictionary:
			_manifest_data = parsed as Dictionary
	return _manifest_data

static func _file_present(path: String) -> bool:
	return FileAccess.file_exists(path) or ResourceLoader.exists(path)

static func actor_definition(boss_id: String, fallback: Dictionary) -> Dictionary:
	if fallback.is_empty():
		return fallback

	# 1. Prefer full multi-clip 3D animated sheets (idle, walk, attack, skill, hit, death)
	var manifest := _load_manifest()
	var bosses_map: Dictionary = manifest.get("bosses", {}) if manifest.get("bosses") is Dictionary else {}
	if bosses_map.has(boss_id):
		var b_entry: Dictionary = bosses_map[boss_id]
		var clips_meta: Dictionary = b_entry.get("clips", {}) if b_entry.get("clips") is Dictionary else {}
		var idle_sheet := str((clips_meta.get("idle", {}) as Dictionary).get("sheet", ""))
		if not idle_sheet.is_empty() and _file_present(idle_sheet):
			var cell := int(manifest.get("cell", 192))
			var def_anim := fallback.duplicate()
			def_anim["cell"] = cell
			def_anim["boss_motion"] = false
			def_anim["boss_animated_3d"] = true
			def_anim["boss_id"] = boss_id
			def_anim["origin"] = manifest.get("origin", [0.5, 0.8195])
			var built_clips := {}
			for clip_name: String in clips_meta.keys():
				var cm: Dictionary = clips_meta[clip_name]
				var sh_path := str(cm.get("sheet", ""))
				if sh_path.is_empty() or not _file_present(sh_path):
					continue
				var fcnt := maxi(1, int(cm.get("frames", 1)))
				var dirs := {}
				for di in DIRECTIONS.size():
					var facing: String = DIRECTIONS[di]
					var frames_arr: Array = []
					for fi in fcnt:
						frames_arr.append([fi * cell, di * cell, cell, cell, 0, 0, 0, 0])
					dirs[facing] = frames_arr
				built_clips[clip_name] = {
					"sheet": sh_path,
					"directions": dirs,
					"fps": float(cm.get("fps", 10.0)),
					"loop": bool(cm.get("loop", true)),
				}
			if built_clips.has("idle") and not built_clips.has("respawn"):
				built_clips["respawn"] = built_clips["idle"]
			if built_clips.has("walk") and not built_clips.has("run"):
				built_clips["run"] = built_clips["walk"]
			if not built_clips.is_empty():
				def_anim["clips"] = built_clips
				return def_anim

	# 2. Fallback: static 8-directional turntable sprite sheet (<boss_id>.webp)
	var sheet := SHEET_DIR + boss_id + ".webp"
	if not _file_present(sheet):
		return fallback
	var definition := fallback.duplicate()
	definition["cell"] = CELL
	definition["boss_motion"] = true
	definition["boss_id"] = boss_id
	definition["origin"] = [0.5, 0.8195]
	var original_clips: Dictionary = fallback.get("clips", {})
	var clips := {}
	for clip_name: String in original_clips:
		var original: Dictionary = original_clips[clip_name]
		var original_directions: Dictionary = original.get("directions", {})
		var frames := {}
		for index in range(DIRECTIONS.size()):
			var facing: String = DIRECTIONS[index]
			var rect := [(index % 4) * CELL, (index >> 2) * CELL, CELL, CELL, 0, 0, 0, 0]
			var original_frames: Array = original_directions.get(facing, original_directions.get("down", []))
			var still_frames := []
			still_frames.resize(maxi(1, original_frames.size()))
			still_frames.fill(rect)
			frames[facing] = still_frames
		clips[clip_name] = {"sheet": sheet, "directions": frames, "fps": original.get("fps", 12.0), "loop": original.get("loop", true)}
	definition["clips"] = clips
	return definition
