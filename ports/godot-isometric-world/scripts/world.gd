extends Node2D
## KI Legends — 2D Isometric World, 4 Continents (1024×1024m), Spline Road Network,
## 24 Exp-Zone Combat Clearings, Vivid Water/Lakes/Oceans/Lava, Rich Painted Architecture,
## Blender Geometry Nodes Fortifications, 40 NPCs, 41 Monsters, 10 Fauna Animals & Real 3D Globe.

const ActorScript := preload("res://scripts/actor_view.gd")
const AmbientScript := preload("res://scripts/ambient_fx.gd")
const HellRealmFxScript := preload("res://scripts/hell_realm_fx.gd")
const HellWarriorsAIScript := preload("res://scripts/hell_warriors_ai.gd")
const Map3DScript := preload("res://scripts/map_3d.gd")
const AtlasOverlayScript := preload("res://scripts/atlas_overlay.gd")
const PremiumMinimapScript := preload("res://scripts/premium_minimap.gd")
const WorldAtmosphereScript := preload("res://scripts/world_atmosphere.gd")
const RpgHudScript := preload("res://scripts/rpg_hud.gd")
const LiveLinkScript := preload("res://scripts/live_link.gd")
const LivePeersScript := preload("res://scripts/live_peers.gd")
const LivePanelScript := preload("res://scripts/live_panel.gd")
const GmPanelScript := preload("res://scripts/gm_panel.gd")
const InteriorRoomScript := preload("res://scripts/interior_room.gd")
const LabyrinthRoomScript := preload("res://scripts/labyrinth_room.gd")
const RacialTrialsEngineScript := preload("res://scripts/racial_trials_engine.gd")
const RacialTrialsRoomScript := preload("res://scripts/racial_trials_room.gd")
const DialogueStripScript := preload("res://scripts/dialogue_strip.gd")
const LoadingScreenScript := preload("res://scripts/loading_screen.gd")
const QuestJournalScript := preload("res://scripts/quest_journal.gd")
const GameMenuScript := preload("res://scripts/game_menu.gd")
const ForgedUI := preload("res://scripts/forged_ui.gd")
const CombatVfxScript := preload("res://scripts/combat_vfx.gd")
const StickScript := preload("res://scripts/stick.gd")
const AudioScript := preload("res://scripts/world_audio.gd")
const MapStyle := preload("res://scripts/map_style.gd")
const BossAiScript := preload("res://scripts/boss_ai_iso.gd")
const WorldEventsScript := preload("res://scripts/world_events_iso.gd")
const QuestEngineScript := preload("res://scripts/quest_engine_iso.gd")
const CombatEngine := preload("res://scripts/combat_engine_iso.gd")
const KiLang := preload("res://scripts/ki_lang.gd")

const ISO_W := 5.6
const ISO_D := 2.8
const ISO_H := 3.8
const STEP := 4
const SPEED := 22.0
const RECALL_CHANNEL_S := 2.5
const RECALL_COOLDOWN_S := 45.0
const SPRITE_SCALE := 0.56
const JOYSTICK_DEADZONE_PX := 14.0
const JOYSTICK_MAX_RADIUS_PX := 62.0
const PROP_CHUNK_PX := 640.0

const REGION_ORDER := ["pyra", "verdant", "aether", "nexus"]
const OCEAN_NEIGHBORS := {
	"verdant": {"east": "aether", "west": "aether", "south": "pyra", "north": "pyra"},
	"aether": {"west": "verdant", "east": "verdant", "south": "nexus", "north": "nexus"},
	"pyra": {"east": "nexus", "west": "nexus", "north": "verdant", "south": "verdant"},
	"nexus": {"west": "pyra", "east": "pyra", "north": "aether", "south": "aether"},
}
const REGION_TITLES := {
	"pyra": "Pyra — Twierdza Popiołu i Wulkaniczny Kontynent",
	"verdant": "Verdantia — Zielona Przystań i Szmaragdowa Dolina",
	"aether": "Aetheria — Lodowe Sanktuarium i Śnieżne Szczyty",
	"nexus": "Nexus-9 — Węzeł Świadomości i Obwody Rdzeni",
	"island-1": "Wyspa Pierwszego Echa — Archipelag Poz. 5–8",
	"island-2": "Wyspa Złamanej Pieczęci — Archipelag Poz. 8–12",
	"island-3": "Wyspa Odwróconej Latarki — Archipelag Poz. 11–15",
	"island-4": "Wyspa Czterech Cum — Archipelag Poz. 14–18",
	"island-5": "Wyspa Milczącego Nieba — Archipelag Poz. 18–24",
	"island-6": "Wyspa Ostatniego Tonu — Endgame Poz. 22–40",
	"hell-realm": "Piekielny Wymiar — Mroczne Pustkowie Popiołu i Lawy",
}
const HERO_ACTORS := {
	"pyra": ["pyra.hero", "Ignis (Wojownik Pyry)"],
	"verdant": ["verdant.hero", "Sylvan (Strażnik Verdantii)"],
	"aether": ["aether.hero", "Aurelius (Mędrzec Aetherii)"],
	"nexus": ["nexus.hero", "Cypher-9 (Egzekutor Nexusa)"],
}

var current_land := "pyra"
var region_title := "Pyra — Twierdza Popiołu"
var grid_size := 512
var world_size := 4096.0
var safe_city_radius := 250.0
var capital_center := Vector2(2048.0, 2048.0)
var heights := PackedFloat32Array()
var walkable := PackedByteArray()
var surface_img: Image
var sub_biomes: Array = []
var roads: Array = []
var landmarks: Array = []
var buildings: Array = []
var npcs_data: Array = []
var exp_zones: Array = []
var monsters_data: Array = []
var fauna_data: Array = []
var labyrinths_data: Array = []
var treasures_data: Array = []
var gatherables_data: Array = []
var waystones_data: Array = []
var props: Array = []

var actors_db: Dictionary = {}
var monsters_db: Dictionary = {}
var animals_db: Dictionary = {}
var islands_db: Dictionary = {}
var hell_realm_db: Dictionary = {}
var hell_return_land := "pyra"
var hell_return_portal_pos := Vector2(6116.0, 6162.0)
var near_hell_return_portal := false
var hell_warrior_spawns: Array = []
var hell_strus_packs: Array = []
var hell_geysers: Array = []
var _hell_minimap_tex: Texture2D
var _hell_fx_node: Node2D
var _pending_portal_password := ""
var boss_ai: RefCounted
var hell_warriors_ai: RefCounted
var world_events: RefCounted
var quest_engine: RefCounted
var discovered_islands: Dictionary = {}
var nearest_world_event: Dictionary = {}
var near_island_harbor := false
var btn_event_interact := Button.new()
var _island_surface_tex: Texture2D
var _island_weights_tex: Texture2D

var ocean_skirt := MeshInstance2D.new()
var terrain_mesh := Node2D.new()
var terrain_chunks: Array[Dictionary] = []
var _last_sync_scan_ms := -9999
var _last_sync_scan_pos := Vector2(-9999.0, -9999.0)
var ysort := Node2D.new()
var combat_vfx: Node2D
var hero
var live_agents: Array[Dictionary] = []
var prop_nodes: Array[Node2D] = []
var prop_chunks: Dictionary = {}
var _visible_prop_chunks: Dictionary = {}
var building_occluders: Array[Dictionary] = []
var wind_shader: Shader
var wind_mats: Array[ShaderMaterial] = []
var treasure_nodes: Dictionary = {}
var opened_treasures: Dictionary = {}
var _treasure_pending := {}
var _gather_pending := {}
var gatherable_nodes: Dictionary = {}
var gatherable_cd: Dictionary = {}
var waystone_nodes: Dictionary = {}
var discovered_waystones: Dictionary = {}
var ground_loot: Array[Dictionary] = []
var last_combat_time := -99.0
var recall_channel := 0.0
var recall_cooldown := 0.0
var _cull_accum := 0.0
var _ocean_cross_cd := 0.0
var guide_tour_active := false
var guide_tour_phase := ""
var guide_tour_stops: Array[Dictionary] = []
var guide_tour_idx := 0
var guide_tour_timer := 0.0
var guide_tour_wait_bark_t := 0.0
var guide_tour_agent_idx := -1
var guide_tour_beacon_t := 0.0
var _guide_tour_boot_checked := false
var guide_tour_seen_fn: Callable
var guide_tour_mark_fn: Callable
var _guide_tour_seen_in_session: Dictionary = {}
var camera := Camera2D.new()
var hud := CanvasLayer.new()
var atmosphere: Control
var rpg_hud: Control
var gm_panel: Control
var game_menu: Control
var interior_room: Control
var labyrinth_room: Control
var racial_trials_room: Control
var racial_trials_engine = null
var dialogue_strip: Control
var loading_screen: Control
var quest_journal: Control
var is_booting := false
var btn_enter_bldg := Button.new()
var btn_talk_npc := Button.new()
var btn_open_treasure := Button.new()
var btn_gather := Button.new()
var combat_toast_lbl := Label.new()
var combat_toast_t := 0.0
var premium_minimap: Control
var map_3d: SubViewportContainer
var atlas_overlay: Control
var stick_layer := Control.new()
var shadow_tex: Texture2D

var hero_pos := Vector2(512.0, 512.0)
var target_pos := Vector2(-1.0, -1.0)
var motion := Vector2.ZERO
var map_expanded := false
var atlas_expanded := false
var gm_open := false
var in_interior := false
var in_labyrinth := false
var in_racial_trial := false
var nearest_treasure: Dictionary = {}
var nearest_gatherable: Dictionary = {}
const RACE_TO_LAND := {"legend": "pyra", "planetary": "verdant", "sage": "aether", "android": "nexus"}
var start_race := ""
var hero_race_land := ""
var start_land := "pyra"
var start_level := 0
var start_gold := -1
var start_name := ""
var server_char_id := ""
var server_character: Dictionary = {}
const POSITION_LAYOUT := "superior-isometric-v1"
const LOOT_PICKUP_RADIUS := 16.0
var _position_sent := {}
var _position_pending := false
var _region_load_id := 0

var live_auth_fn: Callable
var live_refresh_fn: Callable
var live_link: Node
var live_peers: Node
var live_panel: Control

var server_action_fn: Callable = Callable()
var gm_access_fn: Callable = Callable()
var _had_gm_access := false
var _gm_ki_preview := false
var server_ping_fn: Callable = Callable()
var last_ping_ms := -1
var _ping_poll_t := 0.0
var _ping_in_flight := false
var initial_music_vol := 0.45
var initial_ambience_vol := 0.55
var initial_sfx_vol := 0.80
var initial_hud_layout: Dictionary = {}
var audio_settings_fn: Callable = Callable()
var hud_layout_changed_fn: Callable = Callable()
var return_to_char_select_fn: Callable = Callable()
var logout_fn: Callable = Callable()
var quit_game_fn: Callable = Callable()
var combo_step := 0
var combo_reset_t := 0.0
var ki_mode_timer := 0.0
var locked_target_id := ""
var dodge_invuln_t := 0.0
var dodge_dash_t := 0.0
var dodge_dash_dir := Vector2.ZERO
var aim_world_dir := Vector2(1.0, 0.0)
var _sim_acc := 0.0
var active_hero_projectiles: Array[Dictionary] = []
var attack_buffer_t := 0.0
var attack_buffer_skill := -1
var attack_buffer_nid := ""
var perfect_dodge_cd := 0.0
var ki_channel_t := 0.0
var ki_channel_ki_rate := 0.0
var ki_channel_hp_rate := 0.0
var android_overheat_t := 0.0
var android_last_shot_t := -99.0
var legend_streak := 0
var planetary_combo := 0
var hero_buffs: Dictionary = {}
var active_circles: Array[Dictionary] = []
var delayed_seals: Array[Dictionary] = []
var audio: Node
var nearest_enterable: Dictionary = {}
var nearest_npc_agent: Dictionary = {}
var active_talk_agent: Dictionary = {}
var gm_speed_mult := 1.0
var gm_noclip := false
var gm_form_active := false
var gm_flying := false
var gm_boost_active := false
var _gm_trail_accum := 0.0
var _gm_last_trail_pos := Vector2.ZERO
const GM_BOOST_MULT := 3.5
var gm_map_teleport_mode := false
var gm_minimap_teleport := false
var zoom_level := 1.15
var move_pointer := -1
var move_origin := Vector2.ZERO
var pinch_pointers: Dictionary = {}
var pinch_distance := 0.0
var _tap_peer_idx := -1
var _tap_peer_start := Vector2.ZERO
var _tap_peer_ms := 0
var tex_cache: Dictionary = {}
var current_exp_idx := 0
var world_time := 0.0
var _was_in_water := false
var camera_shake_t := 0.0
var camera_shake_dur := 0.01
var camera_shake_amp := 0.0
var _hitstop_t := 0.0
var _cam_lookahead := Vector2.ZERO
var _cam_zoom_kick := 0.0
var _cam_zoom_kick_t := 0.0
var _cam_zoom_kick_dur := 0.45
var _footstep_fx_cd := 0.0
var _transition_veil: Control = null
var _transition_t := 0.0
var _transition_dur := 0.52
var _transition_tint := Color(1.0, 0.72, 0.28)
var _transition_title := ""

func trigger_camera_shake(amp: float, dur: float) -> void:
	if amp >= camera_shake_amp or camera_shake_t <= 0.0:
		camera_shake_amp = amp
		camera_shake_dur = maxf(dur, 0.05)
		camera_shake_t = camera_shake_dur

func trigger_hitstop(dur: float = 0.032) -> void:
	_hitstop_t = maxf(_hitstop_t, clampf(dur, 0.012, 0.08))

func trigger_camera_zoom_pulse(kick: float = 0.065, dur: float = 0.48) -> void:
	_cam_zoom_kick = maxf(_cam_zoom_kick, clampf(kick, 0.01, 0.14))
	_cam_zoom_kick_dur = maxf(dur, 0.15)
	_cam_zoom_kick_t = _cam_zoom_kick_dur

func _biome_tint(land_k: String = "") -> Color:
	var raw_k := land_k if not land_k.is_empty() else current_land
	if raw_k == "hell-realm":
		return Color(0.96, 0.18, 0.22)
	var lk := get_theme_land(raw_k)
	match lk:
		"verdant": return Color(0.32, 0.96, 0.56)
		"aether": return Color(0.56, 0.88, 1.0)
		"nexus": return Color(0.18, 0.96, 1.0)
		_: return Color(1.0, 0.62, 0.22)

func trigger_scene_transition(title_txt: String = "", tint: Color = Color(0, 0, 0, 0), dur: float = 0.52) -> void:
	if is_booting:
		return
	_transition_title = title_txt
	_transition_tint = tint if tint.a > 0.05 else _biome_tint()
	_transition_dur = maxf(dur, 0.24)
	_transition_t = _transition_dur
	if _transition_veil != null:
		_transition_veil.visible = true
		_transition_veil.queue_redraw()

func _draw_transition_veil() -> void:
	if _transition_veil == null or _transition_t <= 0.0:
		return
	var s := _transition_veil.size
	if s.x < 10.0 or s.y < 10.0:
		return
	var p := clampf(_transition_t / maxf(_transition_dur, 0.05), 0.0, 1.0)
	# Fast veil flash-in then silky Ki-portal dissolve out
	var veil_a := sin(p * PI) * 0.72 if p > 0.5 else (p * 2.0) * (p * 2.0) * 0.72
	_transition_veil.draw_rect(Rect2(Vector2.ZERO, s), Color(0.02, 0.025, 0.045, veil_a))
	var center := s * 0.5
	var max_r := s.length() * 0.42
	var r_now := lerpf(max_r, 36.0, p)
	_transition_veil.draw_arc(center, r_now, 0.0, TAU, 56, Color(_transition_tint.r, _transition_tint.g, _transition_tint.b, veil_a * 0.78), 3.0, true)
	_transition_veil.draw_arc(center, r_now * 0.82, 0.0, TAU, 48, Color(1.0, 0.96, 0.84, veil_a * 0.48), 1.6, true)
	if not _transition_title.is_empty() and veil_a > 0.08:
		var f := MapStyle.font()
		var tw := f.get_string_size(_transition_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		var tp := Vector2((s.x - tw) * 0.5, s.y * 0.5 + 8.0)
		_transition_veil.draw_string_outline(f, tp, _transition_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 6, Color(0.02, 0.02, 0.04, minf(1.0, veil_a * 1.4)))
		_transition_veil.draw_string(f, tp, _transition_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1.0, 0.94, 0.76, minf(1.0, veil_a * 1.45)))

func _stop_lingering_loading_audio() -> void:
	var root := get_tree().root if get_tree() != null else null
	if root == null:
		return
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		if nd is AudioStreamPlayer and (audio == null or not audio.is_ours(nd)):
			var ap := nd as AudioStreamPlayer
			if ap.playing:
				ap.stop()
		for ch in nd.get_children():
			stack.append(ch)

func _ready() -> void:
	audio = AudioScript.new()
	add_child(audio)
	audio.set_volumes(initial_music_vol, initial_sfx_vol, initial_ambience_vol)
	if audio.has_method("attach_ui_tree"):
		audio.attach_ui_tree(self)
	shadow_tex = make_shadow_tex()
	wind_shader = load("res://shaders/wind_sway.gdshader")
	if wind_shader != null:
		for wi in 6:
			var wm := ShaderMaterial.new()
			wm.shader = wind_shader
			wm.set_shader_parameter("sway_speed", 1.35 + float(wi % 3) * 0.24)
			wm.set_shader_parameter("sway_amount", 0.015 + float(wi % 2) * 0.005)
			wm.set_shader_parameter("phase_offset", float(wi) * 1.15)
			wind_mats.append(wm)
	ocean_skirt.z_index = -15
	add_child(ocean_skirt)
	terrain_mesh.z_index = -10
	add_child(terrain_mesh)
	ysort.y_sort_enabled = true
	ysort.z_index = 0
	add_child(ysort)
	combat_vfx = CombatVfxScript.new()
	add_child(combat_vfx)

	camera.enabled = true
	camera.zoom = Vector2(zoom_level, zoom_level)
	add_child(camera)

	add_child(hud)
	loading_screen = LoadingScreenScript.new()
	loading_screen.world = self
	loading_screen.z_index = 200
	hud.add_child(loading_screen)

	var is_qa := ("--qa" in OS.get_cmdline_user_args() or "--qa" in OS.get_cmdline_args())
	if is_qa:
		load_databases()
		build_hud()
		switch_region("pyra")
		call_deferred("_stop_lingering_loading_audio")
		call_deferred("run_qa")
	else:
		is_booting = true
		loading_screen.show_loading("Wczytywanie bazy ras, potworów, zwierząt i 40 NPC…", 0.14, "KI Legends • Planeta Superior")
		audio.play_music("loading")
		call_deferred("_boot_world_async")

func _boot_world_async() -> void:
	await get_tree().process_frame
	load_databases()
	loading_screen.set_stage(0.38, "Budowanie interfejsu HUD, minimapy i Globusa 3D…", "4 kontynenty • 24 malowane wnętrza budynków")
	await get_tree().process_frame
	await get_tree().process_frame
	build_hud()
	var load_title := str(REGION_TITLES.get(start_land, REGION_TITLES["pyra"]))
	loading_screen.set_stage(0.68, "Generowanie terenu, sieci dróg, kamieni szlaku i budynków…", "Kontynent: %s" % load_title)
	await get_tree().process_frame
	await get_tree().process_frame
	hero_race_land = str(RACE_TO_LAND.get(start_race, start_land)) if start_race != "" else start_land
	if rpg_hud != null and rpg_hud.has_method("set_hero_land"):
		rpg_hud.set_hero_land(hero_race_land)
	switch_region(start_land)
	if not server_character.is_empty():
		apply_server_character(server_character)
		restore_server_position()
	elif rpg_hud != null:
		if start_name != "":
			rpg_hud.hero_custom_name = start_name
		if start_level > 0:
			rpg_hud.hero_level = start_level
			rpg_hud.recalc_stats(false)
		if start_gold >= 0:
			rpg_hud.hero_gold = start_gold
	loading_screen.set_stage(0.92, "Kalibracja kamery, dialogów NPC i obiektów świata…", "Synchronizacja gotowa")
	call_deferred("_stop_lingering_loading_audio")
	await get_tree().process_frame
	await get_tree().process_frame
	is_booting = false
	_start_live_presence()
	loading_screen.finish_loading()

func _start_live_presence() -> void:
	if not is_server_authoritative() or not live_auth_fn.is_valid():
		return
	live_link = LiveLinkScript.new()
	live_link.auth = live_auth_fn
	live_link.refresh_auth = live_refresh_fn
	live_link.payload = _live_snapshot
	live_link.character_id = server_char_id
	live_peers = LivePeersScript.new()
	live_peers.world = self
	live_panel = LivePanelScript.new()
	live_panel.world = self
	live_panel.link = live_link
	live_panel.z_index = 42
	hud.add_child(live_panel)
	add_child(live_peers)
	live_link.peers_received.connect(func(frame: Dictionary) -> void:
		live_peers.accept(frame)
		live_panel.update_online(int(frame.get("online", 0)), int(frame.get("power", 0)))
		_refresh_hero_nameplate()
	)
	live_link.chat_received.connect(func(frame: Dictionary) -> void:
		live_panel.add_line(frame)
		if frame.get("scope") == "local":
			if str(frame.get("id", "")) == str(live_link.peer_id) and hero != null and not in_interior and not in_labyrinth:
				hero.show_bubble(str(frame.get("text", "")), 4.0)
			else:
				live_peers.show_bubble(frame)
	)
	live_link.profile_received.connect(func(frame: Dictionary) -> void:
		if not in_interior and not in_labyrinth:
			live_panel.show_profile(frame)
	)
	live_link.friends_received.connect(func(frame: Dictionary) -> void:
		live_panel.apply_friends(frame)
		var acc: Variant = frame.get("accepted", [])
		if acc is Array:
			live_peers.set_friends(acc as Array)
	)
	live_link.friend_invite_received.connect(func(frame: Dictionary) -> void:
		var from_nick := str(frame.get("fromNick", "Gracz"))
		var from_acc := str(frame.get("fromAccountId", from_nick))
		live_panel.show_invite_banner("friend", from_acc, "Zaproszenie do znajomych od %s" % from_nick)
	)
	live_link.party_received.connect(func(frame: Dictionary) -> void:
		live_panel.apply_party(frame)
	)
	live_link.party_invite_received.connect(func(frame: Dictionary) -> void:
		var from_nick := str(frame.get("fromNick", "Gracz"))
		var pid := str(frame.get("partyId", ""))
		live_panel.show_invite_banner("party", pid, "Zaproszenie do drużyny od %s" % from_nick)
	)
	live_link.guild_received.connect(func(frame: Dictionary) -> void:
		live_panel.apply_guild(frame)
		_refresh_hero_nameplate()
	)
	live_link.guild_invite_received.connect(func(frame: Dictionary) -> void:
		var from_nick := str(frame.get("fromNick", "Gracz"))
		var gid := str(frame.get("guildId", ""))
		var gname := str(frame.get("guildName", "Gildia"))
		var gtag := str(frame.get("guildTag", ""))
		live_panel.show_invite_banner("guild", gid, "%s zaprasza do gildii <%s> %s" % [from_nick, gtag, gname])
	)
	live_link.system_received.connect(func(frame: Dictionary) -> void:
		var msg := str(frame.get("text", "")).strip_edges()
		if not msg.is_empty():
			live_panel.add_system_line(msg)
			show_combat_toast("★ OGŁOSZENIE: %s" % msg, Color(1.0, 0.86, 0.34))
	)
	live_link.status_changed.connect(func(connected: bool, message: String) -> void:
		live_panel.set_status(connected, message)
		_refresh_hero_nameplate()
		if not connected:
			live_peers.clear()
		elif live_link.has_method("send_ping"):
			live_link.send_ping()
	)
	if live_link.has_signal("ping_received"):
		live_link.ping_received.connect(func(rtt_ms: int) -> void:
			last_ping_ms = maxi(1, rtt_ms)
		)
	add_child(live_link)

func _refresh_hero_nameplate() -> void:
	if hero == null or not is_instance_valid(hero):
		return
	var actor_land := hero_race_land if hero_race_land != "" else current_land
	var h_info: Array = HERO_ACTORS.get(actor_land, ["pyra.hero", "Ignis"])
	var base_name: String = start_name if start_name != "" else str(h_info[1])
	if rpg_hud != null and not str(rpg_hud.hero_custom_name).is_empty():
		base_name = str(rpg_hud.hero_custom_name)
	if gm_form_active and can_use_gm():
		base_name = "✦ [GM] %s" % base_name
	var gtag := str(live_link.guild_tag) if live_link != null else ""
	var desired := ("%s\n<%s>" % [base_name, gtag]) if not gtag.is_empty() else base_name
	if hero.label.text != desired:
		hero.label.text = desired
		var dy: float = float(hero.display.y) if hero.get("display") is Vector2 else 110.0
		var base_y := -dy - (54.0 if not gtag.is_empty() else 36.0)
		hero._base_label_y = base_y
		var lift: float = float(hero.get_gm_lift_px()) if hero.has_method("get_gm_lift_px") else 0.0
		hero.label.position = Vector2(-260, base_y - lift)

func _live_snapshot() -> Dictionary:
	var facing := 2
	var pose := "idle"
	var action := 0
	if hero != null:
		facing = maxi(0, ActorScript.DIRECTIONS.find(hero.direction))
		pose = str(hero.state)
		var until: float = hero.one_shot_until
		if Time.get_ticks_msec() / 1000.0 < until:
			pose = str(hero.one_shot_clip)
			action = int(round(until * 1000.0))
	var gm_on := gm_form_active and can_use_gm()
	return {
		"land": current_land,
		"x": hero_pos.x,
		"y": hero_pos.y,
		"facing": facing,
		"pose": pose,
		"action": action,
		"ki": ki_mode_timer > 0.0,
		"gm": gm_on,
		"fly": gm_on and gm_flying,
		"boost": gm_on and gm_boost_active,
		"visible": not in_interior and not in_labyrinth and not is_booting,
	}

func _exit_tree() -> void:
	tex_cache.clear()
	ActorScript.sheet_cache.clear()
	AmbientScript.soft_texture = null
	CombatVfxScript._glow_tex = null
	ForgedUI._tex_cache.clear()
	MapStyle.title_font = null
	MapStyle.vignette_texture = null

func load_databases() -> void:
	if FileAccess.file_exists("res://data/actors.json"):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/actors.json"))
		if parsed is Dictionary:
			actors_db = parsed
	if FileAccess.file_exists("res://data/monsters.json"):
		var parsed_m: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/monsters.json"))
		if parsed_m is Dictionary:
			monsters_db = (parsed_m as Dictionary).get("monsters", {})
	if FileAccess.file_exists("res://data/animals.json"):
		var parsed_a: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/animals.json"))
		if parsed_a is Dictionary:
			animals_db = (parsed_a as Dictionary).get("animals", {})
	islands_db.clear()
	if FileAccess.file_exists("res://data/islands.json"):
		var parsed_i: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/islands.json"))
		if parsed_i is Dictionary:
			for isl: Variant in (parsed_i as Dictionary).get("islands", []):
				if isl is Dictionary:
					var id_k := str((isl as Dictionary).get("id", ""))
					if not id_k.is_empty():
						islands_db[id_k] = isl as Dictionary
	hell_realm_db.clear()
	if FileAccess.file_exists("res://data/hell_realm.json"):
		var parsed_h: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/hell_realm.json"))
		if parsed_h is Dictionary:
			hell_realm_db = parsed_h as Dictionary
	if boss_ai == null:
		boss_ai = BossAiScript.new()
		boss_ai.setup(self)
	if world_events == null:
		world_events = WorldEventsScript.new()
		world_events.setup(self)
	if quest_engine == null:
		quest_engine = QuestEngineScript.new()
		quest_engine.setup(self)
	if racial_trials_engine == null:
		racial_trials_engine = RacialTrialsEngineScript.new()

func is_island_land(land: String) -> bool:
	return land.begins_with("island-") and islands_db.has(land)

func is_hell_realm(land: String) -> bool:
	return land == "hell-realm"

func get_theme_land(land: String) -> String:
	if is_hell_realm(land):
		return "pyra"
	if is_island_land(land):
		return str((islands_db[land] as Dictionary).get("theme", "verdant"))
	return land

func is_server_authoritative() -> bool:
	return server_char_id != "" and server_action_fn.is_valid()

func apply_server_character(ch: Dictionary) -> void:
	if ch.is_empty():
		return
	server_character = ch.duplicate(true)
	if rpg_hud != null and rpg_hud.has_method("apply_server_character"):
		rpg_hud.apply_server_character(ch)
	var st: Dictionary = ch.get("state", {})
	if racial_trials_engine == null:
		racial_trials_engine = RacialTrialsEngineScript.new()
	var ch_race := str(ch.get("race", start_race))
	if not ch_race.is_empty():
		racial_trials_engine.apply_server_state(st.get("racialTrials", {}), ch_race)
	if interior_room != null and interior_room.has_method("apply_server_bank"):
		interior_room.apply_server_bank(st)
	if dialogue_strip != null and dialogue_strip.has_method("apply_server_quests"):
		dialogue_strip.apply_server_quests(st)
	if quest_engine != null:
		quest_engine.apply_server_state(st)
		quest_engine._refresh_npc_markers()
	if world_events != null:
		world_events.apply_server_state(st)
	if quest_journal != null and quest_journal.has_method("apply_server_goals") and ch.has("goals") and ch["goals"] is Array:
		quest_journal.apply_server_goals(ch["goals"] as Array)
	var prog: Dictionary = st.get("progress", {}) if st.get("progress") is Dictionary else {}
	var opened_arr = prog.get("openedTreasures", [])
	if opened_arr is Array:
		for tid in opened_arr:
			opened_treasures[str(tid)] = true
		_refresh_treasure_nodes_visibility()
	var disc_ws = prog.get("discoveredWaystones", [])
	if disc_ws is Array:
		for wid in disc_ws:
			discovered_waystones[str(wid)] = true
		_refresh_waystone_nodes()
	var disc_isl = prog.get("discoveredIslands", st.get("discoveredIslands", []))
	if disc_isl is Array:
		for iid in disc_isl:
			discovered_islands[str(iid)] = true

func dispatch_server_action(payload: Dictionary, on_done: Callable = Callable()) -> bool:
	if not is_server_authoritative():
		return false
	server_action_fn.call(server_char_id, payload, func(res: Dictionary) -> void:
		if bool(res.get("ok", false)):
			var ch: Dictionary = res.get("character", {})
			if not ch.is_empty() and str(payload["type"]) != "save_position" and int(ch.get("revision", 0)) >= int(server_character.get("revision", 0)):
				apply_server_character(ch)
			if bool(res.get("teleportCapital", false)):
				teleport_to_capital()
		if on_done.is_valid():
			on_done.call(res)
	)
	return true

func restore_server_position() -> bool:
	var saved: Variant = (server_character.get("state", {}) as Dictionary).get("position")
	if not (saved is Dictionary) or saved.get("layout") != POSITION_LAYOUT or saved.get("land") != current_land:
		return false
	var pos := Vector2(float(saved.get("x", -1.0)), float(saved.get("z", -1.0)))
	if not _can_save_world_point(pos):
		return false
	hero_pos = pos
	target_pos = Vector2(-1.0, -1.0)
	sync_hero(true)
	return true

func _can_save_world_point(pos: Vector2) -> bool:
	return pos.is_finite() and not walkable.is_empty() and is_walkable(pos.x, pos.y)

func save_server_position() -> void:
	if not is_server_authoritative() or is_booting or gm_noclip or gm_flying or _position_pending:
		return
	if str(server_character.get("land", "")) != current_land or not _can_save_world_point(hero_pos):
		return
	# hero_pos stays at the surface entrance while inside a building or labyrinth.
	var point := hero_pos.snapped(Vector2(0.01, 0.01))
	if not _can_save_world_point(point):
		point = hero_pos
	var state: Dictionary = server_character.get("state", {})
	var payload := {
		"type": "save_position",
		"land": current_land,
		"layout": POSITION_LAYOUT,
		"epoch": int(state.get("positionEpoch", 0)),
		"position": {"x": point.x, "z": point.y},
	}
	if payload == _position_sent:
		return
	_position_pending = true
	dispatch_server_action(payload, func(result: Dictionary) -> void:
		_position_pending = false
		if bool(result.get("ok", false)):
			_position_sent = payload
	)

func trigger_server_ping() -> void:
	# Prefer zero-DB, zero-TLS-handshake WebSocket RTT ping on the already-open live_link socket!
	if live_link != null and bool(live_link.get("connected")) and live_link.has_method("send_ping"):
		live_link.send_ping()
		return
	if _ping_in_flight or not server_ping_fn.is_valid():
		return
	_ping_in_flight = true
	var t0 := Time.get_ticks_msec()
	server_ping_fn.call(func(ok: bool, rtt_ms: int = -1) -> void:
		_ping_in_flight = false
		if ok:
			last_ping_ms = rtt_ms if rtt_ms >= 0 else maxi(1, int(Time.get_ticks_msec() - t0))
		else:
			last_ping_ms = -1
	)

func rebuild_hero(land: String) -> void:
	var prev_dir := "down"
	var prev_pos := Vector2.ZERO
	if hero != null and is_instance_valid(hero):
		prev_dir = str(hero.direction)
		prev_pos = hero.position
		hero.queue_free()
	hero = ActorScript.new()
	var actor_land := hero_race_land if hero_race_land != "" else land
	var h_info: Array = HERO_ACTORS.get(actor_land, ["pyra.hero", "Ignis"])
	var use_gm := gm_form_active and can_use_gm() and actors_db.has("gm.hero")
	var h_key: String = "gm.hero" if use_gm else str(h_info[0])
	var h_name: String = start_name if start_name != "" else str(h_info[1])
	if actors_db.has(h_key):
		var h_def: Dictionary = actors_db[h_key]
		hero.setup(h_def, h_name, false, true, "hero")
	hero.ki_race = "gm" if use_gm else _hero_race_key()
	hero.is_gm_avatar = use_gm
	hero.direction = prev_dir
	hero.scale = Vector2(0.45, 0.45)
	if prev_pos != Vector2.ZERO:
		hero.position = prev_pos
	ysort.add_child(hero)
	if use_gm:
		hero.set_gm_flight(gm_flying, true)
		hero.set_gm_boost(gm_boost_active)
	if ki_mode_timer > 0.0:
		hero.set_ki_mode(true, ki_mode_timer)
	_refresh_hero_nameplate()

func surface_color_for(land: String) -> Vector3:
	if is_hell_realm(land):
		return Vector3(1.18, 0.20, 0.04)
	var theme := get_theme_land(land)
	match theme:
		"pyra":
			return Vector3(1.0, 0.28, 0.04)
		"verdant":
			return Vector3(0.10, 0.66, 0.82)
		"aether":
			return Vector3(0.16, 0.82, 0.94)
		"nexus":
			return Vector3(0.08, 0.88, 0.98)
		_:
			return Vector3(1.0, 0.28, 0.04)

func load_tex(path: String) -> Texture2D:
	if tex_cache.has(path):
		return tex_cache[path]
	if FileAccess.file_exists(path):
		var bytes := FileAccess.get_file_as_bytes(path)
		if not bytes.is_empty():
			var img := Image.new()
			var err := img.load_webp_from_buffer(bytes) if path.ends_with(".webp") else (img.load_png_from_buffer(bytes) if path.ends_with(".png") else img.load_jpg_from_buffer(bytes))
			if err == OK:
				var tex := ImageTexture.create_from_image(img)
				tex_cache[path] = tex
				return tex
	if ResourceLoader.exists(path):
		var res := load(path)
		if res is Texture2D:
			tex_cache[path] = res
			return res
	return null

func sea_voyage_fee_for(land: String) -> int:
	if not is_island_land(land):
		return 0
	if discovered_islands.is_empty():
		return 0 # First voyage to the Archipelago is FREE!
	return int((islands_db[land] as Dictionary).get("voyage_cost", 10))

func sea_voyage_to(land: String) -> bool:
	if not REGION_TITLES.has(land):
		return false
	if is_island_land(land):
		var fee := sea_voyage_fee_for(land)
		if not is_server_authoritative() and fee > 0 and rpg_hud != null:
			if int(rpg_hud.hero_gold) < fee:
				show_combat_toast("⛵ Rejs na %s kosztuje %d zł (brak złota)." % [str((islands_db[land] as Dictionary).get("name", land)), fee], Color(1.0, 0.56, 0.36))
				return false
			rpg_hud.hero_gold -= fee
			rpg_hud._refresh_visuals()
		discovered_islands[land] = true
	switch_region(land)
	if is_island_land(land):
		var isl: Dictionary = islands_db[land]
		trigger_scene_transition(str(isl.get("name", land)).to_upper(), _biome_tint(land), 0.58)
		show_combat_toast("⛵ Przypłynąłeś na %s (Poz. %d+)!" % [str(isl.get("name", land)), int(isl.get("recommended_level", 5))], Color(0.36, 0.96, 0.92))
	else:
		trigger_scene_transition(str(REGION_TITLES.get(land, land)).split("—")[0].strip_edges().to_upper(), _biome_tint(land), 0.54)
	return true

func enter_hell_realm(password: String) -> bool:
	var clean_pw := password.strip_edges().to_lower()
	if clean_pw != "hell":
		show_combat_toast("Nieprawidłowe hasło portalu.", Color(1.0, 0.36, 0.34))
		if audio != null:
			audio.sfx("common/no-energy", 0.85, 0.04)
		return false
	if REGION_ORDER.has(current_land):
		hell_return_land = current_land
	elif REGION_ORDER.has(hero_race_land):
		hell_return_land = hero_race_land
	else:
		hell_return_land = "pyra"
	_pending_portal_password = clean_pw
	switch_region("hell-realm")
	trigger_scene_transition("PIEKIELNY WYMIAR", Color(0.95, 0.16, 0.22), 0.72)
	if combat_vfx != null and hero != null and combat_vfx.has_method("spawn_teleport_flash"):
		combat_vfx.spawn_teleport_flash(hero.position, _hero_race_key())
	if audio != null:
		audio.sfx("ui/portal", 0.96, 0.04)
	show_combat_toast("🌀 Przekroczyłeś Portal do Piekielnego Wymiaru (3× Pyra) — porozmawiaj z Kharvenem przy Portalu!", Color(1.0, 0.48, 0.36))
	for ag: Dictionary in live_agents:
		if str(ag.get("id", "")) == "hell_npc_kharven":
			var kh_node = ag.get("node", null)
			if is_instance_valid(kh_node) and kh_node.has_method("show_bubble"):
				kh_node.show_bubble("Witaj w Piekielnym Wymiarze! Podejdź — opowiem Ci o Sanktuarium, Strusiach i Wojownikach!", 6.5)
			break
	return true

func leave_hell_realm() -> void:
	var dest := hell_return_land if REGION_ORDER.has(hell_return_land) else (hero_race_land if REGION_ORDER.has(hero_race_land) else "pyra")
	switch_region(dest)
	trigger_scene_transition(str(REGION_TITLES.get(dest, dest)).split("—")[0].strip_edges().to_upper(), _biome_tint(dest), 0.58)
	if combat_vfx != null and hero != null and combat_vfx.has_method("spawn_teleport_flash"):
		combat_vfx.spawn_teleport_flash(hero.position, _hero_race_key())
	if audio != null:
		audio.sfx("ui/portal", 0.92, 0.04)
	show_combat_toast("🌀 Powróciłeś przez Portal na planetę Superior.", Color(0.46, 0.96, 1.0))

func switch_region(land: String) -> void:
	if not REGION_TITLES.has(land):
		return
	_region_load_id += 1
	_clear_transient_combat_state()
	if live_peers != null:
		live_peers.clear()
	current_land = land
	if is_island_land(land):
		discovered_islands[land] = true
	region_title = REGION_TITLES[land]
	var theme_land := get_theme_land(land)
	var is_hell := is_hell_realm(land)
	current_exp_idx = 0
	load_terrain(land)
	rebuild_hero(theme_land)
	build_isometric_mesh()
	build_world_objects_and_actors()
	var spawn := capital_center if is_hell else (capital_center + (Vector2(0.0, 4.0) if is_island_land(land) else Vector2(0.0, 22.0)))
	hero_pos = spawn if is_walkable(spawn.x, spawn.y) else capital_center
	if audio != null:
		audio.play_music("hell-realm" if is_hell else theme_land)
		audio.play_ambience("hell-realm" if is_hell else theme_land, not is_hell)
	if not is_booting and is_server_authoritative():
		var travel_payload := {"type": "travel", "land": land}
		if is_hell and not _pending_portal_password.is_empty():
			travel_payload["portalPassword"] = _pending_portal_password
		_pending_portal_password = ""
		dispatch_server_action(travel_payload)
	else:
		_pending_portal_password = ""
	target_pos = Vector2(-1.0, -1.0)
	if premium_minimap != null:
		if is_hell and _hell_minimap_tex != null and premium_minimap.has_method("set_custom_region_texture"):
			premium_minimap.set_custom_region_texture(_hell_minimap_tex, _island_surface_tex, true)
		else:
			premium_minimap.load_region_texture(theme_land)
	if atmosphere != null:
		atmosphere.set_region("hell-realm" if is_hell else theme_land)
	if rpg_hud != null:
		rpg_hud.set_region(land)
	sync_hero(true)
	if map_3d != null:
		map_3d.rebuild_for_region()
	if atlas_overlay != null:
		atlas_overlay.sync_live_hero()
	guide_tour_active = false
	guide_tour_phase = ""
	guide_tour_agent_idx = -1
	_guide_tour_boot_checked = false

func _load_procedural_island(land: String) -> void:
	var isl: Dictionary = islands_db[land]
	grid_size = int(isl.get("grid_size", 128))
	world_size = float(isl.get("world_size", 512.0))
	var harb_arr: Array = isl.get("safe_harbor", [256.0, 356.0])
	capital_center = Vector2(float(harb_arr[0]), float(harb_arr[1]))
	safe_city_radius = float(isl.get("safe_radius", 72.0))
	var seed_i := int(isl.get("seed", 101))
	var cx := world_size * 0.5
	var cz := world_size * 0.5

	heights = PackedFloat32Array()
	heights.resize(grid_size * grid_size)
	walkable = PackedByteArray()
	walkable.resize(grid_size * grid_size)
	surface_img = Image.create(grid_size, grid_size, false, Image.FORMAT_RGBA8)
	var w_img := Image.create(grid_size, grid_size, false, Image.FORMAT_RGBA8)

	for gz in grid_size:
		var wz := float(gz) * world_size / float(grid_size - 1)
		for gx in grid_size:
			var wx := float(gx) * world_size / float(grid_size - 1)
			var dx := wx - cx
			var dz := wz - cz
			var dist := sqrt(dx * dx + dz * dz)
			var ang := atan2(dz, dx)
			var coast_r := 198.0 + sin(ang * 3.0 + float(seed_i) * 0.13) * 14.0 + cos(ang * 5.0 - float(seed_i) * 0.09) * 8.0
			var idx := gz * grid_size + gx
			var is_land := dist <= coast_r - 12.0
			walkable[idx] = 1 if is_land else 0
			var h := -4.2
			var is_road := false
			if dist < coast_r:
				var edge_t := clampf((coast_r - dist) / 38.0, 0.0, 1.0)
				var hill := (sin(wx * 0.028 + float(seed_i)) * cos(wz * 0.025 - float(seed_i) * 0.4) + 1.0) * 5.5
				var harbor_flat := clampf((Vector2(wx, wz).distance_to(capital_center) - 42.0) / 48.0, 0.0, 1.0)
				h = lerpf(-1.6, 3.2 + hill * harbor_flat, edge_t)
				# Central cobblestone trail from harbor to northern shrine
				if absf(wx - cx) < 16.0 and wz >= 120.0 and wz <= capital_center.y + 12.0:
					is_road = true
					h = lerpf(h, 3.5, 0.65)
			heights[idx] = h
			var water_g := 0.0 if is_land else 1.0
			var road_b := 0.85 if is_road else 0.0
			var is_shore := (dist >= coast_r - 28.0 and is_land)
			surface_img.set_pixel(gx, gz, Color(0.0, water_g, road_b, 1.0))
			var w0 := 0.85 if is_land and not is_road else 0.15
			var w1 := 0.85 if is_road else (0.55 if is_shore else 0.10)
			var w2 := clampf(h / 14.0, 0.0, 0.7)
			w_img.set_pixel(gx, gz, Color(w0, w1, w2, 1.0))

	_island_surface_tex = ImageTexture.create_from_image(surface_img)
	_island_weights_tex = ImageTexture.create_from_image(w_img)

	sub_biomes = [{"name": str(isl.get("name", land)), "x": cx, "z": cz}]
	roads = [{"tier": "main", "pts": [[cx, capital_center.y], [cx, 136.0]]}]
	buildings = []
	npcs_data = []
	exp_zones = [{"name": "%s (Poz. %d+)" % [str(isl.get("name", land)), int(isl.get("recommended_level", 5))], "x": cx, "z": 185.0}]
	monsters_data = []
	fauna_data = []
	labyrinths_data = []
	treasures_data = []
	gatherables_data = []
	waystones_data = []
	gatherable_cd.clear()
	props = []
	landmarks = [{"id": land + "_harbor", "title": "Przystań: " + str(isl.get("name", land)), "x": capital_center.x, "z": capital_center.y}]

	var npc_d: Variant = isl.get("npc", {})
	if npc_d is Dictionary and not (npc_d as Dictionary).is_empty():
		npcs_data.append((npc_d as Dictionary).duplicate(true))
	for m: Variant in isl.get("monsters", []):
		if m is Dictionary:
			monsters_data.append((m as Dictionary).duplicate(true))
	for tr: Variant in isl.get("treasures", []):
		if tr is Dictionary:
			treasures_data.append((tr as Dictionary).duplicate(true))
	for g: Variant in isl.get("gatherables", []):
		if g is Dictionary:
			gatherables_data.append((g as Dictionary).duplicate(true))
	# Deterministic scenic biome props ring around the island
	var prop_list: Array = isl.get("props", [])
	if not prop_list.is_empty():
		for pi in 24:
			var pa := (float(pi) / 24.0) * TAU + float(seed_i) * 0.17
			var pr := 115.0 + float((pi * 37 + seed_i) % 58)
			var px := cx + cos(pa) * pr
			var pz := cz + sin(pa) * pr
			if Vector2(px, pz).distance_to(capital_center) > 54.0 and is_walkable(px, pz):
				props.append({
					"x": px,
					"z": pz,
					"sprite": str(prop_list[pi % prop_list.size()]),
					"kind": "tree",
					"w": 240.0,
					"h": 260.0,
				})

func _load_hell_realm() -> void:
	grid_size = int(hell_realm_db.get("gridSize", hell_realm_db.get("grid_size", 512)))
	world_size = float(hell_realm_db.get("worldSize", hell_realm_db.get("world_size", 12288.0)))
	var arr_d: Dictionary = hell_realm_db.get("arrival", {}) if hell_realm_db.get("arrival") is Dictionary else {}
	capital_center = Vector2(float(arr_d.get("x", 6144.0)), float(arr_d.get("z", 6144.0)))
	safe_city_radius = float(arr_d.get("safeRadius", arr_d.get("safe_radius", 260.0)))
	var rp_raw: Variant = arr_d.get("returnPortal", arr_d.get("return_portal", {}))
	var rp_d: Dictionary = rp_raw as Dictionary if rp_raw is Dictionary else {}
	hell_return_portal_pos = Vector2(float(rp_d.get("x", 6116.0)), float(rp_d.get("z", 6162.0)))

	var cx := world_size * 0.5
	var cz := world_size * 0.5
	var lp_raw: Variant = hell_realm_db.get("lavaPools", hell_realm_db.get("lava_pools", []))
	var lava_pools: Array = lp_raw as Array if lp_raw is Array else []
	if lava_pools.is_empty():
		lava_pools = [
			{"x": 8420.0, "z": 3820.0, "rx": 410.0, "rz": 270.0, "rot": 0.35},
			{"x": 10120.0, "z": 6820.0, "rx": 380.0, "rz": 310.0, "rot": -0.22},
			{"x": 8560.0, "z": 8520.0, "rx": 430.0, "rz": 260.0, "rot": 0.52},
			{"x": 4120.0, "z": 8420.0, "rx": 350.0, "rz": 240.0, "rot": -0.44},
			{"x": 3920.0, "z": 4220.0, "rx": 320.0, "rz": 220.0, "rot": 0.28},
			{"x": 5450.0, "z": 2250.0, "rx": 310.0, "rz": 190.0, "rot": 0.12},
		]

	heights = PackedFloat32Array()
	heights.resize(grid_size * grid_size)
	walkable = PackedByteArray()
	walkable.resize(grid_size * grid_size)
	surface_img = Image.create(grid_size, grid_size, false, Image.FORMAT_RGBA8)
	var w_img := Image.create(grid_size, grid_size, false, Image.FORMAT_RGBA8)
	var mini_sz := 256
	var mini_img := Image.create(mini_sz, mini_sz, false, Image.FORMAT_RGBA8)

	var pool_cos := PackedFloat32Array()
	var pool_sin := PackedFloat32Array()
	var pool_rot := PackedFloat32Array()
	for lp_v in lava_pools:
		var rot := float((lp_v as Dictionary).get("rot", 0.0))
		pool_rot.append(rot)
		pool_cos.append(cos(rot))
		pool_sin.append(sin(rot))

	# Exact 1:1 parity with sampleHellRealmTerrain() in src/game/world/hellRealm.ts
	for gz in grid_size:
		var wz := float(gz) * world_size / float(grid_size - 1)
		var dz := wz - cz
		for gx in grid_size:
			var wx := float(gx) * world_size / float(grid_size - 1)
			var dx := wx - cx
			var dist := sqrt(dx * dx + dz * dz)
			var ang := atan2(dz, dx)
			var rim_r := 5720.0 + sin(ang * 5.0 + 0.7) * 145.0 + cos(ang * 9.0 - 1.2) * 85.0 + sin(ang * 13.0 + 2.1) * 42.0
			var idx := gz * grid_size + gx

			var out_rim := wx < 48.0 or wz < 48.0 or wx > world_size - 48.0 or wz > world_size - 48.0 or dist >= rim_r
			var in_lava := out_rim
			var on_road := false
			var h := -6.0
			if not out_rim:
				var in_sanctuary := dist <= 320.0
				var on_axis_ns := absf(dx - sin(dz * 0.0009) * 180.0) < 64.0 and absf(dz) < 5350.0
				var on_axis_ew := absf(dz - cos(dx * 0.0009) * 180.0) < 64.0 and absf(dx) < 5350.0
				var on_sanc_ring := absf(dist - safe_city_radius) < 44.0
				var on_arena_ring := absf(dist - 2680.0) < 38.0
				on_road = (not in_sanctuary) and (on_axis_ns or on_axis_ew or on_sanc_ring or on_arena_ring)
				if not in_sanctuary and not on_road:
					for pi in lava_pools.size():
						var p: Dictionary = lava_pools[pi]
						var lx := wx - float(p.get("x", 0.0))
						var lz := wz - float(p.get("z", 0.0))
						var prx := maxf(float(p.get("rx", 300.0)), 1.0)
						var prz := maxf(float(p.get("rz", 200.0)), 1.0)
						var rx_r := (lx * pool_cos[pi] - lz * pool_sin[pi]) / prx
						var rz_r := (lx * pool_sin[pi] + lz * pool_cos[pi]) / prz
						var wobble := 1.0 + sin(atan2(rz_r, rx_r) * 4.0 + pool_rot[pi] * 3.0) * 0.12
						if rx_r * rx_r + rz_r * rz_r < wobble * wobble:
							in_lava = true
							break
					if not in_lava and dist > 1520.0 and dist < 5250.0:
						var r1 := absf(dz - (1650.0 + sin(dx * 0.0011) * 520.0)) < 62.0 and dx > 720.0 and dx < 4600.0
						var r2 := absf(dx - (-1980.0 + cos(dz * 0.0012) * 480.0)) < 58.0 and dz > -3400.0 and dz < 3200.0
						if r1 or r2:
							in_lava = true
				if in_lava:
					h = -2.8
				else:
					var edge_fade := clampf((rim_r - dist) / 260.0, 0.0, 1.0)
					var sanc_flat := clampf((dist - 240.0) / 260.0, 0.0, 1.0)
					var undul := (sin(wx * 0.0019 + 0.5) * cos(wz * 0.0017 - 0.3) + 1.0) * 3.8 + sin(wx * 0.0052 - wz * 0.0044) * 1.4
					h = (2.6 + undul * sanc_flat) * edge_fade - 1.2 * (1.0 - edge_fade)
					if on_road:
						h = h * 0.45 + 2.8 * 0.55
			walkable[idx] = 0 if in_lava else 1
			heights[idx] = h
			var lava_r := 1.0 if (in_lava and not out_rim) else 0.0
			var void_g := 1.0 if out_rim else 0.0
			var road_b := 0.88 if ((on_road or dist <= 320.0) and not in_lava) else 0.0
			surface_img.set_pixel(gx, gz, Color(lava_r, void_g, road_b, 1.0))
			var ash_w := clampf(0.55 + 0.35 * sin(wx * 0.0023 + wz * 0.0019), 0.20, 1.0)
			var w0 := ash_w if (not in_lava and not on_road) else 0.14
			var w1 := 0.84 if (on_road or dist <= 320.0) else (0.48 if dist > rim_r - 360.0 else 0.14)
			var w2 := clampf(maxf(h, 0.0) / 14.0, 0.0, 0.78)
			w_img.set_pixel(gx, gz, Color(w0, w1, w2, 1.0))
			if (gx & 1) == 0 and (gz & 1) == 0:
				var mx := mini(gx >> 1, mini_sz - 1)
				var mz := mini(gz >> 1, mini_sz - 1)
				if out_rim:
					# Deep cosmic spacetime void outside the floating dimensional shard!
					mini_img.set_pixel(mx, mz, Color(0.024, 0.008, 0.052, 1.0))
				elif dist > rim_r - 140.0:
					# Fractured glowing crimson-violet edge where the realm tears into spacetime
					mini_img.set_pixel(mx, mz, Color(0.62, 0.14, 0.34, 1.0))
				elif in_lava:
					mini_img.set_pixel(mx, mz, Color(0.98, 0.34, 0.06, 1.0))
				elif absf(dist - safe_city_radius) < 56.0:
					# Luminous violet-gold perimeter marking the 5% Safe Sanctuary around Portal!
					mini_img.set_pixel(mx, mz, Color(0.62, 0.38, 0.92, 1.0))
				elif on_road or dist <= 320.0:
					mini_img.set_pixel(mx, mz, Color(0.48, 0.38, 0.35, 1.0))
				elif dist < safe_city_radius:
					mini_img.set_pixel(mx, mz, Color(0.20, 0.14, 0.24, 1.0))
				else:
					var ash_v := clampf(0.11 + maxf(h, 0.0) * 0.013, 0.08, 0.24)
					mini_img.set_pixel(mx, mz, Color(ash_v * 1.15, ash_v * 0.82, ash_v * 0.88, 1.0))

	_island_surface_tex = ImageTexture.create_from_image(surface_img)
	_island_weights_tex = ImageTexture.create_from_image(w_img)
	_hell_minimap_tex = ImageTexture.create_from_image(mini_img)

	sub_biomes = []
	var sb_raw: Variant = hell_realm_db.get("subBiomes", hell_realm_db.get("sub_biomes", []))
	if sb_raw is Array:
		for sb in (sb_raw as Array):
			if sb is Dictionary:
				sub_biomes.append((sb as Dictionary).duplicate(true))
	if sub_biomes.is_empty():
		sub_biomes = [{"name": "Piekielny Wymiar — Mroczne Pustkowie", "x": cx, "z": cz}]

	# Sampled curved cardinal ash highways + 5% Sanctuary ring road + Inner Arena ring road
	var ns_pts: Array = []
	var ew_pts: Array = []
	for si in range(-26, 27):
		var off := float(si) * 200.0
		ns_pts.append([cx + sin(off * 0.0009) * 180.0, cz + off])
		ew_pts.append([cx + off, cz + cos(off * 0.0009) * 180.0])
	var sanc_ring_pts: Array = []
	var arena_ring_pts: Array = []
	for ri in 49:
		var ra := TAU * float(ri) / 48.0
		sanc_ring_pts.append([cx + cos(ra) * safe_city_radius, cz + sin(ra) * safe_city_radius])
		arena_ring_pts.append([cx + cos(ra) * 2680.0, cz + sin(ra) * 2680.0])
	roads = [
		{"tier": "highway", "pts": ns_pts},
		{"tier": "highway", "pts": ew_pts},
		{"tier": "highway", "pts": sanc_ring_pts},
		{"tier": "trail", "pts": arena_ring_pts},
	]
	buildings = []
	var kh_raw: Variant = hell_realm_db.get("portalNpc", hell_realm_db.get("portal_npc", {}))
	var kh_d: Dictionary = kh_raw as Dictionary if kh_raw is Dictionary else {}
	npcs_data = [{
		"quest_npc_id": str(kh_d.get("id", "hell_npc_kharven")),
		"name": str(kh_d.get("name", "Kharven")),
		"role": str(kh_d.get("role", "Strażnik Szczeliny i Przewodnik Otchłani")),
		"actor_id": str(kh_d.get("actorId", "npc.kharven")),
		"x": float(kh_d.get("x", cx + 26.0)),
		"z": float(kh_d.get("z", cz + 14.0)),
		"patrol_radius": float(kh_d.get("patrolRadius", 14.0)),
		"quest_mark": "!",
	}]
	exp_zones = []
	hell_warrior_spawns = []
	hell_strus_packs = []
	var sp_raw: Variant = hell_realm_db.get("strusPacks", hell_realm_db.get("strus_packs", []))
	if sp_raw is Array:
		for sp_item in (sp_raw as Array):
			if sp_item is Dictionary:
				hell_strus_packs.append((sp_item as Dictionary).duplicate(true))
	var ws_raw: Variant = hell_realm_db.get("warriorSpawns", hell_realm_db.get("warrior_spawn_zones", []))
	if ws_raw is Array:
		for wz_item in (ws_raw as Array):
			if wz_item is Dictionary:
				var wd := (wz_item as Dictionary).duplicate(true)
				hell_warrior_spawns.append(wd)
				var min_lv := int(wd.get("minLevel", wd.get("min_level", 12)))
				var max_lv := int(wd.get("maxLevel", wd.get("max_level", 20)))
				exp_zones.append({
					"id": str(wd.get("id", "")),
					"name": "%s (Poz. %d–%d)" % [str(wd.get("name", "Arena Wojowników")), min_lv, max_lv],
					"x": float(wd.get("x", cx)),
					"z": float(wd.get("z", cz)),
					"radius": float(wd.get("radius", 240.0)),
					"level": min_lv,
					"band": "red",
				})
	hell_geysers = []
	var gy_raw: Variant = hell_realm_db.get("geysers", [])
	if gy_raw is Array:
		for g_item in (gy_raw as Array):
			if g_item is Dictionary:
				hell_geysers.append((g_item as Dictionary).duplicate(true))

	monsters_data = []
	fauna_data = []
	labyrinths_data = []
	treasures_data = []
	gatherables_data = []
	waystones_data = []
	gatherable_cd.clear()
	props = []
	landmarks = [{"id": "hell_return_portal", "title": "Portal Powrotny — Planeta Superior", "x": hell_return_portal_pos.x, "z": hell_return_portal_pos.y}]

	# Rich chunk-culled dark wasteland, fossil, lava-fissure, and obsidian scenery across 12288x12288!
	var wasteland_sprites := [
		["res://assets/biomes/pyra_dragon_ribcage.webp", 330.0, 250.0],
		["res://assets/objects/c3f1e31a-pyra-continent-fissure.webp", 300.0, 175.0],
		["res://assets/objects/61486b9a-pyra-continent-obsidian-spire.webp", 265.0, 345.0],
		["res://assets/biomes/pyra_obsidian_monolith.webp", 225.0, 315.0],
		["res://assets/biomes/pyra_charred_ironwood.webp", 235.0, 275.0],
		["res://assets/biomes/pyra_sulfur_boulders.webp", 225.0, 185.0],
		["res://assets/objects/5aa5d3c0-pyra-continent-rock-arch.webp", 315.0, 275.0],
		["res://assets/library/fortifications/pyra-fort-ruined_wall.webp", 295.0, 245.0],
		["res://assets/objects/3d90558c-pyra-continent-rocks.webp", 215.0, 175.0],
		["res://assets/objects/49b51ecf-pyra-continent-crystals.webp", 195.0, 225.0],
		["res://assets/biomes/pyra_obsidian_bridge_arch.webp", 305.0, 265.0],
		["res://assets/objects/b6d73268-pyra-continent-cliff.webp", 325.0, 285.0],
		["res://assets/library/props/prop_ruined_archway.webp", 280.0, 260.0],
		["res://assets/biomes/pyra_war_totem.webp", 180.0, 250.0],
	]
	var roadside_sprites := [
		["res://assets/biomes/pyra_dragon_ribcage.webp", 310.0, 235.0],
		["res://assets/objects/c3f1e31a-pyra-continent-fissure.webp", 285.0, 165.0],
		["res://assets/objects/61486b9a-pyra-continent-obsidian-spire.webp", 245.0, 325.0],
		["res://assets/biomes/pyra_charred_ironwood.webp", 220.0, 265.0],
		["res://assets/biomes/pyra_sulfur_boulders.webp", 210.0, 170.0],
		["res://assets/biomes/pyra_obsidian_monolith.webp", 215.0, 300.0],
		["res://assets/objects/pyra-street-lantern.webp", 125.0, 210.0],
		["res://assets/library/fortifications/pyra-fort-ruined_wall.webp", 265.0, 220.0],
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 6662026

	var is_clear_of_arenas := func(pvec: Vector2, pad: float) -> bool:
		for wz_c: Dictionary in hell_warrior_spawns:
			if pvec.distance_to(Vector2(float(wz_c.get("x", 0.0)), float(wz_c.get("z", 0.0)))) < pad:
				return false
		return true

	# A) Scenic roadside fossils, glowing fissures, lanterns, spires & charred trees along ALL 4 cardinal ash highways!
	for step_i in range(-54, 55):
		var off := float(step_i) * 94.0
		if absf(off) < 260.0 or absf(off) > 5150.0:
			continue
		for side: float in [-1.0, 1.0]:
			var lat: float = side * rng.randf_range(80.0, 126.0)
			# N-S Ash Highway flank
			var ns_x := cx + sin(off * 0.0009) * 180.0 + lat
			var ns_z := cz + off + rng.randf_range(-18.0, 18.0)
			if is_walkable(ns_x, ns_z) and is_clear_of_arenas.call(Vector2(ns_x, ns_z), 110.0):
				var spec_ns: Array = roadside_sprites[int(abs(step_i * 3 + int(side))) % roadside_sprites.size()]
				var sc_ns := rng.randf_range(0.86, 1.24)
				props.append({
					"x": ns_x, "z": ns_z,
					"sprite": str(spec_ns[0]), "kind": "rock",
					"w": float(spec_ns[1]) * sc_ns, "h": float(spec_ns[2]) * sc_ns,
				})
			# E-W Ash Highway flank
			var ew_x := cx + off + rng.randf_range(-18.0, 18.0)
			var ew_z := cz + cos(off * 0.0009) * 180.0 + lat
			if is_walkable(ew_x, ew_z) and is_clear_of_arenas.call(Vector2(ew_x, ew_z), 110.0):
				var spec_ew: Array = roadside_sprites[int(abs(step_i * 5 + int(side) + 2)) % roadside_sprites.size()]
				var sc_ew := rng.randf_range(0.86, 1.24)
				props.append({
					"x": ew_x, "z": ew_z,
					"sprite": str(spec_ew[0]), "kind": "rock",
					"w": float(spec_ew[1]) * sc_ew, "h": float(spec_ew[2]) * sc_ew,
				})

	# B) Scenic 5% Safe Sanctuary Perimeter Ring (r = 1280m) fossils, monoliths, fissures & ruined walls
	for si in 48:
		var ang := TAU * float(si) / 48.0
		# Leave clean wide openings right at the 4 Cardinal Border Gates!
		var d_card := minf(minf(absf(sin(ang)), absf(cos(ang))), 1.0)
		if d_card < 0.09:
			continue
		var r_off := safe_city_radius + (76.0 if (si % 2 == 0) else -74.0)
		var sx := cx + cos(ang) * r_off
		var sz := cz + sin(ang) * r_off
		if is_walkable(sx, sz):
			var spec_s: Array = roadside_sprites[si % roadside_sprites.size()]
			var sc_s := rng.randf_range(0.92, 1.26)
			props.append({
				"x": sx, "z": sz,
				"sprite": str(spec_s[0]), "kind": "rock",
				"w": float(spec_s[1]) * sc_s, "h": float(spec_s[2]) * sc_s,
			})

	# B2) Dramatic Lava Lake Shoreline Scenery (dragon fossils, obsidian spires, sulfur boulders & glowing fissures along ALL 14 molten lava shores!)
	for lpi in lava_pools.size():
		var lp_d: Dictionary = lava_pools[lpi]
		var lpx := float(lp_d.get("x", 0.0))
		var lpz := float(lp_d.get("z", 0.0))
		var lprx := float(lp_d.get("rx", 220.0))
		var lprz := float(lp_d.get("rz", 160.0))
		var lrot := float(lp_d.get("rot", 0.0))
		var lc := cos(-lrot)
		var ls := sin(-lrot)
		for sh_i in 12:
			var sang := TAU * float(sh_i) / 12.0 + float(lpi) * 0.31
			var ux := cos(sang) * (lprx * 1.24 + 34.0)
			var uz := sin(sang) * (lprz * 1.24 + 34.0)
			var sx := lpx + ux * lc - uz * ls
			var sz := lpz + ux * ls + uz * lc
			if is_walkable(sx, sz) and Vector2(sx, sz).distance_to(capital_center) > 250.0 and is_clear_of_arenas.call(Vector2(sx, sz), 115.0):
				var spec_lp: Array = wasteland_sprites[(lpi * 5 + sh_i) % wasteland_sprites.size()]
				var sc_lp := rng.randf_range(0.88, 1.30)
				props.append({
					"x": sx, "z": sz,
					"sprite": str(spec_lp[0]), "kind": "rock",
					"w": float(spec_lp[1]) * sc_lp, "h": float(spec_lp[2]) * sc_lp,
				})

	# C) Dense Wasteland Scenery (1,150 chunk-culled dragon fossils, fissures, spires, boulders, arches & ironwood)
	var placed := 0
	var attempts := 0
	while placed < 1150 and attempts < 5200:
		attempts += 1
		var ang := rng.randf_range(0.0, TAU)
		var dist := sqrt(rng.randf()) * 5420.0
		var px := cx + cos(ang) * dist
		var pz := cz + sin(ang) * dist
		var pvec := Vector2(px, pz)
		# Keep Portal arrival plaza, road corridors, and warrior arena battle floors unobstructed!
		if pvec.distance_to(capital_center) < 250.0:
			continue
		var dx_c := px - cx
		var dz_c := pz - cz
		if absf(dx_c - sin(dz_c * 0.0009) * 180.0) < 76.0 or absf(dz_c - cos(dx_c * 0.0009) * 180.0) < 76.0:
			continue
		if absf(dist - safe_city_radius) < 56.0:
			continue
		if not is_walkable(px, pz):
			continue
		if not is_clear_of_arenas.call(pvec, 118.0):
			continue
		var spec: Array = wasteland_sprites[placed % wasteland_sprites.size()]
		var sc := rng.randf_range(0.84, 1.38)
		props.append({
			"x": px,
			"z": pz,
			"sprite": str(spec[0]),
			"kind": "rock",
			"w": float(spec[1]) * sc,
			"h": float(spec[2]) * sc,
		})
		placed += 1

func load_terrain(land: String) -> void:
	_island_surface_tex = null
	_island_weights_tex = null
	_hell_minimap_tex = null
	hell_warrior_spawns = []
	hell_strus_packs = []
	hell_geysers = []
	if is_hell_realm(land):
		_load_hell_realm()
		return
	if is_island_land(land):
		_load_procedural_island(land)
		return
	var rdir := "res://regions/" + land
	heights = FileAccess.get_file_as_bytes(rdir + "/height.r32").to_float32_array()
	walkable = FileAccess.get_file_as_bytes(rdir + "/walkable.u8")
	var surf_tex: Texture2D = load_tex(rdir + "/surface.png")
	surface_img = surf_tex.get_image() if surf_tex != null else null

	sub_biomes = []
	roads = []
	buildings = []
	npcs_data = []
	exp_zones = []
	monsters_data = []
	fauna_data = []
	labyrinths_data = []
	treasures_data = []
	gatherables_data = []
	waystones_data = []
	gatherable_cd.clear()
	props = []
	landmarks = []

	var bpath := rdir + "/buildings.json"
	if FileAccess.file_exists(bpath):
		var bdata: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(bpath))
		grid_size = int(bdata.get("grid_size", 512))
		world_size = float(bdata.get("world_size", 1024.0))
		safe_city_radius = float(bdata.get("safe_city_radius", 250.0))
		var half := world_size * 0.5
		var cap_arr: Array = bdata.get("capital_center", [0.0, 0.0])
		if cap_arr.size() >= 2:
			capital_center = Vector2(float(cap_arr[0]) + half, float(cap_arr[1]) + half)
		else:
			capital_center = Vector2(half, half)

		for sb: Dictionary in bdata.get("sub_biomes", []):
			var sbc: Dictionary = sb.duplicate()
			sbc["x"] = float(sb.get("x", 0.0)) + half
			sbc["z"] = float(sb.get("z", 0.0)) + half
			sub_biomes.append(sbc)

		for rd: Dictionary in bdata.get("roads", []):
			var conv_pts: Array = []
			for pt: Array in rd.get("pts", []):
				conv_pts.append([float(pt[0]) + half, float(pt[1]) + half])
			roads.append({"tier": str(rd.get("tier", "footpath")), "pts": conv_pts})

		for b: Dictionary in bdata.get("buildings", []):
			var bc: Dictionary = b.duplicate()
			bc["x"] = float(b.get("x", 0.0)) + half
			bc["z"] = float(b.get("z", 0.0)) + half
			if b.has("entrance"):
				var ent_arr: Array = b.get("entrance", [0.0, 0.0])
				bc["entrance"] = [float(ent_arr[0]) + half, float(ent_arr[1]) + half]
			buildings.append(bc)
			if str(b.get("role", "")) in ["landmark", "hall", "arena", "smithy", "inn", "shop", "depot", "labyrinth"]:
				landmarks.append({"id": str(b.get("id", "")), "title": str(b.get("title", "")), "x": bc["x"], "z": bc["z"]})

		for n: Dictionary in bdata.get("npcs", []):
			var nc: Dictionary = n.duplicate()
			nc["x"] = float(n.get("x", 0.0)) + half
			nc["z"] = float(n.get("z", 0.0)) + half
			npcs_data.append(nc)

		for ez: Dictionary in bdata.get("exp_zones", []):
			var ezc: Dictionary = ez.duplicate()
			ezc["x"] = float(ez.get("x", 0.0)) + half
			ezc["z"] = float(ez.get("z", 0.0)) + half
			exp_zones.append(ezc)

		for m: Dictionary in bdata.get("monsters", []):
			var mc: Dictionary = m.duplicate()
			mc["x"] = float(m.get("x", 0.0)) + half
			mc["z"] = float(m.get("z", 0.0)) + half
			monsters_data.append(mc)

		for fa: Dictionary in bdata.get("fauna", []):
			var fac: Dictionary = fa.duplicate()
			fac["x"] = float(fa.get("x", 0.0)) + half
			fac["z"] = float(fa.get("z", 0.0)) + half
			fauna_data.append(fac)

		for lab: Dictionary in bdata.get("labyrinths", []):
			var lc: Dictionary = lab.duplicate(true)
			lc["x"] = float(lab.get("x", 0.0)) + half
			lc["z"] = float(lab.get("z", 0.0)) + half
			labyrinths_data.append(lc)

		for tr: Dictionary in bdata.get("treasures", []):
			var tc: Dictionary = tr.duplicate(true)
			tc["x"] = float(tr.get("x", 0.0)) + half
			tc["z"] = float(tr.get("z", 0.0)) + half
			treasures_data.append(tc)

		for g: Dictionary in bdata.get("gatherables", []):
			var gc: Dictionary = g.duplicate(true)
			gc["x"] = float(g.get("x", 0.0)) + half
			gc["z"] = float(g.get("z", 0.0)) + half
			gatherables_data.append(gc)

		for ws_item: Dictionary in bdata.get("waystones", []):
			var wsc: Dictionary = ws_item.duplicate(true)
			wsc["x"] = float(ws_item.get("x", 0.0)) + half
			wsc["z"] = float(ws_item.get("z", 0.0)) + half
			waystones_data.append(wsc)

		for p: Dictionary in bdata.get("props", []):
			var pc: Dictionary = p.duplicate()
			pc["x"] = float(p.get("x", 0.0)) + half
			pc["z"] = float(p.get("z", 0.0)) + half
			props.append(pc)
	_sanitize_walkable_grid()

func _set_walkable_disc(wx: float, wz: float, radius_u: float, val: int, keep_roads: bool = false) -> void:
	if walkable.is_empty() or grid_size <= 1 or world_size <= 1.0:
		return
	var scale := float(grid_size - 1) / world_size
	var cx := wx * scale
	var cz := wz * scale
	var rg := radius_u * scale
	var r2 := rg * rg
	var x0 := clampi(int(floor(cx - rg)), 0, grid_size - 1)
	var x1 := clampi(int(ceil(cx + rg)), 0, grid_size - 1)
	var z0 := clampi(int(floor(cz - rg)), 0, grid_size - 1)
	var z1 := clampi(int(ceil(cz + rg)), 0, grid_size - 1)
	var has_surf := keep_roads and surface_img != null and surface_img.get_width() > 1 and surface_img.get_height() > 1
	var sw := surface_img.get_width() - 1 if has_surf else 0
	var sh := surface_img.get_height() - 1 if has_surf else 0
	for gz in range(z0, z1 + 1):
		var dz := float(gz) - cz
		var row := gz * grid_size
		var sz := clampi(int(round(float(gz) / float(grid_size - 1) * float(sh))), 0, sh) if has_surf else 0
		for gx in range(x0, x1 + 1):
			var dx := float(gx) - cx
			if dx * dx + dz * dz <= r2:
				if has_surf:
					var sx := clampi(int(round(float(gx) / float(grid_size - 1) * float(sw))), 0, sw)
					if surface_img.get_pixel(sx, sz).b > 0.22:
						continue
				walkable[row + gx] = val

func _sanitize_walkable_grid() -> void:
	# Rebuilds dry-land walkability from real terrain (surface.png water/road channels + height.r32 + current buildings.json)
	# so legacy ghost collision blobs baked into walkable.u8 can NEVER create invisible walls on open ground or roads.
	if walkable.size() != grid_size * grid_size or heights.size() != grid_size * grid_size or surface_img == null:
		return
	var sw := surface_img.get_width()
	var sh := surface_img.get_height()
	if sw <= 1 or sh <= 1:
		return
	var inv_g := 1.0 / float(grid_size - 1)
	for gz in grid_size:
		var sz := clampi(int(round(float(gz) * inv_g * float(sh - 1))), 0, sh - 1)
		var row := gz * grid_size
		for gx in grid_size:
			var sx := clampi(int(round(float(gx) * inv_g * float(sw - 1))), 0, sw - 1)
			var col := surface_img.get_pixel(sx, sz)
			var idx := row + gx
			if col.b > 0.22:
				# Painted roads & bridges are always walkable
				walkable[idx] = 255
			elif col.g > 0.28 or heights[idx] <= 1.2:
				# Ocean, rivers, lava lakes & submerged coastline remain blocked
				walkable[idx] = 0
			else:
				# Open dry ground is always walkable (eliminates 100% of ghost invisible walls!)
				walkable[idx] = 255
	# Stamp tight conservative inner footprints ONLY for actual visible solid buildings (never covering roads!)
	const SOLID_RADII := {
		"landmark": 14.0,
		"hall": 14.0,
		"arena": 14.0,
		"inn": 11.0,
		"smithy": 11.0,
		"shop": 11.0,
		"depot": 11.0,
		"house": 9.5,
		"tower": 9.5,
	}
	for b: Dictionary in buildings:
		var role := str(b.get("role", ""))
		if SOLID_RADII.has(role):
			_set_walkable_disc(float(b.get("x", 0.0)), float(b.get("z", 0.0)), float(SOLID_RADII[role]), 0, true)
	# Guarantee unobstructed approach around bridges, capital plaza, entrances, NPCs, waystones, labyrinths & loot
	_set_walkable_disc(capital_center.x, capital_center.y, 38.0, 255, false)
	for b: Dictionary in buildings:
		var role := str(b.get("role", ""))
		if role == "bridge":
			_set_walkable_disc(float(b.get("x", 0.0)), float(b.get("z", 0.0)), 44.0, 255, false)
		elif role == "gate" or role == "labyrinth":
			_set_walkable_disc(float(b.get("x", 0.0)), float(b.get("z", 0.0)), 24.0, 255, false)
		if b.has("entrance"):
			var ent: Array = b.get("entrance", [])
			if ent.size() >= 2:
				_set_walkable_disc(float(ent[0]), float(ent[1]), 24.0, 255, false)
	# Guarantee every road polyline (including bridge approaches, canals & low troughs) is continuously walkable
	for rd: Dictionary in roads:
		var pts: Array = rd.get("pts", [])
		for pi in range(pts.size() - 1):
			var p0: Array = pts[pi]
			var p1: Array = pts[pi + 1]
			if p0.size() < 2 or p1.size() < 2:
				continue
			var x0 := float(p0[0])
			var z0 := float(p0[1])
			var x1 := float(p1[0])
			var z1 := float(p1[1])
			var seg_len := Vector2(x1 - x0, z1 - z0).length()
			var steps := maxi(1, int(ceil(seg_len / 7.0)))
			for si in range(steps + 1):
				var t := float(si) / float(steps)
				_set_walkable_disc(lerpf(x0, x1, t), lerpf(z0, z1, t), 12.0, 255, false)
	for n: Dictionary in npcs_data:
		_set_walkable_disc(float(n.get("x", 0.0)), float(n.get("z", 0.0)), 18.0, 255, false)
	for ws_item: Dictionary in waystones_data:
		_set_walkable_disc(float(ws_item.get("x", 0.0)), float(ws_item.get("z", 0.0)), 20.0, 255, false)
	for lab: Dictionary in labyrinths_data:
		_set_walkable_disc(float(lab.get("x", 0.0)), float(lab.get("z", 0.0)), 24.0, 255, false)
	for tr: Dictionary in treasures_data:
		_set_walkable_disc(float(tr.get("x", 0.0)), float(tr.get("z", 0.0)), 18.0, 255, false)
	for g: Dictionary in gatherables_data:
		_set_walkable_disc(float(g.get("x", 0.0)), float(g.get("z", 0.0)), 16.0, 255, false)

func iso(x: float, z: float, h: float) -> Vector2:
	return Vector2((x - z) * ISO_W, (x + z) * ISO_D - h * ISO_H)

func unproject(screen: Vector2, h: float) -> Vector2:
	var sy := screen.y + h * ISO_H
	var a := screen.x / ISO_W
	var b := sy / ISO_D
	return Vector2((a + b) * 0.5, (b - a) * 0.5)

func screen_to_ground(screen: Vector2) -> Vector2:
	var h := height_at(hero_pos.x, hero_pos.y)
	var p := unproject(screen, h)
	for _i in 4:
		h = height_at(p.x, p.y)
		p = unproject(screen, h)
	return p

func grid_index(gx: int, gz: int) -> int:
	return clampi(gz, 0, grid_size - 1) * grid_size + clampi(gx, 0, grid_size - 1)

func height_at(x: float, z: float) -> float:
	if heights.is_empty():
		return 0.0
	var fx := clampf(x / world_size * float(grid_size - 1), 0.0, float(grid_size - 1))
	var fz := clampf(z / world_size * float(grid_size - 1), 0.0, float(grid_size - 1))
	var x0 := int(floor(fx))
	var z0 := int(floor(fz))
	var x1 := mini(grid_size - 1, x0 + 1)
	var z1 := mini(grid_size - 1, z0 + 1)
	var tx := fx - float(x0)
	var tz := fz - float(z0)
	var h0 := lerpf(heights[grid_index(x0, z0)], heights[grid_index(x1, z0)], tx)
	var h1 := lerpf(heights[grid_index(x0, z1)], heights[grid_index(x1, z1)], tx)
	return lerpf(h0, h1, tz)

func is_walkable(x: float, z: float) -> bool:
	if walkable.is_empty():
		return true
	if x < 12.0 or z < 12.0 or x > world_size - 12.0 or z > world_size - 12.0:
		return false
	var gx := int(round(x / world_size * float(grid_size - 1)))
	var gz := int(round(z / world_size * float(grid_size - 1)))
	return walkable[grid_index(gx, gz)] > 0

func is_on_road(x: float, z: float) -> bool:
	if surface_img == null:
		return false
	var sw := surface_img.get_width()
	var sh := surface_img.get_height()
	if sw <= 1 or sh <= 1:
		return false
	var gx := clampi(int(round(x / world_size * float(sw - 1))), 0, sw - 1)
	var gz := clampi(int(round(z / world_size * float(sh - 1))), 0, sh - 1)
	return surface_img.get_pixel(gx, gz).b > 0.24

func is_in_water(x: float, z: float) -> bool:
	if surface_img == null:
		return false
	var sw := surface_img.get_width()
	var sh := surface_img.get_height()
	if sw <= 1 or sh <= 1:
		return false
	var gx := clampi(int(round(x / world_size * float(sw - 1))), 0, sw - 1)
	var gz := clampi(int(round(z / world_size * float(sh - 1))), 0, sh - 1)
	return surface_img.get_pixel(gx, gz).g > 0.28

func vertex_color(gx: int, gz: int) -> Color:
	var hx := heights[grid_index(gx + 2, gz)] - heights[grid_index(gx - 2, gz)]
	var hz := heights[grid_index(gx, gz + 2)] - heights[grid_index(gx, gz - 2)]
	var normal := Vector3(-hx, 3.6, -hz).normalized()
	var sun := Vector3(-0.55, 0.74, -0.38).normalized()
	var shade := clampf(0.54 + 0.56 * normal.dot(sun), 0.34, 1.15)
	if is_hell_realm(current_land):
		return Color(shade * 0.80, shade * 0.64, shade * 0.66, 1.0)
	return Color(shade, shade * 0.98, shade * 0.95, 1.0)

func _emit_ocean_quad(ost: SurfaceTool, x0: float, z0: float, x1: float, z1: float, edge_h: float) -> void:
	var ws := maxf(world_size, 1.0)
	var o00 := {"pos": iso(x0, z0, edge_h), "uv": Vector2(x0 / ws, z0 / ws), "color": Color.WHITE}
	var o10 := {"pos": iso(x1, z0, edge_h), "uv": Vector2(x1 / ws, z0 / ws), "color": Color.WHITE}
	var o11 := {"pos": iso(x1, z1, edge_h), "uv": Vector2(x1 / ws, z1 / ws), "color": Color.WHITE}
	var o01 := {"pos": iso(x0, z1, edge_h), "uv": Vector2(x0 / ws, z1 / ws), "color": Color.WHITE}
	emit_tri(ost, o00, o10, o11)
	emit_tri(ost, o00, o11, o01)

func build_isometric_mesh() -> void:
	for child in terrain_mesh.get_children():
		child.queue_free()
	terrain_chunks.clear()

	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/terrain.gdshader")
	var theme_land := get_theme_land(current_land)
	var rdir := "res://regions/" + theme_land
	for i in 4:
		var t_png := load_tex("%s/mat_%d.png" % [rdir, i])
		var t_webp := load_tex("%s/mat_%d.webp" % [rdir, i])
		mat.set_shader_parameter("mat_%d_tex" % i, t_png if t_png != null else t_webp)
	var wtex := load_tex("%s/water.png" % rdir)
	mat.set_shader_parameter("water_tex", wtex)
	if (is_island_land(current_land) or is_hell_realm(current_land)) and _island_surface_tex != null and _island_weights_tex != null:
		mat.set_shader_parameter("weights_tex", _island_weights_tex)
		mat.set_shader_parameter("surface_tex", _island_surface_tex)
		mat.set_shader_parameter("map_art_tex", _hell_minimap_tex if (is_hell_realm(current_land) and _hell_minimap_tex != null) else load_tex("%s/map_art.png" % rdir))
	else:
		var weights_path := "%s/weights.png" % rdir
		if FileAccess.file_exists(weights_path):
			mat.set_shader_parameter("weights_tex", load_tex(weights_path))
		mat.set_shader_parameter("surface_tex", load_tex("%s/surface.png" % rdir))
		mat.set_shader_parameter("map_art_tex", load_tex("%s/map_art.png" % rdir))
	mat.set_shader_parameter("surface_color", surface_color_for(current_land))
	var ws_s := maxf(world_size / 1024.0, 0.5)
	var uv_sc := 88.0 * ws_s
	mat.set_shader_parameter("uv_scale", uv_sc)
	mat.set_shader_parameter("world_scale", ws_s)
	mat.set_shader_parameter("is_hell", 1.0 if is_hell_realm(current_land) else 0.0)
	mat.set_shader_parameter("map_tint_strength", 0.28 if is_hell_realm(current_land) else 0.56)

	# Spatial indexed terrain chunks: 16x16 for huge dimensions (12288m), 8x8 for continents!
	var chunk_grid := 16 if world_size > 6000.0 else 8
	var max_g := grid_size - 1
	var chunk_step := maxi(STEP, int(ceil(float(max_g) / float(chunk_grid) / float(STEP))) * STEP)
	for cz in range(0, max_g, chunk_step):
		var gz_end := mini(max_g, cz + chunk_step)
		for cx in range(0, max_g, chunk_step):
			var gx_end := mini(max_g, cx + chunk_step)
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var min_p := Vector2(1e9, 1e9)
			var max_p := Vector2(-1e9, -1e9)
			var gz := cz
			while gz < gz_end:
				var gz_next := mini(gz + STEP, gz_end)
				var gx := cx
				while gx < gx_end:
					var gx_next := mini(gx + STEP, gx_end)
					var p00 := grid_vertex(gx, gz)
					var p10 := grid_vertex(gx_next, gz)
					var p11 := grid_vertex(gx_next, gz_next)
					var p01 := grid_vertex(gx, gz_next)
					for v_d: Dictionary in [p00, p10, p11, p01]:
						var vp: Vector2 = v_d["pos"]
						min_p.x = minf(min_p.x, vp.x)
						min_p.y = minf(min_p.y, vp.y)
						max_p.x = maxf(max_p.x, vp.x)
						max_p.y = maxf(max_p.y, vp.y)
					emit_tri(st, p00, p10, p11)
					emit_tri(st, p00, p11, p01)
					gx = gx_next
				gz = gz_next
			st.index()
			var mi := MeshInstance2D.new()
			mi.mesh = st.commit()
			mi.material = mat
			mi.visible = false
			terrain_mesh.add_child(mi)
			var bounds := Rect2(min_p - Vector2(64.0, 64.0), (max_p - min_p) + Vector2(128.0, 128.0))
			terrain_chunks.append({"node": mi, "rect": bounds})

	# 4-strip outer ocean frame around the continent ONLY (zero pixels drawn behind land = eliminates 100% hidden ocean overdraw!)
	var edge_h := heights[0] if not heights.is_empty() else -4.2
	var pad := 2600.0
	var ost := SurfaceTool.new()
	ost.begin(Mesh.PRIMITIVE_TRIANGLES)
	_emit_ocean_quad(ost, -pad, -pad, world_size + pad, 0.0, edge_h)
	_emit_ocean_quad(ost, -pad, world_size, world_size + pad, world_size + pad, edge_h)
	_emit_ocean_quad(ost, -pad, 0.0, 0.0, world_size, edge_h)
	_emit_ocean_quad(ost, world_size, 0.0, world_size + pad, world_size, edge_h)
	ocean_skirt.mesh = ost.commit()
	var omat := ShaderMaterial.new()
	omat.shader = load("res://shaders/ocean_skirt.gdshader")
	omat.set_shader_parameter("water_tex", wtex)
	omat.set_shader_parameter("uv_scale", uv_sc)
	omat.set_shader_parameter("world_scale", ws_s)
	ocean_skirt.material = omat
	ocean_skirt.visible = not is_hell_realm(current_land)
	ocean_skirt.modulate = Color.WHITE

func grid_vertex(gx: int, gz: int) -> Dictionary:
	var wx := float(gx) * world_size / float(grid_size - 1)
	var wz := float(gz) * world_size / float(grid_size - 1)
	var h := heights[grid_index(gx, gz)]
	var uv := Vector2(float(gx) / float(grid_size - 1), float(gz) / float(grid_size - 1))
	return {"pos": iso(wx, wz, h), "uv": uv, "color": vertex_color(gx, gz)}

func emit_tri(st: SurfaceTool, a: Dictionary, b: Dictionary, c: Dictionary) -> void:
	for v: Dictionary in [a, b, c]:
		st.set_color(v.color)
		st.set_uv(v.uv)
		st.add_vertex(Vector3(v.pos.x, v.pos.y, 0.0))

func make_shadow_tex() -> Texture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 0.78, 1.0])
	g.colors = PackedColorArray([
		Color(0.0, 0.0, 0.0, 0.82),
		Color(0.0, 0.0, 0.0, 0.52),
		Color(0.0, 0.0, 0.0, 0.16),
		Color(0.0, 0.0, 0.0, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	return tex

func add_contact_shadow(parent: Node2D, w_px: float, alpha: float = 0.38, y_off: float = 4.0) -> void:
	if shadow_tex == null:
		return
	var sh := Sprite2D.new()
	sh.texture = shadow_tex
	sh.z_index = -1
	var sx := clampf((w_px * SPRITE_SCALE) / 64.0 * 0.74, 0.65, 11.5)
	sh.scale = Vector2(sx, sx * 0.44)
	sh.position = Vector2(0.0, y_off)
	sh.modulate = Color(0.02, 0.02, 0.05, alpha)
	parent.add_child(sh)

func make_fitted_sprite(tex_path: String, box_w: float, box_h: float, anchor_y: float = 0.88) -> Sprite2D:
	var sp := Sprite2D.new()
	var tex := load_tex(tex_path)
	if tex != null:
		sp.texture = tex
		sp.centered = false
		var tsize := tex.get_size()
		var fit := minf((box_w * SPRITE_SCALE) / maxf(tsize.x, 1.0), (box_h * SPRITE_SCALE) / maxf(tsize.y, 1.0))
		sp.scale = Vector2(fit, fit)
		sp.offset = -Vector2(0.5, anchor_y) * tsize
	return sp

func build_world_objects_and_actors() -> void:
	live_agents.clear()
	_clear_ground_loot()
	prop_nodes.clear()
	prop_chunks.clear()
	_visible_prop_chunks.clear()
	building_occluders.clear()
	treasure_nodes.clear()
	gatherable_nodes.clear()
	waystone_nodes.clear()
	_last_cull_cam = Vector2(1e9, 1e9)
	for child in ysort.get_children():
		if child != hero:
			child.queue_free()

	var body_f: Font = MapStyle.body_font()

	var register_chunk := func(nd: Node2D, pos: Vector2) -> void:
		nd.visible = false
		var ck := Vector2i(int(floor(pos.x / PROP_CHUNK_PX)), int(floor(pos.y / PROP_CHUNK_PX)))
		if not prop_chunks.has(ck):
			prop_chunks[ck] = []
		(prop_chunks[ck] as Array).append(nd)

	# 1. Painted Architectural Buildings + Labyrinth Portals + Fortifications & Bridges
	for b: Dictionary in buildings:
		var bx := float(b.get("x", 512.0))
		var bz := float(b.get("z", 512.0))
		var bh := height_at(bx, bz)
		var sp_path := str(b.get("sprite", ""))
		var bw := float(b.get("w", 420.0))
		var bh_px := float(b.get("h", 420.0))
		var role := str(b.get("role", "building"))

		var node := Node2D.new()
		var bpos := iso(bx, bz, bh)
		node.position = bpos
		if role == "bridge":
			node.z_index = -2
		else:
			add_contact_shadow(node, bw, 0.42 if role in ["landmark", "labyrinth"] else 0.34, 4.0)
		var sp := make_fitted_sprite(sp_path, bw, bh_px, 0.54 if role == "bridge" else 0.86)
		node.add_child(sp)

		var fx_kind := AmbientScript.kind_for(sp_path)
		if fx_kind != "":
			var fx := AmbientScript.create(fx_kind, Vector2.ZERO, sp_path)
			node.add_child(fx)

		if role in ["landmark", "hall", "arena", "smithy", "inn", "shop", "depot", "gate", "labyrinth"]:
			var lbl := Label.new()
			lbl.text = ("⚔ LABIRYNT: %s (Poz.%d)" % [str(b.get("title", "")), int(b.get("level", 5))]) if role == "labyrinth" else str(b.get("title", ""))
			lbl.position = Vector2(-240, -bh_px * SPRITE_SCALE * 0.82 - 22.0)
			lbl.size = Vector2(480, 30)
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl.add_theme_font_override("font", body_f)
			lbl.add_theme_font_size_override("font_size", 20 if role in ["landmark", "labyrinth"] else 18)
			lbl.add_theme_color_override("font_color", Color(0.96, 0.56, 1.0) if role == "labyrinth" else (Color(1.0, 0.84, 0.38) if role == "landmark" else Color(1.0, 0.94, 0.74)))
			lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.02, 0.96))
			lbl.add_theme_constant_override("outline_size", 7)
			node.add_child(lbl)

		ysort.add_child(node)
		register_chunk.call(node, bpos)
		if role != "bridge":
			building_occluders.append({
				"node": node,
				"pos": bpos,
				"w": bw * SPRITE_SCALE,
				"h": bh_px * SPRITE_SCALE,
				"alpha": 1.0,
			})

	# 2. Diverse Painted Flora, Trees, Flowers, Waterfalls, Rocks, Ruins, Shrines & Biome Landmarks (GPU wind sway + spatial chunk culling)
	for pi in props.size():
		var p: Dictionary = props[pi]
		var px := float(p.get("x", 512.0))
		var pz := float(p.get("z", 512.0))
		var ph := height_at(px, pz)
		var p_path := str(p.get("sprite", ""))
		var p_kind := str(p.get("kind", ""))
		var pw := float(p.get("w", 260.0))
		var ph_px := float(p.get("h", 280.0))

		var pnode := Node2D.new()
		var ppos := iso(px, pz, ph)
		pnode.position = ppos
		add_contact_shadow(pnode, pw, 0.30, 3.0)
		var psp := make_fitted_sprite(p_path, pw, ph_px, 0.88)
		if not wind_mats.is_empty():
			var pl := p_path.to_lower()
			if p_kind in ["tree", "bush"] or "tree" in pl or "pine" in pl or "cypress" in pl or "bush" in pl or "fern" in pl or "sakura" in pl or "flower" in pl or "palm" in pl or "willow" in pl or "bonsai" in pl:
				psp.material = wind_mats[pi % wind_mats.size()]
		pnode.add_child(psp)

		var p_fx := AmbientScript.kind_for(p_path)
		if p_fx != "":
			var fx_node := AmbientScript.create(p_fx, Vector2.ZERO, p_path)
			pnode.add_child(fx_node)

		ysort.add_child(pnode)
		prop_nodes.append(pnode)
		register_chunk.call(pnode, ppos)

	# 2b. Hidden World Treasures & Adventure Shrines (6 per continent)
	for tr: Dictionary in treasures_data:
		var tid := str(tr.get("id", ""))
		var tx := float(tr.get("x", 512.0))
		var tz := float(tr.get("z", 512.0))
		var th := height_at(tx, tz)
		var t_req_lv := int(tr.get("min_level", 1))
		var tnode := Node2D.new()
		var tpos := iso(tx, tz, th)
		tnode.position = tpos
		add_contact_shadow(tnode, 240.0, 0.36, 3.0)
		var tsp := make_fitted_sprite("res://assets/library/props/prop_runic_obelisk.webp", 230.0, 275.0, 0.88)
		tnode.add_child(tsp)
		var tlbl := Label.new()
		tlbl.text = ("★ UKRYTY SKARB (Poz.%d+): %s" % [t_req_lv, str(tr.get("title", "Skarb"))]) if t_req_lv > 1 else ("★ UKRYTY SKARB: %s" % str(tr.get("title", "Skarb")))
		tlbl.position = Vector2(-220, -172)
		tlbl.size = Vector2(440, 28)
		tlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tlbl.add_theme_font_override("font", body_f)
		tlbl.add_theme_font_size_override("font_size", 16)
		tlbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
		tlbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.01, 0.98))
		tlbl.add_theme_constant_override("outline_size", 6)
		tnode.add_child(tlbl)
		if opened_treasures.has(tid):
			tnode.modulate = Color(0.55, 0.55, 0.58, 0.55)
			tlbl.text = "✓ ODKRYTO: %s" % str(tr.get("title", "Skarb"))
			tlbl.add_theme_color_override("font_color", Color(0.56, 0.88, 0.66))
		ysort.add_child(tnode)
		treasure_nodes[tid] = tnode
		register_chunk.call(tnode, tpos)

	# 2c. Interactive Wilderness Gatherables & Healing Rest Campfires (Paczka B: 28 per continent)
	for g: Dictionary in gatherables_data:
		var gid := str(g.get("id", ""))
		var gkind := str(g.get("kind", "gather"))
		var gx := float(g.get("x", 512.0))
		var gz := float(g.get("z", 512.0))
		var gh := height_at(gx, gz)
		var gsp_path := str(g.get("sprite", ""))
		var gw := float(g.get("w", 205.0))
		var gh_px := float(g.get("h", 205.0))
		var gnode := Node2D.new()
		var gpos := iso(gx, gz, gh)
		gnode.position = gpos
		add_contact_shadow(gnode, gw, 0.34, 3.0)
		var gsp := make_fitted_sprite(gsp_path, gw, gh_px, 0.86)
		gnode.add_child(gsp)
		var gfx_kind := "fire" if gkind == "campfire" else AmbientScript.kind_for(gsp_path)
		if gfx_kind != "":
			var gfx := AmbientScript.create(gfx_kind, Vector2.ZERO, gsp_path)
			gnode.add_child(gfx)
		var glbl := Label.new()
		glbl.text = ("🔥 %s (Odpoczynek)" % str(g.get("title", "Ognisko"))) if gkind == "campfire" else ("✦ %s" % str(g.get("title", "Surowiec")))
		glbl.position = Vector2(-190, -gh_px * SPRITE_SCALE * 0.84 - 16.0)
		glbl.size = Vector2(380, 26)
		glbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		glbl.add_theme_font_override("font", body_f)
		glbl.add_theme_font_size_override("font_size", 15)
		glbl.add_theme_color_override("font_color", Color(1.0, 0.76, 0.36) if gkind == "campfire" else Color(0.56, 0.98, 0.72))
		glbl.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.01, 0.98))
		glbl.add_theme_constant_override("outline_size", 6)
		gnode.add_child(glbl)
		ysort.add_child(gnode)
		gatherable_nodes[gid] = gnode
		register_chunk.call(gnode, gpos)

	# 2d. Discoverable Fast-Travel Waystones (4 per continent)
	for ws_item: Dictionary in waystones_data:
		var wid := str(ws_item.get("id", ""))
		var wwx := float(ws_item.get("x", 512.0))
		var wwz := float(ws_item.get("z", 512.0))
		var wwh := height_at(wwx, wwz)
		var wnode := Node2D.new()
		var wpos := iso(wwx, wwz, wwh)
		wnode.position = wpos
		add_contact_shadow(wnode, 250.0, 0.38, 3.0)
		var wsp := make_fitted_sprite("res://assets/library/props/prop_runic_obelisk.webp", 240.0, 295.0, 0.88)
		wsp.modulate = Color(0.68, 0.96, 1.0, 1.0) if is_waystone_discovered(wid) else Color(0.76, 0.82, 0.92, 0.90)
		wnode.add_child(wsp)
		var wlbl := Label.new()
		wlbl.name = "WsLbl"
		wlbl.text = ("✦ KAMIEŃ SZLAKU: %s" % str(ws_item.get("title", ""))) if is_waystone_discovered(wid) else ("◇ KAMIEŃ SZLAKU: %s (Podejdź)" % str(ws_item.get("title", "")))
		wlbl.position = Vector2(-230, -182)
		wlbl.size = Vector2(460, 28)
		wlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wlbl.add_theme_font_override("font", body_f)
		wlbl.add_theme_font_size_override("font_size", 16)
		wlbl.add_theme_color_override("font_color", Color(0.42, 0.98, 1.0) if is_waystone_discovered(wid) else Color(0.84, 0.90, 0.98))
		wlbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.98))
		wlbl.add_theme_constant_override("outline_size", 6)
		wnode.add_child(wlbl)
		ysort.add_child(wnode)
		waystone_nodes[wid] = wnode
		register_chunk.call(wnode, wpos)

	# 3. Exp-Zone Combat Clearing Banners ("EXPOWISKA Lv. 1..18")
	for ez: Dictionary in exp_zones:
		var ex := float(ez.get("x", 512.0))
		var ez_z := float(ez.get("z", 512.0))
		var eh := height_at(ex, ez_z)
		var ez_node := Node2D.new()
		var ez_pos := iso(ex, ez_z, eh)
		ez_node.position = ez_pos
		var banner := Label.new()
		banner.text = "⚔ %s" % str(ez.get("name", ""))
		banner.position = Vector2(-240, -165)
		banner.size = Vector2(480, 34)
		banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		banner.add_theme_font_override("font", body_f)
		banner.add_theme_font_size_override("font_size", 19)
		banner.add_theme_color_override("font_color", Color(1.0, 0.76, 0.28))
		banner.add_theme_color_override("font_outline_color", Color(0.08, 0.02, 0.02, 0.98))
		banner.add_theme_constant_override("outline_size", 7)
		ez_node.add_child(banner)
		ysort.add_child(ez_node)
		register_chunk.call(ez_node, ez_pos)

	# 4. Capital & Wilderness NPCs with Quest Markers (! / ?) and Patrols
	for idx in npcs_data.size():
		var n: Dictionary = npcs_data[idx]
		var aid := str(n.get("actor_id", ""))
		if not actors_db.has(aid):
			continue
		var adef: Dictionary = actors_db[aid]
		var n_name := str(n.get("name", "Mieszkaniec"))
		var npc_id := str(n.get("quest_npc_id", aid))
		var qm := str(n.get("quest_mark", ""))
		if quest_engine != null:
			var dyn_qm: String = quest_engine.marker_for_npc(npc_id, n_name, current_land)
			if not dyn_qm.is_empty():
				qm = dyn_qm
		var npc_actor := ActorScript.new()
		npc_actor.setup(
			adef,
			n_name,
			false,
			false,
			"npc",
			0,
			qm,
			str(n.get("role", ""))
		)
		npc_actor.scale = Vector2(0.50, 0.50) if aid == "npc.kharven" else Vector2(0.42, 0.42)
		var nx := float(n.get("x", 512.0))
		var nz := float(n.get("z", 512.0))
		npc_actor.position = iso(nx, nz, height_at(nx, nz))
		ysort.add_child(npc_actor)
		live_agents.append({
			"kind": "npc",
			"id": npc_id,
			"actor_id": aid,
			"name": n_name,
			"role": str(n.get("role", "Obywatel")),
			"quest_mark": qm,
			"last_bark_t": -20.0 - float(idx) * 2.5,
			"node": npc_actor,
			"home": Vector2(nx, nz),
			"pos": Vector2(nx, nz),
			"radius": float(n.get("patrol_radius", 18.0)),
			"speed": 10.5,
			"phase": float(idx) * 1.37,
			"ai_state": "idle",
			"ai_timer": randf_range(1.2, 5.2),
			"ai_target": Vector2(nx, nz),
		})

	# 5. Live Canonical Monsters + Named Zone Mini-Boss Elites (Lv. 1..18, 0 inside safe capitals!)
	for idx in monsters_data.size():
		var m: Dictionary = monsters_data[idx]
		var mid := str(m.get("actor_id", ""))
		if not monsters_db.has(mid):
			continue
		var m_entry: Dictionary = monsters_db[mid]
		var m_actor_def: Dictionary = m_entry.get("actor", {})
		if m_actor_def.is_empty():
			continue
		var is_el := bool(m.get("is_elite", false))
		var sc_m := float(m.get("scale_mult", 1.0))
		var mon_actor := ActorScript.new()
		mon_actor.setup(
			m_actor_def,
			str(m.get("name", "")),
			false,
			false,
			"monster",
			int(m.get("level", 1)),
			"",
			"",
			is_el
		)
		mon_actor.scale = Vector2(0.47 * sc_m, 0.47 * sc_m)
		var mx := float(m.get("x", 512.0))
		var mz := float(m.get("z", 512.0))
		mon_actor.position = iso(mx, mz, height_at(mx, mz))
		ysort.add_child(mon_actor)
		var m_lv := int(m.get("level", 1))
		var m_hp := int(m.get("hp", 135 + m_lv * 68 + m_lv * m_lv * 9))
		var m_atk := int(m.get("atk", 16 + m_lv * 8))
		var m_ag := {
			"kind": "monster",
			"id": str(m.get("id", mid)),
			"actor_id": mid,
			"name": str(m.get("name", "Potwór")),
			"level": m_lv,
			"is_elite": is_el,
			"max_hp": m_hp,
			"cur_hp": m_hp,
			"atk": m_atk,
			"atk_cd": 0.0,
			"aggro_windup": 0.0,
			"was_aggro": false,
			"atk_count": 0,
			"roared": false,
			"dmg_dealt_to_hero": 0,
			"xp": int(m.get("xp", 18 + m_lv * 7)),
			"gold": int(m.get("gold", 8 + m_lv * 4)),
			"alive": true,
			"death_hide_t": 0.0,
			"respawn_t": 0.0,
			"node": mon_actor,
			"home": Vector2(mx, mz),
			"pos": Vector2(mx, mz),
			"radius": float(m.get("patrol_radius", 26.0)),
			"speed": 13.0,
			"phase": float(idx) * 1.91,
			"ai_state": "idle",
			"ai_timer": randf_range(1.0, 4.0),
			"ai_target": Vector2(mx, mz),
		}
		if boss_ai != null:
			boss_ai.hydrate_monster_agent(m_ag, m_entry)
		live_agents.append(m_ag)

	# 5b. Stage 4: Canonical Multi-Phase Continent Bosses (2 per continent) & 14 Dynamic World Events
	if boss_ai != null and not is_island_land(current_land) and not is_hell_realm(current_land):
		boss_ai.spawn_region_bosses(current_land)
	if world_events != null:
		world_events.build_for_region(current_land)
	if is_hell_realm(current_land):
		# Ground runes, magma fissures, ash bands & Return Portal floor sigil
		_hell_fx_node = HellRealmFxScript.new()
		_hell_fx_node.world = self
		_hell_fx_node.z_index = -1
		ysort.add_child(_hell_fx_node)

		# Grand Return Portal back to Planet Superior
		var p_nd := Node2D.new()
		var rp_w := hell_return_portal_pos
		p_nd.position = iso(rp_w.x, rp_w.y, height_at(rp_w.x, rp_w.y))
		add_contact_shadow(p_nd, 340.0, 0.44, 4.0)
		var p_sp := make_fitted_sprite("res://assets/biomes/pyra_fire_arch.webp", 360.0, 380.0, 0.90)
		p_sp.modulate = Color(1.0, 0.52, 0.64, 1.0)
		p_nd.add_child(p_sp)
		var p_fx: Node2D = AmbientScript.create("hell_portal", Vector2(0.0, -24.0), "hell_portal")
		p_nd.add_child(p_fx)
		var p_lbl := Label.new()
		p_lbl.text = "🌀 PORTAL POWROTNY (Planeta Superior)"
		p_lbl.position = Vector2(-240, -252)
		p_lbl.size = Vector2(480, 30)
		p_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p_lbl.add_theme_font_override("font", body_f)
		p_lbl.add_theme_font_size_override("font_size", 16)
		p_lbl.add_theme_color_override("font_color", Color(1.0, 0.66, 0.84))
		p_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.01, 0.03, 0.98))
		p_lbl.add_theme_constant_override("outline_size", 6)
		p_nd.add_child(p_lbl)
		ysort.add_child(p_nd)

		# Atmospheric Portal Sanctuary Hub (Safe Zone = 5% of total realm area, r = 1280m around Portal!)
		var cx_s := capital_center.x
		var cz_s := capital_center.y
		# 8 Blazing Obsidian Braziers encircling the Portal Arrival Plaza
		for bi in 8:
			var bang := float(bi) * (TAU / 8.0) + PI / 8.0
			var br := 58.0 if (bi % 2 == 0) else 72.0
			var bx := cx_s + cos(bang) * br
			var bz := cz_s + sin(bang) * br
			var b_nd := Node2D.new()
			var bpos := iso(bx, bz, height_at(bx, bz))
			b_nd.position = bpos
			add_contact_shadow(b_nd, 130.0, 0.36, 2.0)
			var b_sp := make_fitted_sprite("res://assets/objects/pyra-citadel-brazier.webp", 125.0, 175.0, 0.88)
			b_sp.modulate = Color(0.95, 0.72, 0.68, 1.0)
			b_nd.add_child(b_sp)
			b_nd.add_child(AmbientScript.create("hell_arena_brazier", Vector2(0.0, -34.0), "sanctuary_brazier"))
			ysort.add_child(b_nd)
			register_chunk.call(b_nd, bpos)

		# Sanctuary Guardian Statues, Runic Obelisks, Obsidian Altar, Dragon Fossils & Glowing Fissures!
		var sanctuary_props := [
			[cx_s - 66.0, cz_s - 48.0, "res://assets/library/props/prop_guardian_statue.webp", 180.0, 250.0, Color(0.86, 0.72, 0.82, 1.0)],
			[cx_s + 66.0, cz_s - 48.0, "res://assets/library/props/prop_guardian_statue.webp", 180.0, 250.0, Color(0.86, 0.72, 0.82, 1.0)],
			[cx_s - 64.0, cz_s + 54.0, "res://assets/library/props/prop_runic_obelisk.webp", 185.0, 255.0, Color(0.84, 0.64, 0.96, 1.0)],
			[cx_s + 64.0, cz_s + 54.0, "res://assets/library/props/prop_runic_obelisk.webp", 185.0, 255.0, Color(0.84, 0.64, 0.96, 1.0)],
			[cx_s + 42.0, cz_s - 18.0, "res://assets/objects/pyra-aaa-altar.webp", 215.0, 210.0, Color(0.92, 0.66, 0.72, 1.0)],
			[cx_s - 118.0, cz_s - 92.0, "res://assets/biomes/pyra_dragon_ribcage.webp", 310.0, 235.0, Color(0.88, 0.76, 0.72, 1.0)],
			[cx_s + 122.0, cz_s + 98.0, "res://assets/biomes/pyra_dragon_ribcage.webp", 320.0, 240.0, Color(0.88, 0.76, 0.72, 1.0)],
			[cx_s - 125.0, cz_s + 82.0, "res://assets/objects/c3f1e31a-pyra-continent-fissure.webp", 290.0, 170.0, Color(1.0, 0.82, 0.74, 1.0)],
			[cx_s + 116.0, cz_s - 88.0, "res://assets/objects/c3f1e31a-pyra-continent-fissure.webp", 285.0, 165.0, Color(1.0, 0.82, 0.74, 1.0)],
			[cx_s - 155.0, cz_s - 14.0, "res://assets/library/fortifications/pyra-fort-ruined_wall.webp", 275.0, 230.0, Color(0.82, 0.64, 0.68, 1.0)],
			[cx_s + 155.0, cz_s + 16.0, "res://assets/library/fortifications/pyra-fort-ruined_wall.webp", 275.0, 230.0, Color(0.82, 0.64, 0.68, 1.0)],
			[cx_s - 98.0, cz_s - 142.0, "res://assets/objects/61486b9a-pyra-continent-obsidian-spire.webp", 250.0, 330.0, Color(0.86, 0.68, 0.74, 1.0)],
			[cx_s + 98.0, cz_s + 142.0, "res://assets/objects/61486b9a-pyra-continent-obsidian-spire.webp", 250.0, 330.0, Color(0.86, 0.68, 0.74, 1.0)],
			[cx_s + 145.0, cz_s - 135.0, "res://assets/biomes/pyra_charred_ironwood.webp", 230.0, 270.0, Color(0.86, 0.68, 0.64, 1.0)],
			[cx_s - 145.0, cz_s + 135.0, "res://assets/biomes/pyra_charred_ironwood.webp", 230.0, 270.0, Color(0.86, 0.68, 0.64, 1.0)],
		]
		for sp_item: Array in sanctuary_props:
			var sx := float(sp_item[0])
			var sz := float(sp_item[1])
			var s_nd := Node2D.new()
			var spos := iso(sx, sz, height_at(sx, sz))
			s_nd.position = spos
			add_contact_shadow(s_nd, float(sp_item[3]) * 0.72, 0.36, 3.0)
			var s_sp := make_fitted_sprite(str(sp_item[2]), float(sp_item[3]), float(sp_item[4]), 0.88)
			s_sp.modulate = sp_item[5] as Color
			s_nd.add_child(s_sp)
			ysort.add_child(s_nd)
			register_chunk.call(s_nd, spos)

		# 4 Real Volcanic Direction Signposts (DROGOWSKAZY) right around the Portal Arrival Hub!
		var signposts := [
			[cx_s + 18.0, cz_s - 84.0, "⬆ PÓŁNOC: Pole Gejzerów • Azazel (Poz. 10–34+)", Color(1.0, 0.86, 0.42)],
			[cx_s + 18.0, cz_s + 84.0, "⬇ POŁUDNIE: Cmentarzysko Tytanów • Yama i Samael (Poz. 17–40+)", Color(1.0, 0.64, 0.46)],
			[cx_s + 88.0, cz_s - 20.0, "➡ WSCHÓD: Jeziora Lawy • Amon, Asmodeusz, Abaddon (Poz. 13–37+)", Color(1.0, 0.74, 0.36)],
			[cx_s - 88.0, cz_s - 20.0, "⬅ ZACHÓD: Popielna Równina • Malphas, Belial, Aeshma (Poz. 10–27+)", Color(0.92, 0.80, 1.0)],
		]
		for sg: Array in signposts:
			var gx_s := float(sg[0])
			var gz_s := float(sg[1])
			var sg_nd := Node2D.new()
			var sgpos := iso(gx_s, gz_s, height_at(gx_s, gz_s))
			sg_nd.position = sgpos
			add_contact_shadow(sg_nd, 115.0, 0.38, 2.0)
			var sg_sp := make_fitted_sprite("res://assets/objects/ec9ccb6a-pyra-continent-sign.webp", 140.0, 185.0, 0.90)
			sg_sp.modulate = Color(1.0, 0.88, 0.80, 1.0)
			sg_nd.add_child(sg_sp)
			var sg_lbl := Label.new()
			sg_lbl.text = str(sg[2])
			sg_lbl.position = Vector2(-260, -148)
			sg_lbl.size = Vector2(520, 26)
			sg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sg_lbl.add_theme_font_override("font", body_f)
			sg_lbl.add_theme_font_size_override("font_size", 14)
			sg_lbl.add_theme_color_override("font_color", sg[3] as Color)
			sg_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.01, 0.02, 0.98))
			sg_lbl.add_theme_constant_override("outline_size", 5)
			sg_nd.add_child(sg_lbl)
			ysort.add_child(sg_nd)
			register_chunk.call(sg_nd, sgpos)

		# 4 Grand 5% Safe Sanctuary Border Gates (r = 1280m on N, S, E, W ash highways)
		var border_gates := [
			[cx_s + sin(-safe_city_radius * 0.0009) * 180.0, cz_s - safe_city_radius, "res://assets/library/fortifications/pyra-fort-gate_x.webp", "⚠ PÓŁNOCNA BRAMA SANKTUARIUM (5%) — ZA BRAMĄ WOJOWNICY PIEKIEŁ", Vector2(46.0, 0.0)],
			[cx_s + sin(safe_city_radius * 0.0009) * 180.0, cz_s + safe_city_radius, "res://assets/library/fortifications/pyra-fort-gate_x.webp", "⚠ POŁUDNIOWA BRAMA SANKTUARIUM (5%) — ZA BRAMĄ WOJOWNICY PIEKIEŁ", Vector2(46.0, 0.0)],
			[cx_s + safe_city_radius, cz_s + cos(safe_city_radius * 0.0009) * 180.0, "res://assets/library/fortifications/pyra-fort-gate_z.webp", "⚠ WSCHODNIA BRAMA SANKTUARIUM (5%) — ZA BRAMĄ WOJOWNICY PIEKIEŁ", Vector2(0.0, 46.0)],
			[cx_s - safe_city_radius, cz_s + cos(-safe_city_radius * 0.0009) * 180.0, "res://assets/library/fortifications/pyra-fort-gate_z.webp", "⚠ ZACHODNIA BRAMA SANKTUARIUM (5%) — ZA BRAMĄ WOJOWNICY PIEKIEŁ", Vector2(0.0, 46.0)],
		]
		for bg: Array in border_gates:
			var bgx := float(bg[0])
			var bgz := float(bg[1])
			var bperp: Vector2 = bg[4] as Vector2
			var g_nd := Node2D.new()
			var bgpos := iso(bgx, bgz, height_at(bgx, bgz))
			g_nd.position = bgpos
			add_contact_shadow(g_nd, 310.0, 0.42, 4.0)
			var g_sp := make_fitted_sprite(str(bg[2]), 340.0, 320.0, 0.88)
			g_sp.modulate = Color(0.92, 0.72, 0.84, 1.0)
			g_nd.add_child(g_sp)
			var g_lbl := Label.new()
			g_lbl.text = str(bg[3])
			g_lbl.position = Vector2(-310, -225)
			g_lbl.size = Vector2(620, 28)
			g_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			g_lbl.add_theme_font_override("font", body_f)
			g_lbl.add_theme_font_size_override("font_size", 15)
			g_lbl.add_theme_color_override("font_color", Color(1.0, 0.82, 0.36))
			g_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.01, 0.03, 0.98))
			g_lbl.add_theme_constant_override("outline_size", 6)
			g_nd.add_child(g_lbl)
			ysort.add_child(g_nd)
			register_chunk.call(g_nd, bgpos)
			for side_s: float in [-1.0, 1.0]:
				var fbx: float = bgx + bperp.x * side_s
				var fbz: float = bgz + bperp.y * side_s
				var fb_nd := Node2D.new()
				var fbpos := iso(fbx, fbz, height_at(fbx, fbz))
				fb_nd.position = fbpos
				add_contact_shadow(fb_nd, 130.0, 0.36, 2.0)
				var fb_sp := make_fitted_sprite("res://assets/objects/pyra-citadel-brazier.webp", 125.0, 175.0, 0.88)
				fb_nd.add_child(fb_sp)
				fb_nd.add_child(AmbientScript.create("hell_arena_brazier", Vector2(0.0, -34.0), "gate_brazier"))
				ysort.add_child(fb_nd)
				register_chunk.call(fb_nd, fbpos)
			var ws_x := bgx + bperp.x * 1.45
			var ws_z := bgz + bperp.y * 1.45
			var ws_nd := Node2D.new()
			var wspos := iso(ws_x, ws_z, height_at(ws_x, ws_z))
			ws_nd.position = wspos
			add_contact_shadow(ws_nd, 110.0, 0.36, 2.0)
			ws_nd.add_child(make_fitted_sprite("res://assets/objects/ec9ccb6a-pyra-continent-sign.webp", 135.0, 180.0, 0.90))
			ysort.add_child(ws_nd)
			register_chunk.call(ws_nd, wspos)

		# 96 Active Erupting Hot Geysers scattered around Sanctuary rim, ash highways, lava lakes & all 18 arenas!
		for gy: Dictionary in hell_geysers:
			var gx := float(gy.get("x", 0.0))
			var gz := float(gy.get("z", 0.0))
			var g_nd := Node2D.new()
			var gpos := iso(gx, gz, height_at(gx, gz))
			g_nd.position = gpos
			add_contact_shadow(g_nd, 215.0, 0.38, 3.0)
			var g_sp := make_fitted_sprite("res://assets/biomes/pyra_magma_geyser.webp", 220.0, 230.0, 0.86)
			g_sp.modulate = Color(0.94, 0.68, 0.60, 1.0)
			g_nd.add_child(g_sp)
			var g_fx: Node2D = AmbientScript.create("hell_geyser", Vector2(0.0, -18.0), "hell_geyser")
			g_fx.set("geyser_period", float(gy.get("period", 6.5)))
			g_fx.set("geyser_phase", float(gy.get("phase", 0.0)))
			g_fx.set("geyser_intensity", float(gy.get("intensity", 1.0)))
			g_nd.add_child(g_fx)
			ysort.add_child(g_nd)
			register_chunk.call(g_nd, gpos)

		# 18 Prepared Warrior Spawn Arenas: close-in colosseum braziers, war totems, dragon fossils & obsidian monoliths
		# (Note: exp_zones already draws ONE crisp banner per arena — no duplicate arena label!)
		for wz_a: Dictionary in hell_warrior_spawns:
			var ax := float(wz_a.get("x", 0.0))
			var az := float(wz_a.get("z", 0.0))
			# 4 close-in hellfire braziers framing the active combat circle (r = 66m, always visible in fight!)
			for bi in 4:
				var bang := float(bi) * (PI * 0.5) + PI * 0.25
				var bx := ax + cos(bang) * 66.0
				var bz := az + sin(bang) * 66.0
				if not is_walkable(bx, bz):
					continue
				var b_nd := Node2D.new()
				var bpos := iso(bx, bz, height_at(bx, bz))
				b_nd.position = bpos
				add_contact_shadow(b_nd, 135.0, 0.36, 3.0)
				var b_sp := make_fitted_sprite("res://assets/objects/pyra-citadel-brazier.webp", 130.0, 180.0, 0.88)
				b_sp.modulate = Color(0.94, 0.64, 0.56, 1.0)
				b_nd.add_child(b_sp)
				b_nd.add_child(AmbientScript.create("hell_arena_brazier", Vector2(0.0, -34.0), "arena_brazier"))
				ysort.add_child(b_nd)
				register_chunk.call(b_nd, bpos)
			# 4 outer war totems, dragon ribcage fossils & obsidian monoliths framing the colosseum (r = 86m)
			for ti in 4:
				var tang := float(ti) * (PI * 0.5)
				var tx := ax + cos(tang) * 86.0
				var tz := az + sin(tang) * 86.0
				if not is_walkable(tx, tz):
					continue
				var t_nd := Node2D.new()
				var tpos := iso(tx, tz, height_at(tx, tz))
				t_nd.position = tpos
				var sp_p := "res://assets/biomes/pyra_war_totem.webp"
				var sw := 195.0
				var sh := 265.0
				if ti == 1:
					sp_p = "res://assets/biomes/pyra_dragon_ribcage.webp"
					sw = 310.0
					sh = 235.0
				elif ti == 3:
					sp_p = "res://assets/biomes/pyra_obsidian_monolith.webp"
					sw = 225.0
					sh = 310.0
				add_contact_shadow(t_nd, sw * 0.75, 0.36, 3.0)
				var t_sp := make_fitted_sprite(sp_p, sw, sh, 0.88)
				t_sp.modulate = Color(0.88, 0.66, 0.62, 1.0)
				t_nd.add_child(t_sp)
				ysort.add_child(t_nd)
				register_chunk.call(t_nd, tpos)
		_spawn_hell_warriors()
		_spawn_hell_struses()
	if is_island_land(current_land):
		var h_nd := Node2D.new()
		var hp_w := capital_center + Vector2(-18.0, 14.0)
		h_nd.position = iso(hp_w.x, hp_w.y, height_at(hp_w.x, hp_w.y))
		add_contact_shadow(h_nd, 220.0, 0.36, 3.0)
		var h_sp := make_fitted_sprite("res://assets/library/props/prop_runic_obelisk.webp", 205.0, 250.0, 0.88)
		h_sp.modulate = Color(0.42, 0.96, 1.0, 1.0)
		h_nd.add_child(h_sp)
		var h_lbl := Label.new()
		h_lbl.text = "⛵ PRZYSTAŃ POWROTNA (Kontynent)"
		h_lbl.position = Vector2(-210, -166)
		h_lbl.size = Vector2(420, 28)
		h_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		h_lbl.add_theme_font_override("font", body_f)
		h_lbl.add_theme_font_size_override("font_size", 16)
		h_lbl.add_theme_color_override("font_color", Color(0.42, 0.98, 1.0))
		h_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.98))
		h_lbl.add_theme_constant_override("outline_size", 6)
		h_nd.add_child(h_lbl)
		ysort.add_child(h_nd)

	# 6. Animated Wildlife Fauna Animals (A-01..A-10) roaming near lakes, rivers & forests
	for idx in fauna_data.size():
		var fa: Dictionary = fauna_data[idx]
		var faid := str(fa.get("actor_id", ""))
		if not animals_db.has(faid):
			continue
		var fa_entry: Dictionary = animals_db[faid]
		var fa_actor_def: Dictionary = fa_entry.get("actor", {})
		if fa_actor_def.is_empty():
			continue
		var ani_actor := ActorScript.new()
		ani_actor.setup(
			fa_actor_def,
			str(fa.get("name", "")),
			false,
			false,
			"animal"
		)
		ani_actor.scale = Vector2(0.44, 0.44)
		var fx := float(fa.get("x", 512.0))
		var fz := float(fa.get("z", 512.0))
		ani_actor.position = iso(fx, fz, height_at(fx, fz))
		ysort.add_child(ani_actor)
		var fa_name := str(fa.get("name", "Dzikie Zwierzę"))
		live_agents.append({
			"id": "animal_%s_%d" % [faid, idx],
			"actor_id": faid,
			"name": fa_name,
			"level": 1,
			"is_elite": false,
			"max_hp": 75,
			"cur_hp": 75,
			"atk": 6,
			"atk_cd": 0.0,
			"dmg_dealt_to_hero": 0,
			"alive": true,
			"death_hide_t": 0.0,
			"respawn_t": 0.0,
			"kind": "animal",
			"node": ani_actor,
			"home": Vector2(fx, fz),
			"pos": Vector2(fx, fz),
			"radius": float(fa.get("patrol_radius", 24.0)),
			"speed": 13.0,
			"phase": float(idx) * 2.23,
			"ai_state": "idle",
			"ai_timer": randf_range(1.5, 4.5),
			"ai_target": Vector2(fx, fz),
		})

func teleport_to_capital() -> void:
	var spawn := capital_center + Vector2(0.0, 22.0)
	hero_pos = spawn if is_walkable(spawn.x, spawn.y) else capital_center
	target_pos = Vector2(-1.0, -1.0)
	sync_hero()
	trigger_scene_transition("STOLICA", _biome_tint(), 0.44)
	if combat_vfx != null and hero != null and combat_vfx.has_method("spawn_teleport_flash"):
		combat_vfx.spawn_teleport_flash(hero.position, _hero_race_key())
	if audio != null:
		audio.sfx("ui/teleport", 0.85, 0.04)

func teleport_to_world_pos(land: String, wx: float, wz: float, show_fx: bool = true) -> void:
	if land != current_land and REGION_TITLES.has(land):
		switch_region(land)
	var tx := clampf(wx, 18.0, world_size - 18.0)
	var tz := clampf(wz, 18.0, world_size - 18.0)
	if not gm_noclip and not gm_flying and not is_walkable(tx, tz):
		# Snap cleanly to nearest walkable dry point within 120m so tap-on-map never gets stuck in water!
		var found := false
		for rad in range(4, 126, 6):
			for ak in range(16):
				var ang := TAU * float(ak) / 16.0
				var cx := clampf(tx + cos(ang) * float(rad), 18.0, world_size - 18.0)
				var cz := clampf(tz + sin(ang) * float(rad), 18.0, world_size - 18.0)
				if is_walkable(cx, cz):
					tx = cx
					tz = cz
					found = true
					break
			if found:
				break
	hero_pos = Vector2(tx, tz)
	target_pos = Vector2(-1.0, -1.0)
	sync_hero()
	if show_fx:
		var cname := str(REGION_TITLES.get(current_land, current_land)).split("—")[0].strip_edges()
		trigger_scene_transition(cname.to_upper(), _biome_tint(), 0.48)
		if combat_vfx != null and hero != null and combat_vfx.has_method("spawn_teleport_flash"):
			combat_vfx.spawn_teleport_flash(hero.position, _hero_race_key())
		if audio != null:
			audio.sfx("ui/teleport", 0.88, 0.04)
		show_combat_toast("⚡ Teleportacja → %s (%d, %d)" % [cname, int(round(tx)), int(round(tz))], Color(0.48, 0.96, 1.0))

func cycle_town_stronghold() -> void:
	var towns: Array = []
	for b: Dictionary in buildings:
		if str(b.get("map_kind", "")) == "town":
			towns.append(b)
	if towns.is_empty():
		return
	var pick: Dictionary = towns[current_exp_idx % towns.size()]
	current_exp_idx = (current_exp_idx + 1) % towns.size()
	var ent = pick.get("entrance", [])
	if ent is Array and ent.size() >= 2:
		hero_pos = Vector2(float(ent[0]), float(ent[1]))
	else:
		hero_pos = Vector2(float(pick.get("x", 512.0)), float(pick.get("z", 512.0)) + 48.0)
	target_pos = Vector2(-1.0, -1.0)
	sync_hero()

func cycle_exp_zone() -> void:
	cycle_town_stronghold()

func build_hud() -> void:
	if hud.get_parent() == null:
		add_child(hud)

	atmosphere = WorldAtmosphereScript.new()
	atmosphere.world = self
	hud.add_child(atmosphere)

	rpg_hud = RpgHudScript.new()
	rpg_hud.world = self
	hud.add_child(rpg_hud)
	if not initial_hud_layout.is_empty() and rpg_hud.has_method("apply_hud_layout"):
		rpg_hud.apply_hud_layout(initial_hud_layout)
	quest_journal = QuestJournalScript.new()
	quest_journal.world = self
	quest_journal.z_index = 45
	hud.add_child(quest_journal)

	premium_minimap = PremiumMinimapScript.new()
	premium_minimap.world = self
	hud.add_child(premium_minimap)

	map_3d = Map3DScript.new()
	map_3d.world = self
	map_3d.visible = false
	hud.add_child(map_3d)

	atlas_overlay = AtlasOverlayScript.new()
	atlas_overlay.world = self
	atlas_overlay.visible = false
	hud.add_child(atlas_overlay)

	gm_panel = GmPanelScript.new()
	gm_panel.world = self
	gm_panel.visible = false
	hud.add_child(gm_panel)

	game_menu = GameMenuScript.new()
	game_menu.world = self
	game_menu.visible = false
	hud.add_child(game_menu)

	# Large mobile-friendly Forged "WEJDŹ DO BUDYNKU" prompt button
	ForgedUI.style_button(btn_enter_bldg, "gold", 21, 26.0, 12.0)
	btn_enter_bldg.text = "▶ WEJDŹ DO BUDYNKU"
	btn_enter_bldg.visible = false
	btn_enter_bldg.pressed.connect(func() -> void:
		if not nearest_enterable.is_empty():
			enter_building(nearest_enterable)
	)
	hud.add_child(btn_enter_bldg)

	# Contextual mobile Forged "ROZMAWIAJ Z NPC" button
	ForgedUI.style_button(btn_talk_npc, "slate", 20, 26.0, 11.0)
	btn_talk_npc.text = "▶ ROZMAWIAJ"
	btn_talk_npc.visible = false
	btn_talk_npc.pressed.connect(func() -> void:
		if not nearest_npc_agent.is_empty():
			open_npc_dialogue(nearest_npc_agent)
	)
	hud.add_child(btn_talk_npc)

	interior_room = InteriorRoomScript.new()
	interior_room.world = self
	interior_room.visible = false
	hud.add_child(interior_room)

	labyrinth_room = LabyrinthRoomScript.new()
	labyrinth_room.world = self
	labyrinth_room.visible = false
	hud.add_child(labyrinth_room)

	racial_trials_room = RacialTrialsRoomScript.new()
	racial_trials_room.world = self
	racial_trials_room.visible = false
	hud.add_child(racial_trials_room)

	# Contextual Forged golden "OTWÓRZ UKRYTY SKARB" button
	ForgedUI.style_button(btn_open_treasure, "gold", 21, 26.0, 12.0)
	btn_open_treasure.text = "★ OTWÓRZ UKRYTY SKARB"
	btn_open_treasure.visible = false
	btn_open_treasure.pressed.connect(func() -> void:
		if not nearest_treasure.is_empty():
			claim_treasure_reward(nearest_treasure, "")
	)
	hud.add_child(btn_open_treasure)

	# Contextual Forged button for Wilderness Gatherables & Healing Rest Campfires (Paczka B)
	ForgedUI.style_button(btn_gather, "gold", 21, 26.0, 12.0)
	btn_gather.text = "✦ ZBIERZ SUROWIEC"
	btn_gather.visible = false
	btn_gather.pressed.connect(func() -> void:
		if not nearest_gatherable.is_empty():
			interact_gatherable(nearest_gatherable)
	)
	hud.add_child(btn_gather)

	# Contextual Forged button for Stage 4 Dynamic World Events & Island Return Harbor
	ForgedUI.style_button(btn_event_interact, "gold", 21, 26.0, 12.0)
	btn_event_interact.text = "⚡ ZDARZENIE"
	btn_event_interact.visible = false
	btn_event_interact.pressed.connect(func() -> void:
		trigger_event_or_harbor_interact()
	)
	hud.add_child(btn_event_interact)

	combat_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combat_toast_lbl.add_theme_font_override("font", MapStyle.body_font())
	combat_toast_lbl.add_theme_font_size_override("font_size", 22)
	combat_toast_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.44))
	combat_toast_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.01, 0.98))
	combat_toast_lbl.add_theme_constant_override("outline_size", 7)
	combat_toast_lbl.visible = false
	hud.add_child(combat_toast_lbl)

	dialogue_strip = DialogueStripScript.new()
	dialogue_strip.world = self
	dialogue_strip.visible = false
	hud.add_child(dialogue_strip)

	stick_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	stick_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick_layer.set_script(StickScript)
	stick_layer.set("world", self)
	hud.add_child(stick_layer)

	_transition_veil = Control.new()
	_transition_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_transition_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transition_veil.z_index = 95
	_transition_veil.visible = false
	_transition_veil.draw.connect(_draw_transition_veil)
	hud.add_child(_transition_veil)
	layout_minimap()

func _refresh_treasure_nodes_visibility() -> void:
	for tid: String in treasure_nodes.keys():
		var nd: Node2D = treasure_nodes[tid]
		if not is_instance_valid(nd):
			continue
		if opened_treasures.has(tid):
			nd.modulate = Color(0.55, 0.55, 0.58, 0.55)

func is_treasure_opened(tid: String) -> bool:
	return opened_treasures.has(tid)

func is_waystone_discovered(wid: String) -> bool:
	return discovered_waystones.has(wid)

func _refresh_waystone_nodes() -> void:
	for ws_item: Dictionary in waystones_data:
		var wid := str(ws_item.get("id", ""))
		var wnode: Node2D = waystone_nodes.get(wid, null)
		if not is_instance_valid(wnode):
			continue
		var disc := is_waystone_discovered(wid)
		var lbl := wnode.get_node_or_null("WsLbl") as Label
		if lbl != null:
			lbl.text = ("✦ KAMIEŃ SZLAKU: %s" % str(ws_item.get("title", ""))) if disc else ("◇ KAMIEŃ SZLAKU: %s (Podejdź)" % str(ws_item.get("title", "")))
			lbl.add_theme_color_override("font_color", Color(0.42, 0.98, 1.0) if disc else Color(0.84, 0.90, 0.98))

func _discover_waystone(ws_item: Dictionary) -> void:
	var wid := str(ws_item.get("id", ""))
	if wid.is_empty() or discovered_waystones.has(wid):
		return
	discovered_waystones[wid] = true
	_refresh_waystone_nodes()
	dispatch_server_action({"type": "discover_waystone", "waystoneId": wid})
	if combat_vfx != null and hero != null and combat_vfx.has_method("spawn_teleport_flash"):
		combat_vfx.spawn_teleport_flash(hero.position, _hero_race_key())
	if audio != null:
		audio.sfx("ui/portal", 0.88, 0.04)
	show_combat_toast("✦ Odkryto Kamień Szlaku: %s! Dostępny na Mapie [M]." % str(ws_item.get("title", wid)), Color(0.42, 0.98, 1.0))

func start_recall_to_capital() -> void:
	if in_interior or in_labyrinth:
		return
	if recall_channel > 0.0:
		return
	if hero_pos.distance_to(capital_center) <= safe_city_radius:
		show_combat_toast("Jesteś już przy Portalu Piekielnego Wymiaru!" if is_hell_realm(current_land) else "Jesteś już w bezpiecznej stolicy!", Color(0.76, 0.92, 1.0))
		return
	if recall_cooldown > 0.05:
		show_combat_toast("Kamień Powrotu ładuje się jeszcze przez %d s." % int(ceil(recall_cooldown)), Color(1.0, 0.72, 0.42))
		return
	target_pos = Vector2(-1.0, -1.0)
	recall_channel = RECALL_CHANNEL_S
	if audio != null:
		audio.sfx("ui/portal", 0.72, 0.05)
	show_combat_toast("🌀 Kamień Powrotu (%.1f s) — nie ruszaj się i unikaj ciosów!" % RECALL_CHANNEL_S, Color(0.46, 0.96, 1.0))

func notify_hero_healed() -> void:
	for ag: Dictionary in live_agents:
		if str(ag.get("kind", "")) == "monster":
			ag["dmg_dealt_to_hero"] = 0

func snapshot_unsettled_damage() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	_capture_damage(live_agents, entries)
	if in_labyrinth and is_instance_valid(labyrinth_room):
		_capture_damage(labyrinth_room.guardians, entries)
	return entries

func _capture_damage(agents: Array, entries: Array[Dictionary]) -> void:
	for agent: Dictionary in agents:
		var amount := int(agent.get("dmg_dealt_to_hero", 0))
		if amount > 0:
			entries.append({"agent": agent, "amount": amount})

func settle_potion_damage(before: Array[Dictionary], healed: int) -> int:
	var remaining := healed
	for entry: Dictionary in before:
		var agent: Dictionary = entry["agent"]
		var current := int(agent.get("dmg_dealt_to_hero", 0))
		var settled := mini(remaining, mini(current, int(entry["amount"])))
		agent["dmg_dealt_to_hero"] = current - settled
		remaining -= settled
	var outstanding := 0
	for entry: Dictionary in snapshot_unsettled_damage():
		outstanding += int(entry["amount"])
	return outstanding

func show_combat_toast(msg: String, col: Color = Color(1.0, 0.90, 0.44)) -> void:
	combat_toast_lbl.text = msg
	combat_toast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	combat_toast_lbl.add_theme_color_override("font_color", col)
	var vp := get_viewport_rect().size
	var left_x := 492.0
	var right_x := maxf(vp.x - 306.0, left_x + 240.0)
	var toast_y := 104.0 if not locked_target_id.is_empty() else 18.0
	combat_toast_lbl.size = Vector2(right_x - left_x, 56.0)
	combat_toast_lbl.position = Vector2(left_x, toast_y)
	combat_toast_lbl.visible = not (in_interior or in_labyrinth)
	combat_toast_t = 3.8

func recent_world_combat() -> bool:
	return world_time - last_combat_time < 8.0

func _show_campfire_rest(title: String) -> void:
	notify_hero_healed()
	if combat_vfx != null and hero != null:
		combat_vfx.spawn_heal_aura(hero.position, Color(0.38, 0.98, 0.62))
	if hero != null and hero.has_method("show_damage_number"):
		hero.show_damage_number("+100% HP / KI", Color(0.42, 1.0, 0.64), true)
	if audio != null:
		audio.sfx("ui/open", 0.85)
	show_combat_toast("🔥 Odpoczynek przy %s — odzyskano 100%% HP i KI!" % title, Color(0.46, 0.98, 0.68))

func _mark_gathered(gid: String) -> void:
	gatherable_cd[gid] = 90.0
	var node: Node2D = gatherable_nodes.get(gid, null)
	if is_instance_valid(node):
		node.modulate = Color(0.46, 0.46, 0.50, 0.42)
		if combat_vfx != null:
			combat_vfx.spawn_heal_aura(node.position, Color(1.0, 0.88, 0.34))

func interact_gatherable(g: Dictionary) -> void:
	var gid := str(g.get("id", ""))
	if gid.is_empty() or _gather_pending.has(gid) or float(gatherable_cd.get(gid, 0.0)) > 0.0:
		return
	var gkind := str(g.get("kind", "gather"))
	var gtitle := str(g.get("title", "Surowiec"))
	var is_camp := gkind == "campfire"
	if is_camp and recent_world_combat():
		show_combat_toast("Odpocznij po zakończeniu walki.", Color(1.0, 0.58, 0.38))
		return
	if hero != null and hero.has_method("play_action"):
		hero.play_action("interact", "victory", 0.55)
	if is_server_authoritative():
		var region_load := _region_load_id
		var point := {"x": hero_pos.x, "z": hero_pos.y}
		var payload := {"type": "campfire_rest", "siteId": gid, "position": point} if is_camp else {
			"type": "gather_node", "nodeId": gid, "land": current_land, "position": point,
		}
		_gather_pending[gid] = true
		dispatch_server_action(payload, func(res: Dictionary) -> void:
			_gather_pending.erase(gid)
			if region_load != _region_load_id:
				return
			if not bool(res.get("ok", false)):
				show_combat_toast(str(res.get("notice", "")), Color(1.0, 0.58, 0.38))
			elif is_camp:
				gatherable_cd[gid] = 8.0
				_show_campfire_rest(gtitle)
			else:
				_mark_gathered(gid)
				if audio != null:
					var is_wood := ("ziol" in gtitle.to_lower() or "kwiat" in gtitle.to_lower() or "drewn" in gtitle.to_lower() or "korzen" in gtitle.to_lower() or "grzyb" in gtitle.to_lower())
					audio.sfx("crafting/harvest-wood" if is_wood else "crafting/harvest-ore", 0.88, 0.07)
				show_combat_toast(str(res.get("notice", "")), Color(0.78, 0.94, 0.56))
		)
		return
	if is_camp:
		gatherable_cd[gid] = 8.0
		if rpg_hud != null:
			rpg_hud.hero_hp = rpg_hud.hero_max_hp
			rpg_hud.hero_ki = rpg_hud.hero_max_ki
			rpg_hud._sync_bar_uniforms()
			rpg_hud._refresh_visuals()
		_show_campfire_rest(gtitle)
	else:
		_mark_gathered(gid)
		var rxp := int(g.get("xp", 22))
		var rgold := int(g.get("gold", 12))
		var item_id := str(g.get("item_id", gid))
		var iname := str(g.get("item_name", gtitle))
		var iicon := str(g.get("icon", "emblem_scroll.webp"))
		if rpg_hud != null:
			rpg_hud.hero_gold += rgold
			if rpg_hud.has_method("add_item_to_backpack"):
				var cat_it: Dictionary = GmPanelScript.find_item(item_id)
				if not cat_it.is_empty():
					rpg_hud.add_item_to_backpack(cat_it, 1)
				else:
					rpg_hud.add_item_to_backpack({
						"id": item_id,
						"name": iname,
						"cat": "material",
						"icon": iicon,
						"desc": "Surowiec zebrany na kontynencie %s" % current_land.capitalize(),
						"rarity": Color(0.54, 0.96, 0.68),
					}, 1)
			if rpg_hud.has_method("grant_local_xp"):
				var lvl_up: bool = rpg_hud.grant_local_xp(rxp)
				if lvl_up and audio != null:
					audio.sfx("common/level-up", 0.96, 0.03)
					if audio.has_method("play_hero_voice"):
						audio.play_hero_voice(_hero_race_key(), "shout", 0.90)
			else:
				rpg_hud._refresh_visuals()
		if hero != null and hero.has_method("show_damage_number"):
			hero.show_damage_number("+1 %s" % iname, Color(1.0, 0.92, 0.42), false)
		if audio != null:
			var is_wood2 := ("ziol" in iname.to_lower() or "kwiat" in iname.to_lower() or "drewn" in iname.to_lower() or "korzen" in iname.to_lower() or "grzyb" in iname.to_lower())
			audio.sfx("crafting/harvest-wood" if is_wood2 else "crafting/harvest-ore", 0.88, 0.07)
		show_combat_toast("✦ Zebrano: %s (+%d PD, +%d zł)" % [iname, rxp, rgold], Color(0.56, 0.98, 0.72))
	sync_hero()

func claim_treasure_reward(tr: Dictionary, lab_id: String = "", on_done: Callable = Callable()) -> bool:
	var tid := str(tr.get("id", ""))
	if tid.is_empty() or opened_treasures.has(tid) or _treasure_pending.has(tid):
		return false
	var req_lv := maxi(1, int(tr.get("min_level", 1)))
	var hero_lv: int = int(rpg_hud.hero_level) if rpg_hud != null else 1
	if not gm_noclip and hero_lv < req_lv:
		if audio != null:
			audio.sfx("ui/locked", 0.85, 0.04)
		show_combat_toast("🔒 Wymagany Poziom %d, aby otworzyć: %s (masz Poz. %d)!" % [req_lv, str(tr.get("title", "Skarb")), hero_lv], Color(1.0, 0.45, 0.32))
		return false
	if is_server_authoritative():
		var region_load := _region_load_id
		var point: Vector2 = labyrinth_room.hero_px if not lab_id.is_empty() and labyrinth_room != null else hero_pos
		var payload := {"type": "claim_treasure", "treasureId": tid, "position": {"x": point.x, "z": point.y}}
		if not lab_id.is_empty():
			payload["labyrinthId"] = lab_id
		_treasure_pending[tid] = true
		dispatch_server_action(payload, func(res: Dictionary) -> void:
			_treasure_pending.erase(tid)
			if region_load != _region_load_id:
				return
			var ok := bool(res.get("ok", false))
			var notice := str(res.get("notice", ""))
			if ok:
				if hero != null and hero.has_method("play_action"):
					hero.play_action("interact", "victory", 0.55)
				if audio != null:
					audio.sfx("ui/chest", 0.92, 0.04)
			if on_done.is_valid():
				on_done.call(notice)
			else:
				show_combat_toast(notice, Color(1.0, 0.92, 0.40) if ok else Color(1.0, 0.58, 0.38))
			sync_hero()
		)
		return true
	opened_treasures[tid] = true
	_refresh_treasure_nodes_visibility()
	if hero != null and hero.has_method("play_action"):
		hero.play_action("interact", "victory", 0.55)
	var rgold := int(tr.get("gold", 150))
	var rxp := int(tr.get("xp", 95))
	var ritem := str(tr.get("item_id", ""))
	if rpg_hud != null:
		rpg_hud.hero_gold += rgold
		if not ritem.is_empty() and rpg_hud.has_method("add_item_to_backpack"):
			var cat_it: Dictionary = GmPanelScript.find_item(ritem)
			if not cat_it.is_empty():
				rpg_hud.add_item_to_backpack(cat_it, 1)
		if rpg_hud.has_method("grant_local_xp"):
			var lvl_up: bool = rpg_hud.grant_local_xp(rxp)
			if lvl_up and audio != null:
				audio.sfx("common/level-up", 0.95, 0.03)
		else:
			rpg_hud._refresh_visuals()
	if audio != null:
		audio.sfx("ui/chest", 0.92, 0.04)
	show_combat_toast("★ ODKRYTO SKARB: %s (+%d zł, +%d PD)" % [str(tr.get("title", "Skarb")), rgold, rxp], Color(1.0, 0.92, 0.40))
	sync_hero()
	return true

func _clear_ground_loot() -> void:
	for d: Dictionary in ground_loot:
		var nd = d.get("node", null)
		if is_instance_valid(nd):
			nd.queue_free()
	ground_loot.clear()

func _ground_loot_point(origin: Vector2) -> Vector2:
	var base_angle := randf() * TAU
	if origin.distance_to(hero_pos) < 44.0 and not origin.is_equal_approx(hero_pos):
		base_angle = (origin - hero_pos).angle()
	for step in 16:
		var angle := base_angle + TAU * float(step) / 16.0
		var point := origin + Vector2.from_angle(angle) * 32.0
		if is_walkable(point.x, point.y) and point.distance_to(hero_pos) > LOOT_PICKUP_RADIUS:
			return point
	return origin

func spawn_ground_loot(origin_world: Vector2, kind: String, label_txt: String, col: Color, icon_name: String, gold_val: int = 0, item_dict: Dictionary = {}, item_qty: int = 1, apply_local: bool = false, is_rare_beam: bool = false, server_drop: Dictionary = {}) -> void:
	var dest_w := _ground_loot_point(origin_world) if server_drop.is_empty() else Vector2(float(server_drop["x"]), float(server_drop["z"]))
	var start_s := iso(origin_world.x, origin_world.y, height_at(origin_world.x, origin_world.y))
	var dest_s := iso(dest_w.x, dest_w.y, height_at(dest_w.x, dest_w.y))

	var root_n := Node2D.new()
	root_n.position = start_s
	root_n.z_index = 2

	# Diablo-style pulsing ground halo + vertical rarity beam
	var fx_n := Node2D.new()
	fx_n.draw.connect(func() -> void:
		fx_n.draw_set_transform(Vector2(0, 2), 0.0, Vector2(1.0, 0.44))
		fx_n.draw_circle(Vector2.ZERO, 28.0 if is_rare_beam else 21.0, Color(col.r, col.g, col.b, 0.28))
		fx_n.draw_arc(Vector2.ZERO, 26.0 if is_rare_beam else 19.0, 0.0, TAU, 24, Color(col.r, col.g, col.b, 0.86), 2.5, true)
		fx_n.draw_set_transform(Vector2.ZERO)
		if is_rare_beam:
			fx_n.draw_rect(Rect2(-6.0, -104.0, 12.0, 104.0), Color(col.r, col.g, col.b, 0.28), true)
			fx_n.draw_rect(Rect2(-2.2, -88.0, 4.4, 88.0), Color(1.0, 0.96, 0.84, 0.56), true)
	)
	root_n.add_child(fx_n)

	# Crisp item/coin icon sprite
	var icon_n := Sprite2D.new()
	var tex := load_tex("res://assets/ui/icons/" + icon_name)
	if tex != null:
		icon_n.texture = tex
		var sz := maxf(float(tex.get_width()), float(tex.get_height()))
		if sz > 1.0:
			var sc := (40.0 if is_rare_beam else 33.0) / sz
			icon_n.scale = Vector2(sc, sc)
	icon_n.position = Vector2(0.0, -16.0)
	root_n.add_child(icon_n)

	# Diablo-style readable loot nameplate (big outlined label for mobile screens)
	var lbl := Label.new()
	lbl.text = label_txt
	lbl.position = Vector2(-130.0, -58.0 if is_rare_beam else -50.0)
	lbl.size = Vector2(260.0, 28.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", MapStyle.body_font())
	lbl.add_theme_font_size_override("font_size", 17 if is_rare_beam else 16)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.015, 0.02, 0.98))
	lbl.add_theme_constant_override("outline_size", 6)
	root_n.add_child(lbl)

	ysort.add_child(root_n)
	ground_loot.append({
		"node": root_n,
		"icon": icon_n,
		"kind": kind,
		"label": label_txt,
		"color": col,
		"start_s": start_s,
		"dest_s": dest_s,
		"world_pos": dest_w,
		"gold": gold_val,
		"item": item_dict,
		"qty": item_qty,
		"server_drop": server_drop,
		"apply_local": apply_local,
		"age": 0.0,
	})

func _step_ground_loot(delta: float) -> void:
	if ground_loot.is_empty():
		return
	var alive: Array[Dictionary] = []
	for d: Dictionary in ground_loot:
		var nd: Node2D = d.get("node", null)
		if not is_instance_valid(nd):
			continue
		var age := float(d["age"]) + delta
		d["age"] = age
		if age > 120.0:
			nd.queue_free()
			continue
		if age < 0.36:
			var f := age / 0.36
			var p_lin: Vector2 = (d["start_s"] as Vector2).lerp(d["dest_s"] as Vector2, f)
			var arc_y := -sin(f * PI) * 48.0
			nd.position = p_lin + Vector2(0.0, arc_y)
		else:
			var bob := sin(age * 4.0) * 3.5
			var ico_n = d.get("icon", null)
			if is_instance_valid(ico_n):
				ico_n.position.y = -16.0 + bob
			nd.position = d["dest_s"]
			var drop: Dictionary = d["server_drop"]
			if not drop.is_empty():
				if bool(drop.get("removed", false)):
					nd.queue_free()
				else:
					if age >= 0.45:
						try_pickup_server_loot(drop, hero_pos, func(notice: String, success: bool) -> void:
							show_combat_toast(notice, Color(1.0, 0.88, 0.28) if success else Color(1.0, 0.58, 0.38))
						)
					alive.append(d)
				continue
			if age >= 0.45 and hero_pos.distance_to(d["world_pos"] as Vector2) <= LOOT_PICKUP_RADIUS:
				var col: Color = d["color"]
				if str(d["kind"]) == "gold":
					var gv := int(d["gold"])
					if bool(d["apply_local"]) and rpg_hud != null and gv > 0:
						rpg_hud.hero_gold += gv
						rpg_hud._refresh_visuals()
					if audio != null:
						audio.sfx("common/gold", 0.94, 0.06)
					if hero != null and hero.has_method("show_damage_number"):
						hero.show_damage_number("+%d zł" % gv, Color(1.0, 0.90, 0.28), false)
				else:
					var it_d: Dictionary = d["item"]
					var q := int(d["qty"])
					if bool(d["apply_local"]) and rpg_hud != null and not it_d.is_empty() and rpg_hud.has_method("add_item_to_backpack"):
						if not rpg_hud.add_item_to_backpack(it_d, q):
							alive.append(d)
							continue
					if audio != null:
						audio.sfx("common/loot", 0.94, 0.06)
					if hero != null and hero.has_method("show_damage_number"):
						hero.show_damage_number("+%d %s" % [q, str(it_d.get("name", d["label"]))], col, false)
				nd.queue_free()
				continue
		alive.append(d)
	ground_loot = alive

func server_loot_label(drop: Dictionary) -> String:
	var parts := PackedStringArray()
	var gold := int(drop.get("gold", 0))
	if gold > 0:
		parts.append("%d zł" % gold)
	for item: Dictionary in drop.get("items", []):
		var iid := str(item["id"])
		var item_def: Dictionary = GmPanelScript.find_item(iid)
		parts.append("%s ×%d" % [str(item_def.get("name", iid)), int(item["qty"])])
	return " • ".join(parts)

func try_pickup_server_loot(drop: Dictionary, position: Vector2, feedback: Callable) -> void:
	var point := Vector2(float(drop["x"]), float(drop["z"]))
	if position.distance_to(point) > LOOT_PICKUP_RADIUS:
		drop.erase("step_away")
		return
	if bool(drop.get("pending", false)) or bool(drop.get("step_away", false)) or Time.get_ticks_msec() < int(drop.get("retry_at", 0)):
		return
	var payload := {
		"type": "pickup_loot",
		"token": str(drop["token"]),
		"land": str(drop["land"]),
		"position": {"x": position.x, "z": position.y},
	}
	if drop.has("room"):
		payload["room"] = str(drop["room"])
	drop["pending"] = true
	dispatch_server_action(payload, func(res: Dictionary) -> void:
		drop["pending"] = false
		var ok := bool(res.get("ok", false))
		var code := str(res.get("errorCode", ""))
		drop["removed"] = ok or code == "NOT_FOUND"
		if ok and audio != null:
			audio.sfx("common/loot" if not (drop.get("items", []) as Array).is_empty() else "common/gold", 0.94, 0.05)
		if code == "BACKPACK_FULL":
			drop["step_away"] = true
		drop["retry_at"] = Time.get_ticks_msec() + 1800
		if feedback.is_valid():
			feedback.call(str(res.get("notice", "")), ok)
	)

func request_pve_defeat(target_id: String, point: Vector2, hp_cost: int, resolved: Callable) -> bool:
	return dispatch_server_action({
		"type": "pve_defeat",
		"targetId": target_id,
		"land": current_land,
		"drop": {"x": point.x, "z": point.y},
		"hpCost": clampi(hp_cost, 0, 5000),
	}, resolved)

func _report_surface_defeat(agent_id: String, origin: Vector2, hp_cost: int, elite: bool) -> bool:
	var region_load := _region_load_id
	return request_pve_defeat(agent_id, _ground_loot_point(origin), hp_cost, func(res: Dictionary) -> void:
		if region_load != _region_load_id:
			return
		var drop: Dictionary = res.get("lootDrop", {})
		var ok := bool(res.get("ok", false))
		if ok and not drop.is_empty():
			var items: Array = drop.get("items", [])
			var def: Dictionary = GmPanelScript.find_item(str(items[0]["id"])) if not items.is_empty() else {}
			var icon := str(def.get("icon", "gear-coin.webp"))
			spawn_ground_loot(origin, "gold" if items.is_empty() else "item", server_loot_label(drop), Color(1.0, 0.88, 0.28), icon, 0, {}, 0, false, elite, drop)
		show_combat_toast(str(res.get("notice", "")), Color(1.0, 0.84, 0.42) if ok else Color(1.0, 0.55, 0.36))
	)

func report_monster_kill(spawn_id: String, lvl: int, mname: String, hp_cost: int = 0, is_elite: bool = false, drop_pos: Vector2 = Vector2(-1.0, -1.0)) -> void:
	var base_xp := (18 + lvl * 7) * (3 if is_elite else 1)
	var hero_lv: int = int(rpg_hud.hero_level) if rpg_hud != null else 1
	var lv_diff := hero_lv - lvl
	var rxp := maxi(5, int(round(float(base_xp) * 0.25))) if lv_diff >= 5 else (maxi(8, int(round(float(base_xp) * 0.50))) if lv_diff >= 3 else base_xp)
	var rgold := (8 + lvl * 4) * (3 if is_elite else 1)
	var loot_origin := drop_pos if drop_pos.x >= 0.0 else hero_pos
	if _report_surface_defeat(spawn_id, loot_origin, hp_cost, is_elite):
		return
	if rpg_hud != null:
		# Offline/local mode: spawn physical Diablo drops that credit gold & items on walk-over!
		spawn_ground_loot(loot_origin, "gold", "★ %d Złota" % rgold, Color(1.0, 0.88, 0.28), "gear-coin.webp", rgold, {}, 1, true, is_elite)
		if is_elite:
			var core_it: Dictionary = GmPanelScript.find_item("mat_elite_core")
			if not core_it.is_empty():
				spawn_ground_loot(loot_origin, "item", "★ %s" % str(core_it.get("name", "Rdzeń Elity")), Color(0.96, 0.56, 1.0), str(core_it.get("icon", "emblem_crystal.webp")), 0, core_it, 1, true, true)
			var pot_it: Dictionary = GmPanelScript.find_item("potion_hp")
			if not pot_it.is_empty():
				spawn_ground_loot(loot_origin, "item", "★ %s" % str(pot_it.get("name", "Eliksir")), Color(1.0, 0.48, 0.42), str(pot_it.get("icon", "potion-hp.webp")), 0, pot_it, 1, true, false)
		elif randf() < 0.35:
			var pot_n: Dictionary = GmPanelScript.find_item("potion_hp")
			if not pot_n.is_empty():
				spawn_ground_loot(loot_origin, "item", "★ %s" % str(pot_n.get("name", "Eliksir")), Color(1.0, 0.48, 0.42), str(pot_n.get("icon", "potion-hp.webp")), 0, pot_n, 1, true, false)
		if rpg_hud.has_method("grant_local_xp"):
			var lvl_up: bool = rpg_hud.grant_local_xp(rxp)
			if lvl_up and audio != null:
				audio.sfx("common/level-up", 0.96, 0.03)
				if audio.has_method("play_hero_voice"):
					audio.play_hero_voice(_hero_race_key(), "shout", 0.92)
		else:
			rpg_hud._refresh_visuals()
	if is_elite:
		show_combat_toast("★ POKONANO ELITĘ: %s! (+%d PD) — podejdź po łup!" % [mname, rxp], Color(1.0, 0.86, 0.24))
	else:
		show_combat_toast("⚔ Pokonano: %s (Poz.%d) • +%d PD — łup na ziemi!" % [mname, lvl, rxp], Color(1.0, 0.78, 0.36))

func handle_hero_defeat() -> void:
	if in_labyrinth:
		exit_labyrinth()
	recall_channel = 0.0
	if audio != null:
		audio.sfx("common/player-death", 0.92)
		if audio.has_method("play_hero_voice"):
			audio.play_hero_voice(_hero_race_key(), "death", 1.0)
	if hero != null and hero.has_method("set_ki_mode"):
		ki_mode_timer = 0.0
		hero.set_ki_mode(false)
	if hero != null and hero.has_method("play_action"):
		hero.play_action("death", "hitheavy", 0.70)
	for ag: Dictionary in live_agents:
		if str(ag.get("kind", "")) == "monster":
			ag["cur_hp"] = int(ag.get("max_hp", 200))
			ag["dmg_dealt_to_hero"] = 0
			ag["atk_cd"] = 0.0
			ag["was_aggro"] = false
			var mnd = ag.get("node", null)
			if is_instance_valid(mnd):
				mnd.hp_ratio = 1.0
				mnd.queue_redraw()
	if not dispatch_server_action({"type": "hero_defeat"}):
		if rpg_hud != null:
			rpg_hud.hero_xp = maxf(0.0, floor(rpg_hud.hero_xp * 0.90))
			rpg_hud.hero_hp = maxf(1.0, round(rpg_hud.hero_max_hp * 0.65))
			rpg_hud.hero_ki = maxf(0.0, round(rpg_hud.hero_max_ki * 0.65))
			rpg_hud._sync_bar_uniforms()
			rpg_hud._refresh_visuals()
		teleport_to_capital()
		if hero != null and hero.has_method("play_action"):
			hero.play_action("respawn", "interact", 0.65)
		if audio != null:
			audio.sfx("common/respawn", 0.85)
	_clear_transient_combat_state()
	show_combat_toast("☠ PORAŻKA W WALCE! Tracisz 10% PD i budzisz się w bezpiecznej stolicy.", Color(1.0, 0.36, 0.28))

func _clear_transient_combat_state() -> void:
	locked_target_id = ""
	dodge_invuln_t = 0.0
	dodge_dash_t = 0.0
	dodge_dash_dir = Vector2.ZERO
	ki_channel_t = 0.0
	ki_channel_ki_rate = 0.0
	ki_channel_hp_rate = 0.0
	android_overheat_t = 0.0
	legend_streak = 0
	planetary_combo = 0
	hero_buffs.clear()
	active_circles.clear()
	delayed_seals.clear()
	active_hero_projectiles.clear()
	attack_buffer_t = 0.0
	attack_buffer_skill = -1
	attack_buffer_nid = ""
	perfect_dodge_cd = 0.0
	if boss_ai != null:
		boss_ai.clear_transient()
	for ag: Dictionary in live_agents:
		var mnd = ag.get("node", null)
		if is_instance_valid(mnd) and ("is_locked_target" in mnd):
			mnd.is_locked_target = false

func _hero_has_talent(nid: String) -> bool:
	return rpg_hud != null and rpg_hud.has_method("has_talent") and bool(rpg_hud.has_talent(nid))

func _get_planetary_terrain() -> String:
	if is_in_water(hero_pos.x, hero_pos.y):
		return "water"
	if height_at(hero_pos.x, hero_pos.y) >= 18.0 or current_land == "pyra" or current_land == "nexus":
		return "rock"
	return "forest"

func _android_max_charge() -> float:
	if _hero_has_talent("C7"):
		return 150.0
	if _hero_has_talent("C8"):
		return 70.0
	return 100.0

func is_free_ki_active() -> bool:
	return float(hero_buffs.get("overload_t", 0.0)) > 0.05 or float(hero_buffs.get("enlighten_t", 0.0)) > 0.05

func can_hero_cast_skill(nid: String) -> bool:
	if boss_ai != null and boss_ai.is_hero_stunned():
		show_combat_toast("★ Jesteś OGŁUSZONY!", Color(1.0, 0.86, 0.28))
		return false
	if _hero_race_key() == "android" and android_overheat_t > 0.05 and nid != "C4" and nid != "T":
		show_combat_toast("⚠ PRZEGRZANIE! Użyj Chłodzenia [C4] lub odczekaj %.1fs." % android_overheat_t, Color(1.0, 0.44, 0.32))
		return false
	return true

func _find_agent_idx_by_id(aid: String) -> int:
	if aid.is_empty():
		return -1
	for i in live_agents.size():
		if str(live_agents[i].get("id", "")) == aid:
			return i
	return -1

func set_locked_target(target_id: String) -> void:
	locked_target_id = target_id
	for ag: Dictionary in live_agents:
		var mnd = ag.get("node", null)
		if is_instance_valid(mnd) and ("is_locked_target" in mnd):
			var want := (not locked_target_id.is_empty()) and (str(ag.get("id", "")) == locked_target_id) and bool(ag.get("alive", true))
			if bool(mnd.is_locked_target) != want:
				mnd.is_locked_target = want
				mnd.queue_redraw()
	if combat_toast_lbl != null and combat_toast_lbl.visible:
		combat_toast_lbl.position.y = 104.0 if not locked_target_id.is_empty() else 18.0
	if rpg_hud != null and rpg_hud.has_method("_refresh_visuals"):
		rpg_hud._refresh_visuals()

func get_locked_target_info() -> Dictionary:
	if locked_target_id.is_empty():
		return {}
	var idx := _find_agent_idx_by_id(locked_target_id)
	if idx < 0:
		locked_target_id = ""
		return {}
	var ag: Dictionary = live_agents[idx]
	if not bool(ag.get("alive", true)) or hero_pos.distance_to(ag["pos"] as Vector2) > 420.0:
		set_locked_target("")
		return {}
	var sts: Array[String] = []
	if float(ag.get("burn_t", 0.0)) > 0.05: sts.append("burn")
	if float(ag.get("stun_t", 0.0)) > 0.05: sts.append("stun")
	if float(ag.get("slow_t", 0.0)) > 0.05: sts.append("slow")
	if float(ag.get("marked_t", 0.0)) > 0.05: sts.append("marked")
	if float(ag.get("seal_t", 0.0)) > 0.05: sts.append("seal")
	var weaks: Array[String] = []
	if boss_ai != null:
		weaks = boss_ai.weakness_tags_for(ag)
	return {
		"id": str(ag.get("id", "")),
		"name": str(ag.get("name", "Cel")),
		"level": int(ag.get("level", 1)),
		"hp": float(ag.get("cur_hp", 0)),
		"max_hp": float(ag.get("max_hp", 100)),
		"boss": bool(ag.get("is_elite", false)) or bool(ag.get("is_boss", false)),
		"statuses": sts,
		"weaknesses": weaks,
	}

func cycle_locked_target() -> void:
	var cands: Array[Dictionary] = []
	for ag: Dictionary in live_agents:
		var ak := str(ag.get("kind", ""))
		if (ak != "monster" and ak != "animal") or not bool(ag.get("alive", true)):
			continue
		var d := hero_pos.distance_to(ag["pos"] as Vector2)
		if d <= 280.0:
			cands.append({"id": str(ag.get("id", "")), "d": d, "node": ag.get("node", null)})
	if cands.is_empty():
		set_locked_target("")
		return
	cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
	var next_i := 0
	for i in cands.size():
		if str(cands[i]["id"]) == locked_target_id:
			next_i = (i + 1) % cands.size()
			break
	set_locked_target(str(cands[next_i]["id"]))
	var nd = cands[next_i]["node"]
	if combat_vfx != null and is_instance_valid(nd) and combat_vfx.has_method("spawn_target_reticle"):
		combat_vfx.spawn_target_reticle(nd.position, _hero_race_key(), 1.2)

func trigger_perfect_dodge() -> bool:
	if perfect_dodge_cd > 0.0:
		if hero != null and hero.has_method("show_damage_number"):
			hero.show_damage_number("UNIK!", Color(0.46, 0.98, 0.72), true)
		return false
	perfect_dodge_cd = CombatEngine.PERFECT_DODGE_COOLDOWN
	hero_buffs["perfect_dodge_emp_t"] = CombatEngine.PERFECT_DODGE_EMP_SEC
	if rpg_hud != null:
		var ki_add := float(rpg_hud.hero_max_ki) * CombatEngine.PERFECT_DODGE_KI_PCT
		rpg_hud.hero_ki = minf(float(rpg_hud.hero_max_ki), float(rpg_hud.hero_ki) + ki_add)
		rpg_hud._refresh_visuals()
	trigger_hitstop(0.028)
	trigger_camera_zoom_pulse(0.032, 0.24)
	if hero != null:
		if hero.has_method("show_damage_number"):
			hero.show_damage_number("★ IDEALNY UNIK! +KI", Color(0.32, 0.98, 1.0), true)
		if combat_vfx != null and combat_vfx.has_method("spawn_perfect_dodge_ring"):
			combat_vfx.spawn_perfect_dodge_ring(hero.position as Vector2, _hero_race_key())
	if audio != null:
		audio.sfx("ui/miss", 0.92, 0.04)
		audio.sfx("development/ki-charge", 0.62, 0.06)
	show_combat_toast("★ IDEALNY UNIK! +15%% KI • Następny cios +25%% obrażeń!", Color(0.36, 0.98, 1.0))
	return true

func perform_dodge(is_planetary_a1: bool = false) -> void:
	if in_interior or in_racial_trial or map_expanded or atlas_expanded:
		return
	if in_labyrinth and labyrinth_room != null and labyrinth_room.has_method("perform_labyrinth_dodge"):
		labyrinth_room.perform_labyrinth_dodge(is_planetary_a1)
		return
	recall_channel = 0.0
	ki_channel_t = 0.0
	var race_k := _hero_race_key()
	var s_dir := motion if (move_pointer != -1 and motion.length_squared() > 0.01) else Vector2.ZERO
	var explicit_world_dir := Vector2.ZERO
	if s_dir.length_squared() < 0.01:
		var kd := Vector2.ZERO
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): kd.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): kd.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): kd.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): kd.y += 1.0
		if kd.length_squared() > 0.01:
			s_dir = kd.normalized()
		elif boss_ai != null and boss_ai.has_method("get_evasion_dir_for_hero"):
			var evade_w: Vector2 = boss_ai.get_evasion_dir_for_hero()
			if evade_w.length_squared() > 0.01:
				explicit_world_dir = evade_w.normalized()
		if explicit_world_dir.length_squared() < 0.01 and s_dir.length_squared() < 0.01:
			explicit_world_dir = aim_world_dir if aim_world_dir.length_squared() > 0.01 else Vector2(1.0, 0.0)
	if explicit_world_dir.length_squared() > 0.01:
		dodge_dash_dir = explicit_world_dir.normalized()
	else:
		dodge_dash_dir = CombatEngine.iso_screen_to_world_dir(s_dir)
	aim_world_dir = dodge_dash_dir
	var dash_mult := 1.0
	if is_planetary_a1 and racial_trials_engine != null:
		dash_mult = float(racial_trials_engine.get_ability_variant_mods("A1").get("dash_mult", 1.0))
	dodge_dash_t = 0.26 * dash_mult
	dodge_invuln_t = 0.52 if is_planetary_a1 else 0.46
	var was_perfect := boss_ai != null and boss_ai.has_method("is_hero_in_imminent_danger") and bool(boss_ai.is_hero_in_imminent_danger())
	if is_planetary_a1:
		if _hero_has_talent("A3") or _hero_has_talent("A7"):
			hero_buffs["dodge_empower_t"] = 4.5
		if _hero_has_talent("A8"):
			hero_buffs["dodge_def_t"] = 4.5
	if hero != null:
		# Cancel any attack recovery lock immediately so dodge feels snappy mid-combo!
		if "one_shot_until" in hero:
			hero.one_shot_until = 0.0
		var face_dash := CombatEngine.world_dir_to_iso_screen(dodge_dash_dir)
		if face_dash.length_squared() > 0.01 and hero.has_method("face"):
			hero.face(face_dash)
		if hero.has_method("play_action"):
			hero.play_action("dodge", "dodge", 0.34)
		if not was_perfect and hero.has_method("show_damage_number"):
			hero.show_damage_number("UNIK!", Color(0.46, 0.98, 0.72), false)
		if combat_vfx != null:
			if combat_vfx.has_method("spawn_dash_afterimage"):
				var dash_to: Vector2 = (hero.position as Vector2) + face_dash * 88.0
				combat_vfx.spawn_dash_afterimage(hero.position as Vector2, dash_to, race_k)
			if combat_vfx.has_method("spawn_footstep_fx"):
				combat_vfx.spawn_footstep_fx(hero.position as Vector2, get_theme_land(current_land), is_in_water(hero_pos.x, hero_pos.y), true)
	if was_perfect:
		trigger_perfect_dodge()
	# Sudden dodge dash startles nearby wildlife fauna
	_scatter_nearby_fauna(hero_pos, 64.0)
	if audio != null:
		audio.sfx("common/dodge", 0.90, 0.05)
		if audio.has_method("play_hero_voice"):
			audio.play_hero_voice(race_k, "dodge", 0.90)

func start_ki_channel(dur: float = 2.0, ki_pct: float = 0.28, hp_pct: float = 0.0) -> void:
	if in_interior or in_labyrinth or map_expanded or atlas_expanded or rpg_hud == null:
		return
	recall_channel = 0.0
	target_pos = Vector2(-1.0, -1.0)
	ki_channel_t = maxf(0.4, dur)
	ki_channel_ki_rate = (float(rpg_hud.hero_max_ki) * ki_pct) / ki_channel_t
	ki_channel_hp_rate = (float(rpg_hud.hero_max_hp) * hp_pct) / ki_channel_t
	if hero != null:
		if hero.has_method("play_action"):
			hero.play_action("channel", "channel", ki_channel_t)
		if combat_vfx != null and combat_vfx.has_method("spawn_channel_ring"):
			combat_vfx.spawn_channel_ring(hero.position, _hero_race_key(), ki_channel_t)
	if audio != null:
		audio.sfx("development/ki-charge", 0.78)

func _spawn_ground_circle(world_p: Vector2, radius: float, life: float, kind: String, def_bonus: float, slow_pct: float, burn_dps: float) -> void:
	active_circles.append({
		"pos": world_p,
		"radius": radius,
		"life": life,
		"max_life": life,
		"kind": kind,
		"def_bonus": def_bonus,
		"slow_pct": slow_pct,
		"burn_dps": burn_dps,
		"tick_acc": 0.0,
	})
	if combat_vfx != null and combat_vfx.has_method("spawn_light_circle"):
		combat_vfx.spawn_light_circle(iso(world_p.x, world_p.y, height_at(world_p.x, world_p.y)), radius * 0.72, _hero_race_key(), life, kind)

func _grant_hero_shield(amount: float, dur: float, reflect_pct: float = 0.0) -> void:
	if rpg_hud == null:
		return
	rpg_hud.hero_shield_hp = maxf(float(rpg_hud.hero_shield_hp), amount)
	rpg_hud.hero_shield_timer = maxf(float(rpg_hud.hero_shield_timer), dur)
	if reflect_pct > 0.0:
		hero_buffs["reflect_pct"] = maxf(float(hero_buffs.get("reflect_pct", 0.0)), reflect_pct)
	if audio != null and audio.has_method("play_hero_voice"):
		audio.play_hero_voice(_hero_race_key(), "guard", 0.88)
	if hero != null and combat_vfx != null:
		combat_vfx.spawn_shield_dome(hero.position, _hero_race_key())
		if hero.has_method("show_damage_number"):
			hero.show_damage_number("+%d OSŁONA" % int(round(amount)), Color(0.42, 0.94, 1.0), false)

func _sync_agent_status_flags(ag: Dictionary) -> void:
	var mnode = ag.get("node", null)
	if not is_instance_valid(mnode) or not ("status_flags" in mnode):
		return
	var flags: Dictionary = {}
	if float(ag.get("burn_t", 0.0)) > 0.05: flags["burn"] = true
	if float(ag.get("stun_t", 0.0)) > 0.05: flags["stun"] = true
	if float(ag.get("slow_t", 0.0)) > 0.05: flags["slow"] = true
	if float(ag.get("marked_t", 0.0)) > 0.05: flags["marked"] = true
	if float(ag.get("seal_t", 0.0)) > 0.05: flags["seal"] = true
	mnode.status_flags = flags
	mnode.queue_redraw()

func _apply_damage_to_agent(h_idx: int, raw_dmg: int, is_crit: bool, race_k: String, kill_heal_pct: float, apply_burn: float = 0.0, apply_stun: float = 0.0, apply_slow: float = 0.0, apply_mark: float = 0.0, elements: Array[String] = []) -> bool:
	if h_idx < 0 or h_idx >= live_agents.size():
		return false
	var target: Dictionary = live_agents[h_idx]
	if not bool(target.get("alive", true)):
		return false
	var is_animal := (str(target.get("kind", "")) == "animal")
	var is_boss := bool(target.get("is_boss", false))
	var m_lvl := int(target.get("level", 1))
	var is_el := bool(target.get("is_elite", false))
	var el_tag := ""
	var dmg := maxi(4, raw_dmg)
	var is_hell_w := bool(target.get("is_hell_warrior", false))
	if is_hell_w and hell_warriors_ai != null and target.get("hell_inst") is Dictionary:
		var use_els_hw: Array[String] = elements if not elements.is_empty() else (boss_ai.hero_attack_elements(race_k, "R", 0, false, ki_mode_timer > 0.0) if boss_ai != null else ["physical"])
		var hw_inst: Dictionary = target["hell_inst"]
		var hw_pos: Vector2 = target["pos"] as Vector2
		var to_hero_w := (hero_pos - hw_pos).normalized() if hero_pos.distance_squared_to(hw_pos) > 0.01 else Vector2(0.0, 1.0)
		var hw_face: Vector2 = hw_inst.get("facing", Vector2(0.0, 1.0)) as Vector2
		var from_behind := hw_face.dot(to_hero_w) < -0.25
		var is_melee_hit := hero_pos.distance_to(hw_pos) <= 135.0
		var hw_res: Dictionary = hell_warriors_ai.apply_damage_to_warrior(hw_inst, float(raw_dmg), use_els_hw, is_melee_hit, from_behind)
		if bool(hw_res.get("riposte_triggered", false)):
			var r_dmg := int(hw_res.get("riposte_damage", 240))
			if boss_ai != null:
				boss_ai._deal_raw_damage_to_hero(r_dmg, target, "RIPOSTA!")
			show_combat_toast("⚔ %s SKONTROWAŁ RIPOSTĄ! Wstrzymaj ataki wręcz podczas czerwonej postawy!" % str(target.get("name", "Wojownik")), Color(1.0, 0.28, 0.32))
			var rnode = target.get("node", null)
			if is_instance_valid(rnode) and rnode.has_method("play_action"):
				rnode.play_action("attack", "idle", 0.55)
			return false
		dmg = int(hw_res.get("damage", dmg))
		target["cur_hp"] = int(hw_inst.get("hp", 0))
		target["boss_shield_active"] = float(hw_inst.get("active_defense_t", 0.0)) > 0.05
		var hnode = target.get("node", null)
		if is_instance_valid(hnode):
			hnode.boss_phase = int(hw_inst.get("phase_index", 0)) + 1
			hnode.boss_shield_active = bool(target["boss_shield_active"])
			if bool(hw_res.get("shield_broken", false)):
				show_combat_toast("★ PRZEŁAMANIE GARDY %s! (+30%% obrażeń)" % str(target.get("name", "")).to_upper(), Color(0.42, 0.96, 1.0))
			if bool(hw_res.get("phase_shifted", false)):
				show_combat_toast("🔥 %s wchodzi w FAZĘ %d!" % [str(target.get("name", "")), int(hw_inst.get("phase_index", 0)) + 1], Color(1.0, 0.56, 0.22))
				if combat_vfx != null:
					combat_vfx.spawn_ki_burst(hnode.position, "legend", 210.0)
			elif int(target["cur_hp"]) > 0 and hnode.has_method("play_action") and float(hw_inst.get("active_defense_t", 0.0)) <= 0.05:
				hnode.play_action("hit", "idle", 0.35)
	elif not is_animal and boss_ai != null:
		var use_els: Array[String] = elements if not elements.is_empty() else boss_ai.hero_attack_elements(race_k, "R", 0, false, ki_mode_timer > 0.0)
		var emod: Dictionary = boss_ai.compute_element_modifier(target, use_els)
		dmg = maxi(3, int(round(float(dmg) * float(emod.get("mult", 1.0)))))
		el_tag = str(emod.get("tag", ""))
		target["cur_hp"] = maxi(0, int(target.get("cur_hp", 200)) - dmg)
	else:
		target["cur_hp"] = maxi(0, int(target.get("cur_hp", 200)) - dmg)
	if apply_burn > 0.0:
		target["burn_t"] = maxf(float(target.get("burn_t", 0.0)), apply_burn)
		target["burn_dps"] = maxf(float(target.get("burn_dps", 0.0)), maxf(8.0, float(dmg) * 0.22))
		if audio != null and audio.has_method("play_status_sfx"):
			audio.play_status_sfx("burn", 0.78)
	if apply_stun > 0.0 and not is_animal:
		target["stun_t"] = maxf(float(target.get("stun_t", 0.0)), apply_stun)
		if audio != null and audio.has_method("play_status_sfx"):
			audio.play_status_sfx("stun", 0.82)
	if apply_slow > 0.0:
		target["slow_t"] = maxf(float(target.get("slow_t", 0.0)), apply_slow)
		if audio != null and audio.has_method("play_status_sfx"):
			audio.play_status_sfx("slow", 0.76)
	if apply_mark > 0.0:
		target["marked_t"] = maxf(float(target.get("marked_t", 0.0)), apply_mark)
	if is_animal and int(target["cur_hp"]) > 0:
		target["flee_t"] = 4.5
	var mnode = target.get("node", null)
	if is_crit:
		trigger_camera_shake(4.5, 0.14)
		trigger_hitstop(0.032)
	elif combo_step == 3:
		trigger_hitstop(0.044)
	# Physical knockback impulse on non-boss enemies (damped cleanly in boss_ai_iso.step_monster_ai)
	if not is_animal and not is_boss and int(target["cur_hp"]) > 0:
		var push_v: Vector2 = (target["pos"] as Vector2) - hero_pos
		if push_v.length_squared() > 0.04:
			var kb_mag := 92.0 if (is_crit or combo_step == 3) else 48.0
			target["kb_vel"] = push_v.normalized() * kb_mag
	if audio != null:
		audio.sfx("common/hit-crit" if is_crit else "common/hit", 0.94 if is_crit else 0.88)
		if int(target["cur_hp"]) > 0 and audio.has_method("play_monster_hurt"):
			audio.play_monster_hurt(str(target.get("actor_id", "")), is_boss, bool(target.get("boss_shield_active", false)), str(target.get("boss_id", "")))
	if is_instance_valid(mnode):
		mnode.hp_ratio = clampf(float(target["cur_hp"]) / maxf(float(target["max_hp"]), 1.0), 0.0, 1.0)
		_sync_agent_status_flags(target)
		if mnode.has_method("trigger_hit_flash"):
			var flash_c := Color(2.0, 1.85, 1.25, 1.0) if is_crit else (Color(1.4, 2.0, 2.0, 1.0) if el_tag == "SŁABOŚĆ!" else Color(1.85, 1.55, 1.40, 1.0))
			mnode.trigger_hit_flash(flash_c, 0.15 if is_crit else 0.11)
		if combat_vfx != null:
			combat_vfx.spawn_impact(mnode.position, race_k, is_crit)
		if mnode.has_method("show_damage_number"):
			var tag := "KRYT! -" if is_crit else "-"
			var dcol := Color(1.0, 0.86, 0.22) if is_crit else Color(1.0, 0.42, 0.26)
			if el_tag == "SŁABOŚĆ!":
				tag = "SŁABOŚĆ! -" if not is_crit else "SŁABOŚĆ KRYT! -"
				dcol = Color(0.36, 0.98, 1.0)
			elif el_tag == "ODPORNOŚĆ":
				tag = "ODP. -"
				dcol = Color(0.68, 0.72, 0.80)
			mnode.show_damage_number("%s%d" % [tag, dmg], dcol, is_crit or el_tag == "SŁABOŚĆ!")
	if not is_animal and boss_ai != null and int(target["cur_hp"]) > 0:
		boss_ai.on_agent_damaged(target, dmg, apply_stun, elements)
	if int(target["cur_hp"]) <= 0:
		if is_boss:
			trigger_hitstop(0.055)
			trigger_camera_zoom_pulse(0.09, 0.65)
		elif is_el:
			trigger_hitstop(0.042)
		var hp_cost := int(target.get("dmg_dealt_to_hero", 0))
		if not is_animal and boss_ai != null:
			if boss_ai.on_agent_killed(target, hp_cost):
				return false # Monster revived via traits.revive!
		target["dmg_dealt_to_hero"] = 0
		target["alive"] = false
		target["was_aggro"] = false
		target["burn_t"] = 0.0
		target["stun_t"] = 0.0
		target["slow_t"] = 0.0
		target["marked_t"] = 0.0
		target["seal_t"] = 0.0
		target["flee_t"] = 0.0
		target["death_hide_t"] = 0.85
		if not is_boss:
			target["respawn_t"] = 22.0 if is_animal else (45.0 if is_el else 11.0)
		if str(target.get("id", "")) == locked_target_id:
			set_locked_target("")
		if kill_heal_pct > 0.0 and rpg_hud != null:
			rpg_hud.hero_hp = minf(rpg_hud.hero_max_hp, rpg_hud.hero_hp + rpg_hud.hero_max_hp * kill_heal_pct)
		if race_k == "planetary" and _hero_has_talent("A5"):
			hero_buffs["kill_spd_t"] = 5.0
		if is_instance_valid(mnode):
			mnode.hp_ratio = 0.0
			_sync_agent_status_flags(target)
			if (is_el or is_boss) and combat_vfx != null:
				combat_vfx.spawn_ki_burst(mnode.position, race_k, 210.0 if is_boss else 145.0)
			if mnode.has_method("play_action"):
				mnode.play_action("death", "hit", 0.85)
		if audio != null:
			audio.play_monster_sfx(str(target.get("actor_id", "")), "die", str(target.get("boss_id", "")))
		if is_animal:
			if not _report_surface_defeat(str(target["id"]), target["pos"] as Vector2, hp_cost, false):
				_report_local_animal_kill(target)
		elif not is_boss:
			if not bool(target.get("is_minion", false)):
				report_monster_kill(str(target["id"]), m_lvl, str(target.get("name", "Potwór")), hp_cost, is_el, target["pos"] as Vector2)
			if world_events != null:
				world_events.on_agent_killed(str(target.get("id", "")))
			if quest_engine != null:
				quest_engine.on_monster_killed(str(target.get("actor_id", "")), current_land, str(target.get("id", "")))
		return true
	elif is_instance_valid(mnode) and mnode.has_method("play_action"):
		mnode.play_action("hit", "hit", 0.28)
	return false

func _scatter_nearby_fauna(origin: Vector2, radius: float = 58.0) -> void:
	for ag: Dictionary in live_agents:
		if str(ag.get("kind", "")) != "animal" or not bool(ag.get("alive", true)):
			continue
		var ap: Vector2 = ag["pos"]
		if origin.distance_to(ap) <= radius:
			ag["flee_t"] = maxf(float(ag.get("flee_t", 0.0)), 3.2)
			var nd = ag.get("node", null)
			if combat_vfx != null and is_instance_valid(nd) and combat_vfx.has_method("spawn_footstep_fx"):
				combat_vfx.spawn_footstep_fx(nd.position as Vector2, get_theme_land(current_land), false, false)

func _hero_race_key() -> String:
	if rpg_hud != null and rpg_hud.has_method("_race_key"):
		return str(rpg_hud._race_key())
	return str({"pyra": "legend", "verdant": "planetary", "aether": "sage", "nexus": "android"}.get(hero_race_land if hero_race_land != "" else current_land, "legend"))

func _hero_aim_screen_dir(best_idx: int) -> Vector2:
	if best_idx >= 0 and hero != null:
		var mnd = live_agents[best_idx].get("node", null)
		if is_instance_valid(mnd):
			var d: Vector2 = (mnd.position as Vector2) - (hero.position as Vector2)
			if d.length_squared() > 1.0:
				return d.normalized()
	var dir_map := {
		"right": Vector2(1.0, 0.0), "down-right": Vector2(0.7, 0.7), "down": Vector2(0.0, 1.0),
		"down-left": Vector2(-0.7, 0.7), "left": Vector2(-1.0, 0.0), "up-left": Vector2(-0.7, -0.7),
		"up": Vector2(0.0, -1.0), "up-right": Vector2(0.7, -0.7),
	}
	var d_name := str(hero.direction) if hero != null else "down-right"
	return dir_map.get(d_name, Vector2(0.7, 0.7)) as Vector2

func _activate_ki_mode_visuals(race_k: String, duration_sec: float = 20.0) -> void:
	ki_mode_timer = duration_sec
	if race_k == "legend" and rpg_hud != null:
		rpg_hud.hero_res = 100.0
	elif race_k == "android":
		android_overheat_t = 0.0
	if hero != null and hero.has_method("set_ki_mode"):
		hero.ki_race = race_k
		if bool(hero.ki_mode_active):
			hero.set_ki_remaining(duration_sec)
			hero.play_action("kitransform", "kiskillc")
		else:
			hero.set_ki_mode(true, duration_sec)
	trigger_camera_shake(13.0, 0.60)
	trigger_camera_zoom_pulse(0.085, 0.62)
	trigger_hitstop(0.042)
	_scatter_nearby_fauna(hero_pos, 95.0)
	if combat_vfx != null and hero != null:
		combat_vfx.spawn_transform_pillar(hero.position, race_k)
	if audio != null:
		if audio.has_method("play_transform_sfx"):
			audio.play_transform_sfx(race_k)
		else:
			audio.sfx("development/ki-charge", 0.95)
	show_combat_toast("✦ FORMA KI AKTYWNA (%ds) — +25%% ATK, +15%% DEF, +10%% SPD i aura KI!" % int(round(duration_sec)), Color(0.42, 0.98, 1.0))

func activate_ki_mode_gm(duration_sec: float = 20.0) -> void:
	if not can_use_gm():
		return
	_gm_ki_preview = true
	_activate_ki_mode_visuals(_hero_race_key(), duration_sec)

func perform_combat_attack(skill_idx: int, surge_mult: float = 1.0, node_id: String = "") -> void:
	var nid := node_id
	if nid.is_empty():
		nid = rpg_hud.get_hotbar_node(skill_idx) if (rpg_hud != null and rpg_hud.has_method("get_hotbar_node")) else ("R" if skill_idx == 0 else ("T" if skill_idx == 5 else "A1"))
	if in_labyrinth and labyrinth_room != null:
		if labyrinth_room.has_method("perform_labyrinth_skill"):
			labyrinth_room.perform_labyrinth_skill(skill_idx, nid)
		elif labyrinth_room.has_method("perform_labyrinth_attack"):
			labyrinth_room.perform_labyrinth_attack()
		return
	if in_interior or in_racial_trial or map_expanded or atlas_expanded:
		return
	recall_channel = 0.0
	ki_channel_t = 0.0
	var race_k := _hero_race_key()
	if not can_hero_cast_skill(nid):
		if skill_idx == 0 and attack_buffer_t <= 0.0:
			attack_buffer_t = CombatEngine.ATTACK_BUFFER_SEC
			attack_buffer_skill = skill_idx
			attack_buffer_nid = nid
		return
	var is_ranged_race := race_k in ["sage", "android"]
	var passives: Dictionary = rpg_hud.get_talent_passives() if (rpg_hud != null and rpg_hud.has_method("get_talent_passives")) else {}
	var spec: Dictionary = rpg_hud.get_skill_spec(nid) if (rpg_hud != null and rpg_hud.has_method("get_skill_spec")) else {}
	var variant_mods: Dictionary = racial_trials_engine.get_ability_variant_mods(nid) if racial_trials_engine != null else {}
	surge_mult *= float(variant_mods.get("damage_mult", 1.0))
	var range_mult := (1.0 + float(passives.get("rangeMult", 0.0))) * float(variant_mods.get("range_mult", 1.0))
	var base_reach := (235.0 if is_ranged_race else 132.0) if skill_idx == 0 else float(spec.get("radius", 220.0))
	if race_k == "legend" and nid == "C4" and _hero_has_talent("C7"):
		base_reach *= 1.50
	elif race_k == "planetary" and nid == "B1" and _hero_has_talent("B8"):
		base_reach *= 1.40
	var reach := base_reach * range_mult

	# Manual input world direction (stick/WASD) > explicit locked target > persistent aim_world_dir!
	var manual_s := motion if (move_pointer != -1 and motion.length_squared() > 0.01) else Vector2.ZERO
	if manual_s.length_squared() < 0.01:
		var kd := Vector2.ZERO
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): kd.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): kd.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): kd.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): kd.y += 1.0
		if kd.length_squared() > 0.01:
			manual_s = kd.normalized()
	var manual_w := CombatEngine.iso_screen_to_world_dir(manual_s) if manual_s.length_squared() > 0.01 else Vector2.ZERO
	var locked_idx := _find_agent_idx_by_id(locked_target_id)
	var has_valid_lock := locked_idx >= 0 and bool(live_agents[locked_idx].get("alive", true)) and hero_pos.distance_to(live_agents[locked_idx]["pos"] as Vector2) <= reach * 1.15
	var locked_pos := (live_agents[locked_idx]["pos"] as Vector2) if has_valid_lock else Vector2.ZERO
	var attack_world_dir := CombatEngine.resolve_aim_world_dir(manual_w, aim_world_dir, hero_pos, locked_pos, has_valid_lock)
	aim_world_dir = attack_world_dir

	# Find target(s): basic melee uses real directional cone/arc hitbox; skills honor lock or nearest in reach
	var best_idx := locked_idx if has_valid_lock else -1
	var best_d := hero_pos.distance_to(locked_pos) if has_valid_lock else reach
	var is_aoe := bool(spec.get("aoe", false)) or nid == "T"
	var hit_indices: Array[int] = []
	var nearby_foes := 0
	for idx in live_agents.size():
		var ag: Dictionary = live_agents[idx]
		var ag_k := str(ag.get("kind", ""))
		if (ag_k != "monster" and ag_k != "animal") or not bool(ag.get("alive", true)):
			continue
		var d := hero_pos.distance_to(ag["pos"] as Vector2)
		if d <= 165.0:
			nearby_foes += 1
		if skill_idx > 0 and (locked_idx < 0 or best_idx < 0):
			if d < best_d:
				best_d = d
				best_idx = idx
		if is_aoe and d <= reach:
			hit_indices.append(idx)

	var aim_dir := CombatEngine.world_dir_to_iso_screen(attack_world_dir)
	if skill_idx > 0 and best_idx >= 0 and hero != null:
		var tpos: Vector2 = live_agents[best_idx]["pos"]
		var dv := tpos - hero_pos
		if dv.length_squared() > 0.01:
			aim_world_dir = dv.normalized()
			attack_world_dir = aim_world_dir
			aim_dir = CombatEngine.world_dir_to_iso_screen(attack_world_dir)
	if hero != null and aim_dir.length_squared() > 0.01 and hero.has_method("face"):
		hero.face(aim_dir)
	var target_node = live_agents[best_idx].get("node", null) if best_idx >= 0 else null
	var base_atk := int(rpg_hud.get_total_attack()) if (rpg_hud != null and rpg_hud.has_method("get_total_attack")) else 34
	var hero_lv: int = int(rpg_hud.hero_level) if rpg_hud != null else 1
	var crit_pct: float = float(rpg_hud.get_total_crit()) if (rpg_hud != null and rpg_hud.has_method("get_total_crit")) else 6.0
	var kill_heal_pct := float(passives.get("killHealPct", 0.0))
	var shield_mult := float(passives.get("shieldMult", 1.0))

	# Global damage multiplier (passives, Forma KI, Perfect Dodge empower, racial buffs)
	var dmg_scale := (1.0 + float(passives.get("dmgMult", 0.0))) * maxf(surge_mult, 1.0)
	if ki_mode_timer > 0.0:
		dmg_scale *= 1.25
	if float(hero_buffs.get("perfect_dodge_emp_t", 0.0)) > 0.05:
		dmg_scale *= CombatEngine.PERFECT_DODGE_EMP_MULT
		hero_buffs["perfect_dodge_emp_t"] = 0.0
	if race_k == "legend" and rpg_hud != null:
		if world_time - last_combat_time >= 5.0 and _hero_has_talent("C5") and float(rpg_hud.hero_res) < 20.0:
			rpg_hud.hero_res = 20.0
		dmg_scale *= (1.0 + float(rpg_hud.hero_res) * 0.001)
		if float(hero_buffs.get("rage_t", 0.0)) > 0.05:
			dmg_scale *= (1.40 if _hero_has_talent("B7") else 1.30)
		if _hero_has_talent("A8") and nearby_foes <= 1:
			dmg_scale *= 1.25
	if float(hero_buffs.get("overload_t", 0.0)) > 0.05:
		dmg_scale *= 1.40
	if float(hero_buffs.get("enlighten_t", 0.0)) > 0.05:
		dmg_scale *= 1.30
	if skill_idx > 0 and float(hero_buffs.get("meditate_emp_t", 0.0)) > 0.05:
		dmg_scale *= 1.25
		hero_buffs["meditate_emp_t"] = 0.0

	# ==========================================================================
	# 1) FORMA KI [T]
	# ==========================================================================
	if nid == "T" or skill_idx == 5:
		if rpg_hud != null and rpg_hud.has_method("is_hotbar_skill_unlocked") and not rpg_hud.is_hotbar_skill_unlocked(5):
			show_combat_toast("Forma KI [T] odblokowuje się od poz. 20 w drzewku [K] (wymaga A9, B9 lub C9)!", Color(1.0, 0.68, 0.34))
			return
		_gm_ki_preview = false
		_activate_ki_mode_visuals(race_k, 20.0)
		if not hit_indices.is_empty():
			last_combat_time = world_time
			for h_idx in hit_indices:
				var dmg_t := maxi(12, int(round(float(base_atk) * 2.10 * dmg_scale)))
				_apply_damage_to_agent(h_idx, dmg_t, false, race_k, kill_heal_pct, 3.0 if race_k == "legend" else 0.0, 0.8)
		return

	# ==========================================================================
	# 2) SELF / UTILITY / SPECIAL NON-STANDARD SKILLS BY RACE
	# ==========================================================================
	if race_k == "legend":
		if nid == "B4":
			hero_buffs["rage_t"] = 8.0
			if hero != null:
				hero.play_action("sk_B4", "skillb")
				if hero.has_method("show_damage_number"):
					hero.show_damage_number("GNIEW +ATK!", Color(1.0, 0.48, 0.18), true)
				if combat_vfx != null and combat_vfx.has_method("spawn_channel_ring"):
					combat_vfx.spawn_channel_ring(hero.position, race_k, 1.0)
			if audio != null: audio.play_race_skill(race_k, "B4")
			return
		if nid == "B9":
			hero_buffs["last_flame_t"] = 5.0
			_grant_hero_shield((40.0 + float(rpg_hud.hero_max_hp) * 0.28) * shield_mult, 5.5)
			if hero != null:
				hero.play_action("sk_B9", "guard")
				if hero.has_method("show_damage_number"):
					hero.show_damage_number("OSTATNI PŁOMIEŃ!", Color(1.0, 0.78, 0.24), true)
			if audio != null: audio.play_race_skill(race_k, "B9")
			return
	elif race_k == "android":
		if nid == "B1":
			var ref_p := 0.25 if (_hero_has_talent("B5") or _hero_has_talent("B7")) else 0.0
			_grant_hero_shield((36.0 + float(rpg_hud.hero_max_hp) * 0.24) * shield_mult, 6.5, ref_p)
			if hero != null: hero.play_action("guard", "guard")
			if audio != null: audio.play_race_skill(race_k, "B1")
			return
		if nid == "C4":
			android_overheat_t = 0.0
			if rpg_hud != null:
				rpg_hud.hero_res = 0.0
				var heal_c4 := float(rpg_hud.hero_max_hp) * 0.10
				rpg_hud.hero_hp = minf(float(rpg_hud.hero_max_hp), float(rpg_hud.hero_hp) + heal_c4)
				if hero != null and hero.has_method("show_damage_number"):
					hero.show_damage_number("CHŁODZENIE +%d" % int(round(heal_c4)), Color(0.32, 0.96, 1.0), false)
			if hero != null:
				hero.play_action("channel", "channel", 0.65)
				if combat_vfx != null and combat_vfx.has_method("spawn_channel_ring"):
					combat_vfx.spawn_channel_ring(hero.position, race_k, 0.9)
			if audio != null: audio.play_race_skill(race_k, "C4")
			return
		if nid == "B9":
			hero_buffs["fortify_t"] = 6.0
			_grant_hero_shield((50.0 + float(rpg_hud.hero_max_hp) * 0.30) * shield_mult, 6.0, 0.25)
			if hero != null:
				hero.play_action("sk_B9", "skillb")
				if hero.has_method("show_damage_number"):
					hero.show_damage_number("FORTYFIKACJA +60% OBR", Color(0.36, 0.94, 1.0), true)
			if audio != null: audio.play_race_skill(race_k, "B9")
			return
		if nid == "C9":
			hero_buffs["overload_t"] = 6.0
			android_overheat_t = 0.0
			if hero != null:
				hero.play_action("sk_C9", "skillc")
				if hero.has_method("show_damage_number"):
					hero.show_damage_number("PRZECIĄŻENIE 0 KI!", Color(0.28, 0.98, 1.0), true)
				if combat_vfx != null:
					combat_vfx.spawn_ki_burst(hero.position, race_k, 160.0)
			if audio != null: audio.play_race_skill(race_k, "C9")
			return
	elif race_k == "planetary":
		if nid == "A1":
			perform_dodge(true)
			return
		if nid == "C1":
			var hot_pct := 0.18 if _hero_has_talent("C6") else 0.12
			hero_buffs["hot_t"] = 4.0
			hero_buffs["hot_rate"] = (float(rpg_hud.hero_max_hp) * hot_pct) / 4.0 if rpg_hud != null else 6.0
			if _hero_has_talent("C8") and rpg_hud != null:
				rpg_hud.hero_ki = minf(float(rpg_hud.hero_max_ki), float(rpg_hud.hero_ki) + 15.0)
			if hero != null:
				hero.play_action("channel", "channel", 0.65)
				if hero.has_method("show_damage_number"):
					hero.show_damage_number("KORZENNY ODDECH", Color(0.42, 0.98, 0.58), false)
				if combat_vfx != null and combat_vfx.has_method("spawn_channel_ring"):
					combat_vfx.spawn_channel_ring(hero.position, race_k, 1.2)
			if audio != null: audio.play_race_skill(race_k, "C1")
			return
		if nid == "C4":
			var ref_p := 0.25 if _hero_has_talent("C7") else 0.0
			_grant_hero_shield((38.0 + float(rpg_hud.hero_max_hp) * 0.26) * shield_mult, 7.0, ref_p)
			if hero != null: hero.play_action("guard", "guard")
			if audio != null: audio.play_race_skill(race_k, "C4")
			return
		if nid == "C9":
			if rpg_hud != null:
				var h9 := float(rpg_hud.hero_max_hp) * 0.40
				rpg_hud.hero_hp = minf(float(rpg_hud.hero_max_hp), float(rpg_hud.hero_hp) + h9)
				_grant_hero_shield(float(rpg_hud.hero_max_hp) * 0.20 * shield_mult, 7.0)
				if hero != null and hero.has_method("show_damage_number"):
					hero.show_damage_number("+%d ODRODZENIE!" % int(round(h9)), Color(0.38, 1.0, 0.62), true)
			_spawn_ground_circle(hero_pos, 145.0, 3.5, "light", 0.12, 0.0, 0.0)
			if hero != null: hero.play_action("sk_C9", "skillc")
			if audio != null: audio.play_race_skill(race_k, "C9")
			return
	elif race_k == "sage":
		if nid == "B1":
			var sh_dur := 8.5 if _hero_has_talent("B3") else 6.5
			var ref_s := 0.25 if (_hero_has_talent("B5") or _hero_has_talent("B8")) else 0.0
			_grant_hero_shield((36.0 + float(rpg_hud.hero_max_hp) * 0.25) * shield_mult, sh_dur, ref_s)
			if hero != null: hero.play_action("guard", "guard")
			if audio != null: audio.play_race_skill(race_k, "B1")
			return
		if nid == "C1":
			start_ki_channel(1.6, 0.30, 0.0)
			if _hero_has_talent("C6"):
				hero_buffs["meditate_emp_t"] = 6.0
			if audio != null: audio.play_race_skill(race_k, "C1")
			return
		if nid == "C4":
			start_ki_channel(1.8, 0.0, 0.30 if _hero_has_talent("C7") else 0.20)
			if audio != null: audio.play_race_skill(race_k, "C4")
			return
		if nid == "B9":
			_spawn_ground_circle(hero_pos, 220.0, 8.0, "temple", 0.30, 0.40, 0.0)
			if hero != null:
				hero.play_action("sk_B9", "skillb")
				if hero.has_method("show_damage_number"):
					hero.show_damage_number("ŚWIĄTYNIA ŚWIATŁA!", Color(1.0, 0.92, 0.48), true)
			if audio != null: audio.play_race_skill(race_k, "B9")
			return
		if nid == "C9":
			hero_buffs["enlighten_t"] = 8.0
			if hero != null:
				hero.play_action("sk_C9", "skillc")
				if hero.has_method("show_damage_number"):
					hero.show_damage_number("OŚWIECENIE 0 KI!", Color(0.62, 0.94, 1.0), true)
				if combat_vfx != null and combat_vfx.has_method("spawn_channel_ring"):
					combat_vfx.spawn_channel_ring(hero.position, race_k, 1.6)
			if audio != null: audio.play_race_skill(race_k, "C9")
			return

	# ==========================================================================
	# 3) OFFENSIVE ATTACKS & SKILLS (ANIMATION + VFX + RACIAL MECHANICS)
	# ==========================================================================
	var skill_mult := 1.0 if skill_idx == 0 else float(spec.get("mult", 1.65))
	var apply_burn := 0.0
	var apply_stun := 0.0
	var apply_slow := 0.0
	var apply_mark := 0.0
	var push_back := 0.0
	var guaranteed_crit := false

	var cur_combo_step := 0
	var melee_arc_hits: Array[Dictionary] = []
	var spawned_hero_proj := false
	if skill_idx == 0:
		var combo_clips := ["attack", "attack2", "attack3", "finisher"]
		cur_combo_step = combo_step % 4
		var chosen := "heavy_strike" if (gm_form_active and hero != null and bool(hero.is_gm_avatar)) else str(combo_clips[cur_combo_step])
		combo_step = (combo_step + 1) % 4
		combo_reset_t = 2.4
		skill_mult *= CombatEngine.combo_damage_mult(cur_combo_step)
		if hero != null and hero.has_method("play_action"):
			hero.play_action(chosen, "heavy_strike" if gm_form_active else "attack")
		# Forward micro-lunge on melee hit 3 & finisher 4 (strictly respects walkable terrain!)
		if not is_ranged_race:
			var lunge_d := CombatEngine.combo_lunge_dist(cur_combo_step)
			if lunge_d > 0.1:
				try_move(attack_world_dir * lunge_d)
				sync_hero()
			melee_arc_hits = CombatEngine.query_melee_arc_targets(
				hero_pos,
				attack_world_dir,
				reach,
				CombatEngine.combo_arc_half_rad(cur_combo_step),
				live_agents,
				30.0
			)
			if not melee_arc_hits.is_empty():
				best_idx = int(melee_arc_hits[0]["idx"])
				target_node = live_agents[best_idx].get("node", null)
				hit_indices.clear()
				for mh: Dictionary in melee_arc_hits:
					hit_indices.append(int(mh["idx"]))
		else:
			var shot_dir := CombatEngine.soft_aim_ranged_dir(hero_pos, attack_world_dir, reach, live_agents, locked_idx if has_valid_lock else -1, 28.0)
			aim_world_dir = shot_dir
			aim_dir = CombatEngine.world_dir_to_iso_screen(shot_dir)
			if hero != null and hero.has_method("face"):
				hero.face(aim_dir)
			var proj_end_w := hero_pos + shot_dir * reach
			var proj_end_iso := iso(proj_end_w.x, proj_end_w.y, height_at(proj_end_w.x, proj_end_w.y))
			if combat_vfx != null and hero != null:
				if gm_form_active and bool(hero.is_gm_avatar) and combat_vfx.has_method("spawn_gm_heavy_strike"):
					combat_vfx.spawn_gm_heavy_strike(hero.position, aim_dir)
					trigger_camera_shake(8.0, 0.24)
				else:
					combat_vfx.spawn_bolt(hero.position, proj_end_iso, race_k, 1.25 if cur_combo_step == 3 else 1.0)
			_spawn_hero_projectile(hero_pos, shot_dir, reach, race_k, cur_combo_step, base_atk, hero_lv, crit_pct, skill_mult, dmg_scale, kill_heal_pct, guaranteed_crit, passives)
			spawned_hero_proj = true
		if not is_ranged_race and combat_vfx != null and hero != null:
			if gm_form_active and bool(hero.is_gm_avatar) and combat_vfx.has_method("spawn_gm_heavy_strike"):
				combat_vfx.spawn_gm_heavy_strike(hero.position, aim_dir)
				trigger_camera_shake(8.0, 0.24)
			else:
				combat_vfx.spawn_slash(hero.position, aim_dir, race_k, 1.25 if cur_combo_step == 3 else (1.04 if cur_combo_step == 2 else 0.92), cur_combo_step % 2 == 1)
		if audio != null:
			if gm_form_active and hero != null and bool(hero.is_gm_avatar):
				audio.play_gm_sfx("gm_heavy_strike", 0.96, 0.04)
			elif audio.has_method("play_hero_combo_attack"):
				audio.play_hero_combo_attack(race_k, cur_combo_step, ki_mode_timer > 0.0)
			else:
				audio.play_race_skill(race_k, "R")
		if race_k == "planetary":
			planetary_combo = (planetary_combo + 1) % 3
			if planetary_combo == 0:
				skill_mult *= 1.30
			if float(hero_buffs.get("dodge_empower_t", 0.0)) > 0.05:
				hero_buffs["dodge_empower_t"] = 0.0
				if _hero_has_talent("A3"):
					skill_mult *= 1.25
				if _hero_has_talent("A7"):
					guaranteed_crit = true
		elif race_k == "android" and rpg_hud != null:
			android_last_shot_t = world_time
			var charge_add := (4.0 * (0.85 if _hero_has_talent("C3") else 1.0)) * float(passives.get("resGainMult", 1.0))
			var max_c := _android_max_charge()
			rpg_hud.hero_res = minf(max_c, float(rpg_hud.hero_res) + charge_add)
			if float(rpg_hud.hero_res) >= max_c - 0.1 and not _hero_has_talent("C8") and ki_mode_timer <= 0.0:
				android_overheat_t = 1.0 if _hero_has_talent("C2") else 2.0
				show_combat_toast("⚠ PRZEGRZANIE RDZENIA (%.1fs)!" % android_overheat_t, Color(1.0, 0.42, 0.28))
		elif race_k == "sage" and _hero_has_talent("B2"):
			var near_circle := false
			for ci: Dictionary in active_circles:
				if hero_pos.distance_to(ci["pos"] as Vector2) < 95.0:
					near_circle = true
					break
			if not near_circle:
				_spawn_ground_circle(hero_pos, 118.0, 6.0, "light", 0.10, 0.22 if _hero_has_talent("B6") else 0.0, 0.0)
		if spawned_hero_proj:
			last_combat_time = world_time
			return
	else:
		var is_gm_hero := gm_form_active and hero != null and bool(hero.is_gm_avatar)
		var clip_name := "ki_blast" if is_gm_hero else str(spec.get("clip", "skill"))
		var fb_name := "ki_blast" if is_gm_hero else str(spec.get("fb", "skill"))
		if hero != null and hero.has_method("play_action"):
			hero.play_action(clip_name, fb_name)
		if audio != null:
			if is_gm_hero:
				audio.play_gm_sfx("gm_ki_blast", 0.96, 0.04)
			else:
				audio.play_race_skill(race_k, nid)
		var end_pos: Vector2 = (target_node.position as Vector2) if is_instance_valid(target_node) else (hero.position + aim_dir * 165.0)
		if is_gm_hero and combat_vfx != null and combat_vfx.has_method("spawn_gm_ki_blast"):
			combat_vfx.spawn_gm_ki_blast(hero.position, end_pos, float(hero.get_gm_lift_px()))
			trigger_camera_shake(9.5, 0.30)

		if race_k == "legend":
			if nid == "A1":
				if _hero_has_talent("A7"): skill_mult *= 1.35
				if _hero_has_talent("A2"): apply_burn = 3.5
				if combat_vfx != null and hero != null: combat_vfx.spawn_slash(hero.position, aim_dir, race_k, 1.45, false)
			elif nid == "B1":
				apply_stun = 1.2
				_grant_hero_shield((30.0 + float(rpg_hud.hero_max_hp) * 0.22) * shield_mult, 6.0)
			elif nid == "C1":
				if _hero_has_talent("C3"): apply_burn = 4.0
				if combat_vfx != null and hero != null: combat_vfx.spawn_ki_burst(hero.position, race_k, 175.0)
			elif nid == "A4":
				var pre_a4: Vector2 = hero.position if hero != null else Vector2.ZERO
				if best_idx >= 0:
					var to_t := ((live_agents[best_idx]["pos"] as Vector2) - hero_pos)
					if to_t.length() > 28.0:
						try_move(to_t.normalized() * minf(to_t.length() - 22.0, 120.0))
						sync_hero()
				if combat_vfx != null and hero != null:
					combat_vfx.spawn_dash_afterimage(pre_a4, hero.position, race_k)
					combat_vfx.spawn_slash(hero.position, aim_dir, race_k, 1.5, true)
			elif nid == "C4":
				var spent_z := float(rpg_hud.hero_res) if rpg_hud != null else 0.0
				if rpg_hud != null and ki_mode_timer <= 0.0:
					rpg_hud.hero_res = 0.0
				skill_mult = (1.0 + spent_z / 50.0) * (1.25 if _hero_has_talent("C8") else 1.0)
				apply_burn = 3.5
				if combat_vfx != null and hero != null: combat_vfx.spawn_ki_burst(hero.position, race_k, 210.0 if _hero_has_talent("C7") else 160.0)
			elif nid == "A9":
				if combat_vfx != null and hero != null:
					combat_vfx.spawn_slash(hero.position, aim_dir, race_k, 1.75, false)
					combat_vfx.spawn_ki_burst(end_pos, race_k, 145.0)
			elif nid == "C9":
				apply_burn = 5.0
				if combat_vfx != null and hero != null:
					combat_vfx.spawn_ki_burst(hero.position, race_k, 240.0)
					if combat_vfx.has_method("spawn_lightning_strike"):
						combat_vfx.spawn_lightning_strike(end_pos + Vector2(0.0, -340.0), end_pos, race_k, 4.4)
		elif race_k == "android":
			if nid == "A1":
				apply_mark = 6.0
				if best_idx >= 0:
					set_locked_target(str(live_agents[best_idx]["id"]))
				if combat_vfx != null and hero != null:
					combat_vfx.spawn_bolt(hero.position, end_pos, race_k, 1.15)
					combat_vfx.spawn_target_reticle(end_pos, race_k, 1.6)
			elif nid == "C1":
				var spent_c := float(rpg_hud.hero_res) if rpg_hud != null else 0.0
				if rpg_hud != null:
					rpg_hud.hero_res = 0.0
				skill_mult = 1.0 + spent_c / 50.0
				if combat_vfx != null and hero != null:
					combat_vfx.spawn_beam(hero.position, end_pos, race_k, 26.0, 0.42)
			elif nid == "A4":
				if combat_vfx != null and hero != null:
					combat_vfx.spawn_bolt(hero.position, end_pos, race_k, 1.25)
					combat_vfx.spawn_bolt(hero.position + Vector2(0, -10), end_pos + Vector2(8, -6), race_k, 1.15)
					combat_vfx.spawn_bolt(hero.position + Vector2(0, 10), end_pos + Vector2(-8, 6), race_k, 1.15)
					if combat_vfx.has_method("spawn_lightning_strike"):
						combat_vfx.spawn_lightning_strike(hero.position + Vector2(0.0, -48.0), end_pos + Vector2(0.0, -42.0), race_k, 3.8)
			elif nid == "B4":
				apply_stun = 1.2
				push_back = 55.0
				if combat_vfx != null and hero != null:
					combat_vfx.spawn_ki_burst(hero.position, race_k, 175.0)
					if combat_vfx.has_method("spawn_lightning_strike"):
						combat_vfx.spawn_lightning_strike(hero.position + Vector2(0.0, -340.0), hero.position, race_k, 4.4)
			elif nid == "A9":
				if best_idx >= 0:
					var thp_r := float(live_agents[best_idx].get("cur_hp", 100)) / maxf(1.0, float(live_agents[best_idx].get("max_hp", 100)))
					if thp_r < 0.30:
						skill_mult = 6.0
				if combat_vfx != null and hero != null:
					combat_vfx.spawn_target_reticle(end_pos, race_k, 1.4)
					combat_vfx.spawn_beam(hero.position, end_pos, race_k, 32.0, 0.48)
					if combat_vfx.has_method("spawn_lightning_strike"):
						combat_vfx.spawn_lightning_strike(end_pos + Vector2(0.0, -360.0), end_pos, race_k, 4.8)
		elif race_k == "planetary":
			if nid == "B1":
				apply_slow = 3.5
				if _hero_has_talent("B8"): apply_stun = 1.0
				if combat_vfx != null and hero != null: combat_vfx.spawn_ki_burst(hero.position, race_k, 165.0)
				if _hero_has_talent("B5"):
					delayed_seals.append({"target_id": "", "pos": hero_pos, "life": 0.85, "dmg": int(round(float(base_atk) * 1.10 * dmg_scale)), "splash_r": reach, "spawn_burn_circle": false, "grant_ki": 0.0, "kind": "shockwave"})
			elif nid == "A4" or nid == "A9":
				if combat_vfx != null and hero != null: combat_vfx.spawn_ki_burst(hero.position, race_k, 185.0)
			elif nid == "B4":
				var pre_b4: Vector2 = hero.position if hero != null else Vector2.ZERO
				apply_stun = 1.4
				if best_idx >= 0:
					var leap_v := (live_agents[best_idx]["pos"] as Vector2) - hero_pos
					if leap_v.length() > 30.0:
						try_move(leap_v.normalized() * minf(leap_v.length() - 20.0, 145.0))
						sync_hero()
				if _hero_has_talent("B7"):
					_grant_hero_shield(float(rpg_hud.hero_max_hp) * 0.16 * shield_mult, 5.0)
				if combat_vfx != null and hero != null:
					combat_vfx.spawn_dash_afterimage(pre_b4, hero.position, race_k)
					combat_vfx.spawn_ki_burst(hero.position, race_k, 190.0)
			elif nid == "B9":
				apply_stun = 1.5
				if combat_vfx != null and hero != null: combat_vfx.spawn_ki_burst(hero.position, race_k, 230.0)
		elif race_k == "sage":
			if nid == "A1":
				if combat_vfx != null and hero != null:
					combat_vfx.spawn_bolt(hero.position, end_pos, race_k, 1.2)
					combat_vfx.spawn_target_reticle(end_pos, race_k, 3.0)
				if best_idx >= 0:
					var tid := str(live_agents[best_idx]["id"])
					live_agents[best_idx]["seal_t"] = 3.0
					_sync_agent_status_flags(live_agents[best_idx])
					delayed_seals.append({
						"target_id": tid,
						"pos": live_agents[best_idx]["pos"] as Vector2,
						"life": 3.0,
						"dmg": maxi(14, int(round(float(base_atk) * 2.00 * dmg_scale))),
						"splash_r": 120.0 if _hero_has_talent("A5") else 0.0,
						"spawn_burn_circle": _hero_has_talent("A7"),
						"grant_ki": 15.0 if _hero_has_talent("A8") else 0.0,
						"kind": "seal",
					})
					last_combat_time = world_time
				return
			elif nid == "A4":
				if combat_vfx != null and hero != null:
					combat_vfx.spawn_beam(hero.position, end_pos, race_k, 24.0, 0.45)
					if combat_vfx.has_method("spawn_lightning_strike"):
						combat_vfx.spawn_lightning_strike(hero.position + Vector2(0.0, -52.0), end_pos + Vector2(0.0, -44.0), race_k, 3.8)
			elif nid == "B4":
				var c_pos: Vector2 = (live_agents[best_idx]["pos"] as Vector2) if best_idx >= 0 else hero_pos
				_spawn_ground_circle(c_pos, 160.0, 6.0, "slow", 0.0, 0.40, 0.0)
				apply_slow = 4.0
			elif nid == "A9":
				var c9_pos: Vector2 = (live_agents[best_idx]["pos"] as Vector2) if best_idx >= 0 else hero_pos
				var c9_iso: Vector2 = iso(c9_pos.x, c9_pos.y, height_at(c9_pos.x, c9_pos.y))
				_spawn_ground_circle(c9_pos, 190.0, 1.2, "light", 0.0, 0.25, 0.0)
				if combat_vfx != null and combat_vfx.has_method("spawn_lightning_strike"):
					combat_vfx.spawn_lightning_strike(c9_iso + Vector2(0.0, -360.0), c9_iso, race_k, 4.6)
				delayed_seals.append({
					"target_id": str(live_agents[best_idx]["id"]) if best_idx >= 0 else "",
					"pos": c9_pos,
					"life": 1.15,
					"dmg": maxi(24, int(round(float(base_atk) * 4.20 * dmg_scale))),
					"splash_r": 190.0,
					"spawn_burn_circle": false,
					"grant_ki": 0.0,
					"kind": "shockwave",
				})
				last_combat_time = world_time
				return

	if not is_aoe and skill_idx > 0 and best_idx >= 0:
		hit_indices = [best_idx]
	if hit_indices.is_empty():
		return

	last_combat_time = world_time
	# Active Combat Stage 2: real hits generate KI so aggressive play fuels skills!
	if skill_idx == 0 and rpg_hud != null:
		var ki_gain := CombatEngine.combo_ki_gain(cur_combo_step)
		rpg_hud.hero_ki = minf(float(rpg_hud.hero_max_ki), float(rpg_hud.hero_ki) + ki_gain)
	# Legend real-hit Ember generation (+4, +6 w/ C2) & A3 streak haste!
	if race_k == "legend" and skill_idx == 0 and rpg_hud != null:
		var ember_gain := (6.0 if _hero_has_talent("C2") else 4.0) * float(passives.get("resGainMult", 1.0))
		rpg_hud.hero_res = minf(100.0, float(rpg_hud.hero_res) + ember_gain)
		if _hero_has_talent("A3"):
			legend_streak += 1
			if legend_streak >= 3:
				legend_streak = 0
				hero_buffs["streak_haste_t"] = 4.0

	# Planetary B6: +5 Ki per enemy hit by Impuls Ziemi!
	if race_k == "planetary" and nid == "B1" and _hero_has_talent("B6") and rpg_hud != null:
		rpg_hud.hero_ki = minf(float(rpg_hud.hero_max_ki), float(rpg_hud.hero_ki) + float(hit_indices.size()) * 5.0)

	var atk_elements: Array[String] = []
	if boss_ai != null:
		atk_elements = boss_ai.hero_attack_elements(race_k, nid, skill_idx, is_aoe, ki_mode_timer > 0.0)
	var any_kill := false
	for hi_pos in hit_indices.size():
		var h_idx: int = hit_indices[hi_pos]
		var target: Dictionary = live_agents[h_idx]
		var m_lvl := int(target.get("level", 1))
		var lv_penalty := 0.65 if (m_lvl - hero_lv >= 3) else 1.0
		var tgt_crit := crit_pct
		var cleave_mult := 1.0 if (hi_pos == 0 or skill_idx > 0) else 0.78
		var tgt_mult := skill_mult * dmg_scale * cleave_mult
		if float(target.get("marked_t", 0.0)) > 0.05:
			tgt_crit += 15.0
			if race_k == "android" and _hero_has_talent("A7"):
				tgt_mult *= 1.40
		var is_crit := guaranteed_crit or (randf() * 100.0 < tgt_crit)
		var crit_mult := 1.55 if is_crit else 1.0
		var dmg := maxi(8, int(round(float(base_atk) * tgt_mult * lv_penalty * crit_mult * randf_range(0.92, 1.16))))
		var hit_stun := apply_stun
		if skill_idx == 0 and not bool(target.get("is_boss", false)):
			hit_stun = maxf(hit_stun, CombatEngine.combo_stagger_sec(cur_combo_step, is_crit))
		if push_back > 0.0 and str(target.get("kind", "")) == "monster":
			var away := ((target["pos"] as Vector2) - hero_pos).normalized()
			var cand_pb := (target["pos"] as Vector2) + away * push_back
			if is_walkable(cand_pb.x, cand_pb.y):
				target["pos"] = cand_pb
				var pnd = target.get("node", null)
				if is_instance_valid(pnd):
					pnd.position = iso(cand_pb.x, cand_pb.y, height_at(cand_pb.x, cand_pb.y))
		if _apply_damage_to_agent(h_idx, dmg, is_crit, race_k, kill_heal_pct, apply_burn, hit_stun, apply_slow, apply_mark, atk_elements):
			any_kill = true

	if any_kill and skill_idx != 5 and hero != null and hero.has_method("play_action"):
		hero.play_action("victory", "interact", 0.55)

func _spawn_hero_projectile(
	origin_w: Vector2,
	dir_w: Vector2,
	max_range: float,
	race_k: String,
	cur_combo_step: int,
	base_atk: int,
	hero_lv: int,
	crit_pct: float,
	skill_mult: float,
	dmg_scale: float,
	kill_heal_pct: float,
	guaranteed_crit: bool,
	passives: Dictionary
) -> void:
	var dir_n := dir_w.normalized() if dir_w.length_squared() > 0.001 else Vector2(1.0, 0.0)
	var pierce_max := 2 if cur_combo_step == 3 else 1
	active_hero_projectiles.append({
		"pos": origin_w,
		"dir": dir_n,
		"speed": 410.0,
		"traveled": 0.0,
		"max_dist": maxf(max_range, 160.0),
		"hit_r": 22.0 if cur_combo_step == 3 else 18.0,
		"pierce_left": pierce_max,
		"hit_ids": {},
		"race_k": race_k,
		"combo_step": cur_combo_step,
		"base_atk": base_atk,
		"hero_lv": hero_lv,
		"crit_pct": crit_pct,
		"skill_mult": skill_mult,
		"dmg_scale": dmg_scale,
		"kill_heal_pct": kill_heal_pct,
		"guaranteed_crit": guaranteed_crit,
		"passives": passives.duplicate(true),
	})

func _step_hero_projectiles(delta: float) -> void:
	if active_hero_projectiles.is_empty():
		return
	var pi := active_hero_projectiles.size() - 1
	while pi >= 0:
		var pr: Dictionary = active_hero_projectiles[pi]
		var prev_p: Vector2 = pr["pos"] as Vector2
		var dir: Vector2 = pr["dir"] as Vector2
		var step_d := float(pr.get("speed", 410.0)) * delta
		var next_p := prev_p + dir * step_d
		pr["pos"] = next_p
		pr["traveled"] = float(pr.get("traveled", 0.0)) + step_d
		var hit_r := float(pr.get("hit_r", 18.0))
		var hit_ids: Dictionary = pr["hit_ids"]
		var race_k := str(pr.get("race_k", "sage"))
		var cur_step := int(pr.get("combo_step", 0))
		var base_atk := int(pr.get("base_atk", 34))
		var hero_lv := int(pr.get("hero_lv", 1))
		var crit_pct := float(pr.get("crit_pct", 6.0))
		var skill_mult := float(pr.get("skill_mult", 1.0))
		var dmg_scale := float(pr.get("dmg_scale", 1.0))
		var kill_heal_pct := float(pr.get("kill_heal_pct", 0.0))
		var guaranteed_crit := bool(pr.get("guaranteed_crit", false))
		var atk_elements: Array[String] = boss_ai.hero_attack_elements(race_k, "R", 0, false, ki_mode_timer > 0.0) if boss_ai != null else []

		var pierce_left := int(pr.get("pierce_left", 1))
		var any_kill := false
		for idx in live_agents.size():
			if pierce_left <= 0:
				break
			var ag: Dictionary = live_agents[idx]
			var ak := str(ag.get("kind", ""))
			if (ak != "monster" and ak != "animal") or not bool(ag.get("alive", true)):
				continue
			var aid := str(ag.get("id", str(idx)))
			if hit_ids.has(aid):
				continue
			var body_pad := 14.0 if bool(ag.get("is_boss", false)) else (10.0 if bool(ag.get("is_elite", false)) else 7.0)
			if CombatEngine.segment_hits_circle(prev_p, next_p, ag["pos"] as Vector2, hit_r + body_pad):
				hit_ids[aid] = true
				pierce_left -= 1
				pr["pierce_left"] = pierce_left
				last_combat_time = world_time
				if rpg_hud != null:
					rpg_hud.hero_ki = minf(float(rpg_hud.hero_max_ki), float(rpg_hud.hero_ki) + CombatEngine.combo_ki_gain(cur_step))
				var m_lvl := int(ag.get("level", 1))
				var lv_penalty := 0.65 if (m_lvl - hero_lv >= 3) else 1.0
				var tgt_crit := crit_pct
				var tgt_mult := skill_mult * dmg_scale
				if float(ag.get("marked_t", 0.0)) > 0.05:
					tgt_crit += 15.0
					if race_k == "android" and _hero_has_talent("A7"):
						tgt_mult *= 1.40
				var is_crit := guaranteed_crit or (randf() * 100.0 < tgt_crit)
				var crit_mult := 1.55 if is_crit else 1.0
				var dmg := maxi(8, int(round(float(base_atk) * tgt_mult * lv_penalty * crit_mult * randf_range(0.92, 1.16))))
				var hit_stun := CombatEngine.combo_stagger_sec(cur_step, is_crit) if not bool(ag.get("is_boss", false)) else 0.0
				if _apply_damage_to_agent(idx, dmg, is_crit, race_k, kill_heal_pct, 0.0, hit_stun, 0.0, 0.0, atk_elements):
					any_kill = true
				# Android A8 Multishot bounce from impacted target
				if race_k == "android" and _hero_has_talent("A8"):
					var anchor_p: Vector2 = ag["pos"] as Vector2
					var tnode = ag.get("node", null)
					var extras := 0
					for ei in live_agents.size():
						if ei == idx or extras >= 2:
							continue
						var eag: Dictionary = live_agents[ei]
						var ek := str(eag.get("kind", ""))
						if (ek != "monster" and ek != "animal") or not bool(eag.get("alive", true)):
							continue
						if anchor_p.distance_to(eag["pos"] as Vector2) <= 145.0:
							extras += 1
							var edmg := maxi(5, int(round(float(base_atk) * 0.40 * dmg_scale)))
							if combat_vfx != null and is_instance_valid(tnode) and is_instance_valid(eag.get("node", null)):
								combat_vfx.spawn_bolt((tnode as Node2D).position, (eag["node"] as Node2D).position, race_k, 0.75)
							if _apply_damage_to_agent(ei, edmg, false, race_k, kill_heal_pct):
								any_kill = true
		if any_kill and hero != null and hero.has_method("play_action"):
			hero.play_action("victory", "interact", 0.55)
		if pierce_left <= 0 or float(pr.get("traveled", 0.0)) >= float(pr.get("max_dist", 220.0)):
			active_hero_projectiles.remove_at(pi)
		pi -= 1

func _report_local_animal_kill(target: Dictionary) -> void:
	var aname := str(target.get("name", "Zwierzę"))
	var agold := randi_range(6, 14)
	var axp := 14
	spawn_ground_loot(target["pos"] as Vector2, "gold", "★ %d Złota" % agold, Color(1.0, 0.88, 0.28), "gear-coin.webp", agold, {}, 1, true, false)
	if randf() < 0.45:
		var hpot: Dictionary = GmPanelScript.find_item("potion_hp_small")
		if not hpot.is_empty():
			spawn_ground_loot(target["pos"] as Vector2, "item", "★ %s" % str(hpot.get("name", "Mikstura")), Color(1.0, 0.52, 0.42), str(hpot.get("icon", "potion-hp.webp")), 0, hpot, 1, true, false)
	if rpg_hud != null and rpg_hud.has_method("grant_local_xp"):
		var lvl_up: bool = rpg_hud.grant_local_xp(axp)
		if lvl_up and audio != null:
			audio.sfx("common/level-up", 0.95, 0.03)
	show_combat_toast("⚔ Upolowano: %s (+%d PD) — podejdź po łup!" % [aname, axp], Color(1.0, 0.84, 0.42))

func open_npc_dialogue(ag: Dictionary) -> void:
	if ag.is_empty() or dialogue_strip == null:
		return
	active_talk_agent = ag
	var node = ag.get("node", null)
	dialogue_strip.open_dialogue({
		"id": str(ag.get("id", "")),
		"name": str(ag.get("name", "Mieszkaniec")),
		"role": str(ag.get("role", "Obywatel")),
		"quest_mark": str(ag.get("quest_mark", "")),
		"land": current_land,
		"actor": node,
		"is_interior": false,
	})
	btn_talk_npc.visible = false

func open_interior_dialogue(npc_name: String, b_title: String, b_role: String, actor_node, service_cb: Callable) -> void:
	if dialogue_strip == null:
		return
	active_talk_agent = {}
	dialogue_strip.open_dialogue({
		"id": b_role,
		"name": npc_name,
		"role": b_title,
		"quest_mark": "",
		"land": current_land,
		"actor": actor_node,
		"is_interior": true,
		"building_role": b_role,
		"service_cb": service_cb,
	})

func enter_labyrinth_by_id(lab_id: String) -> void:
	if labyrinth_room == null:
		return
	var found: Dictionary = {}
	for lab: Dictionary in labyrinths_data:
		if str(lab.get("id", "")) == lab_id:
			found = lab
			break
	if found.is_empty():
		return
	var req_lv := maxi(1, int(found.get("level", 6)))
	var hero_lv: int = int(rpg_hud.hero_level) if rpg_hud != null else 1
	if not gm_noclip and hero_lv < req_lv:
		if audio != null:
			audio.sfx("ui/locked", 0.85, 0.04)
		show_combat_toast("🔒 Wymagany Poziom %d, aby wejść do: %s (masz Poz. %d)!" % [req_lv, str(found.get("title", "Labirynt")), hero_lv], Color(1.0, 0.45, 0.32))
		return
	if audio != null:
		audio.sfx("ui/portal", 0.88, 0.04)
	if dialogue_strip != null:
		dialogue_strip.close_dialogue(false)
	active_talk_agent = {}
	in_labyrinth = true
	in_interior = false
	map_expanded = false
	atlas_expanded = false
	gm_open = false
	if rpg_hud != null and rpg_hud.has_method("close_modals"):
		rpg_hud.close_modals()
	target_pos = Vector2(-1.0, -1.0)
	motion = Vector2.ZERO
	move_pointer = -1
	labyrinth_room.enter_labyrinth(current_land, found)
	trigger_scene_transition(str(found.get("title", "LABIRYNT")).to_upper(), Color(0.82, 0.42, 1.0), 0.50)
	layout_minimap()
	stick_layer.queue_redraw()

func exit_labyrinth() -> void:
	if not in_labyrinth:
		return
	in_labyrinth = false
	if labyrinth_room != null:
		if labyrinth_room.has_method("on_exit_labyrinth"):
			labyrinth_room.on_exit_labyrinth()
		else:
			labyrinth_room.visible = false
	motion = Vector2.ZERO
	move_pointer = -1
	target_pos = Vector2(-1.0, -1.0)
	layout_minimap()
	sync_hero()
	trigger_scene_transition("", _biome_tint(), 0.40)
	stick_layer.queue_redraw()

func open_racial_trial(trial_id: String, tier: int) -> bool:
	if racial_trials_engine == null:
		racial_trials_engine = RacialTrialsEngineScript.new()
	if racial_trials_room == null:
		return false
	var race_k := _hero_race_key()
	var def: Dictionary = racial_trials_engine.get_trial(trial_id)
	if def.is_empty() or str(def.get("race", "")) != race_k:
		return false
	if not racial_trials_engine.is_tier_available(trial_id, tier):
		return false
	in_racial_trial = true
	if interior_room != null and interior_room.visible:
		interior_room.visible = false
	motion = Vector2.ZERO
	move_pointer = -1
	racial_trials_room.start_trial(race_k, def, tier)
	layout_minimap()
	return true

func exit_racial_trial() -> void:
	if not in_racial_trial:
		return
	in_racial_trial = false
	if racial_trials_room != null:
		racial_trials_room.close_trial()
	if in_interior and interior_room != null:
		interior_room.visible = true
		if interior_room.has_method("_refresh_service_ui"):
			interior_room._refresh_service_ui()
	layout_minimap()

func on_racial_trial_completed(trial_id: String, tier: int, score: int = 100, errors: int = 0) -> Dictionary:
	if racial_trials_engine == null:
		racial_trials_engine = RacialTrialsEngineScript.new()
	var race_k := _hero_race_key()
	var local_res: Dictionary = racial_trials_engine.record_local_completion(race_k, trial_id, tier, score, errors)
	if bool(local_res.get("ok", false)):
		var cg := int(local_res.get("coin_gain", 0))
		if cg > 0 and rpg_hud != null and not is_server_authoritative():
			rpg_hud.hero_gold += cg
		dispatch_server_action({
			"type": "complete_racial_trial",
			"trialId": trial_id,
			"tier": tier,
			"score": score,
			"errors": errors,
		})
	return local_res

func select_racial_variant(variant_id: String) -> Dictionary:
	if racial_trials_engine == null:
		racial_trials_engine = RacialTrialsEngineScript.new()
	var race_k := _hero_race_key()
	var res: Dictionary = racial_trials_engine.select_variant_local(race_k, variant_id)
	if bool(res.get("ok", false)):
		dispatch_server_action({
			"type": "select_racial_variant",
			"variantId": null if variant_id.is_empty() else variant_id,
		})
	return res

func toggle_racial_module(module_id: String) -> Dictionary:
	if racial_trials_engine == null:
		racial_trials_engine = RacialTrialsEngineScript.new()
	var race_k := _hero_race_key()
	var res: Dictionary = racial_trials_engine.toggle_module_local(race_k, module_id)
	if bool(res.get("ok", false)):
		dispatch_server_action({
			"type": "toggle_racial_module",
			"moduleId": module_id,
		})
	return res

func enter_building(b: Dictionary) -> void:
	if b.is_empty():
		return
	if str(b.get("role", "")) == "labyrinth":
		enter_labyrinth_by_id(str(b.get("labyrinth_id", b.get("id", ""))))
		return
	if interior_room == null:
		return
	if audio != null:
		audio.sfx("common/door")
	if dialogue_strip != null:
		dialogue_strip.close_dialogue(false)
	active_talk_agent = {}
	if gm_flying:
		gm_flying = false
		if hero != null and hero.has_method("set_gm_flight"):
			hero.set_gm_flight(false, true)
		if audio != null and audio.has_method("set_gm_flight_audio"):
			audio.set_gm_flight_audio(false, false, false)
	in_interior = true
	map_expanded = false
	atlas_expanded = false
	gm_open = false
	if rpg_hud != null and rpg_hud.has_method("close_modals"):
		rpg_hud.close_modals()
	target_pos = Vector2(-1.0, -1.0)
	motion = Vector2.ZERO
	move_pointer = -1
	interior_room.enter_building(current_land, b)
	trigger_scene_transition(str(b.get("title", "")).to_upper(), Color(1.0, 0.80, 0.36), 0.42)
	layout_minimap()
	stick_layer.queue_redraw()

func exit_building() -> void:
	if not in_interior:
		return
	if dialogue_strip != null:
		dialogue_strip.close_dialogue(false)
	if audio != null:
		audio.sfx("common/door")
	active_talk_agent = {}
	in_interior = false
	motion = Vector2.ZERO
	move_pointer = -1
	target_pos = Vector2(-1.0, -1.0)
	layout_minimap()
	sync_hero()
	trigger_scene_transition("", _biome_tint(), 0.38)
	stick_layer.queue_redraw()

func cycle_time_of_day() -> void:
	if atmosphere != null:
		var lbl: String = str(atmosphere.cycle_time_mode())
		if rpg_hud != null:
			rpg_hud.set_time_label(lbl)

func layout_minimap() -> void:
	var vp := get_viewport_rect().size
	if in_interior or in_labyrinth:
		if interior_room != null:
			interior_room.visible = in_interior
		if labyrinth_room != null:
			labyrinth_room.visible = in_labyrinth
		if rpg_hud != null:
			rpg_hud.visible = false
		if atmosphere != null:
			atmosphere.visible = false
		if premium_minimap != null:
			premium_minimap.visible = false
		if map_3d != null:
			map_3d.visible = false
		if atlas_overlay != null:
			atlas_overlay.visible = false
		if gm_panel != null:
			gm_panel.visible = false
		btn_enter_bldg.visible = false
		btn_talk_npc.visible = false
		btn_open_treasure.visible = false
		btn_gather.visible = false
		btn_event_interact.visible = false
		combat_toast_lbl.visible = false
		if stick_layer != null:
			stick_layer.visible = true
		return
	if interior_room != null:
		interior_room.visible = false
	if labyrinth_room != null:
		labyrinth_room.visible = false
	var show_world_ui := not (map_expanded or atlas_expanded)
	var menu_open: bool = game_menu != null and bool(game_menu.visible)
	var q_open: bool = quest_journal != null and bool(quest_journal.visible)
	var hud_edit_on: bool = rpg_hud != null and bool(rpg_hud.get("hud_edit_mode"))
	var rpg_modal_open: bool = gm_open or menu_open or q_open or (rpg_hud != null and (bool(rpg_hud.show_talents) or bool(rpg_hud.show_character)))
	var dlg_open: bool = dialogue_strip != null and bool(dialogue_strip.is_open)
	if rpg_hud != null:
		rpg_hud.visible = show_world_ui and not (menu_open or q_open or gm_open or dlg_open)
		rpg_hud.z_index = 90 if hud_edit_on else 0
	if atmosphere != null:
		atmosphere.visible = show_world_ui
	if map_expanded:
		var rect := Rect2(Vector2(64.0, 28.0), Vector2(vp.x - 128.0, vp.y - 56.0))
		if map_3d != null:
			map_3d.position = rect.position
			map_3d.size = rect.size
			map_3d.visible = true
		if premium_minimap != null:
			premium_minimap.visible = false
	else:
		if map_3d != null:
			map_3d.visible = false
		if premium_minimap != null:
			premium_minimap.visible = show_world_ui and not rpg_modal_open
			if "map_tex_rect" in premium_minimap and premium_minimap.map_tex_rect != null:
				premium_minimap.map_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE if hud_edit_on else Control.MOUSE_FILTER_STOP
			var m_off := Vector2.ZERO
			var m_sc := 1.0
			if rpg_hud != null and rpg_hud.has_method("get_zone_offset"):
				m_off = rpg_hud.get_zone_offset("minimap")
				m_sc = float(rpg_hud.get_hud_scale())
			premium_minimap.scale = Vector2(m_sc, m_sc)
			var mw := 276.0 * m_sc
			var mh := 256.0 * m_sc
			premium_minimap.position = Vector2(
				clampf(vp.x - mw - 12.0 + m_off.x, 8.0, maxf(vp.x - mw - 8.0, 8.0)),
				clampf(10.0 + m_off.y, 8.0, maxf(vp.y - mh - 8.0, 8.0))
			)
	if stick_layer != null:
		stick_layer.visible = show_world_ui and not rpg_modal_open and not hud_edit_on
	if atlas_overlay != null:
		atlas_overlay.position = Vector2(16, 14)
		atlas_overlay.size = Vector2(vp.x - 32, vp.y - 28)
		atlas_overlay.visible = atlas_expanded
	if gm_panel != null:
		gm_panel.visible = gm_open and show_world_ui
	if combat_toast_lbl != null and (not show_world_ui or rpg_modal_open or hud_edit_on):
		combat_toast_lbl.visible = false
	_layout_world_prompts(vp, show_world_ui and not rpg_modal_open and not dlg_open and not hud_edit_on)

func _layout_world_prompts(vp: Vector2, allow: bool) -> void:
	var stack_y := vp.y - 168.0
	var bw := clampf(vp.x * 0.38, 320.0, 480.0)
	btn_enter_bldg.visible = allow and not nearest_enterable.is_empty()
	if btn_enter_bldg.visible:
		btn_enter_bldg.size = Vector2(bw, 62.0)
		btn_enter_bldg.position = Vector2((vp.x - bw) * 0.5, stack_y)
		stack_y -= 70.0
	btn_open_treasure.visible = allow and not nearest_treasure.is_empty()
	if btn_open_treasure.visible:
		btn_open_treasure.size = Vector2(bw, 62.0)
		btn_open_treasure.position = Vector2((vp.x - bw) * 0.5, stack_y)
		stack_y -= 70.0
	btn_gather.visible = allow and not nearest_gatherable.is_empty()
	if btn_gather.visible:
		btn_gather.size = Vector2(bw, 62.0)
		btn_gather.position = Vector2((vp.x - bw) * 0.5, stack_y)
		stack_y -= 70.0
	btn_event_interact.visible = allow and (not nearest_world_event.is_empty() or near_island_harbor or near_hell_return_portal)
	if btn_event_interact.visible:
		btn_event_interact.size = Vector2(bw, 62.0)
		btn_event_interact.position = Vector2((vp.x - bw) * 0.5, stack_y)
		stack_y -= 70.0
	var tw := clampf(vp.x * 0.34, 290.0, 420.0)
	btn_talk_npc.visible = allow and not nearest_npc_agent.is_empty()
	if btn_talk_npc.visible:
		btn_talk_npc.size = Vector2(tw, 60.0)
		btn_talk_npc.position = Vector2((vp.x - tw) * 0.5, stack_y)

func trigger_event_or_harbor_interact() -> void:
	if not nearest_world_event.is_empty() and world_events != null:
		world_events.interact_with_event(nearest_world_event)
		sync_hero(true)
	elif near_hell_return_portal and is_hell_realm(current_land):
		leave_hell_realm()
	elif near_island_harbor and is_island_land(current_land):
		var home_land := hero_race_land if REGION_ORDER.has(hero_race_land) else get_theme_land(current_land)
		sea_voyage_to(home_land)
		show_combat_toast("⛵ Powrót na kontynent (rejs powrotny darmowy)!", Color(0.46, 0.96, 1.0))

func notify_audio_changed(mv: float, sv: float, av: float = -1.0) -> void:
	initial_music_vol = mv
	initial_sfx_vol = sv
	if av >= 0.0:
		initial_ambience_vol = av
	if audio_settings_fn.is_valid():
		if audio_settings_fn.get_argument_count() >= 3:
			audio_settings_fn.call(mv, sv, initial_ambience_vol)
		else:
			audio_settings_fn.call(mv, sv)

func notify_hud_layout_changed(layout: Dictionary) -> void:
	initial_hud_layout = layout.duplicate(true)
	layout_minimap()
	if hud_layout_changed_fn.is_valid():
		hud_layout_changed_fn.call(initial_hud_layout)

func start_hud_editor() -> void:
	if game_menu != null and bool(game_menu.visible):
		game_menu.close_menu()
	if rpg_hud != null and rpg_hud.has_method("enter_hud_editor"):
		rpg_hud.enter_hud_editor()
		layout_minimap()

func request_change_character() -> void:
	if return_to_char_select_fn.is_valid():
		return_to_char_select_fn.call()

func request_logout() -> void:
	if logout_fn.is_valid():
		logout_fn.call()

func request_quit_game() -> void:
	if quit_game_fn.is_valid():
		quit_game_fn.call()
	else:
		get_tree().quit()

func toggle_game_menu(force_open: Variant = null) -> void:
	if game_menu == null:
		return
	var next_v: bool = (not bool(game_menu.visible)) if force_open == null else bool(force_open)
	if next_v:
		gm_open = false
		map_expanded = false
		atlas_expanded = false
		if rpg_hud != null and bool(rpg_hud.get("hud_edit_mode")) and rpg_hud.has_method("exit_hud_editor"):
			rpg_hud.exit_hud_editor(true)
		if rpg_hud != null and rpg_hud.has_method("close_modals"):
			rpg_hud.close_modals()
		if quest_journal != null and bool(quest_journal.visible):
			quest_journal.visible = false
		motion = Vector2.ZERO
		move_pointer = -1
		game_menu.open_menu()
	else:
		game_menu.close_menu()
	layout_minimap()
	if rpg_hud != null:
		rpg_hud._refresh_visuals()

func open_world_map_on_hero() -> void:
	if in_interior or in_labyrinth or in_racial_trial:
		return
	if game_menu != null and bool(game_menu.visible):
		game_menu.close_menu()
	if quest_journal != null and bool(quest_journal.visible):
		quest_journal.visible = false
	if rpg_hud != null and rpg_hud.has_method("close_modals"):
		rpg_hud.close_modals()
	if is_hell_realm(current_land):
		if not map_expanded:
			toggle_map()
		return
	if atlas_overlay != null and atlas_overlay.has_method("focus_on_hero"):
		atlas_overlay.focus_on_hero(3.8)
	if audio != null:
		audio.sfx("ui/map-open", 0.85, 0.04)
	toggle_atlas(true)

func handle_back_request() -> bool:
	if live_panel != null and live_panel.is_open():
		live_panel.close_panel()
		return true
	if rpg_hud != null and bool(rpg_hud.get("hud_edit_mode")) and rpg_hud.has_method("exit_hud_editor"):
		rpg_hud.exit_hud_editor(true)
		layout_minimap()
		return true
	if game_menu != null and bool(game_menu.visible):
		toggle_game_menu(false)
		return true
	if dialogue_strip != null and bool(dialogue_strip.is_open):
		dialogue_strip.close_dialogue(true)
		return true
	if in_interior:
		if interior_room != null and bool(interior_room.service_open):
			interior_room.toggle_service_panel(false)
		else:
			exit_building()
		return true
	if in_labyrinth:
		exit_labyrinth()
		return true
	if atlas_expanded:
		toggle_atlas(false)
		return true
	if map_expanded:
		toggle_map()
		return true
	if gm_open:
		toggle_gm_panel(false)
		return true
	if quest_journal != null and bool(quest_journal.visible):
		quest_journal.toggle_journal()
		layout_minimap()
		return true
	if rpg_hud != null and (bool(rpg_hud.show_talents) or bool(rpg_hud.show_character)):
		rpg_hud.close_modals()
		return true
	# Walking in the world -> open real Game Menu (never abruptly kills the game!)
	toggle_game_menu(true)
	return true

func toggle_quest_journal() -> void:
	if quest_journal != null:
		if game_menu != null and bool(game_menu.visible):
			game_menu.close_menu()
		quest_journal.toggle_journal()
		layout_minimap()
		if rpg_hud != null:
			rpg_hud._refresh_visuals()

func can_use_gm() -> bool:
	return gm_access_fn.is_valid() and bool(gm_access_fn.call())

func _refresh_gm_access() -> void:
	var allowed := can_use_gm()
	if allowed == _had_gm_access:
		return
	_had_gm_access = allowed
	if not allowed:
		var was_gm_form := gm_form_active
		gm_open = false
		gm_speed_mult = 1.0
		gm_noclip = false
		gm_form_active = false
		gm_flying = false
		gm_boost_active = false
		if audio != null and audio.has_method("set_gm_flight_audio"):
			audio.set_gm_flight_audio(false, false, false)
		gm_map_teleport_mode = false
		gm_minimap_teleport = false
		if _gm_ki_preview:
			_gm_ki_preview = false
			ki_mode_timer = 0.0
			if hero != null:
				hero.set_ki_mode(false)
		if was_gm_form:
			if not is_walkable(hero_pos.x, hero_pos.y):
				hero_pos = _find_safe_land_spot(hero_pos)
			rebuild_hero(get_theme_land(current_land))
			sync_hero(true)
		layout_minimap()
		if atlas_overlay != null:
			atlas_overlay._refresh_mode_buttons()
			atlas_overlay.queue_redraw()
	if rpg_hud != null:
		rpg_hud._refresh_visuals()

func _find_safe_land_spot(origin: Vector2) -> Vector2:
	if is_walkable(origin.x, origin.y):
		return origin
	for rad in range(6, 180, 6):
		for ak in range(16):
			var ang := TAU * float(ak) / 16.0
			var cx := clampf(origin.x + cos(ang) * float(rad), 18.0, world_size - 18.0)
			var cz := clampf(origin.y + sin(ang) * float(rad), 18.0, world_size - 18.0)
			if is_walkable(cx, cz):
				return Vector2(cx, cz)
	return capital_center

func toggle_gm_form(force_on: Variant = null) -> bool:
	if not can_use_gm():
		return false
	if in_labyrinth:
		show_combat_toast("Forma GameMastera dostępna jest na powierzchni świata.", Color(1.0, 0.78, 0.36))
		return false
	var want: bool = (not gm_form_active) if force_on == null else bool(force_on)
	if want == gm_form_active:
		return gm_form_active
	if not want:
		if gm_flying:
			toggle_gm_flight(false)
		gm_boost_active = false
		if audio != null and audio.has_method("set_gm_flight_audio"):
			audio.set_gm_flight_audio(false, false, false)
	gm_form_active = want
	rebuild_hero(get_theme_land(current_land))
	sync_hero(true)
	if hero != null and combat_vfx != null:
		if gm_form_active:
			combat_vfx.spawn_transform_pillar(hero.position, "gm")
			trigger_camera_shake(11.0, 0.45)
			if audio != null:
				audio.play_gm_sfx("gm_transform", 0.94, 0.02)
			show_combat_toast("✦ FORMA GAMEMASTERA AKTYWNA — LOT [L], PRZYSPIESZENIE [U]!", Color(0.54, 0.96, 1.0))
		else:
			combat_vfx.spawn_teleport_flash(hero.position, _hero_race_key())
			if audio != null:
				audio.play_gm_sfx("gm_boost_off", 0.72, 0.03)
			show_combat_toast("Powrócono do zwykłej postaci bohatera.", Color(1.0, 0.88, 0.56))
	if gm_open and gm_panel != null and gm_panel.active_tab == "teleport":
		gm_panel.refresh_content()
	if rpg_hud != null:
		rpg_hud._refresh_visuals()
	return gm_form_active

func toggle_gm_flight(force_on: Variant = null) -> bool:
	if not can_use_gm():
		return false
	if in_interior or in_labyrinth:
		show_combat_toast("Lot GameMastera działa na otwartej mapie świata.", Color(1.0, 0.78, 0.36))
		return false
	var want: bool = (not gm_flying) if force_on == null else bool(force_on)
	if want and not gm_form_active:
		toggle_gm_form(true)
	if want == gm_flying:
		return gm_flying
	gm_flying = want
	if gm_flying:
		if hero != null and hero.has_method("set_gm_flight"):
			hero.set_gm_flight(true, false)
		_gm_last_trail_pos = hero.position if hero != null else Vector2.ZERO
		if combat_vfx != null and hero != null and combat_vfx.has_method("spawn_gm_liftoff"):
			combat_vfx.spawn_gm_liftoff(hero.position)
		trigger_camera_shake(7.0, 0.30)
		if audio != null:
			audio.play_gm_sfx("gm_takeoff", 0.94, 0.03)
			if audio.has_method("set_gm_flight_audio"):
				audio.set_gm_flight_audio(true, gm_boost_active, false)
		show_combat_toast("🕊 LOT GAMEMASTERA — lecisz nad ziemią i omijasz obiekty!", Color(0.46, 0.96, 1.0))
	else:
		if not gm_noclip and not is_walkable(hero_pos.x, hero_pos.y):
			hero_pos = _find_safe_land_spot(hero_pos)
			sync_hero(true)
		if hero != null and hero.has_method("set_gm_flight"):
			hero.set_gm_flight(false, false)
		if combat_vfx != null and hero != null and combat_vfx.has_method("spawn_gm_land"):
			combat_vfx.spawn_gm_land(hero.position)
		trigger_camera_shake(5.5, 0.22)
		if audio != null:
			if audio.has_method("set_gm_flight_audio"):
				audio.set_gm_flight_audio(false, false, false)
			audio.play_gm_sfx("gm_land", 0.95, 0.03)
		show_combat_toast("✦ Wylądowano na ziemi.", Color(1.0, 0.90, 0.54))
	if rpg_hud != null:
		rpg_hud._refresh_visuals()
	return gm_flying

func toggle_gm_boost(force_on: Variant = null) -> bool:
	if not can_use_gm():
		return false
	var want: bool = (not gm_boost_active) if force_on == null else bool(force_on)
	if want and not gm_form_active:
		toggle_gm_form(true)
	if want == gm_boost_active:
		return gm_boost_active
	gm_boost_active = want
	if hero != null and hero.has_method("set_gm_boost"):
		hero.set_gm_boost(gm_boost_active)
	if gm_boost_active:
		_gm_last_trail_pos = hero.position if hero != null else Vector2.ZERO
		if combat_vfx != null and hero != null and combat_vfx.has_method("spawn_gm_boost_burst"):
			var lift_px: float = float(hero.get_gm_lift_px()) if hero.has_method("get_gm_lift_px") else 0.0
			combat_vfx.spawn_gm_boost_burst(hero.position, lift_px)
		trigger_camera_shake(5.5, 0.20)
		if audio != null:
			audio.play_gm_sfx("gm_boost_on", 0.94, 0.03)
		show_combat_toast("⚡ PRZYSPIESZENIE GAMEMASTERA (3.5×) AKTYWNE!", Color(1.0, 0.88, 0.34))
	else:
		if audio != null:
			audio.play_gm_sfx("gm_boost_off", 0.78, 0.03)
		show_combat_toast("⚡ Przyspieszenie GameMastera wyłączone.", Color(0.84, 0.88, 0.96))
	if rpg_hud != null:
		rpg_hud._refresh_visuals()
	return gm_boost_active

func toggle_gm_panel(force_open: Variant = null) -> void:
	if (force_open == null or bool(force_open)) and not can_use_gm():
		return
	if in_interior or in_labyrinth:
		return
	var next_v: bool = (not gm_open) if force_open == null else bool(force_open)
	gm_open = next_v
	if gm_open:
		map_expanded = false
		atlas_expanded = false
		if game_menu != null and bool(game_menu.visible):
			game_menu.close_menu()
		if rpg_hud != null:
			rpg_hud.close_modals()
		if gm_panel != null:
			gm_panel.refresh_content()
	layout_minimap()
	if rpg_hud != null:
		rpg_hud._refresh_visuals()

func toggle_map() -> void:
	if in_interior or in_labyrinth:
		return
	if atlas_expanded:
		atlas_expanded = false
	if gm_open:
		gm_open = false
	map_expanded = not map_expanded
	layout_minimap()
	stick_layer.queue_redraw()

func toggle_atlas(open: bool) -> void:
	if (in_interior or in_labyrinth) and open:
		return
	atlas_expanded = open
	if atlas_expanded:
		map_expanded = false
		gm_open = false
	else:
		gm_map_teleport_mode = false
	layout_minimap()
	if atlas_overlay != null:
		atlas_overlay.sync_live_hero()
	stick_layer.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		handle_back_request()
		return
	if live_panel != null and live_panel.is_open():
		return
	if game_menu != null and bool(game_menu.visible):
		return
	if rpg_hud != null and bool(rpg_hud.get("hud_edit_mode")):
		return
	if in_labyrinth:
		if event is InputEventScreenTouch:
			handle_touch(event)
		elif event is InputEventScreenDrag:
			handle_drag(event)
		return
	if in_interior:
		if event is InputEventScreenTouch:
			handle_touch(event)
		elif event is InputEventScreenDrag:
			handle_drag(event)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event.keycode == KEY_F1 or event.keycode == KEY_P) and can_use_gm():
			toggle_gm_panel()
			return
		elif (event.keycode == KEY_F2 or event.keycode == KEY_Y) and can_use_gm():
			toggle_gm_form()
			return
		elif event.keycode == KEY_L and can_use_gm():
			toggle_gm_flight()
			return
		elif event.keycode == KEY_U and can_use_gm():
			toggle_gm_boost()
			return
		elif event.keycode == KEY_B and live_panel != null and live_panel.trigger.visible:
			live_panel.open_chat()
			return
		elif event.keycode == KEY_R:
			if not nearest_npc_agent.is_empty():
				open_npc_dialogue(nearest_npc_agent)
				return
			elif rpg_hud != null:
				rpg_hud.trigger_skill(5)
				return
		elif event.keycode == KEY_F or event.keycode == KEY_ENTER:
			if not nearest_enterable.is_empty():
				enter_building(nearest_enterable)
				return
			elif not nearest_treasure.is_empty():
				claim_treasure_reward(nearest_treasure, "")
				return
			elif not nearest_gatherable.is_empty():
				interact_gatherable(nearest_gatherable)
				return
			elif not nearest_world_event.is_empty() or near_island_harbor:
				trigger_event_or_harbor_interact()
				return
		elif event.keycode == KEY_M:
			if atlas_expanded:
				toggle_atlas(false)
			else:
				open_world_map_on_hero()
			return
		elif event.keycode == KEY_T:
			cycle_time_of_day()
			return
		elif event.keycode == KEY_K:
			if rpg_hud != null:
				rpg_hud.toggle_talents()
			return
		elif event.keycode == KEY_I:
			if rpg_hud != null:
				rpg_hud.toggle_character()
			return
		elif event.keycode == KEY_J:
			toggle_quest_journal()
			return
		elif event.keycode == KEY_Q:
			if rpg_hud != null:
				rpg_hud.trigger_skill(0)
			return
		elif event.keycode == KEY_SPACE:
			if rpg_hud != null:
				rpg_hud.trigger_skill(5)
			return
		elif event.keycode == KEY_Z:
			if premium_minimap != null:
				premium_minimap.toggle_zoom_mode()
			return
		elif event.keycode == KEY_G:
			if atlas_overlay != null:
				atlas_overlay.set_mode("globe")
			toggle_atlas(not atlas_expanded)
			return
		elif event.keycode == KEY_TAB:
			if atlas_expanded:
				toggle_atlas(false)
			else:
				open_world_map_on_hero()
			return
		elif event.keycode == KEY_E:
			cycle_exp_zone()
			return
		elif event.keycode == KEY_C:
			if gm_noclip:
				teleport_to_capital()
			else:
				start_recall_to_capital()
			return
		elif event.keycode == KEY_H:
			if rpg_hud != null and not rpg_hud.use_quick_hp_potion():
				show_combat_toast("Brak eliksirów życia w plecaku.", Color(1.0, 0.56, 0.36))
			return
		elif event.keycode == KEY_1:
			if rpg_hud != null:
				rpg_hud.trigger_skill(1)
			return
		elif event.keycode == KEY_2:
			if rpg_hud != null:
				rpg_hud.trigger_skill(2)
			return
		elif event.keycode == KEY_3:
			if rpg_hud != null:
				rpg_hud.trigger_skill(3)
			return
		elif event.keycode == KEY_4:
			if rpg_hud != null:
				rpg_hud.trigger_skill(4)
			return
		elif event.keycode == KEY_V or event.keycode == KEY_SHIFT:
			if rpg_hud != null:
				rpg_hud.trigger_dodge()
			return
		elif event.keycode == KEY_X:
			if rpg_hud != null:
				rpg_hud.trigger_channel()
			return
		elif event.keycode == KEY_N:
			cycle_locked_target()
			return
		elif event.keycode == KEY_EQUAL or event.keycode == KEY_PLUS:
			set_zoom(zoom_level * 1.12)
		elif event.keycode == KEY_MINUS:
			set_zoom(zoom_level / 1.12)
	if gm_open or (quest_journal != null and bool(quest_journal.visible)) or (rpg_hud != null and (bool(rpg_hud.show_talents) or bool(rpg_hud.show_character))):
		return
	if map_expanded:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			toggle_map()
		return
	if atlas_expanded:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			toggle_atlas(false)
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_zoom(zoom_level * 1.1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_zoom(zoom_level / 1.1)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			var world_click: Vector2 = get_canvas_transform().affine_inverse() * event.position
			for ag: Dictionary in live_agents:
				if str(ag.get("kind", "")) != "npc":
					continue
				var nd = ag.get("node", null)
				if is_instance_valid(nd) and world_click.distance_to(nd.position + Vector2(0, -32)) < 68.0:
					if hero_pos.distance_to(ag["pos"] as Vector2) < 95.0:
						open_npc_dialogue(ag)
						return
			for ag_t: Dictionary in live_agents:
				var tk := str(ag_t.get("kind", ""))
				if (tk != "monster" and tk != "animal") or not bool(ag_t.get("alive", true)):
					continue
				var tnd = ag_t.get("node", null)
				if is_instance_valid(tnd) and world_click.distance_to(tnd.position + Vector2(0, -34)) < 64.0:
					set_locked_target(str(ag_t.get("id", "")))
					if combat_vfx != null and combat_vfx.has_method("spawn_target_reticle"):
						combat_vfx.spawn_target_reticle(tnd.position, _hero_race_key(), 1.2)
					return
			if live_peers != null and live_link != null:
				var peer_id: String = live_peers.pick(world_click)
				if not peer_id.is_empty():
					live_link.inspect_peer(peer_id)
					return
			if event.position.x > get_viewport_rect().size.x * 0.38:
				target_pos = screen_to_ground(world_click)
	elif event is InputEventScreenTouch:
		handle_touch(event)
	elif event is InputEventScreenDrag:
		handle_drag(event)

func handle_touch(event: InputEventScreenTouch) -> void:
	if live_panel != null and live_panel.is_open():
		return
	var vp := get_viewport_rect().size
	if event.pressed:
		# Strict bottom-left thumb zone ONLY (never activates over top-left HUD or right combat orbs!)
		var in_thumb_zone := (
			event.position.x >= 16.0
			and event.position.x <= vp.x * 0.36
			and event.position.y >= vp.y * 0.48
			and event.position.y <= vp.y - 16.0
		)
		if in_thumb_zone and move_pointer == -1:
			move_pointer = event.index
			move_origin = Vector2(
				clampf(event.position.x, 82.0, maxf(vp.x * 0.32, 92.0)),
				clampf(event.position.y, vp.y * 0.52, maxf(vp.y - 82.0, vp.y * 0.54))
			)
			motion = Vector2.ZERO
			target_pos = Vector2(-1, -1)
		else:
			pinch_pointers[event.index] = event.position
			if pinch_pointers.size() == 1:
				_tap_peer_idx = event.index
				_tap_peer_start = event.position
				_tap_peer_ms = Time.get_ticks_msec()
			else:
				_tap_peer_idx = -1
				if pinch_pointers.size() == 2:
					pinch_distance = pinch_span()
	else:
		if event.index == move_pointer:
			move_pointer = -1
			motion = Vector2.ZERO
		if event.index == _tap_peer_idx:
			var elapsed := Time.get_ticks_msec() - _tap_peer_ms
			var moved := event.position.distance_to(_tap_peer_start)
			_tap_peer_idx = -1
			if elapsed <= 450 and moved <= 24.0:
				var world_click: Vector2 = get_canvas_transform().affine_inverse() * event.position
				var picked_npc := false
				for ag: Dictionary in live_agents:
					if str(ag.get("kind", "")) != "npc":
						continue
					var nd = ag.get("node", null)
					if is_instance_valid(nd) and world_click.distance_to(nd.position + Vector2(0, -32)) < 68.0:
						if hero_pos.distance_to(ag["pos"] as Vector2) < 95.0:
							open_npc_dialogue(ag)
							picked_npc = true
							break
				if not picked_npc and live_peers != null and live_link != null:
					var peer_id: String = live_peers.pick(world_click)
					if not peer_id.is_empty():
						live_link.inspect_peer(peer_id)
		pinch_pointers.erase(event.index)
		if pinch_pointers.size() < 2:
			pinch_distance = 0.0
	stick_layer.queue_redraw()

func handle_drag(event: InputEventScreenDrag) -> void:
	if event.index == _tap_peer_idx and event.position.distance_to(_tap_peer_start) > 24.0:
		_tap_peer_idx = -1
	if event.index == move_pointer:
		var delta := event.position - move_origin
		var mag := delta.length()
		if mag < JOYSTICK_DEADZONE_PX:
			motion = Vector2.ZERO
		else:
			var scaled := clampf((mag - JOYSTICK_DEADZONE_PX) / (JOYSTICK_MAX_RADIUS_PX - JOYSTICK_DEADZONE_PX), 0.0, 1.0)
			motion = delta.normalized() * scaled
		stick_layer.queue_redraw()
	elif pinch_pointers.has(event.index):
		pinch_pointers[event.index] = event.position
		if pinch_pointers.size() == 2 and pinch_distance > 10.0:
			var span := pinch_span()
			set_zoom(zoom_level * (span / pinch_distance))
			pinch_distance = span

func pinch_span() -> float:
	var keys := pinch_pointers.keys()
	return (pinch_pointers[keys[0]] as Vector2).distance_to(pinch_pointers[keys[1]] as Vector2)

var _i18n_sweep_t := 0.0

func apply_language() -> void:
	KiLang.apply_tree(self)
	if rpg_hud != null and rpg_hud.has_method("queue_redraw"):
		rpg_hud.queue_redraw()
		if rpg_hud.get("canvas") != null:
			rpg_hud.canvas.queue_redraw()

func set_zoom(z: float) -> void:
	zoom_level = clampf(z, 0.65, 2.80)
	camera.zoom = Vector2(zoom_level, zoom_level)

func step_simulation_fixed(frame_delta: float) -> void:
	var clamped_dt := clampf(frame_delta, 0.0, CombatEngine.MAX_FRAME_DT)
	_sim_acc += clamped_dt
	var steps := 0
	while _sim_acc >= CombatEngine.SIM_DT and steps < CombatEngine.MAX_SUBSTEPS:
		step_world(CombatEngine.SIM_DT)
		_sim_acc -= CombatEngine.SIM_DT
		steps += 1
	if steps == 0 and clamped_dt > 0.0:
		# Smooth sub-frame advance on >60Hz displays without altering fixed step math
		step_world(clamped_dt)
		_sim_acc = 0.0

func _process(delta: float) -> void:
	var safe_dt := minf(delta, CombatEngine.MAX_FRAME_DT)
	_refresh_gm_access()
	if KiLang.is_en():
		_i18n_sweep_t += safe_dt
		if _i18n_sweep_t >= 0.25:
			_i18n_sweep_t = 0.0
			KiLang.apply_tree(self)
	if _transition_t > 0.0:
		_transition_t = maxf(0.0, _transition_t - safe_dt)
		if _transition_veil != null:
			if _transition_t <= 0.0:
				_transition_veil.visible = false
			else:
				_transition_veil.queue_redraw()
	if combat_toast_t > 0.0:
		combat_toast_t -= safe_dt
		if combat_toast_t <= 0.0:
			combat_toast_lbl.visible = false
	if live_panel != null:
		var modal := gm_open or map_expanded or atlas_expanded or in_interior or in_labyrinth or in_racial_trial
		modal = modal or (game_menu != null and game_menu.visible) or (quest_journal != null and quest_journal.visible)
		modal = modal or (dialogue_strip != null and bool(dialogue_strip.is_open))
		modal = modal or (rpg_hud != null and (bool(rpg_hud.show_talents) or bool(rpg_hud.show_character) or bool(rpg_hud.hud_edit_mode)))
		live_panel.set_available(not modal)
	if is_booting or in_interior or in_labyrinth or in_racial_trial:
		return
	if game_menu != null and bool(game_menu.visible):
		return
	if rpg_hud != null and bool(rpg_hud.get("hud_edit_mode")):
		return
	if _hitstop_t > 0.0:
		_hitstop_t = maxf(0.0, _hitstop_t - safe_dt)
		return
	step_simulation_fixed(safe_dt)

func _step_agent_patrol(ag: Dictionary, delta: float, move_speed: float, is_monster: bool) -> Vector2:
	var home: Vector2 = ag["home"]
	var prev_p: Vector2 = ag["pos"]
	var st := str(ag.get("ai_state", "idle"))
	var timer := float(ag.get("ai_timer", 2.0)) - delta
	if st == "idle":
		ag["ai_timer"] = timer
		if timer <= 0.0:
			var max_r := clampf(float(ag.get("radius", 20.0)), 12.0, 34.0)
			var picked := false
			for _attempt in 6:
				var ang := randf() * TAU
				var dist := randf_range(10.0, max_r)
				var cand := home + Vector2(cos(ang), sin(ang)) * dist
				if cand.distance_to(prev_p) < 8.0:
					continue
				if is_monster and cand.distance_to(capital_center) <= safe_city_radius + 18.0:
					continue
				if is_walkable(cand.x, cand.y):
					ag["ai_target"] = cand
					ag["ai_state"] = "walk"
					ag["ai_timer"] = 4.8
					picked = true
					break
			if not picked:
				ag["ai_timer"] = randf_range(2.4, 5.0)
		return prev_p
	# Walking straight toward waypoint at natural steady velocity (eliminates one-leg jitter & glide!)
	var target: Vector2 = ag.get("ai_target", home)
	var diff := target - prev_p
	var dist_left := diff.length()
	if dist_left <= 2.4 or timer <= 0.0:
		ag["ai_state"] = "idle"
		ag["ai_timer"] = randf_range(2.8, 6.2)
		return prev_p
	var step_v := diff.normalized() * minf(move_speed * delta, dist_left)
	var cand_p := prev_p + step_v
	if is_monster and cand_p.distance_to(capital_center) <= safe_city_radius + 16.0:
		ag["ai_state"] = "idle"
		ag["ai_timer"] = randf_range(2.5, 5.0)
		return prev_p
	if not is_walkable(cand_p.x, cand_p.y):
		ag["ai_state"] = "idle"
		ag["ai_timer"] = randf_range(2.2, 4.8)
		return prev_p
	ag["ai_timer"] = timer
	return cand_p

func _hero_circle_def_bonus() -> float:
	var best_b := 0.0
	for ci: Dictionary in active_circles:
		if hero_pos.distance_to(ci["pos"] as Vector2) <= float(ci.get("radius", 120.0)):
			best_b = maxf(best_b, float(ci.get("def_bonus", 0.0)))
	return best_b

func _step_stage3_combat_timers(delta: float, is_moving: bool) -> void:
	if dodge_invuln_t > 0.0:
		dodge_invuln_t = maxf(0.0, dodge_invuln_t - delta)
	if perfect_dodge_cd > 0.0:
		perfect_dodge_cd = maxf(0.0, perfect_dodge_cd - delta)
	if dodge_dash_t > 0.0:
		dodge_dash_t = maxf(0.0, dodge_dash_t - delta)
		if dodge_dash_dir.length_squared() > 0.01:
			try_move(dodge_dash_dir * SPEED * 3.25 * delta)
	if android_overheat_t > 0.0:
		android_overheat_t = maxf(0.0, android_overheat_t - delta)
		if android_overheat_t <= 0.0 and rpg_hud != null and _hero_race_key() == "android":
			rpg_hud.hero_res = minf(float(rpg_hud.hero_res), _android_max_charge() * 0.45)

	# Step swept hero ranged projectiles in fixed-timestep!
	_step_hero_projectiles(delta)

	# Drain buffered basic attack seamlessly when cooldown clears
	if attack_buffer_t > 0.0:
		attack_buffer_t = maxf(0.0, attack_buffer_t - delta)
		if attack_buffer_skill >= 0 and can_hero_cast_skill(attack_buffer_nid):
			var b_sk := attack_buffer_skill
			var b_nid := attack_buffer_nid
			attack_buffer_t = 0.0
			attack_buffer_skill = -1
			attack_buffer_nid = ""
			perform_combat_attack(b_sk, 1.0, b_nid)

	# Ki Channeling ([X], Sage C1 Medytacja, Sage C4 Leczniczy Kanał)
	if ki_channel_t > 0.0 and rpg_hud != null:
		if is_moving:
			ki_channel_t = 0.0
		else:
			ki_channel_t = maxf(0.0, ki_channel_t - delta)
			if ki_channel_ki_rate > 0.0:
				rpg_hud.hero_ki = minf(float(rpg_hud.hero_max_ki), float(rpg_hud.hero_ki) + ki_channel_ki_rate * delta)
			if ki_channel_hp_rate > 0.0:
				rpg_hud.hero_hp = minf(float(rpg_hud.hero_max_hp), float(rpg_hud.hero_hp) + ki_channel_hp_rate * delta)

	# Tick hero buff timers + Planetary C1 HoT + Perfect Dodge empower
	for bk in ["rage_t", "last_flame_t", "streak_haste_t", "overload_t", "fortify_t", "dodge_empower_t", "dodge_def_t", "kill_spd_t", "enlighten_t", "meditate_emp_t", "hot_t", "perfect_dodge_emp_t"]:
		var bv := float(hero_buffs.get(bk, 0.0))
		if bv > 0.0:
			hero_buffs[bk] = maxf(0.0, bv - delta)
	if float(hero_buffs.get("hot_t", 0.0)) > 0.0 and rpg_hud != null:
		rpg_hud.hero_hp = minf(float(rpg_hud.hero_max_hp), float(rpg_hud.hero_hp) + float(hero_buffs.get("hot_rate", 0.0)) * delta)
	if rpg_hud != null and float(rpg_hud.hero_shield_timer) <= 0.05:
		hero_buffs["reflect_pct"] = 0.0

	# Tick Active Ground Circles (Sage Light Circle, Slow Circle, Temple, Burn Circle)
	var ci_i := active_circles.size() - 1
	while ci_i >= 0:
		var ci: Dictionary = active_circles[ci_i]
		ci["life"] = float(ci.get("life", 0.0)) - delta
		if float(ci["life"]) <= 0.0:
			active_circles.remove_at(ci_i)
			ci_i -= 1
			continue
		var cpos: Vector2 = ci["pos"]
		var crad := float(ci.get("radius", 120.0))
		var slow_p := float(ci.get("slow_pct", 0.0))
		var burn_d := float(ci.get("burn_dps", 0.0))
		var tick_burn := false
		if burn_d > 0.0:
			ci["tick_acc"] = float(ci.get("tick_acc", 0.0)) + delta
			if float(ci["tick_acc"]) >= 0.50:
				ci["tick_acc"] = float(ci["tick_acc"]) - 0.50
				tick_burn = true
		if slow_p > 0.0 or tick_burn:
			for ai in live_agents.size():
				var ag: Dictionary = live_agents[ai]
				if str(ag.get("kind", "")) != "monster" or not bool(ag.get("alive", true)):
					continue
				if cpos.distance_to(ag["pos"] as Vector2) <= crad:
					if slow_p > 0.0:
						ag["slow_t"] = maxf(float(ag.get("slow_t", 0.0)), 0.35)
					if tick_burn:
						_apply_damage_to_agent(ai, maxi(5, int(round(burn_d * 0.50))), false, _hero_race_key(), 0.0)
		ci_i -= 1

	# Tick Delayed Seals & Shockwaves (Sage A1 / A9, Planetary B5 — ID-safe if target already died!)
	var race_k := _hero_race_key()
	var kill_heal_pct := float((rpg_hud.get_talent_passives() as Dictionary).get("killHealPct", 0.0)) if (rpg_hud != null and rpg_hud.has_method("get_talent_passives")) else 0.0
	var ds_i := delayed_seals.size() - 1
	while ds_i >= 0:
		var ds: Dictionary = delayed_seals[ds_i]
		var tid := str(ds.get("target_id", ""))
		var t_idx := _find_agent_idx_by_id(tid)
		if t_idx >= 0 and bool(live_agents[t_idx].get("alive", true)):
			ds["pos"] = live_agents[t_idx]["pos"] as Vector2
		ds["life"] = float(ds.get("life", 0.0)) - delta
		if float(ds["life"]) <= 0.0:
			var dpos: Vector2 = ds["pos"]
			var ddmg := int(ds.get("dmg", 25))
			var sr := float(ds.get("splash_r", 0.0))
			if combat_vfx != null:
				combat_vfx.spawn_ki_burst(iso(dpos.x, dpos.y, height_at(dpos.x, dpos.y)), race_k, maxf(105.0, sr * 0.85))
			if str(ds.get("kind", "")) == "seal":
				if t_idx >= 0 and bool(live_agents[t_idx].get("alive", true)):
					live_agents[t_idx]["seal_t"] = 0.0
					_apply_damage_to_agent(t_idx, ddmg, false, race_k, kill_heal_pct)
				if sr > 5.0:
					for ai in live_agents.size():
						if ai == t_idx:
							continue
						var ag: Dictionary = live_agents[ai]
						var ak := str(ag.get("kind", ""))
						if (ak != "monster" and ak != "animal") or not bool(ag.get("alive", true)):
							continue
						if dpos.distance_to(ag["pos"] as Vector2) <= sr:
							_apply_damage_to_agent(ai, maxi(8, int(round(float(ddmg) * 0.65))), false, race_k, kill_heal_pct)
				if bool(ds.get("spawn_burn_circle", false)):
					_spawn_ground_circle(dpos, 115.0, 4.0, "burn", 0.0, 0.0, maxf(12.0, float(ddmg) * 0.35))
				var gki := float(ds.get("grant_ki", 0.0))
				if gki > 0.0 and rpg_hud != null:
					rpg_hud.hero_ki = minf(float(rpg_hud.hero_max_ki), float(rpg_hud.hero_ki) + gki)
			else:
				for ai in live_agents.size():
					var ag: Dictionary = live_agents[ai]
					var ak := str(ag.get("kind", ""))
					if (ak != "monster" and ak != "animal") or not bool(ag.get("alive", true)):
						continue
					if dpos.distance_to(ag["pos"] as Vector2) <= maxf(sr, 120.0):
						_apply_damage_to_agent(ai, ddmg, false, race_k, kill_heal_pct, 0.0, 0.0, 2.5 if race_k == "planetary" else 0.0)
			delayed_seals.remove_at(ds_i)
		ds_i -= 1

	# Sync Authentic Per-Race Resource Mechanics & HUD Label
	if rpg_hud != null:
		if race_k == "legend":
			if ki_mode_timer > 0.0:
				rpg_hud.hero_res = 100.0
			elif world_time - last_combat_time >= 5.0 and float(rpg_hud.hero_res) > 0.0:
				rpg_hud.hero_res = maxf(0.0, float(rpg_hud.hero_res) - 5.0 * delta)
			if _hero_has_talent("C6") and float(rpg_hud.hero_res) >= 99.0:
				rpg_hud.hero_ki = minf(float(rpg_hud.hero_max_ki), float(rpg_hud.hero_ki) + float(rpg_hud.get_total_ki_regen()) * 0.50 * delta)
			rpg_hud.hero_res_ratio = clampf(float(rpg_hud.hero_res) / 100.0, 0.0, 1.0)
			rpg_hud.hero_res_label = "Żar %d/100%s" % [int(round(float(rpg_hud.hero_res))), " ★" if float(rpg_hud.hero_res) >= 80.0 else ""]
		elif race_k == "android":
			var max_c := _android_max_charge()
			if android_overheat_t <= 0.0 and world_time - android_last_shot_t >= 1.0 and float(rpg_hud.hero_res) > 0.0:
				rpg_hud.hero_res = maxf(0.0, float(rpg_hud.hero_res) - 6.0 * delta)
			rpg_hud.hero_res_ratio = clampf(float(rpg_hud.hero_res) / maxf(max_c, 1.0), 0.0, 1.0)
			rpg_hud.hero_res_label = ("PRZEGRZANIE %.1fs" % android_overheat_t) if android_overheat_t > 0.05 else ("Ładunek %d/%d" % [int(round(float(rpg_hud.hero_res))), int(round(max_c))])
		elif race_k == "planetary":
			var terr := _get_planetary_terrain()
			var has_b2 := _hero_has_talent("B2")
			if has_b2 and terr == "forest":
				rpg_hud.hero_ki = minf(float(rpg_hud.hero_max_ki), float(rpg_hud.hero_ki) + float(rpg_hud.get_total_ki_regen()) * 0.30 * delta)
			rpg_hud.hero_res = float(planetary_combo) * 50.0
			rpg_hud.hero_res_ratio = clampf(float(planetary_combo) / 2.0, 0.0, 1.0)
			var t_lbl := "Las +30%%KI" if terr == "forest" else ("Skała +10%%OBR" if terr == "rock" else "Woda +8%%SZYB")
			rpg_hud.hero_res_label = ("Teren: %s" % t_lbl) if has_b2 else ("Kombo %d/3" % (planetary_combo + 1))
		elif race_k == "sage":
			var in_c := 0
			for ci: Dictionary in active_circles:
				if hero_pos.distance_to(ci["pos"] as Vector2) <= float(ci.get("radius", 120.0)):
					in_c += 1
			rpg_hud.hero_res = 100.0 if in_c > 0 else (float(rpg_hud.hero_ki) / maxf(1.0, float(rpg_hud.hero_max_ki)) * 100.0)
			rpg_hud.hero_res_ratio = clampf(float(rpg_hud.hero_res) / 100.0, 0.0, 1.0)
			rpg_hud.hero_res_label = ("KRĄG ŚWIATŁA ×%d" % in_c) if in_c > 0 else ("Skupienie %d%%" % int(round(float(rpg_hud.hero_res))))

func step_world(delta: float) -> void:
	world_time += delta
	if recall_cooldown > 0.0:
		recall_cooldown = maxf(0.0, recall_cooldown - delta)
	if camera_shake_t > 0.0:
		camera_shake_t = maxf(0.0, camera_shake_t - delta)
		var decay := camera_shake_t / maxf(camera_shake_dur, 0.05)
		var amp := camera_shake_amp * decay * decay
		camera.offset = Vector2(sin(world_time * 74.0) * amp, cos(world_time * 91.0) * amp * 0.72) if camera_shake_t > 0.0 else Vector2.ZERO
	elif camera.offset != Vector2.ZERO:
		camera.offset = Vector2.ZERO
	if _ocean_cross_cd > 0.0:
		_ocean_cross_cd = maxf(0.0, _ocean_cross_cd - delta)
	if combo_reset_t > 0.0:
		combo_reset_t = maxf(0.0, combo_reset_t - delta)
		if combo_reset_t <= 0.0:
			combo_step = 0
	if ki_mode_timer > 0.0:
		ki_mode_timer = maxf(0.0, ki_mode_timer - delta)
		if hero != null and hero.has_method("set_ki_remaining"):
			hero.set_ki_remaining(ki_mode_timer)
		if ki_mode_timer <= 0.0 and hero != null and hero.has_method("set_ki_mode"):
			hero.set_ki_mode(false)
			if rpg_hud != null:
				rpg_hud._refresh_visuals()
	if rpg_hud != null and rpg_hud.has_method("is_perf_hud_enabled") and rpg_hud.is_perf_hud_enabled():
		_ping_poll_t += delta
		if _ping_poll_t >= 4.0:
			_ping_poll_t = 0.0
			trigger_server_ping()
	if not gatherable_cd.is_empty():
		var expired: Array[String] = []
		for gid: String in gatherable_cd.keys():
			var rem := float(gatherable_cd[gid]) - delta
			if rem <= 0.0:
				expired.append(gid)
			else:
				gatherable_cd[gid] = rem
		for gid: String in expired:
			gatherable_cd.erase(gid)
			var gnode: Node2D = gatherable_nodes.get(gid, null)
			if is_instance_valid(gnode):
				gnode.modulate = Color.WHITE

	var key_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		key_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		key_dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		key_dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		key_dir.y += 1.0
	if live_panel != null and live_panel.is_open():
		key_dir = Vector2.ZERO
	var screen_dir := motion if move_pointer != -1 else key_dir.normalized()
	var move_mag := clampf(screen_dir.length(), 0.0, 1.0)
	var world_dir := Vector2.ZERO
	if screen_dir.length_squared() > 0.001:
		target_pos = Vector2(-1, -1)
		world_dir = Vector2(screen_dir.x + screen_dir.y, screen_dir.y - screen_dir.x).normalized()
	elif target_pos.x >= 0.0:
		var diff := target_pos - hero_pos
		if diff.length() < 1.2:
			target_pos = Vector2(-1, -1)
		else:
			world_dir = diff.normalized()
			screen_dir = Vector2(world_dir.x - world_dir.y, (world_dir.x + world_dir.y) * 0.5).normalized()
			move_mag = 1.0
	var is_moving := world_dir.length_squared() > 0.001
	if is_moving:
		aim_world_dir = world_dir.normalized()
	var is_running := move_mag >= 0.58

	_step_stage3_combat_timers(delta, is_moving)

	# Return-to-Capital Stone (Kamień Powrotu) channeling
	if recall_channel > 0.0:
		if is_moving:
			recall_channel = 0.0
			show_combat_toast("Kamień Powrotu przerwany przez ruch.", Color(1.0, 0.72, 0.42))
		else:
			recall_channel = maxf(0.0, recall_channel - delta)
			if recall_channel <= 0.0:
				recall_cooldown = RECALL_COOLDOWN_S
				teleport_to_capital()
				show_combat_toast("✦ Kamień Powrotu przeniósł Cię do stolicy!", Color(0.46, 0.98, 1.0))

	if is_moving:
		var stat_spd_mult := 1.0
		if rpg_hud != null and rpg_hud.has_method("get_speed_mult"):
			stat_spd_mult = float(rpg_hud.get_speed_mult())
		var outside_city := hero_pos.distance_to(capital_center) > safe_city_radius
		var road_mult := 1.10 if (outside_city and is_on_road(hero_pos.x, hero_pos.y)) else 1.0
		var ki_spd_mult := 1.10 if ki_mode_timer > 0.0 else 1.0
		var buff_spd := 1.0
		if float(hero_buffs.get("streak_haste_t", 0.0)) > 0.05:
			buff_spd *= 1.15
		if float(hero_buffs.get("kill_spd_t", 0.0)) > 0.05:
			buff_spd *= 1.15
		if _hero_race_key() == "planetary" and _hero_has_talent("B2") and _get_planetary_terrain() == "water":
			buff_spd *= 1.08
		var debuff_spd := float(boss_ai.get_hero_slow_mult()) if boss_ai != null else 1.0
		var analog_mult := lerpf(0.45, 1.0, move_mag)
		var eff_gm_spd := gm_speed_mult
		if gm_form_active and can_use_gm():
			if gm_boost_active:
				eff_gm_spd = maxf(gm_speed_mult, GM_BOOST_MULT)
			elif gm_flying:
				eff_gm_spd = maxf(gm_speed_mult, 1.45)
		if debuff_spd > 0.01:
			try_move(world_dir * SPEED * analog_mult * eff_gm_spd * stat_spd_mult * road_mult * ki_spd_mult * buff_spd * debuff_spd * delta)
		# Smooth cinematic camera look-ahead in travel direction + biome ground/water footstep FX
		_cam_lookahead = _cam_lookahead.lerp(screen_dir.normalized() * (22.0 if is_running else 10.0), clampf(delta * 4.5, 0.0, 1.0))
		if not gm_flying:
			_footstep_fx_cd -= delta
			if _footstep_fx_cd <= 0.0:
				var in_w_step := is_in_water(hero_pos.x, hero_pos.y)
				_footstep_fx_cd = (0.24 if in_w_step else 0.30) if is_running else 0.44
				if combat_vfx != null and hero != null and combat_vfx.has_method("spawn_footstep_fx"):
					combat_vfx.spawn_footstep_fx(hero.position as Vector2, get_theme_land(current_land), in_w_step, false)
				if is_running:
					_scatter_nearby_fauna(hero_pos, 46.0)
	else:
		_cam_lookahead = _cam_lookahead.lerp(Vector2.ZERO, clampf(delta * 3.8, 0.0, 1.0))

	# Smooth cinematic camera zoom pulse on Ki Transform / Boss Phase / Ultimate
	if _cam_zoom_kick_t > 0.0:
		_cam_zoom_kick_t = maxf(0.0, _cam_zoom_kick_t - delta)
		var kp := clampf(_cam_zoom_kick_t / maxf(_cam_zoom_kick_dur, 0.05), 0.0, 1.0)
		var eff_z := zoom_level + _cam_zoom_kick * sin(kp * PI)
		camera.zoom = Vector2(eff_z, eff_z)
		if _cam_zoom_kick_t <= 0.0:
			_cam_zoom_kick = 0.0
			camera.zoom = Vector2(zoom_level, zoom_level)

	# Sync low-HP crimson edge vignette on world_atmosphere
	if atmosphere != null and atmosphere.has_method("set_low_hp_ratio") and rpg_hud != null:
		var hp_f := float(rpg_hud.hero_hp) / maxf(1.0, float(rpg_hud.hero_max_hp))
		atmosphere.set_low_hp_ratio(hp_f)

	# Out-of-Combat passive HP/KI recovery (+4% HP/s + talent bonus, +6% KI/s after 5s OOC)
	if world_time - last_combat_time >= 5.0 and rpg_hud != null and float(rpg_hud.hero_hp) > 0.0:
		var ooc_hp_bonus := 0.0
		if rpg_hud.has_method("get_talent_passives"):
			ooc_hp_bonus = float((rpg_hud.get_talent_passives() as Dictionary).get("oocHpRegenBonus", 0.0))
		var regenerated := false
		if float(rpg_hud.hero_hp) < float(rpg_hud.hero_max_hp):
			rpg_hud.hero_hp = minf(float(rpg_hud.hero_max_hp), float(rpg_hud.hero_hp) + float(rpg_hud.hero_max_hp) * (0.04 + ooc_hp_bonus) * delta)
			regenerated = true
			if float(rpg_hud.hero_hp) >= float(rpg_hud.hero_max_hp) - 0.5:
				notify_hero_healed()
		if float(rpg_hud.hero_ki) < float(rpg_hud.hero_max_ki):
			rpg_hud.hero_ki = minf(float(rpg_hud.hero_max_ki), float(rpg_hud.hero_ki) + float(rpg_hud.hero_max_ki) * 0.06 * delta)
			regenerated = true
		if regenerated:
			rpg_hud._sync_bar_uniforms()
			rpg_hud._refresh_visuals()

	# Auto-discover nearby Fast-Travel Waystones (within 72m)
	for ws_item: Dictionary in waystones_data:
		var wid := str(ws_item.get("id", ""))
		if not discovered_waystones.has(wid):
			var wpos := Vector2(float(ws_item.get("x", 0.0)), float(ws_item.get("z", 0.0)))
			if hero_pos.distance_to(wpos) <= 72.0:
				_discover_waystone(ws_item)

	var in_safe_now := hero_pos.distance_to(capital_center) <= safe_city_radius
	var in_water_now := is_in_water(hero_pos.x, hero_pos.y) and not gm_flying
	var audio_theme := "hell-realm" if is_hell_realm(current_land) else get_theme_land(current_land)
	if audio != null:
		if in_water_now and not _was_in_water:
			audio.sfx("movement/water-enter", 0.84, 0.06)
		_was_in_water = in_water_now
		audio.step(delta, is_moving and not gm_flying, audio_theme, false, is_running, in_water_now, in_safe_now)
		audio.play_ambience(audio_theme, in_safe_now and not is_hell_realm(current_land))
		if audio.has_method("set_gm_flight_audio"):
			audio.set_gm_flight_audio(gm_form_active and gm_flying and not in_interior and not in_labyrinth, gm_boost_active, is_moving)
	if hero != null:
		hero.animate(screen_dir, is_running, lerpf(0.62, 1.0, move_mag))
	sync_hero()
	_step_building_occlusion(delta)
	if not _guide_tour_boot_checked and not is_booting and not is_island_land(current_land) and not is_hell_realm(current_land) and world_time >= 1.2 and in_safe_now:
		_guide_tour_boot_checked = true
		if not _is_guide_tour_done():
			start_capital_guide_tour(false)
	if gm_form_active and (gm_flying or gm_boost_active) and is_moving and hero != null and combat_vfx != null:
		_gm_trail_accum += delta
		var trail_step := 0.045 if gm_boost_active else 0.075
		if _gm_trail_accum >= trail_step:
			_gm_trail_accum = 0.0
			if _gm_last_trail_pos != Vector2.ZERO and _gm_last_trail_pos.distance_to(hero.position) > 6.0 and combat_vfx.has_method("spawn_gm_flight_trail"):
				var lift_px: float = float(hero.get_gm_lift_px()) if hero.has_method("get_gm_lift_px") else 0.0
				combat_vfx.spawn_gm_flight_trail(_gm_last_trail_pos, hero.position, lift_px, gm_boost_active)
			_gm_last_trail_pos = hero.position
	elif hero != null:
		_gm_last_trail_pos = hero.position
	_step_ground_loot(delta)

	var dlg_open: bool = dialogue_strip != null and bool(dialogue_strip.is_open)
	var talk_node = active_talk_agent.get("node", null) if dlg_open else null

	# Auto-close outdoor dialogue smoothly if hero walks away (> 72m)
	if dlg_open and not active_talk_agent.is_empty():
		var tpos: Vector2 = active_talk_agent.get("pos", hero_pos)
		if hero_pos.distance_to(tpos) > 72.0:
			dialogue_strip.close_dialogue(true)
			active_talk_agent = {}
			dlg_open = false
			talk_node = null

	var hero_in_safe := hero_pos.distance_to(capital_center) <= safe_city_radius
	var modal_pauses_combat := (
		gm_open
		or map_expanded
		or atlas_expanded
		or dlg_open
		or (quest_journal != null and bool(quest_journal.visible))
		or (rpg_hud != null and (bool(rpg_hud.show_talents) or bool(rpg_hud.show_character)))
	)
	if boss_ai != null:
		boss_ai.step_global_timers(delta, modal_pauses_combat)
	if world_events != null and not modal_pauses_combat:
		world_events.step(delta)
	if quest_engine != null and not modal_pauses_combat:
		quest_engine.on_hero_position(hero_pos, current_land)
	var cam_p := camera.position
	var vp_sz := get_viewport_rect().size
	var inv_z := 1.0 / maxf(zoom_level, 0.45)
	var ag_cull_x := vp_sz.x * 0.56 * inv_z + 320.0
	var ag_cull_y := vp_sz.y * 0.56 * inv_z + 280.0
	var race_k_now := _hero_race_key()
	var kill_heal_now := float((rpg_hud.get_talent_passives() as Dictionary).get("killHealPct", 0.0)) if (rpg_hud != null and rpg_hud.has_method("get_talent_passives")) else 0.0

	# Animate living NPCs, Monsters, Bosses, and Wildlife Fauna animals with Stage 4 Differentiated AI + distance culling
	for idx in live_agents.size():
		var ag: Dictionary = live_agents[idx]
		var node = ag["node"]
		if not is_instance_valid(node):
			continue
		var ag_kind := str(ag.get("kind", "animal"))
		var is_monster := (ag_kind == "monster")
		var is_killable := (is_monster or ag_kind == "animal")
		if is_killable and not bool(ag.get("alive", true)):
			var dh := float(ag.get("death_hide_t", 0.0))
			if dh > 0.0:
				dh = maxf(0.0, dh - delta)
				ag["death_hide_t"] = dh
				node.modulate.a = clampf(dh / 0.85, 0.0, 1.0)
				if dh <= 0.0:
					node.visible = false
			if bool(ag.get("is_minion", false)):
				continue
			ag["respawn_t"] = float(ag.get("respawn_t", 0.0)) - delta
			if float(ag["respawn_t"]) <= 0.0:
				ag["alive"] = true
				ag["cur_hp"] = int(ag.get("max_hp", 200))
				ag["dmg_dealt_to_hero"] = 0
				ag["atk_cd"] = 0.0
				ag["aggro_windup"] = 0.0
				ag["was_aggro"] = false
				ag["roared"] = false
				ag["burn_t"] = 0.0
				ag["stun_t"] = 0.0
				ag["slow_t"] = 0.0
				ag["marked_t"] = 0.0
				ag["seal_t"] = 0.0
				ag["flee_t"] = 0.0
				ag["revived"] = false
				if bool(ag.get("is_boss", false)):
					ag["boss_phase"] = 1
					ag["boss_atk_mult"] = 1.0
					ag["boss_spd_mult"] = 1.0
					ag["boss_dmg_taken_mult"] = 1.0
					ag["boss_shield_active"] = false
					ag["boss_vuln_t"] = 0.0
					node.boss_phase = 1
					node.boss_shield_active = false
				if bool(ag.get("is_hell_warrior", false)) and hell_warriors_ai != null:
					var r_wid := str(ag.get("boss_id", ""))
					var r_inst: Dictionary = hell_warriors_ai.create_instance(r_wid, ag["home"] as Vector2, int(ag.get("party_size", 1)))
					if not r_inst.is_empty():
						ag["hell_inst"] = r_inst
						ag["max_hp"] = int(r_inst["max_hp"])
						ag["cur_hp"] = int(r_inst["max_hp"])
				ag["pos"] = ag["home"]
				ag["ai_state"] = "idle"
				ag["ai_timer"] = randf_range(1.2, 3.2)
				node.hp_ratio = 1.0
				node.modulate = Color.WHITE
				node.position = iso((ag["home"] as Vector2).x, (ag["home"] as Vector2).y, height_at((ag["home"] as Vector2).x, (ag["home"] as Vector2).y))
				_sync_agent_status_flags(ag)
				node.visible = true
				if node.has_method("play_action"):
					node.play_action("respawn", "idle", 0.55)
			continue
		var is_near_combat := is_monster and bool(ag.get("was_aggro", false)) and hero_pos.distance_to(ag["pos"] as Vector2) <= 180.0
		if not is_near_combat and (absf(node.position.x - cam_p.x) > ag_cull_x or absf(node.position.y - cam_p.y) > ag_cull_y):
			if node.visible:
				node.visible = false
			continue
		if not node.visible:
			node.visible = true

		# Tick monster/animal combat debuffs (burn DoT, stun, slow, marked, seal)
		if is_killable:
			var status_changed := false
			for st_k in ["stun_t", "slow_t", "marked_t", "seal_t"]:
				var sv := float(ag.get(st_k, 0.0))
				if sv > 0.0:
					sv = maxf(0.0, sv - delta)
					ag[st_k] = sv
					if sv <= 0.0:
						status_changed = true
			var bt := float(ag.get("burn_t", 0.0))
			if bt > 0.0:
				bt = maxf(0.0, bt - delta)
				ag["burn_t"] = bt
				ag["burn_acc"] = float(ag.get("burn_acc", 0.0)) + delta
				if float(ag["burn_acc"]) >= 0.50:
					ag["burn_acc"] = float(ag["burn_acc"]) - 0.50
					var bdmg := maxi(4, int(round(float(ag.get("burn_dps", 10.0)) * 0.50)))
					if _apply_damage_to_agent(idx, bdmg, false, race_k_now, kill_heal_now):
						continue
				if bt <= 0.0:
					status_changed = true
			if status_changed:
				_sync_agent_status_flags(ag)

		if dlg_open and node == talk_node:
			var to_hero: Vector2 = hero_pos - (ag["pos"] as Vector2)
			var face_s := Vector2(to_hero.x - to_hero.y, (to_hero.x + to_hero.y) * 0.5)
			if face_s.length_squared() > 0.01:
				node.face(face_s)
			node.animate(Vector2.ZERO, false)
			continue
		var prev_p: Vector2 = ag["pos"]
		var next_p := prev_p
		var stride := 0.62 if ag_kind == "npc" else 0.76
		var ag_running := false
		if is_monster and bool(ag.get("is_hell_warrior", false)):
			var hw_step: Dictionary = _step_hell_warrior_agent(ag, node, delta, hero_in_safe, modal_pauses_combat)
			next_p = hw_step.get("next_p", prev_p) as Vector2
			ag_running = bool(hw_step.get("running", false))
			stride = float(hw_step.get("stride", 0.95))
		elif is_monster:
			if boss_ai == null:
				boss_ai = BossAiScript.new()
				boss_ai.setup(self)
			var ai_res: Dictionary = boss_ai.step_monster_ai(idx, ag, delta, hero_in_safe, modal_pauses_combat)
			next_p = ai_res.get("next_p", prev_p) as Vector2
			stride = float(ai_res.get("stride", 0.85))
		elif ag_kind == "animal" and float(ag.get("flee_t", 0.0)) > 0.0:
			ag["flee_t"] = maxf(0.0, float(ag.get("flee_t", 0.0)) - delta)
			var flee_dir := (prev_p - hero_pos)
			if flee_dir.length_squared() < 0.01:
				flee_dir = Vector2(1.0, 0.5)
			var flee_cand := prev_p + flee_dir.normalized() * 24.0 * delta
			if is_walkable(flee_cand.x, flee_cand.y):
				next_p = flee_cand
				ag_running = true
				stride = 1.05
		elif guide_tour_active and idx == guide_tour_agent_idx and ag_kind == "npc":
			var t_res: Dictionary = _step_guide_tour_agent(ag, node, delta)
			next_p = t_res.get("next_p", prev_p) as Vector2
			ag_running = bool(t_res.get("running", false))
			stride = float(t_res.get("stride", 0.85))
		else:
			next_p = _step_agent_patrol(ag, delta, float(ag.get("speed", 10.5)), false)
		var d_pos := next_p - prev_p
		if d_pos.length_squared() > 0.0001:
			ag["pos"] = next_p
			node.position = iso(next_p.x, next_p.y, height_at(next_p.x, next_p.y))
			var s_dir := Vector2(d_pos.x - d_pos.y, (d_pos.x + d_pos.y) * 0.5)
			node.animate(s_dir if s_dir.length_squared() > 0.0004 else Vector2.ZERO, ag_running, stride)
		else:
			if ag_kind == "npc" and hero_pos.distance_to(next_p) < 68.0:
				var to_h_npc: Vector2 = hero_pos - next_p
				var f_npc := Vector2(to_h_npc.x - to_h_npc.y, (to_h_npc.x + to_h_npc.y) * 0.5)
				if f_npc.length_squared() > 0.01 and node.has_method("face"):
					node.face(f_npc)
			node.animate(Vector2.ZERO, false, stride)

		# Layer 1: Ambient floating World Speech Bubbles only when hero walks close to an NPC (skip active tour guide)
		if ag_kind == "npc" and world_time > 2.5 and not (guide_tour_active and idx == guide_tour_agent_idx):
			var dist_h := hero_pos.distance_to(next_p)
			var last_b: float = float(ag.get("last_bark_t", -99.0))
			if dist_h < 34.0 and world_time - last_b > 18.0:
				ag["last_bark_t"] = world_time
				if node.has_method("show_bubble"):
					var bark: String = DialogueStripScript.pick_ambient_bark(current_land, str(ag.get("role", "")), idx + int(world_time))
					node.show_bubble(bark, 4.0)

func _spawn_hell_warriors() -> void:
	if hell_warriors_ai == null:
		hell_warriors_ai = HellWarriorsAIScript.new()
		hell_warriors_ai.load_catalog()
	var party_n := 1
	if live_peers != null and live_peers.has_method("get_peer_count"):
		party_n = clampi(1 + int(live_peers.get_peer_count()), 1, 5)
	for wz_v: Variant in hell_warrior_spawns:
		if not (wz_v is Dictionary):
			continue
		var wz: Dictionary = wz_v
		var aid := str(wz.get("id", ""))
		var wd: Dictionary = hell_warriors_ai.get_warrior_for_arena(aid)
		if wd.is_empty():
			continue
		var slug := str(wd.get("slug", ""))
		var actor_key := "hell.%s" % slug
		if not actors_db.has(actor_key):
			continue # Auto-activates as soon as Meshy animated sheets are baked for this warrior!
		var actor_def: Dictionary = (actors_db[actor_key] as Dictionary).duplicate(true)
		var wid := str(wd.get("id", ""))
		var w_name := "%s, %s" % [str(wd.get("name", "Wojownik")), str(wd.get("title", ""))]
		var min_lv := int(wd.get("minTrainedLevel", 10))
		var wx := float(wz.get("x", 6144.0))
		var wz_pos := float(wz.get("z", 6144.0))
		var hw_inst: Dictionary = hell_warriors_ai.create_instance(wid, Vector2(wx, wz_pos), party_n)
		if hw_inst.is_empty():
			continue
		var w_actor := ActorScript.new()
		w_actor.is_boss = true
		w_actor.boss_id = wid
		w_actor.boss_phase = 1
		w_actor.setup(actor_def, w_name, false, false, "monster", min_lv, "", "Sługa Boga Mroku", true)
		w_actor.scale = Vector2(0.72, 0.72)
		w_actor.position = iso(wx, wz_pos, height_at(wx, wz_pos))
		ysort.add_child(w_actor)
		var weak_d: Dictionary = wd.get("weaknesses", {}) if wd.get("weaknesses") is Dictionary else {}
		live_agents.append({
			"kind": "monster",
			"id": "%s::%s" % [wid, aid],
			"actor_id": actor_key,
			"boss_id": wid,
			"name": w_name,
			"level": min_lv,
			"is_elite": true,
			"is_boss": true,
			"is_hell_warrior": true,
			"party_size": party_n,
			"hell_inst": hw_inst,
			"hell_spec": wd,
			"weak": weak_d,
			"boss_phase": 1,
			"boss_shield_active": false,
			"max_hp": int(hw_inst["max_hp"]),
			"cur_hp": int(hw_inst["max_hp"]),
			"atk": int(hw_inst["atk"]),
			"xp": int(hw_inst["xp_per_player"]),
			"gold": int(hw_inst["gold_per_player"]),
			"alive": true,
			"was_aggro": false,
			"dmg_dealt_to_hero": 0,
			"death_hide_t": 0.0,
			"respawn_t": 0.0,
			"node": w_actor,
			"home": Vector2(wx, wz_pos),
			"pos": Vector2(wx, wz_pos),
			"radius": float(wz.get("radius", 220.0)),
			"speed": float(hw_inst["speed"]) * 18.0,
			"ai_state": "idle",
			"ai_timer": 1.0,
			"ai_target": Vector2(wx, wz_pos),
		})

func _spawn_hell_struses() -> void:
	if hell_strus_packs.is_empty():
		return
	var actor_def: Dictionary = actors_db.get("hell.czarci_strus", {}) as Dictionary
	if actor_def.is_empty():
		return
	var s_idx := 0
	for pack_v: Variant in hell_strus_packs:
		if not (pack_v is Dictionary):
			continue
		var pack: Dictionary = pack_v
		var pid := str(pack.get("id", "strus_pack"))
		var lv := int(pack.get("level", 5))
		var anchors: Array = pack.get("anchors", [])
		for a_v: Variant in anchors:
			if not (a_v is Dictionary):
				continue
			var a_d: Dictionary = a_v
			var sx := float(a_d.get("x", pack.get("x", 6144.0)))
			var sz := float(a_d.get("z", pack.get("z", 6144.0)))
			if not is_walkable(sx, sz) or Vector2(sx, sz).distance_to(capital_center) <= safe_city_radius + 80.0:
				continue
			var strus_actor := ActorScript.new()
			strus_actor.setup(
				actor_def,
				"Czarci Struś",
				false,
				false,
				"monster",
				lv,
				"",
				"",
				false
			)
			strus_actor.scale = Vector2(0.56, 0.56)
			strus_actor.position = iso(sx, sz, height_at(sx, sz))
			ysort.add_child(strus_actor)
			var s_hp := 135 + lv * 68 + lv * lv * 9
			var s_atk := 16 + lv * 8
			live_agents.append({
				"kind": "monster",
				"id": "%s_%02d" % [pid, s_idx + 1],
				"actor_id": "hell.czarci_strus",
				"name": "Czarci Struś",
				"level": lv,
				"is_elite": false,
				"is_hell_strus": true,
				"weak": {"ice": 1.25, "light": 1.15, "fire": 0.75},
				"max_hp": s_hp,
				"cur_hp": s_hp,
				"atk": s_atk,
				"atk_cd": 0.0,
				"aggro_windup": 0.0,
				"was_aggro": false,
				"atk_count": 0,
				"roared": false,
				"dmg_dealt_to_hero": 0,
				"xp": 18 + lv * 7,
				"gold": 8 + lv * 4,
				"alive": true,
				"death_hide_t": 0.0,
				"respawn_t": 0.0,
				"node": strus_actor,
				"home": Vector2(sx, sz),
				"pos": Vector2(sx, sz),
				"radius": 42.0,
				"speed": 16.5,
				"phase": float(s_idx) * 1.63,
				"ai_state": "idle",
				"ai_timer": randf_range(0.8, 3.2),
				"ai_target": Vector2(sx, sz),
			})
			s_idx += 1

func _step_hell_warrior_agent(ag: Dictionary, node: Node2D, delta: float, hero_in_safe: bool, modal_paused: bool) -> Dictionary:
	var prev_p: Vector2 = ag["pos"]
	if hell_warriors_ai == null or not (ag.get("hell_inst") is Dictionary):
		return {"next_p": prev_p, "running": false, "stride": 0.85}
	var inst: Dictionary = ag["hell_inst"]
	if modal_paused or hero_in_safe or (hero_pos.distance_to(ag["home"] as Vector2) > float(ag.get("radius", 240.0)) * 2.6 and not bool(ag.get("was_aggro", false))):
		# Calm patrol inside own arena until challenger steps close
		var pp := _step_agent_patrol(ag, delta, 12.0, false)
		inst["pos"] = pp
		return {"next_p": pp, "running": false, "stride": 0.72}
	var dist_hero := hero_pos.distance_to(prev_p)
	if dist_hero > float(inst.get("aggro_range", 500.0)) * 1.45:
		ag["was_aggro"] = false
		var home_v: Vector2 = ag["home"] as Vector2
		if prev_p.distance_to(home_v) > 24.0:
			var back_p := prev_p.move_toward(home_v, 48.0 * delta)
			inst["pos"] = back_p
			return {"next_p": back_p, "running": false, "stride": 0.82}
		return {"next_p": prev_p, "running": false, "stride": 0.75}
	ag["was_aggro"] = true
	inst["pos"] = prev_p
	var ev: Dictionary = hell_warriors_ai.step_warrior_ai(inst, hero_pos, delta)
	var next_p: Vector2 = inst["pos"] as Vector2
	if not is_walkable(next_p.x, next_p.y):
		next_p = prev_p
		inst["pos"] = prev_p
	var to_h: Vector2 = hero_pos - next_p
	var s_face := Vector2(to_h.x - to_h.y, (to_h.x + to_h.y) * 0.5)
	if s_face.length_squared() > 0.01 and node.has_method("face"):
		node.face(s_face)
	var ev_k := str(ev.get("event", "idle"))
	ag["boss_shield_active"] = float(inst.get("active_defense_t", 0.0)) > 0.05
	node.boss_shield_active = bool(ag["boss_shield_active"])
	if ev_k == "combo_hit":
		var c_step := int(ev.get("combo_step", 1))
		var c_clip := "attack2" if c_step >= 3 else "attack"
		if node.has_method("play_action"):
			node.play_action(c_clip, "idle", 0.48)
		if dist_hero <= float(inst.get("combat_range", 130.0)) + 26.0 and boss_ai != null:
			boss_ai._deal_raw_damage_to_hero(int(ev.get("damage", 100)), ag, "")
			var f_deb := str(ev.get("finisher_debuff", ""))
			if not f_deb.is_empty():
				boss_ai.apply_hero_debuff(f_deb, 4.0, float(inst["atk"]) * 0.18)
	elif ev_k == "telegraph_start":
		if node.has_method("play_action"):
			node.play_action("skill", "idle", clampf(float(ev.get("telegraph_sec", 1.1)), 0.55, 2.2))
		if boss_ai != null:
			var t_rad := clampf(float((inst.get("casting_skill", {}) as Dictionary).get("aoeRadius", 120.0)) * 0.42, 42.0, 96.0)
			var t_sec := float(ev.get("telegraph_sec", 1.1))
			boss_ai.active_telegraphs.append({
				"pos": hero_pos,
				"radius": t_rad,
				"life": t_sec,
				"max_life": t_sec,
				"dmg": 0.0,
				"kind": "danger",
				"fx": [],
				"label": str(ev.get("skill_name", "Atak")),
				"source": ag,
			})
	elif ev_k == "skill_fire":
		var aoe_r := float(ev.get("aoe_radius", 0.0))
		var hit_r := aoe_r if aoe_r > 10.0 else float(inst.get("combat_range", 180.0)) + 45.0
		if combat_vfx != null:
			combat_vfx.spawn_ki_burst(node.position, "legend", clampf(hit_r * 1.1, 120.0, 260.0))
		if dist_hero <= hit_r and boss_ai != null:
			boss_ai._deal_raw_damage_to_hero(int(ev.get("damage", 180)), ag, str(ev.get("skill_name", "")))
			var deb: Variant = ev.get("debuff", {})
			if deb is Dictionary and not (deb as Dictionary).is_empty():
				var dd: Dictionary = deb
				boss_ai.apply_hero_debuff(str(dd.get("kind", "burn")), float(dd.get("durationSec", 4.0)), float(inst["atk"]) * float(dd.get("dpsRatio", 0.2)))
	elif ev_k == "active_defense":
		if node.has_method("play_action"):
			node.play_action("dodge", "idle", 0.58)
		show_combat_toast("🛡 %s aktywuje: %s!" % [str(ag.get("name", "Wojownik")), str(ev.get("name", "Obrona"))], Color(1.0, 0.42, 0.56))
	elif ev_k == "overdrive":
		if combat_vfx != null:
			combat_vfx.spawn_ki_burst(node.position, "legend", 240.0)
		show_combat_toast("⚡ %s wyzwala pełny zasób: %s!" % [str(ag.get("name", "Wojownik")), str(ev.get("resource", "Moc"))], Color(1.0, 0.72, 0.22))
	return {"next_p": next_p, "running": ev_k == "move", "stride": 1.05 if ev_k == "move" else 0.85}

func _step_building_occlusion(delta: float) -> void:
	if hero == null or not is_instance_valid(hero) or building_occluders.is_empty():
		return
	var hpos_s: Vector2 = hero.position
	var rate := clampf(delta * 9.0, 0.0, 1.0)
	for oc: Dictionary in building_occluders:
		var bnode: Node2D = oc.get("node", null)
		if not is_instance_valid(bnode) or not bnode.visible:
			continue
		var bpos: Vector2 = oc["pos"]
		var bw := float(oc["w"])
		var bh := float(oc["h"])
		var behind := hpos_s.y < bpos.y + 14.0 and hpos_s.y > bpos.y - bh * 0.88 and absf(hpos_s.x - bpos.x) < bw * 0.46
		var target_a := 0.34 if behind else 1.0
		var cur_a := float(oc.get("alpha", 1.0))
		if absf(cur_a - target_a) > 0.005:
			cur_a = lerpf(cur_a, target_a, rate)
			oc["alpha"] = cur_a
			bnode.modulate.a = cur_a

func _guide_tour_key() -> String:
	var cid := server_char_id if not server_char_id.is_empty() else (start_name if not start_name.is_empty() else "local")
	return "%s::%s" % [cid, current_land]

func _is_guide_tour_done() -> bool:
	if guide_tour_seen_fn.is_valid():
		return bool(guide_tour_seen_fn.call(current_land))
	return bool(_guide_tour_seen_in_session.get(_guide_tour_key(), false))

func _mark_guide_tour_done() -> void:
	_guide_tour_seen_in_session[_guide_tour_key()] = true
	if guide_tour_mark_fn.is_valid():
		guide_tour_mark_fn.call(current_land)

func _find_guide_agent_idx() -> int:
	for i in live_agents.size():
		var ag: Dictionary = live_agents[i]
		if str(ag.get("kind", "")) != "npc":
			continue
		var nm := str(ag.get("name", "")).to_lower()
		var rl := str(ag.get("role", "")).to_lower()
		var aid := str(ag.get("id", "")).to_lower()
		if nm in ["kaena", "aira", "sora", "lyra-7"] or ("przewodnicz" in rl) or ("guide" in aid):
			return i
	return -1

func _build_capital_tour_stops() -> Array[Dictionary]:
	var role_order := [
		{"role": "shop", "desc": "kupisz tu mikstury, zwoje i sprzedasz łupy z wypraw."},
		{"role": "smithy", "desc": "wykujesz tu mocniejszy sprzęt i ulepszysz broń z surowców."},
		{"role": "depot", "desc": "bezpieczny magazyn i skarbiec na zapasowe przedmioty."},
		{"role": "inn", "desc": "odpoczniesz tu do pełnego HP/KI i wyćwiczysz skupienie (0 PD)."},
		{"role": "arena", "desc": "wyćwiczysz tu ATK, HP, DEF i SPD bez wbijania poziomu (0 PD)."},
		{"role": "gate", "desc": "tędy ruszysz na kontynent po potwory, surowce i skarby!"},
	]
	var stops: Array[Dictionary] = []
	for spec: Dictionary in role_order:
		var want_role := str(spec["role"])
		var best_b: Dictionary = {}
		var best_d := 1e9
		for b: Dictionary in buildings:
			if str(b.get("role", "")) != want_role:
				continue
			var bp := Vector2(float(b.get("x", 0.0)), float(b.get("z", 0.0)))
			var d := bp.distance_to(capital_center)
			if d < safe_city_radius * 1.45 and d < best_d:
				best_d = d
				best_b = b
		if not best_b.is_empty():
			var ent = best_b.get("entrance", [])
			var pt := Vector2(float(best_b.get("x", capital_center.x)), float(best_b.get("z", capital_center.y)) + 34.0)
			if ent is Array and (ent as Array).size() >= 2:
				pt = Vector2(float(ent[0]), float(ent[1]))
			stops.append({
				"role": want_role,
				"title": str(best_b.get("title", want_role.capitalize())),
				"pos": pt,
				"desc": str(spec["desc"]),
			})
	return stops

func start_capital_guide_tour(manual: bool = false) -> void:
	if is_island_land(current_land) or is_hell_realm(current_land):
		return
	var gidx := _find_guide_agent_idx()
	if gidx < 0:
		return
	var stops := _build_capital_tour_stops()
	if stops.is_empty():
		return
	guide_tour_agent_idx = gidx
	guide_tour_stops = stops
	guide_tour_idx = 0
	guide_tour_active = true
	guide_tour_phase = "walk" if manual else "approach"
	guide_tour_timer = 0.0
	guide_tour_wait_bark_t = -10.0
	guide_tour_beacon_t = 0.0
	var ag: Dictionary = live_agents[gidx]
	var gnode = ag.get("node", null)
	var gname := str(ag.get("name", "Przewodniczka"))
	if is_instance_valid(gnode) and gnode.has_method("show_bubble"):
		if manual:
			gnode.show_bubble("Chodź za mną! Pokażę Ci %s." % str(stops[0]["title"]), 4.5)
		else:
			gnode.show_bubble("Witaj w stolicy! Już do Ciebie podchodzę — oprowadzę Cię!", 4.5)
	show_combat_toast("🧭 %s rozpoczyna oprowadzanie po stolicy (możesz je przerwać rozmową)." % gname, Color(1.0, 0.88, 0.44))

func stop_capital_guide_tour(mark_done: bool = true) -> void:
	if not guide_tour_active:
		return
	guide_tour_active = false
	guide_tour_phase = ""
	if mark_done:
		_mark_guide_tour_done()
	if guide_tour_agent_idx >= 0 and guide_tour_agent_idx < live_agents.size():
		var ag: Dictionary = live_agents[guide_tour_agent_idx]
		var gnode = ag.get("node", null)
		if is_instance_valid(gnode) and gnode.has_method("show_bubble"):
			gnode.show_bubble("W razie pytań zawsze mnie tu znajdziesz!", 3.6)
	guide_tour_agent_idx = -1
	show_combat_toast("Oprowadzanie zakończone — możesz je wznowić w rozmowie z Przewodniczką.", Color(0.84, 0.90, 1.0))

func _step_guide_tour_agent(ag: Dictionary, node, delta: float) -> Dictionary:
	var cur_p: Vector2 = ag["pos"]
	if not guide_tour_active or guide_tour_stops.is_empty():
		return {"next_p": cur_p, "running": false, "stride": 0.7}
	# Cancel automatically if player leaves capital area
	if hero_pos.distance_to(capital_center) > safe_city_radius * 1.45:
		stop_capital_guide_tour(true)
		return {"next_p": cur_p, "running": false, "stride": 0.7}

	var move_toward_pt := func(target: Vector2, spd: float) -> Vector2:
		var dv := target - cur_p
		if dv.length() <= 1.5:
			return cur_p
		var step := dv.normalized() * minf(spd * delta, dv.length())
		var cand := cur_p + step
		if is_walkable(cand.x, cand.y):
			return cand
		for ang in [0.48, -0.48, 0.96, -0.96]:
			var alt := cur_p + step.rotated(ang)
			if is_walkable(alt.x, alt.y):
				return alt
		return cand

	if guide_tour_phase == "approach":
		var dist_h := cur_p.distance_to(hero_pos)
		if dist_h > 26.0:
			var np: Vector2 = move_toward_pt.call(hero_pos, 32.0)
			return {"next_p": np, "running": true, "stride": 1.0}
		guide_tour_timer += delta
		if guide_tour_timer <= delta + 0.02 and is_instance_valid(node) and node.has_method("show_bubble"):
			node.show_bubble("Witaj! Jestem %s. Chodź za mną — pokażę Ci najważniejsze miejsca w stolicy!" % str(ag.get("name", "Przewodniczka")), 4.6)
		if guide_tour_timer >= 2.6:
			guide_tour_phase = "walk"
			guide_tour_timer = 0.0
			if is_instance_valid(node) and node.has_method("show_bubble"):
				node.show_bubble("Najpierw zajrzyjmy tutaj: %s!" % str(guide_tour_stops[guide_tour_idx]["title"]), 4.0)
		return {"next_p": cur_p, "running": false, "stride": 0.7}

	if guide_tour_idx >= guide_tour_stops.size():
		_mark_guide_tour_done()
		guide_tour_active = false
		guide_tour_phase = "done"
		if is_instance_valid(node) and node.has_method("show_bubble"):
			node.show_bubble("To już cała stolica! Powodzenia w przygodzie!", 5.0)
		show_combat_toast("✦ Oprowadzanie po stolicy ukończone!", Color(0.46, 0.98, 0.72))
		guide_tour_agent_idx = -1
		return {"next_p": cur_p, "running": false, "stride": 0.7}

	var stop: Dictionary = guide_tour_stops[guide_tour_idx]
	var stop_pos: Vector2 = stop["pos"]
	var stop_title := str(stop["title"])

	# Pulse a clean waypoint reticle at the current stop every 1.4s so player always sees where to follow
	guide_tour_beacon_t -= delta
	if guide_tour_beacon_t <= 0.0 and combat_vfx != null and combat_vfx.has_method("spawn_target_reticle"):
		guide_tour_beacon_t = 1.4
		combat_vfx.spawn_target_reticle(iso(stop_pos.x, stop_pos.y, height_at(stop_pos.x, stop_pos.y)), _hero_race_key(), 1.3)

	if guide_tour_phase == "walk":
		var dist_stop := cur_p.distance_to(stop_pos)
		var dist_hero := cur_p.distance_to(hero_pos)
		if dist_stop <= 18.0:
			if dist_hero > 56.0:
				if world_time - guide_tour_wait_bark_t > 6.5 and is_instance_valid(node) and node.has_method("show_bubble"):
					guide_tour_wait_bark_t = world_time
					node.show_bubble("Tutaj! Podejdź do: %s." % stop_title, 4.0)
				return {"next_p": cur_p, "running": false, "stride": 0.7}
			guide_tour_phase = "explain"
			guide_tour_timer = 0.0
			if is_instance_valid(node) and node.has_method("show_bubble"):
				node.show_bubble("%s — %s" % [stop_title, str(stop["desc"])], 5.4)
			return {"next_p": cur_p, "running": false, "stride": 0.7}
		# Wait if far ahead of player so Guide never leaves player behind
		if dist_hero > 64.0 and hero_pos.distance_to(stop_pos) > dist_stop + 12.0:
			if world_time - guide_tour_wait_bark_t > 6.5 and is_instance_valid(node) and node.has_method("show_bubble"):
				guide_tour_wait_bark_t = world_time
				node.show_bubble("Chodź za mną do: %s!" % stop_title, 3.8)
			return {"next_p": cur_p, "running": false, "stride": 0.7}
		var np: Vector2 = move_toward_pt.call(stop_pos, 26.0)
		return {"next_p": np, "running": true, "stride": 0.94}

	if guide_tour_phase == "explain":
		guide_tour_timer += delta
		if guide_tour_timer >= 4.8:
			guide_tour_idx += 1
			guide_tour_timer = 0.0
			if guide_tour_idx < guide_tour_stops.size():
				guide_tour_phase = "walk"
				if is_instance_valid(node) and node.has_method("show_bubble"):
					node.show_bubble("Chodź dalej — teraz %s!" % str(guide_tour_stops[guide_tour_idx]["title"]), 3.8)
		return {"next_p": cur_p, "running": false, "stride": 0.7}

	return {"next_p": cur_p, "running": false, "stride": 0.7}

func _check_ocean_crossing() -> bool:
	if _ocean_cross_cd > 0.0:
		return false
	var edge := 36.0
	var dir_key := ""
	if hero_pos.x <= edge:
		dir_key = "west"
	elif hero_pos.x >= world_size - edge:
		dir_key = "east"
	elif hero_pos.y <= edge:
		dir_key = "north"
	elif hero_pos.y >= world_size - edge:
		dir_key = "south"
	if dir_key.is_empty():
		return false
	var neigh: Dictionary = OCEAN_NEIGHBORS.get(current_land, {})
	var next_land := str(neigh.get(dir_key, ""))
	if next_land.is_empty() or next_land == current_land:
		return false
	var keep_x := clampf(hero_pos.x, 220.0, world_size - 220.0)
	var keep_z := clampf(hero_pos.y, 220.0, world_size - 220.0)
	_ocean_cross_cd = 2.5
	switch_region(next_land)
	var dest := Vector2(world_size - 180.0, keep_z) if dir_key == "west" else (
		Vector2(180.0, keep_z) if dir_key == "east" else (
			Vector2(keep_x, world_size - 180.0) if dir_key == "north" else Vector2(keep_x, 180.0)
		)
	)
	hero_pos = dest
	target_pos = Vector2(-1.0, -1.0)
	sync_hero()
	if combat_vfx != null and hero != null and combat_vfx.has_method("spawn_teleport_flash"):
		combat_vfx.spawn_teleport_flash(hero.position, _hero_race_key())
	if audio != null:
		audio.sfx("ui/portal", 0.80, 0.05)
	var cname := str(REGION_TITLES.get(next_land, next_land)).split("—")[0].strip_edges()
	show_combat_toast("⛵ Przeprawa morska → %s!" % cname, Color(0.46, 0.94, 1.0))
	return true

func try_move(step: Vector2) -> void:
	if step.length_squared() < 1e-8:
		return
	if gm_noclip or gm_flying:
		hero_pos = Vector2(clampf(hero_pos.x + step.x, 12.0, world_size - 12.0), clampf(hero_pos.y + step.y, 12.0, world_size - 12.0))
		_check_ocean_crossing()
		return
	var dist := step.length()
	var sub_n := clampi(int(ceil(dist / 2.5)), 1, 12)
	var sub := step / float(sub_n)
	var moved := false
	for _i in sub_n:
		var h_now := height_at(hero_pos.x, hero_pos.y)
		var stepped := false
		var cands: Array[Vector2] = [
			hero_pos + sub,
			hero_pos + sub.rotated(0.49),
			hero_pos + sub.rotated(-0.49),
			hero_pos + sub.rotated(0.96),
			hero_pos + sub.rotated(-0.96),
			Vector2(hero_pos.x + sub.x, hero_pos.y),
			Vector2(hero_pos.x, hero_pos.y + sub.y),
		]
		for candidate: Vector2 in cands:
			if is_walkable(candidate.x, candidate.y) and absf(height_at(candidate.x, candidate.y) - h_now) < 7.5:
				hero_pos = candidate
				stepped = true
				moved = true
				break
		if not stepped:
			break
	if moved:
		_check_ocean_crossing()

var _last_cull_cam := Vector2(1e9, 1e9)
var _last_cull_zoom := -1.0

func _cull_props(force: bool = false) -> void:
	var cam_p := camera.position
	if not force and cam_p.distance_squared_to(_last_cull_cam) < 1600.0 and absf(zoom_level - _last_cull_zoom) < 0.02:
		return
	_last_cull_cam = cam_p
	_last_cull_zoom = zoom_level
	var vp := get_viewport_rect().size
	var inv_z := 1.0 / maxf(zoom_level, 0.45)
	var rx := vp.x * 0.56 * inv_z + 380.0
	var ry := vp.y * 0.56 * inv_z + 340.0
	# Frustum-cull the 64 spatial terrain chunks so mobile GPU only renders visible chunks (~3,000 tris vs 131,072!)
	var cam_rect := Rect2(cam_p - Vector2(rx + 180.0, ry + 180.0), Vector2((rx + 180.0) * 2.0, (ry + 180.0) * 2.0))
	for tc: Dictionary in terrain_chunks:
		var tnode: MeshInstance2D = tc["node"]
		if is_instance_valid(tnode):
			var want_v: bool = (tc["rect"] as Rect2).intersects(cam_rect)
			if tnode.visible != want_v:
				tnode.visible = want_v

	var min_cx := int(floor((cam_p.x - rx) / PROP_CHUNK_PX))
	var max_cx := int(floor((cam_p.x + rx) / PROP_CHUNK_PX))
	var min_cy := int(floor((cam_p.y - ry) / PROP_CHUNK_PX))
	var max_cy := int(floor((cam_p.y + ry) / PROP_CHUNK_PX))
	var next_chunks: Dictionary = {}
	for cy in range(min_cy, max_cy + 1):
		for cx in range(min_cx, max_cx + 1):
			var ck := Vector2i(cx, cy)
			if prop_chunks.has(ck):
				next_chunks[ck] = true
				if not _visible_prop_chunks.has(ck):
					for nd: Node2D in prop_chunks[ck]:
						if is_instance_valid(nd):
							nd.visible = true
	for old_ck: Vector2i in _visible_prop_chunks.keys():
		if not next_chunks.has(old_ck) and prop_chunks.has(old_ck):
			for nd: Node2D in prop_chunks[old_ck]:
				if is_instance_valid(nd):
					nd.visible = false
	_visible_prop_chunks = next_chunks

func sync_hero(force_scan: bool = false) -> void:
	var h := height_at(hero_pos.x, hero_pos.y)
	if hero != null:
		hero.position = iso(hero_pos.x, hero_pos.y, h)
		camera.position = hero.position + Vector2(0, -34) + _cam_lookahead
	_cull_props(force_scan)
	if premium_minimap != null:
		premium_minimap.refresh()
	if atlas_overlay != null and atlas_expanded:
		atlas_overlay.sync_live_hero()

	var now_ms := Time.get_ticks_msec()
	if not force_scan and (now_ms - _last_sync_scan_ms) < 120 and hero_pos.distance_squared_to(_last_sync_scan_pos) < 16.0:
		return
	_last_sync_scan_ms = now_ms
	_last_sync_scan_pos = hero_pos

	var nearest := ""
	var best := 99999.0
	for lm: Dictionary in landmarks:
		var d := hero_pos.distance_to(Vector2(float(lm.x), float(lm.z)))
		if d < best:
			best = d
			nearest = str(lm.title)
	var in_safe := hero_pos.distance_to(capital_center) <= safe_city_radius
	if not in_safe and best > 260.0 and not sub_biomes.is_empty():
		var best_sb_d := 99999.0
		for sb: Dictionary in sub_biomes:
			var sd := hero_pos.distance_to(Vector2(float(sb.get("x", 0.0)), float(sb.get("z", 0.0))))
			if sd < best_sb_d:
				best_sb_d = sd
				nearest = str(sb.get("name", nearest))
	if rpg_hud != null:
		rpg_hud.sync_status(nearest, in_safe)

	# Detect nearest enterable building within 56m of its entrance or center
	var best_b: Dictionary = {}
	var best_bd := 56.0
	for b: Dictionary in buildings:
		if not bool(b.get("enterable", false)):
			continue
		var bx := float(b.get("x", 0.0))
		var bz := float(b.get("z", 0.0))
		var d := hero_pos.distance_to(Vector2(bx, bz))
		var ent = b.get("entrance", [])
		if ent is Array and ent.size() >= 2:
			d = minf(d, hero_pos.distance_to(Vector2(float(ent[0]), float(ent[1]))))
		if d < best_bd:
			best_bd = d
			best_b = b
	nearest_enterable = best_b

	# Detect nearest outdoor NPC within 34m for contextual "ROZMAWIAJ" pill
	var best_npc: Dictionary = {}
	var best_nd := 34.0
	for ag: Dictionary in live_agents:
		if str(ag.get("kind", "")) != "npc":
			continue
		var nd := hero_pos.distance_to(ag["pos"] as Vector2)
		if nd < best_nd:
			best_nd = nd
			best_npc = ag
	nearest_npc_agent = best_npc

	# Detect nearest unopened hidden world treasure within 58m
	var best_tr: Dictionary = {}
	var best_td := 58.0
	for tr: Dictionary in treasures_data:
		var tid := str(tr.get("id", ""))
		if opened_treasures.has(tid):
			continue
		var td := hero_pos.distance_to(Vector2(float(tr.get("x", 0.0)), float(tr.get("z", 0.0))))
		if td < best_td:
			best_td = td
			best_tr = tr
	nearest_treasure = best_tr

	# Detect nearest ready wilderness gatherable or rest campfire within 56m
	var best_g: Dictionary = {}
	var best_gd := 56.0
	for g: Dictionary in gatherables_data:
		var gid := str(g.get("id", ""))
		if float(gatherable_cd.get(gid, 0.0)) > 0.0:
			continue
		var gd := hero_pos.distance_to(Vector2(float(g.get("x", 0.0)), float(g.get("z", 0.0))))
		if gd < best_gd:
			best_gd = gd
			best_g = g
	nearest_gatherable = best_g

	nearest_world_event = world_events.get_nearest_interactable() if world_events != null else {}
	near_island_harbor = is_island_land(current_land) and hero_pos.distance_to(capital_center + Vector2(-18.0, 14.0)) <= 52.0
	near_hell_return_portal = is_hell_realm(current_land) and hero_pos.distance_to(hell_return_portal_pos) <= 68.0

	var show_world_ui := not (map_expanded or atlas_expanded or in_interior or in_labyrinth or in_racial_trial)
	var menu_open: bool = game_menu != null and bool(game_menu.visible)
	var q_open: bool = quest_journal != null and bool(quest_journal.visible)
	var rpg_modal_open: bool = gm_open or menu_open or q_open or (rpg_hud != null and (bool(rpg_hud.show_talents) or bool(rpg_hud.show_character)))
	var dlg_open: bool = dialogue_strip != null and bool(dialogue_strip.is_open)
	if not nearest_enterable.is_empty():
		var bprefix := "⚔ WEJDŹ DO LABIRYNTU: " if str(nearest_enterable.get("role", "")) == "labyrinth" else "▶ WEJDŹ: "
		btn_enter_bldg.text = "%s%s" % [bprefix, str(nearest_enterable.get("title", "Budynek"))]
	if not nearest_treasure.is_empty():
		btn_open_treasure.text = "★ OTWÓRZ SKARB: %s" % str(nearest_treasure.get("title", "Skarb"))
	if not nearest_gatherable.is_empty():
		var gkind := str(nearest_gatherable.get("kind", "gather"))
		btn_gather.text = ("🔥 ODPOCZNIJ: %s" % str(nearest_gatherable.get("title", "Ognisko"))) if gkind == "campfire" else ("✦ ZBIERZ: %s" % str(nearest_gatherable.get("title", "Surowiec")))
	if not nearest_world_event.is_empty():
		var ev_act := str((nearest_world_event.get("mech", {}) as Dictionary).get("action", "Zbadaj zdarzenie"))
		btn_event_interact.text = "⚡ %s" % ev_act
	elif near_hell_return_portal:
		btn_event_interact.text = "🌀 WRÓĆ NA PLANETĘ SUPERIOR"
	elif near_island_harbor:
		btn_event_interact.text = "⛵ WRÓĆ NA KONTYNENT (Za darmo)"
	if not nearest_npc_agent.is_empty():
		btn_talk_npc.text = "▶ ROZMAWIAJ: %s" % str(nearest_npc_agent.get("name", "NPC"))
	_layout_world_prompts(get_viewport_rect().size, show_world_ui and not rpg_modal_open and not dlg_open)

func snap(out_dir: String, file: String) -> String:
	for _i in 4:
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var path := out_dir.path_join(file)
	img.save_jpg(path, 0.93)
	return path

func _find_first_bridge_pos() -> Vector2:
	for b: Dictionary in buildings:
		if str(b.get("role", "")) == "bridge":
			return Vector2(float(b.get("x", capital_center.x)), float(b.get("z", capital_center.y)))
	return capital_center + Vector2(-180.0, 20.0)

func run_qa() -> void:
	var out_dir := OS.get_environment("ISO_QA_DIR")
	if out_dir.is_empty():
		out_dir = ProjectSettings.globalize_path("res://qa_out")
	DirAccess.make_dir_recursive_absolute(out_dir)

	var probe := capital_center
	var h := height_at(probe.x, probe.y)
	var roundtrip := unproject(iso(probe.x, probe.y, h), h)
	var roundtrip_err := probe.distance_to(roundtrip)

	var regions_report: Dictionary = {}
	var shots: Array = []

	var cap_shots := {
		"pyra": "pyra-citadel.jpg",
		"verdant": "verdant-harbor.jpg",
		"aether": "aether-sanctuary.jpg",
		"nexus": "nexus-core.jpg",
	}
	var town_shots := {
		"pyra": "pyra-town.jpg",
		"verdant": "verdant-town.jpg",
		"aether": "aether-town.jpg",
		"nexus": "nexus-town.jpg",
	}

	for land: String in REGION_ORDER:
		switch_region(land)
		set_zoom(0.58)
		# 1) Capital City view framed on paved central plaza showing 4-quarter planned city, planar streets to doors & rotating minimap
		var cap_view := capital_center + Vector2(0.0, 12.0)
		hero_pos = cap_view if is_walkable(cap_view.x, cap_view.y) else capital_center
		if premium_minimap != null:
			premium_minimap.set_heading_immediate(Vector2(0.62, -0.78))
		step_world(0.15)
		shots.append(await snap(out_dir, cap_shots[land]))

		# 2) Outer Town / Stronghold Castle Vista (ZERO monsters/exp-zones!)
		var towns_here: Array = []
		for b: Dictionary in buildings:
			if str(b.get("map_kind", "")) == "town":
				towns_here.append(b)
		if not towns_here.is_empty():
			var t_pick: Dictionary = towns_here[0]
			var ent = t_pick.get("entrance", [])
			if ent is Array and ent.size() >= 2:
				hero_pos = Vector2(float(ent[0]), float(ent[1]))
			else:
				hero_pos = Vector2(float(t_pick.get("x", 512.0)), float(t_pick.get("z", 512.0)) + 48.0)
			if premium_minimap != null:
				premium_minimap.set_heading_immediate(Vector2(-0.70, -0.70))
			step_world(0.25)
			shots.append(await snap(out_dir, town_shots[land]))

		var bridge_cnt := 0
		var enterable_cnt := 0
		for b: Dictionary in buildings:
			if str(b.get("role", "")) == "bridge":
				bridge_cnt += 1
			if bool(b.get("enterable", false)):
				enterable_cnt += 1

		regions_report[land] = {
			"title": region_title,
			"world_size_m": world_size,
			"grid_size": grid_size,
			"capital_center": [capital_center.x - world_size * 0.5, capital_center.y - world_size * 0.5],
			"roads_count": roads.size(),
			"buildings_count": buildings.size(),
			"enterable_buildings_count": enterable_cnt,
			"bridges_count": bridge_cnt,
			"npcs_count": npcs_data.size(),
			"exp_zones_count": exp_zones.size(),
			"monsters_count": monsters_data.size(),
			"fauna_count": fauna_data.size(),
			"props_count": props.size(),
		}

	# 3) Real 3D Planet Superior Globe screenshot
	switch_region("pyra")
	if atlas_overlay != null:
		atlas_overlay.set_mode("globe")
	toggle_atlas(true)
	for _i in 6:
		await get_tree().process_frame
	shots.append(await snap(out_dir, "globe-3d.jpg"))

	# 4) 2D Planet Superior Relief Atlas (Overview + Zoomed-in Progressive LOD with Planar Roads & Painted Heraldic Medallions!)
	if atlas_overlay != null:
		atlas_overlay.set_mode("atlas")
	for _i in 4:
		await get_tree().process_frame
	shots.append(await snap(out_dir, "planet-atlas.jpg"))

	if atlas_overlay != null:
		atlas_overlay.focus_atlas_continent("pyra", 3.5)
	for _i in 4:
		await get_tree().process_frame
	shots.append(await snap(out_dir, "planet-atlas-zoom.jpg"))
	toggle_atlas(false)

	# 5) 3D Local Continent Relief Map (ZERO cones! Painted Heraldic Medallions + Planar Roads)
	switch_region("pyra")
	toggle_map()
	for _i in 5:
		await get_tree().process_frame
	map_3d.orbit(Vector2(65, -16))
	shots.append(await snap(out_dir, "map-3d.jpg"))

	map_3d.focus_on_capital_close(480.0)
	for _i in 5:
		await get_tree().process_frame
	shots.append(await snap(out_dir, "map-3d-zoom.jpg"))
	map_3d.reset_overview()
	toggle_map()

	switch_region("verdant")
	toggle_map()
	for _i in 5:
		await get_tree().process_frame
	map_3d.orbit(Vector2(45, -12))
	shots.append(await snap(out_dir, "map-3d-verdant.jpg"))
	toggle_map()

	# 6) Wilderness Road, Single Continuous Bridge Crossing & Deep Sub-Biome Landscape Showcase
	switch_region("verdant")
	set_zoom(0.58)
	hero_pos = _find_first_bridge_pos()
	if premium_minimap != null:
		premium_minimap.set_heading_immediate(Vector2(0.85, 0.52))
	step_world(0.20)
	shots.append(await snap(out_dir, "wilderness-road.jpg"))

	switch_region("pyra")
	set_zoom(0.58)
	hero_pos = _find_first_bridge_pos()
	if premium_minimap != null:
		premium_minimap.set_heading_immediate(Vector2(-0.82, 0.56))
	step_world(0.20)
	shots.append(await snap(out_dir, "pyra-bridge.jpg"))

	# Deep Pyra Sub-Biome Vista (Sulfur Badlands / Dragon Graveyard / Magma Caldera)
	var deep_pt := capital_center + Vector2(620.0, 260.0)
	for p: Dictionary in props:
		if str(p.get("sub_biome", "")) == "sulfur" and str(p.get("kind", "")) == "landmark":
			deep_pt = Vector2(float(p.get("x", deep_pt.x)), float(p.get("z", deep_pt.y))) + Vector2(36.0, 42.0)
			break
	teleport_to_world_pos("pyra", deep_pt.x, deep_pt.y)
	set_zoom(0.62)
	step_world(0.20)
	shots.append(await snap(out_dir, "pyra-wilderness-biome.jpg"))

	# Live Monster Zone QA (Pyra Zone 1 outside safe capital)
	if not exp_zones.is_empty():
		var ez0: Dictionary = exp_zones[0]
		teleport_to_world_pos("pyra", float(ez0.get("x", deep_pt.x)), float(ez0.get("z", deep_pt.y)) + 28.0)
		set_zoom(0.75)
		step_world(0.20)
		shots.append(await snap(out_dir, "pyra-monster-zone.jpg"))

	# Playable Labyrinth Dungeon QA (Pyra Labirynt Wulkanicznej Kaldery)
	if not labyrinths_data.is_empty():
		gm_noclip = true
		enter_labyrinth_by_id(str((labyrinths_data[0] as Dictionary).get("id", "")))
		for _i in 4:
			await get_tree().process_frame
		shots.append(await snap(out_dir, "labyrinth-dungeon.jpg"))
		exit_labyrinth()
		gm_noclip = false

	# 7) AAA 29-Node Diamond Constellation Skill Tree ([K]) & Paperdoll Character Sheet ([I]) on Pyra
	switch_region("pyra")
	set_zoom(0.58)
	hero_pos = capital_center + Vector2(0.0, 12.0)
	step_world(0.1)
	if rpg_hud != null:
		rpg_hud.toggle_talents()
	for _i in 4:
		await get_tree().process_frame
	shots.append(await snap(out_dir, "talent-tree.jpg"))
	if rpg_hud != null:
		rpg_hud.toggle_character()
	for _i in 4:
		await get_tree().process_frame
	shots.append(await snap(out_dir, "character-sheet.jpg"))
	if rpg_hud != null:
		rpg_hud.close_modals()

	# 9) Walkable Building Interior QA (Pyra Smithy — Kuźnia Żaru)
	var smithy_b: Dictionary = {}
	for b: Dictionary in buildings:
		if bool(b.get("enterable", false)) and str(b.get("role", "")) == "smithy":
			smithy_b = b
			break
	if not smithy_b.is_empty():
		enter_building(smithy_b)
		for _i in 4:
			await get_tree().process_frame
		shots.append(await snap(out_dir, "interior-smithy.jpg"))
		exit_building()

	# 10) Live-World Non-Obstructive NPC Dialogue QA (Bottom Strip + Floating Speech Bubble)
	set_zoom(1.35)
	if live_agents.size() >= 2:
		var ag0: Dictionary = live_agents[0]
		hero_pos = (ag0["pos"] as Vector2) + Vector2(12.0, 14.0)
		step_world(0.1)
		open_npc_dialogue(ag0)
		if dialogue_strip != null:
			dialogue_strip.shown_chars = float(dialogue_strip.full_text.length())
			dialogue_strip.body_lbl.text = dialogue_strip.full_text
		var ag1: Dictionary = live_agents[1]
		if is_instance_valid(ag1.get("node", null)) and ag1["node"].has_method("show_bubble"):
			ag1["node"].show_bubble("Ogień w piecach dziś nie gaśnie!", 5.0)
		for _i in 4:
			await get_tree().process_frame
		shots.append(await snap(out_dir, "npc-dialogue.jpg"))
		if dialogue_strip != null:
			dialogue_strip.close_dialogue(false)

	# 11) Real Live Loading Screen QA (matching the intro film with live molten-gold bar & stage text)
	if loading_screen != null:
		loading_screen.set_immediate(0.68, "Wczytywanie 24 malowanych wnętrz budynków i sieci 309 dróg…", "Kontynent: Pyra — Twierdza Popiołu • 59 budynków użytkowych")
		for _i in 3:
			await get_tree().process_frame
		shots.append(await snap(out_dir, "loading-screen.jpg"))
		loading_screen.hide_immediate()

	var report := {
		"project": "ports/godot-isometric-world",
		"phase": "Live-World Non-Obstructive NPC Dialogue (Floating Speech Bubbles + Bottom Dialogue Strip) & Walkable Building Interiors",
		"projection_roundtrip_error_m": snappedf(roundtrip_err, 0.0001),
		"regions": regions_report,
		"screenshots": shots,
	}
	var file := FileAccess.open(out_dir.path_join("results.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "  "))
	file.close()
	print("ISO_WORLD_QA_OK ", out_dir.path_join("results.json"))
	get_tree().quit(0)
