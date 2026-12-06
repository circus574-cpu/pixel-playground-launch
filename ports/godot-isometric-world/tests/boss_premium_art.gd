extends SceneTree

const BossAi := preload("res://scripts/boss_ai_iso.gd")
const BossVisuals := preload("res://scripts/boss_visuals.gd")

class TestWorld extends "res://scripts/world.gd":
	func _ready() -> void:
		set_process(false)
		for node: Node in [ocean_skirt, terrain_mesh, ysort, camera, hud, btn_enter_bldg,
				btn_talk_npc, btn_open_treasure, btn_gather, btn_event_interact, combat_toast_lbl, stick_layer]:
			add_child(node)
		load_databases()

var checks := 0
var failures := 0

func expect(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var world := TestWorld.new()
	root.add_child(world)
	var ai := BossAi.new()
	ai.setup(world)
	for land: String in ["pyra", "verdant", "aether", "nexus"]:
		ai.spawn_region_bosses(land)
	expect(world.live_agents.size() == 8, "The world spawns its original eight regional bosses")
	for agent: Dictionary in world.live_agents:
		var actor = agent["node"]
		var definition: Dictionary = actor.definition
		var idle: Dictionary = definition.clips.idle
		expect(str(idle.sheet).begins_with(BossVisuals.SHEET_DIR), "A premium atlas is used by " + str(agent.id))
		expect(actor.is_boss, "The actor retains its boss behavior")
		expect(bool(definition.get("boss_animated_3d", false)), "Full 3D animation manifest loaded for " + str(agent.id))
		for clip_name: String in ["idle", "walk", "attack", "skill", "hit", "death"]:
			expect(definition.clips.has(clip_name), "Clip %s exists for %s" % [clip_name, str(agent.id)])
			expect(actor.ensure_clip(clip_name), "Clip %s builds SpriteFrames for %s" % [clip_name, str(agent.id)])
			for facing: String in BossVisuals.DIRECTIONS:
				var anim_name := clip_name + ":" + facing
				var fcnt: int = actor.sprite.sprite_frames.get_frame_count(anim_name)
				expect(fcnt >= 4, "Multi-frame clip %s (%d frames) for %s" % [anim_name, fcnt, str(agent.id)])
				var frame0 := actor.sprite.sprite_frames.get_frame_texture(anim_name, 0) as AtlasTexture
				var frame1 := actor.sprite.sprite_frames.get_frame_texture(anim_name, 1) as AtlasTexture
				expect(frame0 != null and frame0.atlas != null and frame0.region.size == Vector2(192, 192),
					"Renderable 192x192 atlas frame0 " + str(agent.id) + " " + anim_name)
				expect(frame1 != null and frame1.region.position != frame0.region.position,
					"Distinct frame1 rect " + str(agent.id) + " " + anim_name)
		var template: Dictionary = world.monsters_db[definition.id].actor if world.monsters_db.has(definition.id) else {}
		if not template.is_empty():
			expect(definition.size == template.size, "Retains guardian scale")
		var fallback := {"id": "original"}
		expect(BossVisuals.actor_definition("missing-art", fallback) == fallback, "Missing texture falls back to guardian")
		actor.play_action("attack", "idle", 1.0)
		expect(str(actor.sprite.animation).begins_with("attack:"), "Attacks play dedicated attack clip")
		actor.play_action("skill", "attack", 1.0)
		expect(str(actor.sprite.animation).begins_with("skill:"), "Skills play dedicated skill clip")
	world.free()
	print("Premium boss art — %d/%d checks passed" % [checks - failures, checks])
	quit(1 if failures else 0)
