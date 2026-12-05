extends SceneTree
## Public Android entry must fail closed even when a world scene or a local save is available.

const Service := preload("res://scripts/service_screen.gd")

class TestOnline extends PyraOnline:
	var requests: Array[String] = []

	func _ready() -> void:
		pass

	func request(_method: int, path: String, _body: Variant = null, _with_token: bool = true, _timeout: float = 15.0, _retry: bool = true) -> Dictionary:
		requests.append(path)
		if path == "/ws/godot/status":
			# The older server reported canEnter for anonymous callers.
			return {"status": 200, "json": {"maintenance": false, "canEnter": true}}
		return {"status": 503, "json": {"message": "Testowy brak serwera postaci"}}

var total := 0
var failed := 0

func expect(ok: bool, label: String) -> void:
	total += 1
	if not ok:
		failed += 1
		printerr("FAIL: ", label)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var online := TestOnline.new()
	var connection := KiNet.hub()
	connection.online_node.queue_free()
	connection.online_node = online
	connection.content_node.online = online
	connection.add_child(online)

	var normal := {"maintenance": false, "canEnter": true}
	expect(not Service.permits_play(normal, false), "anonymous request denied even against older server")
	expect(Service.permits_play(normal, true), "authenticated account can enter")
	expect(not Service.permits_play({}, true), "server outage fails closed")
	expect(not Service.permits_play({"maintenance": true, "canEnter": false}, true), "maintenance denies players")
	expect(Service.permits_play({"maintenance": true, "canEnter": true, "canPreview": true}, true), "staff admission during maintenance")

	var screen := Service.new()
	screen.request = online.request
	root.add_child(screen)
	var actions: Array[String] = []
	screen.picked.connect(func(action: String) -> void: actions.append(action))
	expect(await screen.run() == "login", "guest sent to sign-in")
	await screen.open_world(true)
	expect(actions == ["login"] and screen.preview == null and screen.char_view == null, "direct world entry cannot start for guest")
	expect(online.requests.is_empty(), "guest does not request world content")
	screen.spawn_world(true)
	expect(screen.world == null, "direct scene spawn cannot start for guest")

	online.account_id = "test-account"
	online.access_token = "test-access"
	online.refresh_token = "test-refresh"
	expect(await screen.choose_character() == "", "failed server character list admits no local character")
	expect(screen.char_view == null and screen.active_server_char.is_empty(), "failed roster never opens creation or selection")
	expect(online.requests == ["/ws/godot/characters"], "only authoritative character endpoint used")
	screen.char_id = "old-local-save"
	screen.spawn_world(true)
	expect(screen.world == null, "authenticated player still cannot spawn a local character")
	screen.queue_free()
	await process_frame
	print("Android account guard: %d/%d passed" % [total - failed, total])
	quit(0 if failed == 0 else 1)
