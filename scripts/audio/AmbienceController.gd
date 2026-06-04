extends Node
class_name AmbienceController

const WIND_STREAM = preload("res://assets/sounds/nature/wind.mp3")
const WATER_STREAM = preload("res://assets/sounds/nature/water noise.mp3")
const RAIN_STREAM = preload("res://assets/sounds/nature/R A I N.mp3")
const MUSIC_STREAM = preload("res://assets/sounds/music/theme.mp3")

const MUSIC_VOLUME_DB = -15.0
const WIND_VOLUME_DB = -18.5
const NIGHT_WIND_VOLUME_DB = -15.0
const WATER_NEAR_VOLUME_DB = -18.0
const WATER_FAR_VOLUME_DB = -34.0
const WIND_INTERLUDE_CHANCE = 0.42

var music_player = null
var wind_player = null
var wind_interlude_player = null
var night_wind_player = null
var night_event_player = null
var water_player = null
var rain_player = null
var interlude_timer = null
var night_event_timer = null
var world = null
var player = null
var audio_unlocked = false
var water_mix = WATER_FAR_VOLUME_DB
var in_wind_interlude = false
var night_mode = false
var external_muffle = 0.0
var hard_cut = false
var sound_volume_linear = 1.0
var music_volume_linear = 1.0
var pause_mix = 1.0


func _ready():
	music_player = _make_player("Music", MUSIC_STREAM, MUSIC_VOLUME_DB)
	wind_player = _make_player("Wind", WIND_STREAM, WIND_VOLUME_DB)
	wind_interlude_player = _make_player("WindInterlude", WIND_STREAM, MUSIC_VOLUME_DB)
	night_wind_player = _make_player("NightWind", WIND_STREAM, NIGHT_WIND_VOLUME_DB)
	night_event_player = _make_player("NightEvent", _load_night_stream(), -19.0)
	water_player = _make_player("Water", WATER_STREAM, -30.0)
	rain_player = _make_player("Rain", RAIN_STREAM, -34.0)
	music_player.finished.connect(_on_music_finished)

	interlude_timer = Timer.new()
	interlude_timer.one_shot = true
	interlude_timer.timeout.connect(_on_interlude_timeout)
	add_child(interlude_timer)

	night_event_timer = Timer.new()
	night_event_timer.one_shot = true
	night_event_timer.timeout.connect(_on_night_event_timeout)
	add_child(night_event_timer)


func set_world(world_generator):
	world = world_generator


func get_music_day_cycle_duration():
	if MUSIC_STREAM == null:
		return 0.0
	return max(MUSIC_STREAM.get_length(), 0.0)


func set_player(player_node):
	player = player_node


func set_external_muffle(value):
	external_muffle = clamp(value, 0.0, 1.0)


func set_mix_levels(sound_linear, music_linear):
	sound_volume_linear = clamp(sound_linear, 0.0, 2.0)
	music_volume_linear = clamp(music_linear, 0.0, 2.0)


func set_pause_mix(value):
	pause_mix = clamp(value, 0.0, 1.0)
	_refresh_active_player_volumes()


func unlock_audio():
	if audio_unlocked:
		return

	audio_unlocked = true
	wind_player.volume_db = _silent_db()
	water_player.volume_db = _silent_db()
	rain_player.volume_db = _silent_db()
	music_player.volume_db = _silent_db()
	night_wind_player.volume_db = _silent_db()
	_start_loop(wind_player)
	_start_loop(water_player)
	_start_loop(rain_player)
	if world != null and world.is_night():
		_enter_night_mode()
	else:
		_play_music(true)


func ensure_audio_running():
	if not audio_unlocked:
		unlock_audio()
		return
	if hard_cut:
		restore_audio_after_cut()
		return
	if wind_player != null and not wind_player.playing:
		_start_loop(wind_player)
	if water_player != null and not water_player.playing:
		_start_loop(water_player)
	if rain_player != null and not rain_player.playing:
		_start_loop(rain_player)
	if world != null and world.is_night():
		_enter_night_mode()
	else:
		_enter_day_mode()
	_refresh_active_player_volumes()


func _process(delta):
	if not audio_unlocked or world == null or player == null:
		return
	if hard_cut:
		return

	if world.is_night() != night_mode:
		if world.is_night():
			_enter_night_mode()
		else:
			_enter_day_mode()

	var factor = world.get_water_audio_factor(player.global_position)
	var target_db = lerp(WATER_FAR_VOLUME_DB, WATER_NEAR_VOLUME_DB, factor)
	water_mix = lerp(water_mix, target_db, min(delta * 2.4, 1.0))
	water_player.volume_db = lerp(water_player.volume_db, _current_water_target_db(water_mix), min(delta * 2.8, 1.0))
	var rain_mix = lerp(-36.0, -17.0, world.get_rain_amount())
	rain_player.volume_db = lerp(rain_player.volume_db, _current_rain_target_db(rain_mix), min(delta * 1.8, 1.0))
	wind_player.volume_db = lerp(wind_player.volume_db, _current_wind_target_db(), min(delta * 2.2, 1.0))
	if music_player != null and music_player.playing:
		music_player.volume_db = lerp(music_player.volume_db, _current_music_target_db(), min(delta * 1.8, 1.0))
		if night_mode and music_player.volume_db <= -75.0:
			music_player.stop()
	if night_wind_player != null and night_wind_player.playing:
		night_wind_player.volume_db = lerp(night_wind_player.volume_db, _current_night_wind_target_db(), min(delta * 1.8, 1.0))
		if not night_mode and night_wind_player.volume_db <= -75.0:
			night_wind_player.stop()


func _make_player(player_name, stream, volume_db):
	var player_node = AudioStreamPlayer.new()
	player_node.name = player_name
	player_node.stream = stream
	player_node.volume_db = volume_db
	add_child(player_node)
	return player_node


func _start_loop(player_node):
	if player_node == null or player_node.stream == null:
		return

	if player_node.stream is AudioStreamMP3:
		var looped = player_node.stream.duplicate()
		looped.loop = true
		player_node.stream = looped

	player_node.play()


func _play_music(fade_in = false):
	if music_player == null or music_player.stream == null or night_mode:
		return

	in_wind_interlude = false
	if music_player.playing:
		return
	if fade_in:
		music_player.volume_db = _silent_db()
	else:
		music_player.volume_db = _music_db(MUSIC_VOLUME_DB)
	music_player.play()


func _on_music_finished():
	in_wind_interlude = false


func _start_wind_interlude():
	if wind_interlude_player == null or wind_interlude_player.stream == null or night_mode:
		_play_music(true)
		return

	in_wind_interlude = true
	wind_interlude_player.stop()
	var start_offset = randf_range(8.0, 80.0)
	wind_interlude_player.volume_db = _music_db(MUSIC_VOLUME_DB)
	wind_interlude_player.play(start_offset)
	interlude_timer.start(randf_range(16.0, 28.0))

	var tween = create_tween()
	tween.tween_property(wind_player, "volume_db", _sound_db(-30.0), 1.2)


func _on_interlude_timeout():
	if night_mode:
		if wind_interlude_player != null:
			wind_interlude_player.stop()
		return

	if wind_interlude_player != null:
		wind_interlude_player.stop()

	var tween = create_tween()
	tween.tween_property(wind_player, "volume_db", _sound_db(WIND_VOLUME_DB), 1.2)
	in_wind_interlude = false
	_play_music(true)


func _load_night_stream():
	var night_files = DirAccess.get_files_at("res://assets/sounds/night")
	for file_name in night_files:
		if file_name.to_lower().ends_with(".mp3"):
			return load("res://assets/sounds/night/%s" % file_name)
	return null


func is_music_protecting_sunset():
	return false


func _enter_night_mode():
	night_mode = true
	in_wind_interlude = false
	interlude_timer.stop()
	if wind_interlude_player != null:
		wind_interlude_player.stop()
	if night_wind_player != null and not night_wind_player.playing:
		night_wind_player.volume_db = _silent_db()
		_start_loop(night_wind_player)
	_schedule_night_event()


func _enter_day_mode():
	night_mode = false
	if night_event_timer != null:
		night_event_timer.stop()
	if night_event_player != null:
		night_event_player.stop()
	if not music_player.playing:
		_play_music(true)


func _schedule_night_event():
	if night_event_timer == null or night_event_player == null or night_event_player.stream == null:
		return
	night_event_timer.start(randf_range(20.0, 48.0))


func _on_night_event_timeout():
	if not night_mode or night_event_player == null or night_event_player.stream == null:
		return
	night_event_player.volume_db = _sound_db(randf_range(-22.0, -17.0))
	night_event_player.play(randf_range(0.0, 1.2))
	_schedule_night_event()


func hard_cut_audio():
	hard_cut = true
	if interlude_timer != null:
		interlude_timer.stop()
	if night_event_timer != null:
		night_event_timer.stop()
	for player_node in [music_player, wind_player, wind_interlude_player, night_wind_player, night_event_player, water_player, rain_player]:
		if player_node != null:
			player_node.stop()


func stop_all_audio():
	hard_cut = false
	in_wind_interlude = false
	if interlude_timer != null:
		interlude_timer.stop()
	if night_event_timer != null:
		night_event_timer.stop()
	for player_node in [music_player, wind_player, wind_interlude_player, night_wind_player, night_event_player, water_player, rain_player]:
		if player_node != null:
			player_node.stop()


func restore_audio_after_cut():
	if not hard_cut:
		return
	hard_cut = false
	if not audio_unlocked:
		return
	_start_loop(wind_player)
	_start_loop(water_player)
	_start_loop(rain_player)
	if world != null and world.is_night():
		_enter_night_mode()
	else:
		_play_music(true)
	_refresh_active_player_volumes()


func _refresh_active_player_volumes():
	if not audio_unlocked:
		return
	if water_player != null and water_player.playing:
		water_player.volume_db = _current_water_target_db(water_mix)
	if rain_player != null and rain_player.playing and world != null:
		rain_player.volume_db = _current_rain_target_db(lerp(-36.0, -17.0, world.get_rain_amount()))
	if wind_player != null and wind_player.playing:
		wind_player.volume_db = _current_wind_target_db()
	if music_player != null and music_player.playing:
		music_player.volume_db = _current_music_target_db()
	if night_wind_player != null and night_wind_player.playing:
		night_wind_player.volume_db = _current_night_wind_target_db()
	if wind_interlude_player != null and wind_interlude_player.playing:
		wind_interlude_player.volume_db = _paused_db(_music_db(MUSIC_VOLUME_DB))
	if night_event_player != null and night_event_player.playing:
		night_event_player.volume_db = _paused_db(_sound_db(-19.0))


func _current_water_target_db(target_db):
	return _paused_db(lerp(_sound_db(target_db), _silent_db(), external_muffle))


func _current_rain_target_db(rain_mix):
	return _paused_db(lerp(_sound_db(rain_mix), _silent_db(), external_muffle))


func _current_wind_target_db():
	return _paused_db(lerp(_sound_db(WIND_VOLUME_DB - (1.0 if night_mode else 0.0)), _silent_db(), external_muffle))


func _current_music_target_db():
	var desired_music_db = _silent_db()
	if not night_mode:
		desired_music_db = _music_db(MUSIC_VOLUME_DB)
	return _paused_db(lerp(desired_music_db, _silent_db(), external_muffle))


func _current_night_wind_target_db():
	var desired_night_wind_db = _silent_db()
	if night_mode:
		desired_night_wind_db = _sound_db(NIGHT_WIND_VOLUME_DB)
	return _paused_db(lerp(desired_night_wind_db, _silent_db(), external_muffle))


func _paused_db(target_db):
	return lerp(_silent_db(), target_db, pause_mix)


func _sound_db(base_db):
	if sound_volume_linear <= 0.001:
		return _silent_db()
	return base_db + linear_to_db(max(sound_volume_linear, 0.001))


func _music_db(base_db):
	if music_volume_linear <= 0.001:
		return _silent_db()
	return base_db + linear_to_db(max(music_volume_linear, 0.001))


func _silent_db():
	return -80.0
