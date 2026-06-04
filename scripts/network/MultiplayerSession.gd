extends Node
class_name MultiplayerSession

const DEFAULT_PORT = 7000
const MAX_PLAYERS = 3
const PLAYER_SYNC_INTERVAL = 0.05
const WORLD_SYNC_INTERVAL = 0.25
const ATTACKER_SYNC_INTERVAL = 0.1
const RESPAWN_DURATION = 15.0
const BOT_BASE_PEER_ID = 1001
const BOT_CHAT_LINES = [
	"слышу воду",
	"здесь кто-то был",
	"не стой на свету",
	"лес опять шевелится",
	"в тумане лучше молчать",
	"дождь глушит шаги"
]

var main = null
var world = null
var stress_controller = null
var mode = "offline"
var dedicated_server = false
var player_states = {}
var bot_states = {}
var respawn_timers = {}
var player_sync_accumulator = 0.0
var world_sync_accumulator = 0.0
var attacker_sync_accumulator = 0.0


func _ready():
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func setup(main_node, world_generator, local_stress_controller):
	main = main_node
	world = world_generator
	stress_controller = local_stress_controller


func is_network_active():
	return mode != "offline"


func is_host():
	return mode == "host"


func is_client():
	return mode == "client"


func get_local_peer_id():
	return multiplayer.get_unique_id()


func handle_console_command(command_text):
	var parts = command_text.trim_prefix("/").split(" ", false)
	if parts.is_empty():
		return {"handled": false, "message": ""}

	match parts[0].to_lower():
		"host":
			var port = DEFAULT_PORT
			if parts.size() >= 2 and parts[1].is_valid_int():
				port = int(parts[1])
			return _start_host(port)
		"join":
			if parts.size() < 2:
				return {"handled": true, "message": "usage: /join ip:port"}
			return _start_client(parts[1])
		"leave":
			_leave_session()
			return {"handled": true, "message": "left session"}
		"players":
			return {"handled": true, "message": _build_players_status()}
		"net":
			return {"handled": true, "message": _build_net_status()}
		"server1":
			return _start_client("127.0.0.1:7001")
		"server2":
			return _start_client("127.0.0.1:7002")
		_:
			return {"handled": false, "message": ""}


func start_dedicated_test_server(port, bot_count):
	var result = _start_host(port, true)
	if bool(result.get("handled", false)) and str(result.get("message", "")).begins_with("hosting"):
		_spawn_test_bots(bot_count)
	return result


func send_chat_message(text):
	var trimmed = text.strip_edges()
	if trimmed.is_empty():
		return {"ok": false, "message": ""}
	if not is_network_active():
		return {"ok": false, "message": "offline"}

	if is_host():
		_emit_chat_message(_get_local_chat_name(), trimmed)
	else:
		_submit_chat_message.rpc_id(1, trimmed)
	return {"ok": true, "message": ""}


func handle_local_death():
	if not is_network_active():
		return false

	var peer_id = get_local_peer_id()
	if is_host() and not dedicated_server:
		_mark_player_dead(peer_id)
	else:
		main.set_local_player_dead(true)
		stress_controller.set_suspended(true)
		_report_local_death.rpc_id(1)
	return true


func _process(delta):
	if mode == "offline":
		return

	if is_host():
		_update_respawns(delta)
		_update_bots(delta)
		player_sync_accumulator += delta
		world_sync_accumulator += delta
		attacker_sync_accumulator += delta

		if player_sync_accumulator >= PLAYER_SYNC_INTERVAL:
			player_sync_accumulator = 0.0
			_broadcast_player_states()
		if world_sync_accumulator >= WORLD_SYNC_INTERVAL:
			world_sync_accumulator = 0.0
			_sync_world_state.rpc(_build_world_state())
		if attacker_sync_accumulator >= ATTACKER_SYNC_INTERVAL:
			attacker_sync_accumulator = 0.0
			_sync_attacker_states.rpc(stress_controller.get_shared_attacker_states())
	elif is_client():
		player_sync_accumulator += delta
		if player_sync_accumulator >= PLAYER_SYNC_INTERVAL:
			player_sync_accumulator = 0.0
			_submit_local_player_state.rpc_id(1, _build_local_player_state())


func _start_host(port, dedicated = false):
	if mode != "offline":
		_leave_session()

	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(port, MAX_PLAYERS - 1)
	if error != OK:
		return {"handled": true, "message": "host failed %s" % error}

	multiplayer.multiplayer_peer = peer
	mode = "host"
	dedicated_server = dedicated
	player_states.clear()
	bot_states.clear()
	respawn_timers.clear()
	if dedicated:
		main.enable_dedicated_host_mode(true)
	else:
		player_states[1] = _build_player_entry(1, 1, world.get_spawn_position_for_slot(1), Vector2.ZERO, false)
		main.set_local_player_slot(1)
		main.set_local_player_dead(false)
		world.set_network_simulation_enabled(true)
		stress_controller.set_network_role("host")
		stress_controller.set_suspended(false)
	return {"handled": true, "message": "hosting on %s" % port}


func _start_client(address_text):
	if mode != "offline":
		_leave_session()

	var address = address_text
	var port = DEFAULT_PORT
	if ":" in address_text:
		var colon_index = address_text.rfind(":")
		address = address_text.substr(0, colon_index)
		var port_text = address_text.substr(colon_index + 1)
		if port_text.is_valid_int():
			port = int(port_text)

	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_client(address, port)
	if error != OK:
		return {"handled": true, "message": "join failed %s" % error}

	multiplayer.multiplayer_peer = peer
	mode = "client"
	dedicated_server = false
	player_states.clear()
	bot_states.clear()
	respawn_timers.clear()
	world.set_network_simulation_enabled(false)
	stress_controller.set_network_role("client")
	return {"handled": true, "message": "connecting %s:%s" % [address, port]}


func _leave_session():
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	mode = "offline"
	dedicated_server = false
	player_states.clear()
	bot_states.clear()
	respawn_timers.clear()
	player_sync_accumulator = 0.0
	world_sync_accumulator = 0.0
	attacker_sync_accumulator = 0.0
	world.set_network_simulation_enabled(true)
	stress_controller.set_network_role("offline")
	stress_controller.set_suspended(false)
	main.enable_dedicated_host_mode(false)
	main.reset_to_offline_mode()


func _build_player_entry(peer_id, slot, position, velocity, dead):
	return {
		"peer_id": peer_id,
		"slot": slot,
		"position": position,
		"velocity": velocity,
		"dead": dead
	}


func _build_world_state():
	return world.get_network_world_state()


func _build_local_player_state():
	var state = main.get_local_player_network_state()
	state["peer_id"] = get_local_peer_id()
	state["slot"] = main.get_local_player_slot()
	return state


func _serialize_avatar_states():
	var states = []
	if is_host() and not dedicated_server:
		player_states[1] = _build_player_entry(1, 1, main.get_local_player().global_position, main.get_local_player().velocity, main.is_local_player_dead())
	for peer_id in player_states.keys():
		states.append(player_states[peer_id])
	for bot_id in bot_states.keys():
		states.append(bot_states[bot_id])
	return states


func _build_snapshot_for(peer_id):
	return {
		"local_peer_id": peer_id,
		"world": _build_world_state(),
		"players": _serialize_avatar_states(),
		"attackers": stress_controller.get_shared_attacker_states()
	}


func _broadcast_player_states():
	_sync_player_states.rpc(_serialize_avatar_states())


func _update_respawns(delta):
	for peer_id in respawn_timers.keys():
		respawn_timers[peer_id] -= delta

	var expired = []
	for peer_id in respawn_timers.keys():
		if respawn_timers[peer_id] <= 0.0:
			expired.append(peer_id)

	for peer_id in expired:
		respawn_timers.erase(peer_id)
		_respawn_player(peer_id)


func _respawn_player(peer_id):
	if not player_states.has(peer_id):
		return
	var slot = int(player_states[peer_id]["slot"])
	var spawn_position = world.get_spawn_position_for_slot(slot)
	player_states[peer_id]["dead"] = false
	player_states[peer_id]["position"] = spawn_position
	player_states[peer_id]["velocity"] = Vector2.ZERO
	if peer_id == 1 and not dedicated_server:
		main.respawn_local_player(spawn_position)
	else:
		main.spawn_or_update_remote_player(peer_id, slot, spawn_position, Vector2.ZERO, false)
		main.set_remote_player_dead(peer_id, false)
		_respawn_remote_player.rpc_id(peer_id, spawn_position)
		_set_player_dead_state.rpc(peer_id, false)


func _mark_player_dead(peer_id):
	if not player_states.has(peer_id):
		return
	if bool(player_states[peer_id].get("dead", false)):
		return

	player_states[peer_id]["dead"] = true
	respawn_timers[peer_id] = RESPAWN_DURATION

	if peer_id == 1 and not dedicated_server:
		main.set_local_player_dead(true)
		stress_controller.set_suspended(true)
	else:
		main.set_remote_player_dead(peer_id, true)
		_set_player_dead_state.rpc_id(peer_id, true)

	_set_player_dead_state.rpc(peer_id, true)
	_apply_group_stress_except(peer_id, 20.0)

	if _all_players_dead():
		_restart_shared_run()


func _all_players_dead():
	if player_states.is_empty():
		return false
	for state in player_states.values():
		if not bool(state.get("dead", false)):
			return false
	return true


func _apply_group_stress_except(dead_peer_id, amount):
	for peer_id in player_states.keys():
		if peer_id == dead_peer_id:
			continue
		if bool(player_states[peer_id].get("dead", false)):
			continue
		if peer_id == 1 and not dedicated_server:
			stress_controller.apply_external_stress(amount)
		else:
			_receive_group_stress.rpc_id(peer_id, amount)


func _restart_shared_run():
	var new_seed = randi()
	main.generate_shared_world(new_seed)
	for peer_id in player_states.keys():
		var slot = int(player_states[peer_id]["slot"])
		player_states[peer_id]["dead"] = false
		player_states[peer_id]["position"] = world.get_spawn_position_for_slot(slot)
		player_states[peer_id]["velocity"] = Vector2.ZERO
	for bot_id in bot_states.keys():
		_reset_bot_state(bot_states[bot_id])
	respawn_timers.clear()
	var snapshot = _build_snapshot_for(get_local_peer_id())
	if not dedicated_server:
		main.apply_network_snapshot(snapshot)
	_restart_world_from_snapshot.rpc(snapshot)


func _build_players_status():
	if mode == "offline":
		return "offline"
	var lines = []
	for state in _serialize_avatar_states():
		var prefix = "bot" if int(state["peer_id"]) >= BOT_BASE_PEER_ID else "p"
		lines.append("%s%s slot%s %s" % [prefix, state["peer_id"], state["slot"], "dead" if state["dead"] else "alive"])
	return ", ".join(lines)


func _build_net_status():
	if mode == "offline":
		return "offline"
	return "%s peer %s" % [mode, get_local_peer_id()]


func _next_free_slot():
	var taken = {}
	for state in player_states.values():
		taken[int(state["slot"])] = true
	for state in bot_states.values():
		taken[int(state["slot"])] = true
	for slot in range(1, MAX_PLAYERS + 1):
		if not taken.has(slot):
			return slot
	return 0


func _spawn_test_bots(bot_count):
	var wanted = clamp(bot_count, 0, 2)
	for i in range(wanted):
		var slot = _next_free_slot()
		if slot == 0:
			break
		var bot_id = BOT_BASE_PEER_ID + i
		var bot_state = _build_player_entry(bot_id, slot, world.get_spawn_position_for_slot(slot), Vector2.ZERO, false)
		bot_state["name"] = "moss%d" % (i + 1)
		bot_state["target"] = bot_state["position"]
		bot_state["move_timer"] = randf_range(1.4, 3.2)
		bot_state["chat_timer"] = randf_range(7.0, 15.0)
		bot_states[bot_id] = bot_state


func _reset_bot_state(bot_state):
	var slot = int(bot_state["slot"])
	bot_state["dead"] = false
	bot_state["position"] = world.get_spawn_position_for_slot(slot)
	bot_state["velocity"] = Vector2.ZERO
	bot_state["target"] = bot_state["position"]
	bot_state["move_timer"] = randf_range(1.4, 3.2)
	bot_state["chat_timer"] = randf_range(7.0, 15.0)


func _update_bots(delta):
	if bot_states.is_empty():
		return

	for bot_id in bot_states.keys():
		var bot = bot_states[bot_id]
		bot["move_timer"] -= delta
		bot["chat_timer"] -= delta

		if bot["move_timer"] <= 0.0 or bot["position"].distance_to(bot["target"]) < 18.0:
			bot["move_timer"] = randf_range(1.6, 3.8)
			bot["target"] = _pick_bot_target(bot)

		var to_target = bot["target"] - bot["position"]
		var distance = to_target.length()
		var speed = 70.0 + 28.0 * sin(Time.get_ticks_msec() * 0.001 + float(bot_id))
		if distance > 0.001:
			var move = min(distance, speed * delta)
			var direction = to_target / distance
			bot["position"] += direction * move
			bot["velocity"] = direction * speed
		else:
			bot["velocity"] = Vector2.ZERO

		if bot["chat_timer"] <= 0.0:
			bot["chat_timer"] = randf_range(10.0, 20.0)
			_emit_chat_message(bot.get("name", "moss"), _build_bot_chat_line())

		bot_states[bot_id] = bot


func _pick_bot_target(bot):
	var focus = world.get_spawn_position()
	if not player_states.is_empty():
		var closest = null
		var closest_distance = INF
		for state in player_states.values():
			if bool(state.get("dead", false)):
				continue
			var distance = state["position"].distance_to(bot["position"])
			if distance < closest_distance:
				closest_distance = distance
				closest = state["position"]
		if closest != null:
			focus = closest
	return focus + Vector2(randf_range(-220.0, 220.0), randf_range(-180.0, 180.0))


func _build_bot_chat_line():
	if world.is_night():
		return ["тише", "ночь слушает", "не иди один", "я видел свет между деревьями"].pick_random()
	if world.is_raining():
		return ["дождь всё смывает", "вода заглушает следы", "под дождём легче потеряться"].pick_random()
	return BOT_CHAT_LINES.pick_random()


func _get_local_chat_name():
	return "p%s" % main.get_local_player_slot()


func _emit_chat_message(sender_name, text):
	main.append_chat_message(sender_name, text)
	_receive_chat_message.rpc(sender_name, text)


func _on_peer_connected(peer_id):
	if is_host():
		main.show_status("peer %s joined transport" % peer_id)


func _on_peer_disconnected(peer_id):
	if is_host():
		player_states.erase(peer_id)
		respawn_timers.erase(peer_id)
		main.remove_remote_player(peer_id)
		_sync_player_states.rpc(_serialize_avatar_states())
	elif is_client():
		if peer_id != 1:
			main.remove_remote_player(peer_id)


func _on_connected_to_server():
	_request_join.rpc_id(1)
	main.show_status("connected, waiting snapshot")


func _on_connection_failed():
	main.show_status("connection failed")
	_leave_session()


func _on_server_disconnected():
	main.show_status("server disconnected")
	_leave_session()


@rpc("any_peer", "reliable")
func _request_join():
	if not is_host():
		return
	var peer_id = multiplayer.get_remote_sender_id()
	var slot = _next_free_slot()
	if slot == 0:
		_join_denied.rpc_id(peer_id, "server full")
		return
	player_states[peer_id] = _build_player_entry(peer_id, slot, world.get_spawn_position_for_slot(slot), Vector2.ZERO, false)
	main.spawn_or_update_remote_player(peer_id, slot, player_states[peer_id]["position"], Vector2.ZERO, false)
	_receive_snapshot.rpc_id(peer_id, _build_snapshot_for(peer_id))
	_sync_player_states.rpc(_serialize_avatar_states())
	_emit_chat_message("system", "p%s entered the forest" % slot)


@rpc("authority", "reliable")
func _join_denied(reason):
	main.show_status(reason)
	_leave_session()


@rpc("authority", "reliable")
func _receive_snapshot(snapshot):
	mode = "client"
	dedicated_server = false
	player_states.clear()
	bot_states.clear()
	main.apply_network_snapshot(snapshot)
	world.set_network_simulation_enabled(false)
	stress_controller.set_network_role("client")
	_apply_snapshot_states(snapshot.get("players", []))
	stress_controller.apply_shared_attacker_states(snapshot.get("attackers", []))
	main.show_status("joined session")


func _apply_snapshot_states(states):
	player_states.clear()
	bot_states.clear()
	for state in states:
		var peer_id = int(state["peer_id"])
		if peer_id >= BOT_BASE_PEER_ID:
			bot_states[peer_id] = state
		else:
			player_states[peer_id] = state


@rpc("any_peer", "unreliable")
func _submit_local_player_state(state):
	if not is_host():
		return
	var peer_id = multiplayer.get_remote_sender_id()
	if not player_states.has(peer_id):
		return
	var slot = int(player_states[peer_id]["slot"])
	player_states[peer_id] = _build_player_entry(peer_id, slot, state["position"], state["velocity"], bool(player_states[peer_id].get("dead", false)))
	main.spawn_or_update_remote_player(peer_id, slot, state["position"], state["velocity"], bool(player_states[peer_id]["dead"]))


@rpc("authority", "unreliable")
func _sync_player_states(states):
	if is_host():
		return
	_apply_snapshot_states(states)
	main.apply_network_player_states(states)


@rpc("authority", "unreliable")
func _sync_world_state(state):
	if is_host():
		return
	world.apply_network_world_state(state)


@rpc("authority", "unreliable")
func _sync_attacker_states(states):
	if is_host():
		return
	stress_controller.apply_shared_attacker_states(states)


@rpc("any_peer", "reliable")
func _report_local_death():
	if not is_host():
		return
	var peer_id = multiplayer.get_remote_sender_id()
	_mark_player_dead(peer_id)


@rpc("authority", "reliable")
func _set_player_dead_state(peer_id, value):
	if int(peer_id) == get_local_peer_id():
		main.set_local_player_dead(bool(value))
		stress_controller.set_suspended(bool(value))
	else:
		main.set_remote_player_dead(int(peer_id), bool(value))


@rpc("authority", "reliable")
func _receive_group_stress(amount):
	stress_controller.apply_external_stress(float(amount))


@rpc("authority", "reliable")
func _respawn_remote_player(position):
	main.respawn_local_player(position)
	stress_controller.reset_after_respawn()


@rpc("authority", "reliable")
func _restart_world_from_snapshot(snapshot):
	player_states.clear()
	bot_states.clear()
	main.apply_network_snapshot(snapshot)
	_apply_snapshot_states(snapshot.get("players", []))
	stress_controller.reset_after_respawn()


@rpc("any_peer", "reliable")
func _submit_chat_message(text):
	if not is_host():
		return
	var peer_id = multiplayer.get_remote_sender_id()
	var slot = 0
	if player_states.has(peer_id):
		slot = int(player_states[peer_id]["slot"])
	_emit_chat_message("p%s" % slot, text)


@rpc("authority", "reliable")
func _receive_chat_message(sender_name, text):
	if is_host():
		return
	main.append_chat_message(sender_name, text)
