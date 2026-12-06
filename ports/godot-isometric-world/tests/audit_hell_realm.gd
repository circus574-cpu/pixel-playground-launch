extends SceneTree
## Headless Godot 4.6.3 verification suite for Piekielny Wymiar ("hell-realm").
## Verifies password gate ("hell"), 3x Pyra scale (12288x12288), 42 geysers, 18 Warrior Arenas,
## 102 walkable anchors, off-planet map/atlas/minimap state, and Return Portal back to Superior.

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
	var scene: PackedScene = load("res://world.tscn")
	_check(scene != null, "world.tscn loads cleanly")
	if scene == null:
		quit(1)
		return
	var w := scene.instantiate()
	w.start_race = "legend"
	w.start_land = "pyra"
	w.start_level = 15
	root.add_child(w)
	await process_frame
	await process_frame

	_check(not w.enter_hell_realm("wrong"), "Wrong portal password rejected")
	_check(w.current_land == "pyra", "Hero remains on Pyra after wrong password")

	_check(w.enter_hell_realm("hell"), "Canonical password 'hell' enters hell-realm")
	_check(w.current_land == "hell-realm", "current_land == 'hell-realm'")
	_check(w.is_hell_realm("hell-realm"), "is_hell_realm('hell-realm') == true")
	_check(absf(float(w.world_size) - 12288.0) < 0.1, "world_size == 12288.0 (3x Pyra)")
	_check(w.hell_geysers.size() == 42, "Exactly 42 volcanic geysers loaded (got %d)" % w.hell_geysers.size())
	_check(w.hell_warrior_spawns.size() == 18, "Exactly 18 prepared Warrior Arenas loaded (got %d)" % w.hell_warrior_spawns.size())
	_check(w.is_walkable(w.hero_pos.x, w.hero_pos.y), "Hero arrival position is walkable")
	_check(w.is_walkable(w.hell_return_portal_pos.x, w.hell_return_portal_pos.y), "Return Portal position is walkable")

	var anchor_ok := 0
	var anchor_total := 0
	for wz_var: Variant in w.hell_warrior_spawns:
		var wz: Dictionary = wz_var
		var ancs: Array = wz.get("anchors", [])
		for a_var: Variant in ancs:
			if a_var is Dictionary:
				anchor_total += 1
				var ax := float((a_var as Dictionary).get("x", 0.0))
				var az := float((a_var as Dictionary).get("z", 0.0))
				if w.is_walkable(ax, az):
					anchor_ok += 1
	_check(anchor_total == 102 and anchor_ok == 102, "All 102/102 Warrior Arena spawn anchors are walkable (%d/%d)" % [anchor_ok, anchor_total])

	# Minimap click opens 3D Dimensional Map (NOT Planet Superior Atlas focused on Pyra!)
	w.open_world_map_on_hero()
	_check(w.map_expanded and not w.atlas_expanded, "Minimap click in hell-realm opens 3D Dimensional Map, not Planet Superior")
	w.toggle_map()

	# Return Portal returns cleanly to Pyra
	w.leave_hell_realm()
	_check(w.current_land == "pyra", "Return Portal returns cleanly to Pyra")
	_check(not w.is_hell_realm(w.current_land), "No longer in hell-realm after return")

	print("HELL_REALM_AUDIT: PASSED=%d FAILED=%d" % [passed, failed])
	quit(0 if failed == 0 else 1)
