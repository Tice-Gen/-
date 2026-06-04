extends Node
class_name StressController

signal death_triggered

const STEP_DRY_BEGIN = preload("res://assets/sounds/Steps/Step1_Begin.mp3")
const STEP_DRY_END = preload("res://assets/sounds/Steps/Step1_End.mp3")
const HIGH_STRESS_STREAM = preload("res://assets/sounds/HighStress.mp3")
const PLAYER_TEXTURE = preload("res://assets/textures/players/player.png")
const SPIDER_TEXTURE = preload("res://assets/textures/mobs/spider.png")
const RADIATION_STREAM_PATH = "res://assets/sounds/radiation.mp3"
const ATTACK_FLASH_PEAK_ALPHA = 0.75
const ATTACK_FLASH_RISE_TIME = 10.0 / 60.0
const ATTACK_FLASH_FADE_TIME = 60.0 / 60.0
const TELEPORT_EXPOSED_TIME = 2.0
const TELEPORT_COOLDOWN = 2.8
const SPIDER_FRAME_SIZE = Vector2i(140, 164)
const SPIDER_FRAME_COUNT = 3
const SPIDER_NIGHT_SPEED = 180.0 / 1.2
const SPIDER_DAY_SPEED = 180.0 * 1.5
const SPIDER_ESCAPE_DURATION = 180.0
const SPIDER_PLAYER_BIAS = 110.0
const SPIDER_EAT_RADIUS = 34.0
const SPIDER_KILL_RADIUS = 42.0
const SPIDER_ANIMATION_STEP = 0.1
const SPIDER_NOTICE_RADIUS = 100.0
const SPIDER_STUCK_COVER_THRESHOLD = 0.68
const VIEW_ROTATION_STEP = PI / 4.0

var world = null
var player = null
var cover_intensity = 0.0
var stress = 0.0
var omen_nodes = {}
var follower_nodes = []
var attacker_nodes = []
var debug_nodes = []
var render_layer = null
var night_timer = 0.0
var attack_roll_timer = 0.0
var clearing_timer = 0.0
var footstep_timer = 7.0
var cover_cooldown = 0.0
var cover_active_last_frame = false
var death_sent = false
var death_mode = ""
var omen_audio_factor = 0.0
var omen_player = null
var high_stress_player = null
var attack_flash_alpha = 0.0
var attack_flash_timer = 0.0
var attack_flash_rising = false
var network_role = "offline"
var next_attacker_id = 1
var suspended = false
var player_texture = null
var spider_texture = null
var spider_nodes = []
var spider_respawn_ready = true
var spider_night_spawned = false
var last_night_state = false
var profiler = null
var cover_timer = 0.0
var water_relief_timer = 0.0
var nearby_player_timer = 0.0
var nearby_player_count = 0
var radiation = 0.0
var radiation_zone_timer = 0.0
var radiation_disease_timer = 0.0
var radiation_player = null
var invincible = false
var view_rotation_angle = 0.0
var sound_volume_linear = 1.0
var pause_mix = 1.0


func _ready():
	player_texture = PLAYER_TEXTURE
	spider_texture = SPIDER_TEXTURE
	omen_player = AudioStreamPlayer2D.new()
	omen_player.stream = _load_omen_stream()
	omen_player.max_distance = 1200.0
	omen_player.attenuation = 1.2
	omen_player.volume_db = -60.0
	add_child(omen_player)
	high_stress_player = AudioStreamPlayer.new()
	high_stress_player.stream = _make_looped_mp3(HIGH_STRESS_STREAM)
	high_stress_player.volume_db = -80.0
	add_child(high_stress_player)
	radiation_player = AudioStreamPlayer.new()
	radiation_player.stream = _load_radiation_stream()
	radiation_player.volume_db = -80.0
	add_child(radiation_player)


func _process(delta):
	var process_start_us = Time.get_ticks_usec()
	if world == null or player == null:
		return
	if suspended:
		var suspended_start_us = Time.get_ticks_usec()
		_update_attack_flash(delta)
		_update_high_stress_audio()
		if profiler != null:
			profiler.record_section("stress.suspended_audio", float(Time.get_ticks_usec() - suspended_start_us) / 1000.0)
			var suspended_ms = float(Time.get_ticks_usec() - process_start_us) / 1000.0
			profiler.add_bucket_ms("process", suspended_ms)
			profiler.record_section("stress.process_total", suspended_ms)
		return

	if render_layer == null:
		render_layer = world.get_actor_layer()

	if cover_cooldown > 0.0:
		cover_cooldown -= delta

	_update_omen_sites(delta)
	_update_night_stress(delta)
	_update_radiation(delta)
	_update_safe_clearing_relief(delta)
	_update_cover_relief(delta)
	_update_follower_silhouettes(delta)
	var attackers_start_us = Time.get_ticks_usec()
	_update_attacker_silhouettes(delta)
	if profiler != null:
		profiler.record_section("stress.attackers", float(Time.get_ticks_usec() - attackers_start_us) / 1000.0, {"attackers": attacker_nodes.size()})
	var spiders_start_us = Time.get_ticks_usec()
	_update_spiders(delta)
	if profiler != null:
		profiler.record_section("stress.spiders", float(Time.get_ticks_usec() - spiders_start_us) / 1000.0, {"spiders": spider_nodes.size()})
	var footsteps_start_us = Time.get_ticks_usec()
	_update_false_footsteps(delta)
	if profiler != null:
		profiler.record_section("stress.false_footsteps", float(Time.get_ticks_usec() - footsteps_start_us) / 1000.0)
	var omen_audio_start_us = Time.get_ticks_usec()
	_update_omen_audio(delta)
	if profiler != null:
		profiler.record_section("stress.omen_audio", float(Time.get_ticks_usec() - omen_audio_start_us) / 1000.0)
	_update_attack_flash(delta)
	var high_stress_audio_start_us = Time.get_ticks_usec()
	_update_high_stress_audio()
	if profiler != null:
		profiler.record_section("stress.high_stress_audio", float(Time.get_ticks_usec() - high_stress_audio_start_us) / 1000.0)
		var total_ms = float(Time.get_ticks_usec() - process_start_us) / 1000.0
		profiler.add_bucket_ms("process", total_ms)
		profiler.record_section("stress.process_total", total_ms, {"stress": stress})

	if stress >= 99.0 and not death_sent and not invincible:
		death_mode = "stress"
		attack_flash_alpha = 1.0
		attack_flash_timer = 0.0
		attack_flash_rising = false
		death_sent = true
		death_triggered.emit()


func set_world(world_generator):
	world = world_generator
	if world != null:
		render_layer = world.get_actor_layer()
		last_night_state = world.is_night()


func set_player(player_node):
	player = player_node


func set_profiler(probe):
	profiler = probe


func set_network_role(role):
	network_role = role


func set_cover_intensity(value):
	cover_intensity = clamp(value, 0.0, 1.0)


func set_nearby_player_count(count):
	nearby_player_count = max(count, 0)


func set_sound_volume_linear(value):
	sound_volume_linear = clamp(value, 0.0, 2.0)


func set_pause_mix(value):
	pause_mix = clamp(value, 0.0, 1.0)
	_refresh_audio_mix()


func set_view_rotation_index(index):
	set_view_rotation_angle(float(posmod(index, 8)) * VIEW_ROTATION_STEP)


func set_view_rotation_angle(angle):
	if is_equal_approx(view_rotation_angle, angle):
		return
	view_rotation_angle = angle
	_apply_view_rotation_to_renderables()


func set_invincible(value):
	invincible = value
	if invincible:
		stress = 0.0
		death_sent = false
		death_mode = ""
		attack_flash_alpha = 0.0
		attack_flash_timer = 0.0
		attack_flash_rising = false


func is_invincible():
	return invincible


func get_audio_muffle_factor():
	return omen_audio_factor


func get_panic_overlay_alpha():
	return clamp(max(stress / 100.0, attack_flash_alpha), 0.0, 1.0)


func get_high_stress_factor():
	return clamp(stress / 100.0, 0.0, 1.0)


func get_stress():
	return stress


func get_radiation():
	return radiation


func get_story_state():
	return {
		"stress": stress,
		"radiation": radiation
	}


func apply_story_state(state):
	stress = clamp(float(state.get("stress", 0.0)), 0.0, 98.0 if invincible else 99.0)
	radiation = clamp(float(state.get("radiation", 0.0)), 0.0, 99.0)
	death_sent = false
	death_mode = ""
	attack_flash_alpha = 0.0
	attack_flash_timer = 0.0
	attack_flash_rising = false
	_refresh_audio_mix()


func consume_death_mode():
	var mode = death_mode
	death_mode = ""
	return mode


func set_suspended(value):
	suspended = value


func reset_after_respawn():
	stress = 0.0
	night_timer = 0.0
	cover_cooldown = 0.0
	cover_timer = 0.0
	water_relief_timer = 0.0
	nearby_player_timer = 0.0
	radiation_zone_timer = 0.0
	radiation_disease_timer = 0.0
	cover_active_last_frame = false
	attack_flash_alpha = 0.0
	attack_flash_timer = 0.0
	attack_flash_rising = false
	suspended = false
	death_sent = false
	death_mode = ""
	radiation = 0.0
	spider_respawn_ready = true
	spider_night_spawned = false
	last_night_state = world.is_night() if world != null else false
	_clear_visuals()


func apply_external_stress(amount):
	_add_stress(amount)


func hard_stop_audio():
	if omen_player != null:
		omen_player.stop()
	if high_stress_player != null:
		high_stress_player.stop()
	if radiation_player != null:
		radiation_player.stop()


func _refresh_audio_mix():
	if omen_player != null and omen_player.playing:
		omen_player.volume_db = _scaled_sound_db(lerp(-26.0, 3.0, omen_audio_factor))
	if high_stress_player != null and high_stress_player.playing:
		var stress_factor = clamp(stress / 100.0, 0.001, 1.0)
		high_stress_player.volume_db = _scaled_sound_db(linear_to_db(stress_factor))
	if radiation_player != null and radiation_player.playing:
		var radiation_factor = clamp(radiation * 0.05, 0.001, 1.0)
		radiation_player.volume_db = _scaled_sound_db(linear_to_db(radiation_factor))


func spawn_debug_mob1(world_position):
	return false


func spawn_debug_mob2(world_position):
	if render_layer == null and world != null:
		render_layer = world.get_actor_layer()
	if render_layer == null:
		return false
	var node = _make_silhouette_sprite(0.92)
	node.position = world_position
	render_layer.add_child(node)
	_apply_view_sort(node)
	attacker_nodes.append({
		"attacker_id": next_attacker_id,
		"node": node,
		"speed": randf_range(88.0, 122.0),
		"lifetime": 30.0,
		"mode": "stalk",
		"target": world_position,
		"mode_timer": randf_range(0.4, 1.2),
		"step_timer": randf_range(0.15, 0.32),
		"step_alt": false,
		"seen_player": false,
		"memory_timer": 0.0,
		"last_seen_position": world_position,
		"exposed_timer": 0.0,
		"teleport_cooldown": randf_range(0.8, 1.6),
		"local_hit_cooldown": 0.0
	})
	next_attacker_id += 1
	return true


func spawn_debug_mob3(world_position):
	if render_layer == null and world != null:
		render_layer = world.get_actor_layer()
	if render_layer == null or spider_texture == null:
		return false
	var node = _make_spider_sprite()
	node.position = world_position
	render_layer.add_child(node)
	_apply_view_sort(node)
	var spider = {
		"node": node,
		"speed": SPIDER_NIGHT_SPEED,
		"target": world_position,
		"target_kind": "idle",
		"target_node": null,
		"frame": 0,
		"anim_timer": 0.0,
		"despawn_timer": SPIDER_ESCAPE_DURATION,
		"escape_direction": Vector2.RIGHT.rotated(randf_range(0.0, TAU)),
		"active": true,
		"chase_stress_timer": 0.0
	}
	spider_nodes.append(spider)
	_apply_spider_frame(node, 0)
	if world != null and world.is_night():
		spider_night_spawned = true
		spider_respawn_ready = false
	else:
		_begin_spider_day_escape(spider)
	return true


func get_inspectable_at(world_position):
	var best = {}
	var best_score = INF

	for spider in spider_nodes:
		var node = spider.get("node", null)
		if node == null or not is_instance_valid(node):
			continue
		var score = world_position.distance_to(node.global_position) / 78.0
		if score <= 1.0 and score < best_score:
			best_score = score
			best = {
				"type": "spider",
				"position": node.global_position,
				"distance": world_position.distance_to(node.global_position)
			}

	for silhouette in _get_spider_silhouettes():
		var node = silhouette.get("ref", null)
		if node == null or not is_instance_valid(node):
			continue
		var score = world_position.distance_to(node.global_position) / 56.0
		if score <= 1.0 and score < best_score:
			best_score = score
			best = {
				"type": "silhouette",
				"position": node.global_position,
				"distance": world_position.distance_to(node.global_position)
			}

	return best


func reset_state():
	stress = 0.0
	night_timer = 0.0
	attack_roll_timer = 0.0
	clearing_timer = 0.0
	footstep_timer = randf_range(7.0, 12.0)
	cover_cooldown = 0.0
	cover_active_last_frame = false
	death_sent = false
	omen_audio_factor = 0.0
	attack_flash_alpha = 0.0
	attack_flash_timer = 0.0
	attack_flash_rising = false
	suspended = false
	death_mode = ""
	spider_respawn_ready = true
	spider_night_spawned = false
	last_night_state = world.is_night() if world != null else false
	if omen_player != null:
		omen_player.stop()
	if high_stress_player != null:
		high_stress_player.stop()
	_clear_visuals()


func _update_omen_sites(delta):
	var nearest_site = null
	var nearest_distance = INF

	for site in world.get_active_omen_sites():
		var distance = player.global_position.distance_to(site["center"])
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_site = site

	if nearest_site == null:
		return

	var attraction_radius = max(nearest_site["radius"] * 2.2, 280.0)
	if nearest_distance < attraction_radius:
		var approach = 1.0 - nearest_distance / attraction_radius
		_add_stress(delta * lerp(0.12, 1.3, approach))

	if nearest_distance <= 50.0:
		world.resolve_omen_site(nearest_site["site_id"])
		_add_stress(5.0 if world.is_raining() else 15.0)


func _update_omen_audio(delta):
	var nearest_distance = INF
	var nearest_position = Vector2.ZERO

	for attacker in attacker_nodes:
		var node = attacker["node"]
		if not is_instance_valid(node):
			continue
		var distance = player.global_position.distance_to(node.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_position = node.global_position

	var target_factor = 0.0
	if nearest_distance < INF:
		target_factor = clamp(1.0 - (nearest_distance - 42.0) / 220.0, 0.0, 1.0)
	omen_audio_factor = lerp(omen_audio_factor, target_factor, min(delta * 2.6, 1.0))

	if omen_player == null or omen_player.stream == null:
		return

	if omen_audio_factor > 0.02:
		omen_player.global_position = nearest_position
		if not omen_player.playing:
			omen_player.play()
		omen_player.volume_db = _scaled_sound_db(lerp(-26.0, 3.0, omen_audio_factor))
		omen_player.pitch_scale = lerp(0.92, 1.02, omen_audio_factor)
	elif omen_player.playing:
		omen_player.stop()


func _update_night_stress(delta):
	if world.is_night():
		night_timer += delta
		if night_timer >= 5.0:
			night_timer -= 5.0
			_add_stress(1.0 if world.is_raining() else 2.0)
	else:
		night_timer = 0.0

	if nearby_player_count > 0:
		nearby_player_timer += delta
		if nearby_player_timer >= 5.0:
			nearby_player_timer -= 5.0
			_reduce_stress(float(nearby_player_count))
	else:
		nearby_player_timer = 0.0


func _update_radiation(delta):
	if world == null or player == null:
		return
	var gain_rate = world.get_radiation_gain_rate(player.global_position)
	if gain_rate > 0.0:
		radiation += gain_rate * delta
	if world.is_point_in_radiation_zone(player.global_position):
		radiation_zone_timer += delta
		if radiation_zone_timer >= 15.0:
			radiation_zone_timer -= 15.0
			_add_stress(5.0)
	else:
		radiation_zone_timer = 0.0

	if radiation >= 25.0:
		radiation_disease_timer += delta
		if radiation_disease_timer >= 5.0:
			radiation_disease_timer -= 5.0
			var disease_stage = 1 + int(floor((radiation - 25.0) / 5.0))
			_add_stress(float(max(disease_stage, 1)))
	else:
		radiation_disease_timer = 0.0

	_update_radiation_audio()


func _update_safe_clearing_relief(delta):
	if world.is_in_safe_clearing(player.global_position):
		clearing_timer += delta
		if clearing_timer >= 3.0:
			clearing_timer -= 3.0
			_reduce_stress(1.0)
	else:
		clearing_timer = 0.0

	if world.is_point_near_water(player.global_position, 42.0):
		water_relief_timer += delta
		if water_relief_timer >= 2.0:
			water_relief_timer -= 2.0
			_reduce_stress(2.0)
	else:
		water_relief_timer = 0.0


func _update_cover_relief(delta = 0.0):
	var active = cover_intensity > 0.2
	if active:
		cover_timer += delta
		cover_cooldown += delta
		if cover_timer < 60.0:
			if cover_cooldown >= 5.0:
				cover_cooldown -= 5.0
				_reduce_stress(1.0)
		elif cover_cooldown >= 5.0:
			cover_cooldown -= 5.0
			_add_stress(1.0)
	else:
		cover_timer = 0.0
		cover_cooldown = 0.0
	cover_active_last_frame = active


func _update_follower_silhouettes(delta):
	for follower in follower_nodes:
		if is_instance_valid(follower["node"]):
			follower["node"].queue_free()
	follower_nodes.clear()


func _update_attacker_silhouettes(delta):
	if network_role == "client":
		_update_client_shared_attackers(delta)
		return

	if world.is_night():
		attack_roll_timer += delta
		while attack_roll_timer >= 1.0:
			attack_roll_timer -= 1.0
			if randf() < 0.01 and attacker_nodes.size() < 2:
				_spawn_attacker()
	else:
		attack_roll_timer = 0.0

	for index in range(attacker_nodes.size() - 1, -1, -1):
		var attacker = attacker_nodes[index]
		var node = attacker["node"]
		if not is_instance_valid(node):
			attacker_nodes.remove_at(index)
			continue
		attacker["local_hit_cooldown"] = max(attacker.get("local_hit_cooldown", 0.0) - delta, 0.0)

		attacker["lifetime"] -= delta
		var to_player = player.global_position - node.global_position
		var distance = max(to_player.length(), 0.001)
		var sees_player = _attacker_can_see_player(node.global_position, distance)
		var local_cover = 0.0
		if world != null:
			local_cover = world.get_tree_cover_factor(node.global_position)
		if sees_player:
			attacker["seen_player"] = true
			attacker["memory_timer"] = 1.8
			attacker["last_seen_position"] = player.global_position
		else:
			attacker["memory_timer"] = max(attacker["memory_timer"] - delta, 0.0)
			if attacker["memory_timer"] <= 0.0:
				attacker["seen_player"] = false

		attacker["teleport_cooldown"] = max(attacker["teleport_cooldown"] - delta, 0.0)
		if attacker["mode"] == "hide" or attacker["mode"] == "dash_hide" or local_cover > 0.26:
			attacker["exposed_timer"] = 0.0
		else:
			attacker["exposed_timer"] += delta

		if attacker["exposed_timer"] >= TELEPORT_EXPOSED_TIME and attacker["teleport_cooldown"] <= 0.0:
			var teleport_target = _find_hide_spot(node.global_position, attacker["last_seen_position"])
			if teleport_target.distance_to(node.global_position) > 28.0:
				_perform_attacker_teleport(attacker, teleport_target)

		_update_attacker_mode(attacker, sees_player, delta)
		var target_position = attacker["target"]
		var move_vector = target_position - node.global_position
		var move_distance = move_vector.length()
		if move_distance > 0.001:
			var move_speed = attacker["speed"]
			if attacker["mode"] == "dash_hide":
				move_speed *= 1.9
			elif attacker["mode"] == "hide":
				move_speed *= 0.68
			node.position += move_vector / move_distance * move_speed * delta
			_emit_attacker_step(attacker, node.global_position, delta, move_speed)
		_apply_view_sort(node)

		node.modulate.a = lerp(node.modulate.a, 0.92, min(delta * 4.2, 1.0))

		if distance <= 18.0:
			_trigger_attack_flash()
			_add_stress(8.0)
			node.queue_free()
			attacker_nodes.remove_at(index)
			continue

		if attacker["lifetime"] <= 0.0:
			node.queue_free()
			attacker_nodes.remove_at(index)
			continue

		attacker_nodes[index] = attacker


func _update_spiders(delta):
	if world == null or player == null or render_layer == null:
		return
	if network_role == "client":
		return

	var now_night = world.is_night()
	if now_night and not last_night_state:
		if spider_respawn_ready and spider_nodes.is_empty() and randf() < 0.04:
			_spawn_spider_near_player()
		spider_night_spawned = true
	elif not now_night and last_night_state:
		for spider in spider_nodes:
			_begin_spider_day_escape(spider)
	last_night_state = now_night

	for index in range(spider_nodes.size() - 1, -1, -1):
		var spider = spider_nodes[index]
		var node = spider["node"]
		if not spider.get("active", true) or not is_instance_valid(node):
			spider_nodes.remove_at(index)
			continue

		if now_night:
			_update_spider_night_behavior(spider, delta)
		else:
			_update_spider_day_behavior(spider, delta)

		if not is_instance_valid(node):
			spider_nodes.remove_at(index)
			continue

		spider_nodes[index] = spider


func _update_spider_night_behavior(spider, delta):
	var node = spider["node"]
	spider["speed"] = SPIDER_NIGHT_SPEED
	var prey = _pick_spider_prey(node.global_position)
	spider["target_kind"] = prey["kind"]
	spider["target_node"] = prey["ref"]
	spider["target"] = prey["position"]
	spider["despawn_timer"] = SPIDER_ESCAPE_DURATION

	var move_vector = spider["target"] - node.global_position
	var move_distance = move_vector.length()
	if move_distance > 0.001:
		var direction = _get_spider_move_direction(node.global_position, spider["target"], move_vector / move_distance)
		node.position += direction * spider["speed"] * delta
		_update_spider_animation(spider, delta, spider["speed"], direction)
		_apply_view_sort(node)
	else:
		_update_spider_animation(spider, delta, 0.0, Vector2.ZERO)
		_apply_view_sort(node)

	if spider["target_kind"] == "player":
		spider["chase_stress_timer"] += delta
		while spider["chase_stress_timer"] >= 1.0:
			spider["chase_stress_timer"] -= 1.0
			_add_stress(1.0)
		if player.global_position.distance_to(node.global_position) <= SPIDER_KILL_RADIUS:
			_trigger_spider_kill()
	else:
		spider["chase_stress_timer"] = 0.0
		var target_node = spider.get("target_node", null)
		if target_node != null and is_instance_valid(target_node):
			if target_node.global_position.distance_to(node.global_position) <= SPIDER_EAT_RADIUS:
				_consume_spider_prey(spider["target_kind"], target_node)


func _update_spider_day_behavior(spider, delta):
	var node = spider["node"]
	spider["speed"] = SPIDER_DAY_SPEED
	spider["despawn_timer"] -= delta

	var to_player = node.global_position - player.global_position
	if to_player.length() > 0.001 and to_player.length() < 340.0:
		spider["escape_direction"] = to_player.normalized()
	elif spider["escape_direction"].length() < 0.01:
		spider["escape_direction"] = Vector2.RIGHT.rotated(randf_range(0.0, TAU))

	var escape_direction = _find_spider_clear_direction(node.global_position, spider["escape_direction"])
	spider["escape_direction"] = escape_direction
	node.position += escape_direction * spider["speed"] * delta
	_update_spider_animation(spider, delta, spider["speed"], escape_direction)
	_apply_view_sort(node)

	if spider["despawn_timer"] <= 0.0:
		node.queue_free()
		spider["active"] = false
		spider_respawn_ready = true


func _spawn_spider_near_player():
	if player == null:
		return
	var spawn_angle = randf_range(0.0, TAU)
	var spawn_distance = randf_range(260.0, 460.0)
	if spawn_debug_mob3(player.global_position + Vector2.RIGHT.rotated(spawn_angle) * spawn_distance):
		spider_night_spawned = true
		spider_respawn_ready = false


func _begin_spider_day_escape(spider):
	spider["target_kind"] = "escape"
	spider["target_node"] = null
	spider["despawn_timer"] = SPIDER_ESCAPE_DURATION
	var node = spider["node"]
	if is_instance_valid(node) and player != null:
		var away = node.global_position - player.global_position
		spider["escape_direction"] = away.normalized() if away.length() > 0.01 else Vector2.RIGHT.rotated(randf_range(0.0, TAU))
	else:
		spider["escape_direction"] = Vector2.RIGHT.rotated(randf_range(0.0, TAU))


func _pick_spider_prey(spider_position):
	var player_distance = player.global_position.distance_to(spider_position)
	if player_distance <= SPIDER_NOTICE_RADIUS:
		return {
			"kind": "player",
			"ref": player,
			"position": player.global_position,
			"score": -INF
		}

	var best = {
		"kind": "player",
		"ref": player,
		"position": player.global_position,
		"score": player_distance - SPIDER_PLAYER_BIAS
	}

	for prey in _get_spider_silhouettes():
		var node = prey["ref"]
		if node == null or not is_instance_valid(node):
			continue
		var score = node.global_position.distance_to(spider_position)
		if score < best["score"]:
			best = {
				"kind": prey["kind"],
				"ref": node,
				"position": node.global_position,
				"score": score
			}
	return best


func _get_spider_move_direction(origin, target_position, fallback_direction):
	if fallback_direction.length() <= 0.001:
		return Vector2.ZERO
	if world == null:
		return fallback_direction
	var local_cover = world.get_tree_cover_factor(origin)
	if local_cover <= SPIDER_STUCK_COVER_THRESHOLD:
		return fallback_direction
	var clear_direction = _find_spider_clear_direction(origin, fallback_direction)
	var blend = clamp((local_cover - SPIDER_STUCK_COVER_THRESHOLD) / 0.32, 0.0, 0.75)
	return fallback_direction.lerp(clear_direction, blend).normalized()


func _find_spider_clear_direction(origin, preferred_direction):
	if world == null:
		return preferred_direction.normalized() if preferred_direction.length() > 0.001 else Vector2.RIGHT
	var best_direction = preferred_direction.normalized() if preferred_direction.length() > 0.001 else Vector2.RIGHT
	var best_score = -INF
	for i in range(12):
		var angle = TAU * float(i) / 12.0
		var direction = Vector2.RIGHT.rotated(angle)
		var sample_point = origin + direction * 52.0
		var cover = world.get_tree_cover_factor(sample_point)
		var alignment = direction.dot(best_direction)
		var score = (1.0 - cover) * 2.0 + alignment * 0.65
		if score > best_score:
			best_score = score
			best_direction = direction
	return best_direction.normalized()


func _get_spider_silhouettes():
	var silhouettes = []
	for site_id in omen_nodes.keys():
		var node = omen_nodes[site_id]
		if is_instance_valid(node):
			silhouettes.append({"kind": "omen", "ref": node})
	for follower in follower_nodes:
		var node = follower["node"]
		if is_instance_valid(node):
			silhouettes.append({"kind": "follower", "ref": node})
	for attacker in attacker_nodes:
		var node = attacker["node"]
		if is_instance_valid(node):
			silhouettes.append({"kind": "attacker", "ref": node})
	for node in debug_nodes:
		if is_instance_valid(node):
			silhouettes.append({"kind": "debug", "ref": node})
	return silhouettes


func _consume_spider_prey(kind, target_node):
	match kind:
		"omen":
			for site_id in omen_nodes.keys():
				if omen_nodes[site_id] == target_node:
					if is_instance_valid(target_node):
						target_node.queue_free()
					omen_nodes.erase(site_id)
					return
		"follower":
			for index in range(follower_nodes.size() - 1, -1, -1):
				var follower = follower_nodes[index]
				if follower["node"] == target_node:
					if is_instance_valid(target_node):
						target_node.queue_free()
					follower_nodes.remove_at(index)
					return
		"attacker":
			for index in range(attacker_nodes.size() - 1, -1, -1):
				var attacker = attacker_nodes[index]
				if attacker["node"] == target_node:
					if is_instance_valid(target_node):
						target_node.queue_free()
					attacker_nodes.remove_at(index)
					return
		"debug":
			for index in range(debug_nodes.size() - 1, -1, -1):
				if debug_nodes[index] == target_node:
					if is_instance_valid(target_node):
						target_node.queue_free()
					debug_nodes.remove_at(index)
					return


func _make_spider_sprite():
	var sprite = Sprite2D.new()
	sprite.texture = spider_texture
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0.0, 0.0, float(SPIDER_FRAME_SIZE.x), float(SPIDER_FRAME_SIZE.y))
	sprite.centered = true
	sprite.offset = Vector2(0.0, -10.0)
	sprite.set_meta("billboard_base_scale", 1.5)
	sprite.set_meta("billboard_base_facing", 1.0)
	_apply_view_rotation_to_sprite(sprite)
	return sprite


func _apply_spider_frame(sprite, frame):
	if sprite == null or not is_instance_valid(sprite):
		return
	var frame_index = posmod(frame, SPIDER_FRAME_COUNT)
	sprite.region_rect = Rect2(0.0, float(frame_index * SPIDER_FRAME_SIZE.y), float(SPIDER_FRAME_SIZE.x), float(SPIDER_FRAME_SIZE.y))


func _update_spider_animation(spider, delta, move_speed, direction):
	var node = spider["node"]
	if not is_instance_valid(node):
		return
	if move_speed <= 1.0:
		_apply_spider_frame(node, spider["frame"])
		return
	spider["anim_timer"] += delta
	if spider["anim_timer"] >= SPIDER_ANIMATION_STEP:
		spider["anim_timer"] -= SPIDER_ANIMATION_STEP
		spider["frame"] = (int(spider["frame"]) + 1) % SPIDER_FRAME_COUNT
	_apply_spider_frame(node, int(spider["frame"]))
	if abs(direction.x) > 0.05:
		node.set_meta("billboard_base_facing", -1.0 if direction.x < 0.0 else 1.0)
		_apply_view_rotation_to_sprite(node)


func _update_false_footsteps(delta):
	if stress < 15.0:
		footstep_timer = min(footstep_timer, randf_range(4.0, 8.0))
		return

	footstep_timer -= delta
	if footstep_timer > 0.0:
		return

	footstep_timer = randf_range(7.0, 13.0)
	if world.is_night():
		footstep_timer = randf_range(1.8, 4.6)
	var fake = AudioStreamPlayer2D.new()
	fake.stream = STEP_DRY_BEGIN if randf() < 0.6 else STEP_DRY_END
	fake.pitch_scale = randf_range(0.92, 1.06)
	fake.volume_db = _scaled_sound_db(lerp(-24.0, -15.0, clamp((stress - 15.0) / 84.0, 0.0, 1.0)))
	fake.position = player.global_position + Vector2.RIGHT.rotated(randf_range(0.0, TAU)) * randf_range(320.0, 620.0)
	render_layer.add_child(fake)
	fake.finished.connect(fake.queue_free)
	fake.play()


func _update_attack_flash(delta):
	if death_mode == "stress":
		attack_flash_alpha = 1.0
		return
	if attack_flash_rising:
		attack_flash_timer += delta
		var rise_t = clamp(attack_flash_timer / ATTACK_FLASH_RISE_TIME, 0.0, 1.0)
		attack_flash_alpha = ATTACK_FLASH_PEAK_ALPHA * rise_t
		if rise_t >= 1.0:
			attack_flash_rising = false
			attack_flash_timer = 0.0
	elif attack_flash_alpha > 0.0:
		attack_flash_timer += delta
		var fade_t = clamp(attack_flash_timer / ATTACK_FLASH_FADE_TIME, 0.0, 1.0)
		attack_flash_alpha = lerp(ATTACK_FLASH_PEAK_ALPHA, 0.0, fade_t)
		if fade_t >= 1.0:
			attack_flash_alpha = 0.0
			attack_flash_timer = 0.0


func _spawn_attacker():
	if render_layer == null:
		return
	var spawn_angle = randf_range(0.0, TAU)
	var spawn_distance = randf_range(320.0, 520.0)
	spawn_debug_mob2(player.global_position + Vector2.RIGHT.rotated(spawn_angle) * spawn_distance)


func _trigger_attack_flash():
	attack_flash_alpha = 0.0
	attack_flash_timer = 0.0
	attack_flash_rising = true


func _trigger_spider_kill():
	if invincible:
		_trigger_attack_flash()
		return
	attack_flash_alpha = 1.0
	attack_flash_timer = 0.0
	attack_flash_rising = false
	death_mode = "spider"
	if not death_sent:
		death_sent = true
		death_triggered.emit()


func _make_silhouette_sprite(opacity):
	var sprite = Sprite2D.new()
	sprite.texture = player_texture
	sprite.centered = true
	sprite.offset = Vector2(0, -16)
	sprite.modulate = Color(1.0, 1.0, 1.0, opacity)
	sprite.set_meta("billboard_base_scale", 1.0)
	sprite.set_meta("billboard_base_facing", 1.0)
	_apply_view_rotation_to_sprite(sprite)
	return sprite


func _update_high_stress_audio():
	if high_stress_player == null:
		return
	var factor = get_high_stress_factor()
	if death_mode == "stress":
		factor = 1.0
	if factor <= 0.001:
		if high_stress_player.playing:
			high_stress_player.stop()
		return
	if not high_stress_player.playing:
		high_stress_player.play()
	high_stress_player.volume_db = _scaled_sound_db(linear_to_db(clamp(factor, 0.001, 1.0)))


func _update_radiation_audio():
	if radiation_player == null:
		return
	var factor = clamp(radiation * 0.05, 0.0, 1.0)
	if factor <= 0.001:
		if radiation_player.playing:
			radiation_player.stop()
		return
	if not radiation_player.playing:
		radiation_player.play()
	radiation_player.volume_db = _scaled_sound_db(linear_to_db(clamp(factor, 0.001, 1.0)))


func _make_looped_mp3(stream):
	if stream == null:
		return null
	if stream is AudioStreamMP3:
		var looped = stream.duplicate()
		looped.loop = true
		return looped
	return stream


func get_shared_attacker_states():
	if network_role != "host":
		return []
	var states = []
	for attacker in attacker_nodes:
		var node = attacker["node"]
		if not is_instance_valid(node):
			continue
		states.append({
			"attacker_id": attacker.get("attacker_id", 0),
			"position": node.global_position,
			"opacity": node.modulate.a
		})
	return states


func apply_shared_attacker_states(states):
	if network_role != "client":
		return
	if render_layer == null and world != null:
		render_layer = world.get_actor_layer()
	if render_layer == null:
		return

	var active_ids = {}
	for state in states:
		var attacker_id = int(state.get("attacker_id", 0))
		if attacker_id == 0:
			continue
		active_ids[attacker_id] = true
		var attacker = _find_attacker_by_id(attacker_id)
		if attacker == null:
			var node = _make_silhouette_sprite(float(state.get("opacity", 0.92)))
			node.global_position = state.get("position", Vector2.ZERO)
			render_layer.add_child(node)
			_apply_view_sort(node)
			attacker = {
				"attacker_id": attacker_id,
				"node": node,
				"target_position": node.global_position,
				"local_hit_cooldown": 0.0
			}
			attacker_nodes.append(attacker)
		attacker["target_position"] = state.get("position", attacker["node"].global_position)
		attacker["node"].modulate.a = float(state.get("opacity", attacker["node"].modulate.a))
		_apply_view_sort(attacker["node"])

	for index in range(attacker_nodes.size() - 1, -1, -1):
		var attacker = attacker_nodes[index]
		if not active_ids.has(attacker.get("attacker_id", 0)):
			if is_instance_valid(attacker["node"]):
				attacker["node"].queue_free()
			attacker_nodes.remove_at(index)


func _update_client_shared_attackers(delta):
	for attacker in attacker_nodes:
		var node = attacker["node"]
		if not is_instance_valid(node):
			continue
		attacker["local_hit_cooldown"] = max(attacker.get("local_hit_cooldown", 0.0) - delta, 0.0)
		var target_position = attacker.get("target_position", node.global_position)
		node.global_position = node.global_position.lerp(target_position, min(delta * 10.0, 1.0))
		_apply_view_sort(node)
		if attacker["local_hit_cooldown"] > 0.0:
			continue
		if player.global_position.distance_to(node.global_position) <= 18.0:
			_trigger_attack_flash()
			_add_stress(8.0)
			attacker["local_hit_cooldown"] = 1.2


func _find_attacker_by_id(attacker_id):
	for attacker in attacker_nodes:
		if int(attacker.get("attacker_id", 0)) == attacker_id:
			return attacker
	return null


func _perform_attacker_teleport(attacker, destination):
	var node = attacker["node"]
	if not is_instance_valid(node) or render_layer == null:
		return
	var origin = node.global_position
	_spawn_teleport_burst(origin, destination, node.modulate.a)
	node.global_position = destination
	attacker["target"] = destination
	attacker["mode"] = "hide"
	attacker["mode_timer"] = randf_range(0.75, 1.35)
	attacker["exposed_timer"] = 0.0
	attacker["teleport_cooldown"] = TELEPORT_COOLDOWN


func _spawn_teleport_burst(origin, destination, opacity):
	if player_texture == null:
		return
	var texture_width = float(player_texture.get_width())
	var texture_height = float(player_texture.get_height())
	var half_width = texture_width * 0.5
	var half_height = texture_height * 0.5
	var centers = [
		Vector2(-half_width * 0.5, -half_height * 0.5 - 16.0),
		Vector2(half_width * 0.5, -half_height * 0.5 - 16.0),
		Vector2(-half_width * 0.5, half_height * 0.5 - 16.0),
		Vector2(half_width * 0.5, half_height * 0.5 - 16.0)
	]
	var regions = [
		Rect2(0.0, 0.0, half_width, half_height),
		Rect2(half_width, 0.0, half_width, half_height),
		Rect2(0.0, half_height, half_width, half_height),
		Rect2(half_width, half_height, half_width, half_height)
	]

	for i in range(4):
		var shard = Sprite2D.new()
		shard.texture = player_texture
		shard.region_enabled = true
		shard.region_rect = regions[i]
		shard.centered = true
		shard.offset = centers[i]
		shard.global_position = origin
		shard.modulate = Color(1.0, 1.0, 1.0, opacity * 0.25)
		render_layer.add_child(shard)

		var outward = centers[i].normalized()
		if outward.length() < 0.01:
			outward = Vector2.RIGHT.rotated(float(i) * TAU * 0.25)
		var midpoint = origin + outward * randf_range(18.0, 36.0)
		var arrival = destination + outward * randf_range(18.0, 34.0)

		var tween = create_tween()
		tween.tween_property(shard, "global_position", midpoint, 0.09)
		tween.parallel().tween_property(shard, "modulate:a", opacity * 0.12, 0.09)
		tween.tween_property(shard, "global_position", arrival, 0.08)
		tween.parallel().tween_property(shard, "modulate:a", opacity * 0.25, 0.08)
		tween.tween_property(shard, "global_position", destination, 0.1)
		tween.parallel().tween_property(shard, "modulate:a", 0.0, 0.1)
		tween.tween_callback(shard.queue_free)


func _attacker_can_see_player(attacker_position, distance_to_player):
	if world == null:
		return true
	if distance_to_player > 320.0:
		return false
	var player_cover = world.get_tree_cover_factor(player.global_position)
	var midpoint_cover = world.get_tree_cover_factor(attacker_position.lerp(player.global_position, 0.5))
	var near_player_cover = world.get_tree_cover_factor(player.global_position.lerp(attacker_position, 0.18))
	if player_cover > 0.12 and (midpoint_cover > 0.06 or near_player_cover > 0.08) and distance_to_player > 24.0:
		return false
	return true


func _update_attacker_mode(attacker, sees_player, delta):
	attacker["mode_timer"] -= delta
	var node = attacker["node"]
	var player_cover = 0.0
	if world != null:
		player_cover = world.get_tree_cover_factor(player.global_position)

	if sees_player:
		if attacker["mode_timer"] <= 0.0 and randf() < 0.58:
			var hide_spot = _find_hide_spot(node.global_position, attacker["last_seen_position"])
			if hide_spot != node.global_position:
				attacker["mode"] = "dash_hide"
				attacker["target"] = hide_spot
				attacker["mode_timer"] = randf_range(0.18, 0.42)
				return
		attacker["mode"] = "stalk"
		attacker["target"] = _find_stalk_point(node.global_position, attacker["last_seen_position"])
		if attacker["mode_timer"] <= 0.0:
			attacker["mode_timer"] = randf_range(0.28, 0.74)
		return

	if player_cover > 0.2 and not attacker["seen_player"]:
		if attacker["mode"] != "hide" or attacker["mode_timer"] <= 0.0:
			attacker["mode"] = "hide"
			attacker["target"] = _find_hide_spot(node.global_position, player.global_position)
			attacker["mode_timer"] = randf_range(0.8, 1.6)
		return

	if attacker["memory_timer"] > 0.0:
		if attacker["mode_timer"] <= 0.0 and randf() < 0.5:
			attacker["mode"] = "dash_hide"
			attacker["target"] = _find_hide_spot(node.global_position, attacker["last_seen_position"])
			attacker["mode_timer"] = randf_range(0.18, 0.4)
		else:
			attacker["mode"] = "stalk"
			attacker["target"] = _find_stalk_point(node.global_position, attacker["last_seen_position"])
		return

	if attacker["mode"] == "dash_hide":
		if node.global_position.distance_to(attacker["target"]) < 18.0 or attacker["mode_timer"] <= 0.0:
			attacker["mode"] = "hide"
			attacker["target"] = _find_hide_spot(node.global_position, attacker["last_seen_position"])
			attacker["mode_timer"] = randf_range(0.8, 1.5)
		return

	if attacker["mode"] == "hide":
		if attacker["mode_timer"] <= 0.0 or node.global_position.distance_to(attacker["target"]) < 18.0:
			attacker["target"] = _find_hide_spot(node.global_position, attacker["last_seen_position"])
			attacker["mode_timer"] = randf_range(0.7, 1.4)
		return

	attacker["mode"] = "stalk"
	attacker["target"] = _find_stalk_point(node.global_position, attacker["last_seen_position"])


func _find_hide_spot(origin, focus_point):
	if world == null:
		return origin
	var best_point = origin
	var best_score = -INF
	var away_direction = (origin - focus_point).normalized()
	if away_direction.length() < 0.01:
		away_direction = Vector2.RIGHT.rotated(randf_range(0.0, TAU))

	for i in range(10):
		var angle = away_direction.angle() + randf_range(-1.2, 1.2)
		var distance = randf_range(42.0, 110.0)
		var candidate = origin + Vector2.RIGHT.rotated(angle) * distance
		var cover = world.get_tree_cover_factor(candidate)
		var separation = candidate.distance_to(player.global_position)
		var score = cover * 2.8 + min(separation / 180.0, 1.0)
		if score > best_score:
			best_score = score
			best_point = candidate
	return best_point


func _find_stalk_point(origin, focus_point):
	if world == null:
		return focus_point
	var best_point = focus_point
	var best_score = -INF
	var base_angle = (focus_point - origin).angle()
	for i in range(8):
		var angle = base_angle + randf_range(-1.1, 1.1)
		var distance = randf_range(34.0, 96.0)
		var candidate = focus_point + Vector2.RIGHT.rotated(angle) * distance
		var cover = world.get_tree_cover_factor(candidate)
		var score = cover * 2.0 - candidate.distance_to(origin) / 320.0
		if score > best_score:
			best_score = score
			best_point = candidate
	return best_point


func _emit_attacker_step(attacker, world_position, delta, move_speed):
	attacker["step_timer"] -= delta * lerp(0.9, 1.6, clamp(move_speed / 180.0, 0.0, 1.0))
	if attacker["step_timer"] > 0.0 or render_layer == null:
		return

	attacker["step_timer"] = randf_range(0.22, 0.42)
	var fake = AudioStreamPlayer2D.new()
	fake.stream = STEP_DRY_END if attacker["step_alt"] else STEP_DRY_BEGIN
	attacker["step_alt"] = not attacker["step_alt"]
	fake.pitch_scale = randf_range(0.88, 0.98)
	fake.volume_db = _scaled_sound_db(-18.0 if attacker["mode"] == "dash_hide" else -23.0)
	fake.max_distance = 720.0
	fake.attenuation = 1.3
	fake.global_position = world_position
	render_layer.add_child(fake)
	fake.finished.connect(fake.queue_free)
	fake.play()


func _clear_visuals():
	for site_id in omen_nodes.keys():
		var node = omen_nodes[site_id]
		if is_instance_valid(node):
			node.queue_free()
	omen_nodes.clear()
	for follower in follower_nodes:
		if is_instance_valid(follower["node"]):
			follower["node"].queue_free()
	follower_nodes.clear()
	for attacker in attacker_nodes:
		if is_instance_valid(attacker["node"]):
			attacker["node"].queue_free()
	attacker_nodes.clear()
	for spider in spider_nodes:
		if is_instance_valid(spider["node"]):
			spider["node"].queue_free()
	spider_nodes.clear()
	for node in debug_nodes:
		if is_instance_valid(node):
			node.queue_free()
	debug_nodes.clear()


func _apply_view_rotation_to_renderables():
	for site_id in omen_nodes.keys():
		var omen = omen_nodes[site_id]
		if omen != null and is_instance_valid(omen):
			_apply_view_rotation_to_sprite(omen)
			_apply_view_sort(omen)
	for follower in follower_nodes:
		var follower_node = follower.get("node", null)
		if follower_node != null and is_instance_valid(follower_node):
			_apply_view_rotation_to_sprite(follower_node)
			_apply_view_sort(follower_node)
	for attacker in attacker_nodes:
		var attacker_node = attacker.get("node", null)
		if attacker_node != null and is_instance_valid(attacker_node):
			_apply_view_rotation_to_sprite(attacker_node)
			_apply_view_sort(attacker_node)
	for spider in spider_nodes:
		var spider_node = spider.get("node", null)
		if spider_node != null and is_instance_valid(spider_node):
			_apply_view_rotation_to_sprite(spider_node)
			_apply_view_sort(spider_node)
	for node in debug_nodes:
		if node != null and is_instance_valid(node):
			_apply_view_rotation_to_sprite(node)
			_apply_view_sort(node)


func _scaled_sound_db(base_db):
	if sound_volume_linear <= 0.001:
		return -80.0
	return lerp(-80.0, base_db + linear_to_db(max(sound_volume_linear, 0.001)), pause_mix)


func _apply_view_rotation_to_sprite(sprite):
	if sprite == null or not is_instance_valid(sprite):
		return
	var base_scale = float(sprite.get_meta("billboard_base_scale", 1.0))
	var base_facing = float(sprite.get_meta("billboard_base_facing", 1.0))
	sprite.scale = Vector2(base_scale * base_facing, base_scale)
	sprite.rotation = view_rotation_angle
	sprite.skew = 0.0


func _apply_view_sort(node):
	if world == null or node == null or not is_instance_valid(node):
		return
	world.apply_view_sort_to_node(node, node.global_position)


func _add_stress(amount):
	if invincible:
		stress = 0.0
		return
	var max_stress = 98.0 if invincible else 99.0
	stress = clamp(stress + amount, 0.0, max_stress)


func _reduce_stress(amount):
	stress = clamp(stress - amount, 0.0, 99.0)


func _load_omen_stream():
	var sound_files = DirAccess.get_files_at("res://assets/sounds")
	for file_name in sound_files:
		if file_name.to_lower().ends_with(".mp3"):
			return load("res://assets/sounds/%s" % file_name)
	return null


func _load_radiation_stream():
	var stream = load(RADIATION_STREAM_PATH)
	if stream != null:
		stream.loop = true
	return stream
