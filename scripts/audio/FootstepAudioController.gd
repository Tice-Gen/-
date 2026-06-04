extends Node
class_name FootstepAudioController

const STEP_DRY_BEGIN = preload("res://assets/sounds/Steps/Step1_Begin.mp3")
const STEP_DRY_END = preload("res://assets/sounds/Steps/Step1_End.mp3")
const STEP_WATER_BEGIN = preload("res://assets/sounds/Steps/Step2_Begin.mp3")
const STEP_WATER_END = preload("res://assets/sounds/Steps/Step2_End.mp3")

var begin_player = null
var end_player = null
var moving = false
var expecting_begin = true
var pending_end_surface = ""
var external_muffle = 0.0
var sound_volume_linear = 1.0
var pause_mix = 1.0


func _ready():
	begin_player = AudioStreamPlayer.new()
	begin_player.name = "BeginPlayer"
	add_child(begin_player)
	begin_player.finished.connect(_on_begin_finished)

	end_player = AudioStreamPlayer.new()
	end_player.name = "EndPlayer"
	add_child(end_player)
	end_player.finished.connect(_on_end_finished)


func set_player_moving(is_moving):
	moving = is_moving
	if not moving and pending_end_surface.is_empty():
		if not begin_player.playing and not end_player.playing:
			expecting_begin = true


func set_external_muffle(value):
	external_muffle = clamp(value, 0.0, 1.0)


func set_sound_volume_linear(value):
	sound_volume_linear = clamp(value, 0.0, 2.0)


func set_pause_mix(value):
	pause_mix = clamp(value, 0.0, 1.0)
	if begin_player != null and begin_player.playing:
		begin_player.volume_db = _paused_db(float(begin_player.get_meta("base_volume_db", begin_player.volume_db)))
	if end_player != null and end_player.playing:
		end_player.volume_db = _paused_db(float(end_player.get_meta("base_volume_db", end_player.volume_db)))


func handle_step(surface):
	if expecting_begin and not begin_player.playing and not end_player.playing:
		_play_begin(surface)
		return

	pending_end_surface = surface
	if not begin_player.playing and not end_player.playing:
		_play_pending_end()


func _play_begin(surface):
	expecting_begin = false
	pending_end_surface = ""
	begin_player.stream = _get_begin_stream(surface)
	begin_player.pitch_scale = randf_range(0.97, 1.04)
	var begin_base_db = _scaled_db(-7.0) if surface == "water" else _scaled_db(-4.0)
	begin_player.set_meta("base_volume_db", begin_base_db)
	if surface == "water":
		begin_player.volume_db = _paused_db(lerp(begin_base_db, -80.0, external_muffle))
	else:
		begin_player.volume_db = _paused_db(lerp(begin_base_db, -80.0, external_muffle))
	begin_player.play()


func _play_pending_end():
	if pending_end_surface.is_empty():
		if not moving:
			expecting_begin = true
		return

	end_player.stream = _get_end_stream(pending_end_surface)
	end_player.pitch_scale = randf_range(0.97, 1.03)
	var end_base_db = _scaled_db(-8.0) if pending_end_surface == "water" else _scaled_db(-5.0)
	end_player.set_meta("base_volume_db", end_base_db)
	if pending_end_surface == "water":
		end_player.volume_db = _paused_db(lerp(end_base_db, -80.0, external_muffle))
	else:
		end_player.volume_db = _paused_db(lerp(end_base_db, -80.0, external_muffle))
	end_player.play()
	pending_end_surface = ""


func _on_begin_finished():
	if not pending_end_surface.is_empty():
		_play_pending_end()
	elif not moving:
		expecting_begin = true


func _on_end_finished():
	expecting_begin = true


func _get_begin_stream(surface):
	if surface == "water":
		return STEP_WATER_BEGIN
	return STEP_DRY_BEGIN


func _get_end_stream(surface):
	if surface == "water":
		return STEP_WATER_END
	return STEP_DRY_END


func hard_stop():
	if begin_player != null:
		begin_player.stop()
	if end_player != null:
		end_player.stop()
	expecting_begin = true
	pending_end_surface = ""
	moving = false


func hard_reset():
	hard_stop()


func _scaled_db(base_db):
	if sound_volume_linear <= 0.001:
		return -80.0
	return base_db + linear_to_db(max(sound_volume_linear, 0.001))


func _paused_db(target_db):
	return lerp(-80.0, target_db, pause_mix)
