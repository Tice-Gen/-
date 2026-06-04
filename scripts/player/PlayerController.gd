extends CharacterBody2D
class_name PlayerController

signal step_triggered(surface)
signal movement_state_changed(is_moving)

const PLAYER_TEXTURES = [
	preload("res://assets/textures/players/player.png"),
	preload("res://assets/textures/players/player2.png"),
	preload("res://assets/textures/players/player3.png")
]

@export var base_speed = 180.0
@export var water_speed_multiplier = 0.78
@export var acceleration = 780.0
@export var deceleration = 860.0
@export var dry_step_distance = 38.0
@export var water_step_distance = 31.0

const VIEW_ROTATION_STEP = PI / 4.0

var world = null
var sprite = null
var collision = null
var was_moving = false
var distance_until_step = 0.0
var locally_controlled = true
var movement_enabled = true
var avatar_slot = 1
var remote_target_position = Vector2.ZERO
var remote_target_velocity = Vector2.ZERO
var remote_dead = false
var player_textures = []
var profiler = null
var view_rotation_angle = 0.0
var floor_visual_offset = Vector2.ZERO


func _ready():
	sprite = Sprite2D.new()
	sprite.centered = true
	sprite.offset = Vector2(0, -16)
	add_child(sprite)
	_ensure_player_textures()
	set_avatar_slot(avatar_slot)
	_apply_view_rotation_to_sprite()

	collision = CollisionShape2D.new()
	var shape = CapsuleShape2D.new()
	shape.radius = 10.0
	shape.height = 26.0
	collision.shape = shape
	collision.rotation = deg_to_rad(90.0)
	collision.position = Vector2(0, -2)
	add_child(collision)
	_apply_control_mode()


func set_world(world_generator):
	world = world_generator
	if world != null:
		world.apply_view_sort_to_node(self, global_position)


func set_profiler(probe):
	profiler = probe


func set_locally_controlled(value):
	locally_controlled = value
	_apply_control_mode()


func set_avatar_slot(slot):
	avatar_slot = clamp(slot, 1, PLAYER_TEXTURES.size())
	if sprite != null:
		sprite.texture = player_textures[avatar_slot - 1]


func get_avatar_slot():
	return avatar_slot


func set_view_rotation_index(index):
	set_view_rotation_angle(float(posmod(index, 8)) * VIEW_ROTATION_STEP)


func set_view_rotation_angle(angle):
	if is_equal_approx(view_rotation_angle, angle):
		return
	view_rotation_angle = angle
	_apply_view_rotation_to_sprite()
	if world != null:
		world.apply_view_sort_to_node(self, global_position)


func set_floor_visual_offset(offset):
	floor_visual_offset = offset
	_apply_view_rotation_to_sprite()


func set_dead(value):
	remote_dead = value
	movement_enabled = not value
	if sprite != null:
		sprite.visible = not value
	if collision != null:
		collision.disabled = value or not locally_controlled
	if value:
		velocity = Vector2.ZERO
		distance_until_step = 0.0
		if was_moving:
			was_moving = false
			movement_state_changed.emit(false)


func set_movement_enabled(value):
	movement_enabled = value
	if not value:
		velocity = Vector2.ZERO
		distance_until_step = 0.0


func apply_remote_state(position, replicated_velocity = Vector2.ZERO, is_dead = false):
	remote_target_position = position
	remote_target_velocity = replicated_velocity
	set_dead(is_dead)


func apply_authority_correction(position):
	if remote_dead:
		return
	if global_position.distance_to(position) > 64.0:
		global_position = position
	else:
		global_position = global_position.lerp(position, 0.32)


func get_network_state():
	return {
		"position": global_position,
		"velocity": velocity,
		"dead": remote_dead
	}


func _physics_process(delta):
	var physics_start_us = Time.get_ticks_usec()
	if not locally_controlled:
		_process_remote(delta)
		if profiler != null:
			var remote_ms = float(Time.get_ticks_usec() - physics_start_us) / 1000.0
			profiler.add_bucket_ms("physics", remote_ms)
			profiler.record_section("player.remote_physics", remote_ms)
		return

	if not movement_enabled:
		velocity = Vector2.ZERO
		if world != null:
			world.apply_view_sort_to_node(self, global_position)
		if profiler != null:
			var disabled_ms = float(Time.get_ticks_usec() - physics_start_us) / 1000.0
			profiler.add_bucket_ms("physics", disabled_ms)
			profiler.record_section("player.disabled_physics", disabled_ms)
		return

	var input_vector = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_vector.length() > 0.0:
		input_vector = input_vector.rotated(-view_rotation_angle)
	var target_velocity = Vector2.ZERO

	if input_vector.length() > 0.0:
		var move_speed = base_speed
		if world != null:
			var query_start_us = Time.get_ticks_usec()
			var speed_factor = world.get_tree_speed_factor(global_position)
			if world.get_surface_at(global_position) == "water":
				speed_factor = min(speed_factor, water_speed_multiplier)
			move_speed *= speed_factor
			if profiler != null:
				profiler.record_section("player.world_queries_pre_move", float(Time.get_ticks_usec() - query_start_us) / 1000.0)
		target_velocity = input_vector.normalized() * move_speed

	var accel = deceleration
	if target_velocity.length() > 0.0:
		accel = acceleration

	velocity = velocity.move_toward(target_velocity, accel * delta)
	var move_start_us = Time.get_ticks_usec()
	move_and_slide()
	if world != null:
		global_position = world.clamp_point_to_walkable_area(global_position)
		if world.has_method("resolve_player_world_collision"):
			global_position = world.resolve_player_world_collision(global_position, 10.0)
		world.apply_view_sort_to_node(self, global_position)
	if profiler != null:
		profiler.record_section("player.move_and_slide", float(Time.get_ticks_usec() - move_start_us) / 1000.0)

	var is_moving = velocity.length() > 8.0 and input_vector.length() > 0.0
	if is_moving != was_moving:
		movement_state_changed.emit(is_moving)
		if not is_moving:
			distance_until_step = 0.0
	was_moving = is_moving

	if not is_moving:
		return

	var surface = "ground"
	if world != null:
		var step_query_start_us = Time.get_ticks_usec()
		surface = world.get_surface_at(global_position)
		if profiler != null:
			profiler.record_section("player.world_queries_post_move", float(Time.get_ticks_usec() - step_query_start_us) / 1000.0)

	var step_distance = dry_step_distance
	if surface == "water":
		step_distance = water_step_distance

	distance_until_step += velocity.length() * delta
	if distance_until_step >= step_distance:
		distance_until_step -= step_distance
		step_triggered.emit(surface)
	if profiler != null:
		var total_ms = float(Time.get_ticks_usec() - physics_start_us) / 1000.0
		profiler.add_bucket_ms("physics", total_ms)
		profiler.record_section("player.physics_total", total_ms)


func _process_remote(delta):
	if remote_dead:
		velocity = Vector2.ZERO
		return

	global_position = global_position.lerp(remote_target_position, min(delta * 8.0, 1.0))
	velocity = velocity.lerp(remote_target_velocity, min(delta * 6.0, 1.0))
	if world != null:
		global_position = world.clamp_point_to_walkable_area(global_position)
		if world.has_method("resolve_player_world_collision"):
			global_position = world.resolve_player_world_collision(global_position, 10.0)
		world.apply_view_sort_to_node(self, global_position)


func _apply_control_mode():
	if collision != null:
		collision.disabled = not locally_controlled or remote_dead


func _ensure_player_textures():
	if not player_textures.is_empty():
		return
	player_textures.assign(PLAYER_TEXTURES)


func _apply_view_rotation_to_sprite():
	if sprite == null:
		return
	sprite.offset = Vector2(0, -16) + floor_visual_offset
	sprite.scale = Vector2.ONE
	sprite.rotation = view_rotation_angle
	sprite.skew = 0.0
