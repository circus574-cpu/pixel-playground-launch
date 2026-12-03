extends SceneTree
## OpenGL3 Visual QA for Stage 1 redesigned Entry Screens (Title, Login Curtain, Race Select).

const ART_DIR := "/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/9c64d9d8-8bfe-42e3-b25e-aa99f93984dc"

func _snap(filename: String) -> void:
	for _i in 10:
		await process_frame
	var img := root.get_texture().get_image()
	if img != null:
		img.save_png("%s/%s" % [ART_DIR, filename])
		print("SNAP: %s (%dx%d)" % [filename, img.get_width(), img.get_height()])

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	Engine.set_meta("ki_intro_played", true)
	await process_frame

	# 1. Cinematic Title Screen (skip intro film so we inspect the live entry screen!)
	var TitleScript := load("res://scripts/title_screen.gd")
	var title: Control = TitleScript.new()
	title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(title)
	for _i in 24:
		await process_frame
	assert(title.start_button != null and title.start_button.visible, "title start_button must be visible")
	assert("WEJŚĆ" in title.start_button.text, "title CTA should use upgraded Polish text")
	await _snap("qa_v5_01_title_screen.png")
	title.queue_free()
	await process_frame

	# 2. Obsidian-Glass Sanctuary Login Curtain (GateScreen populated via login_form)
	var GateScript := load("res://scripts/gate_screen.gd")
	var gate: Control = GateScript.new()
	root.add_child(gate)
	gate.call_deferred("login_form", false)
	for _i in 20:
		await process_frame
	gate.email_field.text = "wojownik@kilegends.pl"
	gate.password_field.text = "supersecret123"
	await _snap("qa_v5_02_gate_login.png")
	gate.queue_free()
	await process_frame

	# 3. Race Selection Screen with Live Elemental Backdrop (populated via setup)
	var RaceScript := load("res://scripts/race_screen.gd")
	var race_sc: Control = RaceScript.new()
	root.add_child(race_sc)
	race_sc.setup(false)
	for _i in 12:
		await process_frame
	race_sc.select("android")
	for _i in 18:
		await process_frame
	await _snap("qa_v5_03_race_screen.png")
	race_sc.queue_free()
	await process_frame

	print("QA_ENTRY_SCREENS_V5_PASS")
	quit(0)
