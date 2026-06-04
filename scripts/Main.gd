extends Node2D

const WORLD_GENERATOR_SCRIPT = preload("res://scripts/world/WorldGenerator.gd")
const PLAYER_CONTROLLER_SCRIPT = preload("res://scripts/player/PlayerController.gd")
const AMBIENCE_CONTROLLER_SCRIPT = preload("res://scripts/audio/AmbienceController.gd")
const FOOTSTEP_AUDIO_CONTROLLER_SCRIPT = preload("res://scripts/audio/FootstepAudioController.gd")
const TREE_LEAF_EFFECT_SCRIPT = preload("res://scripts/world/TreeLeafEffect.gd")
const RAIN_OVERLAY_SCRIPT = preload("res://scripts/world/RainOverlay.gd")
const CATTAIL_PATCH_WARMUP_SCRIPT = preload("res://scripts/world/CattailPatch.gd")
const STRESS_CONTROLLER_SCRIPT = preload("res://scripts/game/StressController.gd")
const MULTIPLAYER_SESSION_SCRIPT = preload("res://scripts/network/MultiplayerSession.gd")
const PERFORMANCE_PROBE_SCRIPT = preload("res://scripts/debug/PerformanceProbe.gd")
const VIGNETTE_SHADER = preload("res://shaders/vignette.gdshader")
const WET_OVERLAY_SHADER = preload("res://shaders/wet_overlay.gdshader")
const MENU_TEXTURE = preload("res://assets/textures/UI/Menu.png")
const MENU_DETAIL_TEXTURE = preload("res://assets/textures/UI/Menu2.png")
const MENU_BUTTON_STORY_TEXTURE = preload("res://assets/textures/UI/Textum1.png")
const MENU_BUTTON_HOST_TEXTURE = preload("res://assets/textures/UI/Textum2.png")
const MENU_BUTTON_JOIN_TEXTURE = preload("res://assets/textures/UI/Textum3.png")
const MENU_BUTTON_SETTINGS_TEXTURE = preload("res://assets/textures/UI/Textum4.png")
const MENU_BUTTON_EXIT_TEXTURE = preload("res://assets/textures/UI/Textum5.png")
const INTRO_TITLE_TEXTURE = preload("res://assets/textures/UI/Textum6.png")
const PAUSE_MENU_TEXTURE = preload("res://assets/textures/UI/pauseMenu.png")
const ECHO_RECEIVER_LIE_TEXTURE = preload("res://assets/textures/items/EchoReceiver_Lie.png")
const ECHO_RECEIVER_WORKING_TEXTURE = preload("res://assets/textures/items/EchoReceiver_Working.png")
const DIALOG_WINDOW_TEXTURE = preload("res://assets/textures/Extra/dialoges/dialog_window_speaks.png")
const MENU_WIND_STREAM = preload("res://assets/sounds/nature/wind.mp3")
const LEAFS_TEXTURE = preload("res://assets/textures/Extra/leafs.png")
const SPRUCE_NEEDLES_TEXTURE = preload("res://assets/textures/Extra/spruceNeedles.png")
const WET_NOISE_TEXTURE = preload("res://assets/textures/Extra/noise/WetNoise.png")
const DIALOG_WINDOW_TEXTURE_DIR = "res://assets/textures/Extra/dialoges"
const DEATH_SCREAMER_TEXTURE = preload("res://assets/textures/Extra/Death.png")
const SPIDER_SCREAM_STREAM_PATH = "res://assets/sounds/Р Р†РІР‚вЂњРІвЂћСћР В±РІР‚СњРІР‚СљР Р†Р’В¦РЎв„ўР С”Р’В§РІР‚вЂњР Р†РІР‚вЂњРЎСљ  Р В°РЎВР’ВР Р†РІР‚вЂњРЎв„ў.mp3"
const ECHO_RECEIVER_START_STREAM = preload("res://assets/sounds/EchoReceiver/EchoReceiverStart.mp3")
const ECHO_RECEIVER_SIGNAL_STREAM = preload("res://assets/sounds/EchoReceiver/EchoReceiverSignal.mp3")
const ECHO_RECEIVER_NO_SIGNAL_STREAM = preload("res://assets/sounds/EchoReceiver/EchoReceiverNoSignal.mp3")
const DEATH_SCREAMER_FRAME_SIZE = Vector2i(1672, 941)
const DEATH_SCREAMER_FRAME_COUNT = 3
const INSPECT_DIALOG_DURATION = 3.6
const INSPECT_DIALOG_ZOOM = Vector2(1.28, 1.28)
const DIALOG_FONT_NAMES = ["Georgia", "Palatino Linotype", "Times New Roman"]
const DIALOG_SPEAK_STREAM_PATH = "res://assets/sounds/speak.mp3"
const SETTINGS_CONFIG_PATH = "user://settings.cfg"
const STORY_SAVE_PATH = "user://story_save.dat"
const TARGET_MIN_FPS = 60.0
const PERF_GUARD_LOW_FPS = 57.0
const PERF_GUARD_CRITICAL_FPS = 50.0
const PERF_GUARD_RECOVER_FPS = 63.0
const MENU_BUTTON_SCALE = 0.5
const MENU_BUTTON_HOVER_LIFT = 10.0
const MENU_BUTTON_HOVER_DURATION = 0.18
const PAUSE_AUDIO_FADE_DURATION = 0.32
const WORLD_INTRO_BLACK_HOLD_BEFORE = 1.0
const WORLD_INTRO_TITLE_FADE_IN_DURATION = 0.55
const WORLD_INTRO_TITLE_HOLD_DURATION = 1.5
const WORLD_INTRO_TITLE_FADE_OUT_DURATION = 0.55
const WORLD_INTRO_BLACK_HOLD_AFTER = 1.0
const WORLD_INTRO_BLACK_FADE_OUT_DURATION = 1.0
const WORLD_INTRO_DIALOG_DELAY = 1.0
const WORLD_INTRO_AUDIO_DELAY = 3.0
const STORY_AUTOSAVE_INTERVAL = 5.0
const WORLD_UNITS_PER_GAME_METER = 120.0
const UNDERGROUND_LEVEL_OFFSET = 3200.0
const UNDERGROUND_TRANSITION_SPEED = 2.4
const ECHO_RECEIVER_FRAME_SIZE = Vector2i(220, 424)
const ECHO_RECEIVER_PICKUP_RADIUS = 84.0
const ECHO_RECEIVER_UI_MARGIN = Vector2(18.0, 18.0)
const ECHO_RECEIVER_FRAME_X_OFFSETS = [0.0, 20.0]
const ECHO_RECEIVER_FIRST_FRAME_TICKS = 15.0
const ECHO_RECEIVER_SIGNAL_INTERVAL_MAX = 5.0
const ECHO_RECEIVER_SIGNAL_INTERVAL_STEP = 0.05
const ECHO_RECEIVER_SIGNAL_PITCH_MIN = -4.0
const ECHO_RECEIVER_SIGNAL_PITCH_STEP = 0.03
const ECHO_RECEIVER_SIGNAL_DISTANCE_MAX = 250.0
const ECHO_RECEIVER_SIGNAL_DISTANCE_STEP = 2.5
const ECHO_RECEIVER_SIGNAL_INTERVAL_MIN = 0.2
const ECHO_RECEIVER_START_ANIMATION_SPEED = 2.0
const ECHO_RECEIVER_STORY_START_OFFSET = Vector2(146.0, 28.0)
const GRAPHICS_QUALITY_HIGH = "high"
const GRAPHICS_QUALITY_MEDIUM = "medium"
const GRAPHICS_QUALITY_LOW = "low"
const GRAPHICS_QUALITY_EXTRA_LOW = "extra_low"
const STORY_INTRO_DIALOG_LINES = [
	"Р В РЎСљР В Р’В°Р В РўвЂР В РЎвЂў Р В РЎвЂР В РўвЂР РЋРІР‚С™Р В РЎвЂ. Р В РЎСџР В РЎвЂўР В РЎвЂќР В Р’В° Р В Р’В»Р В Р’ВµР РЋР С“ Р РЋР С“Р В Р вЂ¦Р В РЎвЂўР В Р вЂ Р В Р’В° Р В Р вЂ¦Р В Р’Вµ Р В РЎвЂ”Р В Р’ВµР РЋР вЂљР В Р’ВµР В РўвЂР РЋРЎвЂњР В РЎВР В Р’В°Р В Р’В» Р В РЎВР В Р’ВµР В Р вЂ¦Р РЋР РЏ Р В РЎвЂўР РЋРІР‚С™Р В РЎвЂ”Р РЋРЎвЂњР РЋР С“Р В РЎвЂќР В Р’В°Р РЋРІР‚С™Р РЋР Р‰.",
	"Р В РЎС›Р В РЎвЂР РЋРІР‚В¦Р В РЎвЂў... Р РЋР С“Р В Р’В»Р В РЎвЂР РЋРІвЂљВ¬Р В РЎвЂќР В РЎвЂўР В РЎВ Р РЋРІР‚С™Р В РЎвЂР РЋРІР‚В¦Р В РЎвЂў. Р В РІР‚вЂќР В РўвЂР В Р’ВµР РЋР С“Р РЋР Р‰ Р В Р’В»Р РЋРЎвЂњР РЋРІР‚РЋР РЋРІвЂљВ¬Р В Р’Вµ Р В Р вЂ¦Р В Р’Вµ Р В Р’В·Р В Р’В°Р В РўвЂР В Р’ВµР РЋР вЂљР В Р’В¶Р В РЎвЂР В Р вЂ Р В Р’В°Р РЋРІР‚С™Р РЋР Р‰Р РЋР С“Р РЋР РЏ.",
	"Р В РІР‚в„ўР В РЎвЂўР В Р’В·Р В РўвЂР РЋРЎвЂњР РЋРІР‚В¦ Р РЋРІР‚С™Р РЋР РЏР В Р’В¶Р РЋРІР‚ВР В Р’В»Р РЋРІР‚в„–Р В РІвЂћвЂ“. Р В РІР‚ВР РЋРЎвЂњР В РўвЂР РЋРІР‚С™Р В РЎвЂў Р В РЎВР В Р’ВµР РЋР С“Р РЋРІР‚С™Р В РЎвЂў Р РЋРЎвЂњР В Р’В¶Р В Р’Вµ Р В Р’В·Р В Р вЂ¦Р В Р’В°Р В Р’ВµР РЋРІР‚С™, Р РЋРІР‚РЋР В Р’ВµР В РЎВ Р В Р вЂ Р РЋР С“Р РЋРІР‚В Р В Р’В·Р В Р’В°Р В РЎвЂќР В РЎвЂўР В Р вЂ¦Р РЋРІР‚РЋР В РЎвЂР РЋРІР‚С™Р РЋР С“Р РЋР РЏ.",
	"Р В РІР‚СћР РЋР С“Р В Р’В»Р В РЎвЂ Р В Р вЂ¦Р В Р’Вµ Р РЋР С“Р В РЎВР В РЎвЂўР РЋРІР‚С™Р РЋР вЂљР В Р’ВµР РЋРІР‚С™Р РЋР Р‰ Р В РЎвЂ”Р В РЎвЂў Р РЋР С“Р РЋРІР‚С™Р В РЎвЂўР РЋР вЂљР В РЎвЂўР В Р вЂ¦Р В Р’В°Р В РЎВ, Р В РЎВР В РЎвЂўР В Р’В¶Р В Р’ВµР РЋРІР‚С™, Р РЋР С“Р РЋРІР‚С™Р В Р’В°Р В Р вЂ¦Р В Р’ВµР РЋРІР‚С™ Р РЋРІР‚РЋР РЋРЎвЂњР РЋРІР‚С™Р РЋР Р‰ Р В Р’В»Р В Р’ВµР В РЎвЂ“Р РЋРІР‚РЋР В Р’Вµ.",
	"Р В РІР‚С”Р В Р’В°Р В РўвЂР В Р вЂ¦Р В РЎвЂў. Р В РЎСџР РЋР вЂљР В РЎвЂўР РЋР С“Р РЋРІР‚С™Р В РЎвЂў Р В Р’ВµР РЋРІР‚В°Р РЋРІР‚В Р В РЎвЂўР В РўвЂР В РЎвЂР В Р вЂ¦ Р РЋРІвЂљВ¬Р В Р’В°Р В РЎвЂ“. Р В РЎСџР В РЎвЂўР РЋРІР‚С™Р В РЎвЂўР В РЎВ Р В Р’ВµР РЋРІР‚В°Р РЋРІР‚В Р В РЎвЂўР В РўвЂР В РЎвЂР В Р вЂ¦."
]
const STORY_INTRO_DIALOG_LINES_CLEAN = [
	"My head is ringing. I need to focus and figure out where I am.",
	"Easy. Look around first, move second.",
	"This forest feels wrong from the first second. Stay in control.",
	"The air is heavy. If there is a way out, I will find it.",
	"Panic is useless. One step at a time."
]
const ECHO_RECEIVER_NO_SIGNAL_SHAKE = 15.6
const ECHO_RECEIVER_LIE_SHADOW_OFFSET = Vector2(14.0, 16.0)
const ECHO_RECEIVER_LIE_SHADOW_SCALE = Vector2(1.05, 0.9)
const ECHO_RECEIVER_LIE_SHADOW_ALPHA = 0.34
const TREE_LIGHT_SHADER = preload("res://shaders/tree_side_light.gdshader")
const LEAF_LIGHT_SHADER = preload("res://shaders/leaf_overlay_light.gdshader")
const WARMUP_TEXTURE_PATHS = [
	"res://assets/textures/ground.png",
	"res://assets/textures/ground2.png",
	"res://assets/textures/Attention.png",
	"res://assets/textures/sticks1.png",
	"res://assets/textures/sticks2.png",
	"res://assets/textures/sticks3.png",
	"res://assets/textures/sticks4.png",
	"res://assets/textures/ground3.png",
	"res://assets/textures/cave.png",
	"res://assets/textures/roots.png",
	"res://assets/textures/Cobblestone1.png",
	"res://assets/textures/Cobblestone2.png",
	"res://assets/textures/Cobblestone3.png",
	"res://assets/textures/trees/Namless.png",
	"res://assets/textures/trees/NamlessONE.png",
	"res://assets/textures/trees/NamlessTWO.png",
	"res://assets/textures/trees/DeadNamless.png",
	"res://assets/textures/trees/DeadNamlessONE.png",
	"res://assets/textures/trees/DeadNamlessTWO.png",
	"res://assets/textures/players/player.png",
	"res://assets/textures/players/player2.png",
	"res://assets/textures/players/player3.png",
	"res://assets/textures/Extra/leafs.png",
	"res://assets/textures/Extra/spruceNeedles.png",
	"res://assets/textures/Extra/Death.png",
	"res://assets/textures/Extra/dialoges/Р В Р вЂ Р Р†Р вЂљРІР‚СљР Р†РІР‚С™Р’В¬Р В Р вЂ Р Р†Р вЂљРІР‚СљР Р†РІР‚С™Р’В¬Р В Р вЂ Р Р†Р вЂљРІР‚СљР Р†РІР‚С™Р’В¬Р В Р вЂ Р Р†Р вЂљРІР‚СљР Р†РІР‚С™Р’В¬ speaks.png",
	"res://assets/textures/UI/Menu.png",
	"res://assets/textures/Р СљР’В·cР СљР’В·aР СљР’В·tР СљР’В·tР СљР’В·aР СљР’В·iР СљР’В·lР СљР’В·.png"
]

var world = null
var local_player = null
var remote_players = {}
var ambience = null
var footsteps = null
var stress_controller = null
var multiplayer_session = null
var performance_probe = null
var fade_layer = null
var fade_rect = null
var leaf_overlay = null
var spruce_overlay = null
var leaf_overlay_two = null
var rain_overlay = null
var wet_overlay_rect = null
var vignette_rect = null
var underground_dark_rect = null
var underground_cover_rect = null
var intro_title_rect = null
var echo_receiver_ui_rect = null
var echo_receiver_ui_overlay_rect = null
var echo_receiver_lie_sprite = null
var echo_receiver_lie_shadow_sprite = null
var death_screamer_rect = null
var death_screamer_frames = []
var death_scream_player = null
var dialog_panel = null
var dialog_label = null
var dialog_timer = 0.0
var dialog_zoom_active = false
var dialog_full_text = ""
var dialog_type_timer = 0.0
var dialog_type_index = 0
var dialog_speak_player = null
var console_panel = null
var console_input = null
var console_status_label = null
var status_label = null
var radiation_marker_panel = null
var radiation_marker_label = null
var radiation_marker_visible = false
var stone_biome_marker_panel = null
var stone_biome_marker_label = null
var stone_biome_marker_visible = false
var loading_panel = null
var loading_label = null
var loading_progress = null
var chat_panel = null
var chat_log = null
var chat_input = null
var chat_messages = []
var menu_layer = null
var menu_root = null
var menu_stack = null
var menu_buttons_panel = null
var story_button = null
var story_panel = null
var story_new_button = null
var story_continue_button = null
var host_button = null
var join_button = null
var settings_button = null
var exit_button = null
var menu_detail_panel = null
var menu_status_label = null
var menu_current_panel = null
var host_panel = null
var host_port_input = null
var join_panel = null
var join_address_input = null
var settings_panel = null
var menu_music_player = null
var menu_event_player = null
var menu_event_timer = null
var pause_menu_root = null
var pause_resume_button = null
var pause_main_menu_button = null
var echo_receiver_start_player = null
var echo_receiver_signal_player = null
var menu_audio_unlocked = false
var audio_unlocked = false
var vignette_strength = 0.72
var wet_overlay_alpha = 0.0
var local_player_slot = 1
var local_player_dead = false
var screamer_shake_strength = 0.0
var camera_floor_offset = Vector2.ZERO
var camera_shake_offset = Vector2.ZERO
var underground_transition_target = 0.0
var underground_transition_value = 0.0
var cave_transition_overlap = false
var underground_transition_mode = ""
var underground_transition_timer = 0.0
var underground_transition_duration = 1.1
var underground_transition_start_position = Vector2.ZERO
var underground_transition_end_position = Vector2.ZERO
var settings_data = {
	"screamers_enabled": true,
	"effect_opacity_scale": 1.0,
	"sound_volume": 1.0,
	"music_volume": 1.0,
	"graphics_quality": GRAPHICS_QUALITY_HIGH
}
var gameplay_active = false
var join_pending = false
var pause_active = false
var pause_audio_mix = 1.0
var pause_audio_tween = null
var dedicated_host_mode = false
var perf_guard_level = 0
var perf_guard_low_timer = 0.0
var perf_guard_recover_timer = 0.0
var gameplay_intro_running = false
var gameplay_intro_show_title = true
var gameplay_intro_show_story_dialog = true
var gameplay_intro_token = 0
var gameplay_audio_restore_token = 0
var gameplay_audio_restore_blocked = false
var story_mode_active = false
var story_save_available = false
var story_save_data = {}
var story_autosave_timer = 0.0
var story_save_suspended = false
var startup_dialog_lock_active = false
var echo_receiver_carried = false
var echo_receiver_signal_timer = 0.0
var echo_receiver_anim_timer = 0.0
var echo_receiver_anim_frame = 0
var echo_receiver_drop_active = false
var echo_receiver_drop_position = Vector2.ZERO


func _ready():
	randomize()
	_build_scene()
	_wire_scene()
	_load_settings()
	_load_story_save_data()
	_build_menu()
	_apply_settings()
	_apply_runtime_performance_profile()
	audio_unlocked = true
	menu_audio_unlocked = true
	_set_gameplay_visible(false)
	_set_loading_state(false)
	call_deferred("_run_initial_boot")


func _build_scene():
	world = WORLD_GENERATOR_SCRIPT.new()
	world.name = "World"
	add_child(world)

	local_player = _create_player(true)
	local_player.name = "LocalPlayer"

	ambience = AMBIENCE_CONTROLLER_SCRIPT.new()
	ambience.name = "Ambience"
	add_child(ambience)

	stress_controller = STRESS_CONTROLLER_SCRIPT.new()
	stress_controller.name = "StressController"
	add_child(stress_controller)

	multiplayer_session = MULTIPLAYER_SESSION_SCRIPT.new()
	multiplayer_session.name = "MultiplayerSession"
	add_child(multiplayer_session)

	performance_probe = PERFORMANCE_PROBE_SCRIPT.new()
	performance_probe.name = "PerformanceProbe"
	add_child(performance_probe)

	fade_layer = CanvasLayer.new()
	fade_layer.name = "Overlay"
	add_child(fade_layer)
	performance_probe.attach_overlay(fade_layer)

	leaf_overlay = TREE_LEAF_EFFECT_SCRIPT.new()
	leaf_overlay.name = "LeafOverlay"
	leaf_overlay.configure(LEAFS_TEXTURE, "get_tree_zero_cover_factor", Color(0.9, 0.97, 0.88, 0.0))
	leaf_overlay.z_index = 0
	fade_layer.add_child(leaf_overlay)

	spruce_overlay = TREE_LEAF_EFFECT_SCRIPT.new()
	spruce_overlay.name = "SpruceOverlay"
	spruce_overlay.configure(SPRUCE_NEEDLES_TEXTURE, "get_tree_one_cover_factor", Color(0.82, 0.92, 0.84, 0.0))
	spruce_overlay.z_index = 0
	fade_layer.add_child(spruce_overlay)

	leaf_overlay_two = TREE_LEAF_EFFECT_SCRIPT.new()
	leaf_overlay_two.name = "LeafOverlayTwo"
	leaf_overlay_two.configure(LEAFS_TEXTURE, "get_tree_two_cover_factor", Color(0.84, 0.94, 0.86, 0.0))
	leaf_overlay_two.z_index = 0
	fade_layer.add_child(leaf_overlay_two)

	rain_overlay = RAIN_OVERLAY_SCRIPT.new()
	rain_overlay.name = "RainOverlay"
	rain_overlay.z_index = 0
	fade_layer.add_child(rain_overlay)

	wet_overlay_rect = ColorRect.new()
	wet_overlay_rect.name = "WetOverlay"
	wet_overlay_rect.color = Color.WHITE
	wet_overlay_rect.anchor_right = 1.0
	wet_overlay_rect.anchor_bottom = 1.0
	wet_overlay_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wet_overlay_rect.z_index = 1
	var wet_material = ShaderMaterial.new()
	wet_material.shader = WET_OVERLAY_SHADER
	wet_material.set_shader_parameter("wet_noise", WET_NOISE_TEXTURE)
	wet_material.set_shader_parameter("intensity", 0.0)
	wet_material.set_shader_parameter("opacity_scale", 0.0)
	wet_overlay_rect.material = wet_material
	fade_layer.add_child(wet_overlay_rect)

	vignette_rect = ColorRect.new()
	vignette_rect.name = "VignetteRect"
	vignette_rect.color = Color.WHITE
	vignette_rect.anchor_right = 1.0
	vignette_rect.anchor_bottom = 1.0
	vignette_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette_rect.z_index = 2
	var vignette_material = ShaderMaterial.new()
	vignette_material.shader = VIGNETTE_SHADER
	vignette_material.set_shader_parameter("strength", vignette_strength)
	vignette_rect.material = vignette_material
	fade_layer.add_child(vignette_rect)

	underground_dark_rect = ColorRect.new()
	underground_dark_rect.name = "UndergroundDarkRect"
	underground_dark_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	underground_dark_rect.anchor_right = 1.0
	underground_dark_rect.anchor_bottom = 1.0
	underground_dark_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	underground_dark_rect.z_index = 3
	fade_layer.add_child(underground_dark_rect)

	underground_cover_rect = ColorRect.new()
	underground_cover_rect.name = "UndergroundCoverRect"
	underground_cover_rect.color = Color(0.02, 0.02, 0.02, 0.0)
	underground_cover_rect.anchor_right = 1.0
	underground_cover_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	underground_cover_rect.z_index = 3
	underground_cover_rect.offset_bottom = 0.0
	fade_layer.add_child(underground_cover_rect)

	_build_death_screamer()

	fade_rect = ColorRect.new()
	fade_rect.name = "FadeRect"
	fade_rect.color = Color.BLACK
	fade_rect.anchor_right = 1.0
	fade_rect.anchor_bottom = 1.0
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.z_index = 4
	fade_layer.add_child(fade_rect)
	_build_intro_title_overlay()
	_build_echo_receiver_ui()

	_build_loading_overlay()
	_build_console()
	_build_status_label()
	_build_radiation_marker()
	_build_stone_biome_marker()
	_build_chat()
	_build_dialog()
	_build_pause_menu()
	_build_echo_receiver_audio()


func _create_player(is_local):
	var player = PLAYER_CONTROLLER_SCRIPT.new()
	player.set_locally_controlled(is_local)
	player.set_avatar_slot(local_player_slot if is_local else 1)
	player.set_profiler(performance_probe)

	if is_local:
		var camera = Camera2D.new()
		camera.name = "Camera2D"
		camera.enabled = true
		camera.ignore_rotation = false
		camera.position_smoothing_enabled = true
		camera.position_smoothing_speed = 4.0
		player.add_child(camera)

		footsteps = FOOTSTEP_AUDIO_CONTROLLER_SCRIPT.new()
		footsteps.name = "Footsteps"
		player.add_child(footsteps)

	return player


func _build_console():
	console_panel = PanelContainer.new()
	console_panel.name = "ConsolePanel"
	console_panel.visible = false
	console_panel.offset_left = 18.0
	console_panel.offset_top = 18.0
	console_panel.offset_right = 430.0
	console_panel.offset_bottom = 74.0
	console_panel.z_index = 4
	console_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	fade_layer.add_child(console_panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	console_panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	margin.add_child(vbox)

	console_input = LineEdit.new()
	console_input.name = "ConsoleInput"
	console_input.placeholder_text = "/host 7000"
	console_input.clear_button_enabled = true
	console_input.text_submitted.connect(_on_console_text_submitted)
	vbox.add_child(console_input)

	console_status_label = Label.new()
	console_status_label.visible = false
	console_status_label.modulate = Color(1.0, 0.82, 0.72, 1.0)
	vbox.add_child(console_status_label)


func _build_status_label():
	status_label = Label.new()
	status_label.visible = false
	status_label.offset_left = 18.0
	status_label.offset_top = 18.0
	status_label.offset_right = 520.0
	status_label.offset_bottom = 44.0
	status_label.z_index = 5
	status_label.modulate = Color(1.0, 0.9, 0.8, 1.0)
	fade_layer.add_child(status_label)


func _build_radiation_marker():
	radiation_marker_panel = PanelContainer.new()
	radiation_marker_panel.name = "RadiationMarker"
	radiation_marker_panel.visible = false
	radiation_marker_panel.offset_left = 594.0
	radiation_marker_panel.offset_top = 18.0
	radiation_marker_panel.offset_right = 966.0
	radiation_marker_panel.offset_bottom = 64.0
	radiation_marker_panel.z_index = 5
	radiation_marker_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(radiation_marker_panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 6)
	radiation_marker_panel.add_child(margin)

	radiation_marker_label = Label.new()
	radiation_marker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	radiation_marker_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	radiation_marker_label.add_theme_font_size_override("font_size", 22)
	radiation_marker_label.add_theme_color_override("font_color", Color(0.9, 0.97, 0.76, 1.0))
	margin.add_child(radiation_marker_label)


func _build_stone_biome_marker():
	stone_biome_marker_panel = PanelContainer.new()
	stone_biome_marker_panel.name = "StoneBiomeMarker"
	stone_biome_marker_panel.visible = false
	stone_biome_marker_panel.offset_left = 594.0
	stone_biome_marker_panel.offset_top = 70.0
	stone_biome_marker_panel.offset_right = 966.0
	stone_biome_marker_panel.offset_bottom = 116.0
	stone_biome_marker_panel.z_index = 5
	stone_biome_marker_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(stone_biome_marker_panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 6)
	stone_biome_marker_panel.add_child(margin)

	stone_biome_marker_label = Label.new()
	stone_biome_marker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stone_biome_marker_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stone_biome_marker_label.add_theme_font_size_override("font_size", 22)
	stone_biome_marker_label.add_theme_color_override("font_color", Color(0.82, 0.88, 0.94, 1.0))
	margin.add_child(stone_biome_marker_label)


func _build_chat():
	chat_panel = PanelContainer.new()
	chat_panel.name = "ChatPanel"
	chat_panel.visible = false
	chat_panel.offset_left = 18.0
	chat_panel.offset_top = 640.0
	chat_panel.offset_right = 500.0
	chat_panel.offset_bottom = 882.0
	chat_panel.z_index = 4
	chat_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(chat_panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	chat_panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)

	chat_log = RichTextLabel.new()
	chat_log.scroll_active = false
	chat_log.fit_content = true
	chat_log.bbcode_enabled = false
	chat_log.selection_enabled = false
	chat_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chat_log.custom_minimum_size = Vector2(0, 160)
	vbox.add_child(chat_log)

	chat_input = LineEdit.new()
	chat_input.visible = true
	chat_input.placeholder_text = "chat..."
	chat_input.clear_button_enabled = true
	chat_input.text_submitted.connect(_on_chat_text_submitted)
	vbox.add_child(chat_input)


func _build_loading_overlay():
	loading_panel = PanelContainer.new()
	loading_panel.name = "LoadingPanel"
	loading_panel.visible = false
	loading_panel.anchor_left = 0.5
	loading_panel.anchor_top = 0.5
	loading_panel.anchor_right = 0.5
	loading_panel.anchor_bottom = 0.5
	loading_panel.offset_left = -220.0
	loading_panel.offset_top = -46.0
	loading_panel.offset_right = 220.0
	loading_panel.offset_bottom = 46.0
	loading_panel.z_index = 6
	loading_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(loading_panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 12)
	loading_panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)

	loading_label = Label.new()
	loading_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	loading_label.text = "Preparing world..."
	vbox.add_child(loading_label)

	loading_progress = ProgressBar.new()
	loading_progress.show_percentage = false
	loading_progress.min_value = 0.0
	loading_progress.max_value = 100.0
	loading_progress.value = 0.0
	vbox.add_child(loading_progress)


func _build_intro_title_overlay():
	intro_title_rect = TextureRect.new()
	intro_title_rect.name = "IntroTitle"
	intro_title_rect.visible = false
	intro_title_rect.texture = INTRO_TITLE_TEXTURE
	intro_title_rect.modulate = Color(1.0, 1.0, 1.0, 0.0)
	intro_title_rect.anchor_left = 0.5
	intro_title_rect.anchor_top = 0.5
	intro_title_rect.anchor_right = 0.5
	intro_title_rect.anchor_bottom = 0.5
	intro_title_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_title_rect.z_index = 5
	intro_title_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	intro_title_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var title_size = INTRO_TITLE_TEXTURE.get_size() if INTRO_TITLE_TEXTURE != null else Vector2i(512, 128)
	intro_title_rect.custom_minimum_size = Vector2(title_size)
	intro_title_rect.offset_left = -float(title_size.x) * 0.5
	intro_title_rect.offset_top = -float(title_size.y) * 0.5
	intro_title_rect.offset_right = float(title_size.x) * 0.5
	intro_title_rect.offset_bottom = float(title_size.y) * 0.5
	fade_layer.add_child(intro_title_rect)


func _build_echo_receiver_ui():
	echo_receiver_ui_rect = TextureRect.new()
	echo_receiver_ui_rect.name = "EchoReceiverUI"
	echo_receiver_ui_rect.visible = false
	echo_receiver_ui_rect.anchor_left = 0.0
	echo_receiver_ui_rect.anchor_top = 1.0
	echo_receiver_ui_rect.anchor_right = 0.0
	echo_receiver_ui_rect.anchor_bottom = 1.0
	echo_receiver_ui_rect.offset_left = ECHO_RECEIVER_UI_MARGIN.x
	echo_receiver_ui_rect.offset_top = -ECHO_RECEIVER_FRAME_SIZE.y - ECHO_RECEIVER_UI_MARGIN.y
	echo_receiver_ui_rect.offset_right = ECHO_RECEIVER_UI_MARGIN.x + ECHO_RECEIVER_FRAME_SIZE.x
	echo_receiver_ui_rect.offset_bottom = -ECHO_RECEIVER_UI_MARGIN.y
	echo_receiver_ui_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	echo_receiver_ui_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	echo_receiver_ui_rect.stretch_mode = TextureRect.STRETCH_SCALE
	echo_receiver_ui_rect.z_index = 5
	fade_layer.add_child(echo_receiver_ui_rect)

	echo_receiver_ui_overlay_rect = TextureRect.new()
	echo_receiver_ui_overlay_rect.name = "EchoReceiverUIOverlay"
	echo_receiver_ui_overlay_rect.visible = false
	echo_receiver_ui_overlay_rect.anchor_left = 0.0
	echo_receiver_ui_overlay_rect.anchor_top = 1.0
	echo_receiver_ui_overlay_rect.anchor_right = 0.0
	echo_receiver_ui_overlay_rect.anchor_bottom = 1.0
	echo_receiver_ui_overlay_rect.offset_left = ECHO_RECEIVER_UI_MARGIN.x
	echo_receiver_ui_overlay_rect.offset_top = -ECHO_RECEIVER_FRAME_SIZE.y - ECHO_RECEIVER_UI_MARGIN.y
	echo_receiver_ui_overlay_rect.offset_right = ECHO_RECEIVER_UI_MARGIN.x + ECHO_RECEIVER_FRAME_SIZE.x
	echo_receiver_ui_overlay_rect.offset_bottom = -ECHO_RECEIVER_UI_MARGIN.y
	echo_receiver_ui_overlay_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	echo_receiver_ui_overlay_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	echo_receiver_ui_overlay_rect.stretch_mode = TextureRect.STRETCH_SCALE
	echo_receiver_ui_overlay_rect.z_index = 6
	echo_receiver_ui_overlay_rect.modulate = Color(1.0, 1.0, 1.0, 0.0)
	fade_layer.add_child(echo_receiver_ui_overlay_rect)
	_update_echo_receiver_ui_visual()


func _build_echo_receiver_audio():
	echo_receiver_start_player = AudioStreamPlayer.new()
	echo_receiver_start_player.name = "EchoReceiverStartPlayer"
	echo_receiver_start_player.stream = ECHO_RECEIVER_START_STREAM
	add_child(echo_receiver_start_player)

	echo_receiver_signal_player = AudioStreamPlayer.new()
	echo_receiver_signal_player.name = "EchoReceiverSignalPlayer"
	echo_receiver_signal_player.stream = ECHO_RECEIVER_SIGNAL_STREAM
	add_child(echo_receiver_signal_player)


func _load_dialog_window_texture():
	if DIALOG_WINDOW_TEXTURE != null:
		return DIALOG_WINDOW_TEXTURE
	var dialog_files = DirAccess.get_files_at(DIALOG_WINDOW_TEXTURE_DIR)
	for file_name in dialog_files:
		if file_name.to_lower().ends_with("speaks.png"):
			return load("%s/%s" % [DIALOG_WINDOW_TEXTURE_DIR, file_name])
	return null


func _build_dialog():
	dialog_panel = TextureRect.new()
	dialog_panel.name = "DialogPanel"
	dialog_panel.visible = false
	dialog_panel.texture = _load_dialog_window_texture()
	dialog_panel.offset_left = 488.0
	dialog_panel.offset_top = 728.0
	dialog_panel.offset_right = 1113.0
	dialog_panel.offset_bottom = 860.0
	dialog_panel.z_index = 5
	dialog_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog_panel.stretch_mode = TextureRect.STRETCH_SCALE
	fade_layer.add_child(dialog_panel)

	var margin = MarginContainer.new()
	margin.anchor_right = 1.0
	margin.anchor_bottom = 1.0
	margin.add_theme_constant_override("margin_left", 122)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_right", 42)
	margin.add_theme_constant_override("margin_bottom", 20)
	dialog_panel.add_child(margin)

	dialog_label = Label.new()
	dialog_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialog_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	dialog_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialog_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var dialog_font = SystemFont.new()
	dialog_font.font_names = PackedStringArray(DIALOG_FONT_NAMES)
	dialog_label.add_theme_font_override("font", dialog_font)
	dialog_label.add_theme_font_size_override("font_size", 26)
	dialog_label.add_theme_color_override("font_color", Color(0.15, 0.12, 0.1, 1.0))
	dialog_label.text = ""
	margin.add_child(dialog_label)

	dialog_speak_player = AudioStreamPlayer.new()
	dialog_speak_player.name = "DialogSpeakPlayer"
	dialog_speak_player.stream = _load_dialog_speak_stream()
	add_child(dialog_speak_player)


func _build_pause_menu():
	pause_menu_root = Control.new()
	pause_menu_root.name = "PauseMenu"
	pause_menu_root.visible = false
	pause_menu_root.anchor_right = 1.0
	pause_menu_root.anchor_bottom = 1.0
	pause_menu_root.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_menu_root.z_index = 6
	fade_layer.add_child(pause_menu_root)

	var dim = ColorRect.new()
	dim.anchor_right = 1.0
	dim.anchor_bottom = 1.0
	dim.color = Color(0.01, 0.01, 0.01, 0.62)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_menu_root.add_child(dim)

	var panel = Control.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -306.5
	panel.offset_top = -244.0
	panel.offset_right = 306.5
	panel.offset_bottom = 244.0
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_menu_root.add_child(panel)

	var texture = TextureRect.new()
	texture.texture = PAUSE_MENU_TEXTURE
	texture.anchor_right = 1.0
	texture.anchor_bottom = 1.0
	texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture.stretch_mode = TextureRect.STRETCH_SCALE
	panel.add_child(texture)

	pause_resume_button = _make_pause_action_button(_on_pause_resume_pressed)
	pause_resume_button.position = Vector2(154.0, 222.0)
	pause_resume_button.size = Vector2(304.0, 86.0)
	panel.add_child(pause_resume_button)

	pause_main_menu_button = _make_pause_action_button(_on_pause_main_menu_pressed)
	pause_main_menu_button.position = Vector2(186.0, 332.0)
	pause_main_menu_button.size = Vector2(236.0, 92.0)
	panel.add_child(pause_main_menu_button)


func _build_menu():
	menu_layer = CanvasLayer.new()
	menu_layer.name = "MenuLayer"
	add_child(menu_layer)

	menu_root = Control.new()
	menu_root.name = "MenuRoot"
	menu_root.anchor_right = 1.0
	menu_root.anchor_bottom = 1.0
	menu_layer.add_child(menu_root)

	var background = TextureRect.new()
	background.name = "MenuBackground"
	background.anchor_right = 1.0
	background.anchor_bottom = 1.0
	background.texture = MENU_TEXTURE
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	menu_root.add_child(background)

	var dim = ColorRect.new()
	dim.anchor_right = 1.0
	dim.anchor_bottom = 1.0
	dim.color = Color(0.03, 0.04, 0.04, 0.36)
	menu_root.add_child(dim)

	menu_stack = HBoxContainer.new()
	menu_stack.anchor_right = 1.0
	menu_stack.anchor_bottom = 1.0
	menu_stack.offset_left = 52.0
	menu_stack.offset_top = 52.0
	menu_stack.offset_right = -52.0
	menu_stack.offset_bottom = -52.0
	menu_stack.add_theme_constant_override("separation", 28)
	menu_root.add_child(menu_stack)

	menu_buttons_panel = MarginContainer.new()
	menu_buttons_panel.custom_minimum_size = Vector2(400.0, 0.0)
	menu_stack.add_child(menu_buttons_panel)

	var buttons_canvas = Control.new()
	buttons_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	menu_buttons_panel.add_theme_constant_override("margin_left", 4)
	menu_buttons_panel.add_theme_constant_override("margin_top", 118)
	menu_buttons_panel.add_theme_constant_override("margin_right", 34)
	menu_buttons_panel.add_theme_constant_override("margin_bottom", 28)
	menu_buttons_panel.add_child(buttons_canvas)

	var button_specs = [
		{"texture": MENU_BUTTON_STORY_TEXTURE, "callback": _on_story_mode_pressed},
		{"texture": MENU_BUTTON_HOST_TEXTURE, "callback": _on_host_pressed},
		{"texture": MENU_BUTTON_JOIN_TEXTURE, "callback": _on_join_pressed},
		{"texture": MENU_BUTTON_SETTINGS_TEXTURE, "callback": _on_settings_pressed},
		{"texture": MENU_BUTTON_EXIT_TEXTURE, "callback": _on_exit_pressed}
	]
	var created_buttons = []
	var button_y = 22.0
	var button_area_width = 336.0
	for spec in button_specs:
		var button = _make_menu_texture_button(spec["texture"], spec["callback"])
		var texture_size = spec["texture"].get_size() * MENU_BUTTON_SCALE
		var base_position = Vector2((button_area_width - texture_size.x) * 0.5, button_y)
		button.position = base_position
		button.set_meta("menu_base_position", base_position)
		buttons_canvas.add_child(button)
		_connect_menu_button_hover(button)
		created_buttons.append(button)
		button_y += texture_size.y + 8.0

	story_button = created_buttons[0]
	host_button = created_buttons[1]
	join_button = created_buttons[2]
	settings_button = created_buttons[3]
	exit_button = created_buttons[4]

	menu_status_label = Label.new()
	menu_status_label.position = Vector2(20.0, button_y + 18.0)
	menu_status_label.custom_minimum_size = Vector2(button_area_width - 24.0, 72.0)
	menu_status_label.size = menu_status_label.custom_minimum_size
	menu_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu_status_label.modulate = Color(0.92, 0.86, 0.74, 0.92)
	menu_status_label.text = ""
	buttons_canvas.add_child(menu_status_label)

	menu_detail_panel = Control.new()
	menu_detail_panel.visible = false
	menu_detail_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu_detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	menu_stack.add_child(menu_detail_panel)

	var detail_card = Control.new()
	detail_card.anchor_left = 0.5
	detail_card.anchor_top = 0.5
	detail_card.anchor_right = 0.5
	detail_card.anchor_bottom = 0.5
	detail_card.offset_left = -319.0
	detail_card.offset_top = -253.5
	detail_card.offset_right = 319.0
	detail_card.offset_bottom = 253.5
	menu_detail_panel.add_child(detail_card)

	var detail_background = TextureRect.new()
	detail_background.name = "MenuDetailBackground"
	detail_background.anchor_right = 1.0
	detail_background.anchor_bottom = 1.0
	detail_background.texture = MENU_DETAIL_TEXTURE
	detail_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	detail_background.stretch_mode = TextureRect.STRETCH_SCALE
	detail_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail_card.add_child(detail_background)

	var detail_stack = VBoxContainer.new()
	detail_stack.anchor_right = 1.0
	detail_stack.anchor_bottom = 1.0
	detail_stack.add_theme_constant_override("separation", 16)
	detail_stack.offset_left = 53.0
	detail_stack.offset_top = 47.0
	detail_stack.offset_right = -53.0
	detail_stack.offset_bottom = -40.0
	detail_card.add_child(detail_stack)

	story_panel = _build_story_panel()
	host_panel = _build_host_panel()
	join_panel = _build_join_panel()
	settings_panel = _build_settings_panel()
	detail_stack.add_child(story_panel)
	detail_stack.add_child(host_panel)
	detail_stack.add_child(join_panel)
	detail_stack.add_child(settings_panel)
	_refresh_story_panel_state()
	_show_menu_panel(null)

	menu_music_player = AudioStreamPlayer.new()
	menu_music_player.name = "MenuMusicPlayer"
	menu_music_player.stream = MENU_WIND_STREAM
	add_child(menu_music_player)

	menu_event_player = AudioStreamPlayer.new()
	menu_event_player.name = "MenuEventPlayer"
	menu_event_player.stream = _load_menu_night_stream()
	add_child(menu_event_player)

	menu_event_timer = Timer.new()
	menu_event_timer.one_shot = true
	menu_event_timer.timeout.connect(_on_menu_event_timer_timeout)
	add_child(menu_event_timer)


func _build_story_panel():
	var panel = VBoxContainer.new()
	panel.add_theme_constant_override("separation", 12)

	var title = Label.new()
	title.text = "Story"
	title.add_theme_font_size_override("font_size", 28)
	panel.add_child(title)

	var subtitle = Label.new()
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.text = "Resume the current run or start a new one."
	panel.add_child(subtitle)

	story_new_button = _make_menu_button("Start story", _on_new_story_mode_pressed)
	panel.add_child(story_new_button)

	story_continue_button = _make_menu_button("Continue", _on_continue_story_mode_pressed)
	panel.add_child(story_continue_button)

	return panel


func _build_host_panel():
	var panel = VBoxContainer.new()
	panel.add_theme_constant_override("separation", 12)

	var title = Label.new()
	title.text = "Host"
	title.add_theme_font_size_override("font_size", 28)
	panel.add_child(title)

	var port_label = Label.new()
	port_label.text = "Port"
	panel.add_child(port_label)

	host_port_input = LineEdit.new()
	host_port_input.placeholder_text = "7000"
	host_port_input.text = "7000"
	host_port_input.text_submitted.connect(_on_host_confirm_pressed)
	panel.add_child(host_port_input)

	var start_button = _make_menu_button("Start host", _on_host_confirm_pressed)
	panel.add_child(start_button)
	return panel


func _build_join_panel():
	var panel = VBoxContainer.new()
	panel.add_theme_constant_override("separation", 12)

	var title = Label.new()
	title.text = "Join"
	title.add_theme_font_size_override("font_size", 28)
	panel.add_child(title)

	var address_label = Label.new()
	address_label.text = "IP:Port"
	panel.add_child(address_label)

	join_address_input = LineEdit.new()
	join_address_input.placeholder_text = "127.0.0.1:7000"
	join_address_input.text = "127.0.0.1:7000"
	join_address_input.text_submitted.connect(_on_join_confirm_pressed)
	panel.add_child(join_address_input)

	var join_ip_button = _make_menu_button("Join by IP", _on_join_confirm_pressed)
	panel.add_child(join_ip_button)

	var steam_button = Button.new()
	steam_button.text = "Steam soon"
	steam_button.disabled = true
	panel.add_child(steam_button)
	return panel


func _build_settings_panel():
	var panel = VBoxContainer.new()
	panel.add_theme_constant_override("separation", 14)

	var title = Label.new()
	title.text = "Settings"
	title.add_theme_font_size_override("font_size", 28)
	panel.add_child(title)

	var screamer_toggle = CheckBox.new()
	screamer_toggle.text = "Enable screamers"
	screamer_toggle.button_pressed = bool(settings_data.get("screamers_enabled", true))
	screamer_toggle.toggled.connect(_on_screamers_toggled)
	panel.add_child(screamer_toggle)

	panel.add_child(_make_option_block(
		"Graphics",
		[
			{"label": "High", "value": GRAPHICS_QUALITY_HIGH},
			{"label": "Medium", "value": GRAPHICS_QUALITY_MEDIUM},
			{"label": "Low", "value": GRAPHICS_QUALITY_LOW},
			{"label": "Extra Low", "value": GRAPHICS_QUALITY_EXTRA_LOW}
		],
		String(settings_data.get("graphics_quality", GRAPHICS_QUALITY_HIGH)),
		_on_graphics_quality_changed
	))
	panel.add_child(_make_slider_block("Effect opacity", 0.0, 2.5, 0.05, float(settings_data.get("effect_opacity_scale", 1.0)), _on_effects_slider_changed))
	panel.add_child(_make_slider_block("Sound volume", 0.0, 1.5, 0.05, float(settings_data.get("sound_volume", 1.0)), _on_sound_slider_changed))
	panel.add_child(_make_slider_block("Music volume", 0.0, 1.5, 0.05, float(settings_data.get("music_volume", 1.0)), _on_music_slider_changed))
	return panel


func _make_slider_block(title_text, min_value, max_value, step, initial_value, callback):
	var wrapper = VBoxContainer.new()
	wrapper.add_theme_constant_override("separation", 6)

	var header = Label.new()
	header.text = "%s: %.2f" % [title_text, initial_value]
	wrapper.add_child(header)

	var slider = HSlider.new()
	slider.min_value = min_value
	slider.max_value = max_value
	slider.step = step
	slider.value = initial_value
	slider.value_changed.connect(func(value):
		header.text = "%s: %.2f" % [title_text, value]
		callback.call(value)
	)
	wrapper.add_child(slider)
	return wrapper


func _make_option_block(title_text, options, initial_value, callback):
	var wrapper = VBoxContainer.new()
	wrapper.add_theme_constant_override("separation", 6)

	var header = Label.new()
	header.text = title_text
	wrapper.add_child(header)

	var selector = OptionButton.new()
	var selected_index = 0
	for i in range(options.size()):
		var option = options[i]
		selector.add_item(String(option.get("label", option.get("value", ""))))
		if String(option.get("value", "")) == initial_value:
			selected_index = i
	selector.selected = selected_index
	selector.item_selected.connect(func(index):
		var option = options[index]
		callback.call(String(option.get("value", GRAPHICS_QUALITY_HIGH)))
	)
	wrapper.add_child(selector)
	return wrapper


func _make_menu_button(text, callback):
	var button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0.0, 44.0)
	button.pressed.connect(callback)
	return button


func _make_menu_texture_button(texture, callback):
	var button = TextureButton.new()
	button.texture_normal = texture
	button.texture_hover = texture
	button.texture_pressed = texture
	button.texture_disabled = texture
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	button.custom_minimum_size = texture.get_size() * MENU_BUTTON_SCALE
	button.size = button.custom_minimum_size
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(callback)
	return button


func _make_pause_action_button(callback):
	var button = Button.new()
	button.text = ""
	button.flat = true
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var empty_style = StyleBoxEmpty.new()
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(style_name, empty_style)
	button.pressed.connect(callback)
	return button


func _connect_menu_button_hover(button):
	button.mouse_entered.connect(func():
		_animate_menu_button_hover(button, true)
	)
	button.mouse_exited.connect(func():
		_animate_menu_button_hover(button, false)
	)
	button.focus_entered.connect(func():
		_animate_menu_button_hover(button, true)
	)
	button.focus_exited.connect(func():
		_animate_menu_button_hover(button, false)
	)


func _animate_menu_button_hover(button, hovered):
	if button == null:
		return
	var base_position = button.get_meta("menu_base_position", button.position)
	var tween = button.get_meta("menu_hover_tween", null)
	if tween != null and is_instance_valid(tween):
		tween.kill()
	var hover_offset = -MENU_BUTTON_HOVER_LIFT if hovered else 0.0
	var target_position = base_position + Vector2(0.0, hover_offset)
	tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT if hovered else Tween.EASE_IN_OUT)
	tween.tween_property(button, "position", target_position, MENU_BUTTON_HOVER_DURATION)
	button.set_meta("menu_hover_tween", tween)


func _show_menu_panel(panel):
	menu_current_panel = panel
	if menu_detail_panel != null:
		menu_detail_panel.visible = panel != null
	for candidate in [story_panel, host_panel, join_panel, settings_panel]:
		if candidate != null:
			candidate.visible = candidate == panel


func _toggle_menu_panel(panel):
	if menu_current_panel == panel:
		_show_menu_panel(null)
		_show_menu_status("")
		return
	_show_menu_panel(panel)


func _set_menu_enabled(enabled):
	for button in [story_button, host_button, join_button, settings_button, exit_button]:
		if button != null:
			button.disabled = not enabled
	if story_new_button != null:
		story_new_button.disabled = not enabled
	if story_continue_button != null:
		story_continue_button.disabled = (not enabled) or (not story_save_available)
	if host_port_input != null:
		host_port_input.editable = enabled
	if join_address_input != null:
		join_address_input.editable = enabled


func _show_menu_status(text):
	if menu_status_label != null:
		menu_status_label.text = text


func _set_pause_audio_mix(value):
	pause_audio_mix = clamp(value, 0.0, 1.0)
	if ambience != null:
		ambience.set_pause_mix(pause_audio_mix)
	if footsteps != null:
		footsteps.set_pause_mix(pause_audio_mix)
	if stress_controller != null:
		stress_controller.set_pause_mix(pause_audio_mix)
	if dialog_speak_player != null and dialog_speak_player.stream != null:
		dialog_speak_player.volume_db = lerp(-80.0, _sound_volume_db(-20.0), pause_audio_mix)
	if death_scream_player != null and death_scream_player.stream != null:
		death_scream_player.volume_db = lerp(-80.0, _sound_volume_db(-10.0), pause_audio_mix)


func _animate_pause_audio_mix(target):
	if pause_audio_tween != null and is_instance_valid(pause_audio_tween):
		pause_audio_tween.kill()
	pause_audio_tween = create_tween()
	pause_audio_tween.set_ignore_time_scale(true)
	pause_audio_tween.set_trans(Tween.TRANS_SINE)
	pause_audio_tween.set_ease(Tween.EASE_IN_OUT)
	pause_audio_tween.tween_method(_set_pause_audio_mix, pause_audio_mix, clamp(target, 0.0, 1.0), PAUSE_AUDIO_FADE_DURATION)


func _stop_gameplay_audio():
	if pause_audio_tween != null and is_instance_valid(pause_audio_tween):
		pause_audio_tween.kill()
		pause_audio_tween = null
	_set_pause_audio_mix(1.0)
	if ambience != null:
		ambience.stop_all_audio()
	if footsteps != null:
		footsteps.hard_stop()
	if stress_controller != null:
		stress_controller.set_suspended(true)
		stress_controller.hard_stop_audio()
	if dialog_speak_player != null:
		dialog_speak_player.stop()
	if death_scream_player != null:
		death_scream_player.stop()
	if echo_receiver_start_player != null:
		echo_receiver_start_player.stop()
	if echo_receiver_signal_player != null:
		echo_receiver_signal_player.stop()


func _restore_gameplay_audio():
	_set_pause_audio_mix(1.0)
	if stress_controller != null:
		stress_controller.set_suspended(false)
	if ambience != null:
		ambience.ensure_audio_running()


func _cancel_world_intro_sequence():
	gameplay_intro_token += 1
	gameplay_intro_running = false
	if intro_title_rect != null:
		intro_title_rect.visible = false
		intro_title_rect.modulate.a = 0.0


func _cancel_pending_gameplay_audio_restore():
	gameplay_audio_restore_token += 1
	gameplay_audio_restore_blocked = false


func _start_world_intro_sequence(show_title = true, show_story_dialog = true):
	_cancel_world_intro_sequence()
	_cancel_pending_gameplay_audio_restore()
	gameplay_audio_restore_blocked = true
	gameplay_intro_running = true
	gameplay_intro_show_title = show_title
	gameplay_intro_show_story_dialog = show_story_dialog
	if local_player != null:
		local_player.set_movement_enabled(false)
	if fade_rect != null:
		fade_rect.visible = true
		fade_rect.modulate.a = 1.0
	if intro_title_rect != null:
		intro_title_rect.visible = false
		intro_title_rect.modulate.a = 0.0
	var intro_token = gameplay_intro_token
	call_deferred("_run_world_intro_sequence_async", intro_token)


func _schedule_gameplay_audio_restore():
	gameplay_audio_restore_token += 1
	var restore_token = gameplay_audio_restore_token
	call_deferred("_restore_gameplay_audio_after_delay_async", restore_token)


func _schedule_story_intro_dialog(sequence_token):
	if not story_mode_active:
		return
	call_deferred("_show_story_intro_dialog_async", sequence_token)


func _restore_gameplay_controls_after_intro():
	if local_player == null:
		return
	var movement_enabled = gameplay_active and not dedicated_host_mode and not local_player_dead and not pause_active and not join_pending
	local_player.set_movement_enabled(movement_enabled)


func _run_world_intro_sequence_async(sequence_token):
	await get_tree().create_timer(WORLD_INTRO_BLACK_HOLD_BEFORE).timeout
	if sequence_token != gameplay_intro_token:
		return

	if gameplay_intro_show_title and intro_title_rect != null:
		intro_title_rect.visible = true
		intro_title_rect.modulate.a = 0.0
		var title_fade_in = create_tween()
		title_fade_in.set_ignore_time_scale(true)
		title_fade_in.set_trans(Tween.TRANS_SINE)
		title_fade_in.set_ease(Tween.EASE_OUT)
		title_fade_in.tween_property(intro_title_rect, "modulate:a", 1.0, WORLD_INTRO_TITLE_FADE_IN_DURATION)
		await title_fade_in.finished
	if sequence_token != gameplay_intro_token:
		return

	if gameplay_intro_show_title:
		await get_tree().create_timer(WORLD_INTRO_TITLE_HOLD_DURATION).timeout
		if sequence_token != gameplay_intro_token:
			return

		if intro_title_rect != null:
			var title_fade_out = create_tween()
			title_fade_out.set_ignore_time_scale(true)
			title_fade_out.set_trans(Tween.TRANS_SINE)
			title_fade_out.set_ease(Tween.EASE_IN_OUT)
			title_fade_out.tween_property(intro_title_rect, "modulate:a", 0.0, WORLD_INTRO_TITLE_FADE_OUT_DURATION)
			await title_fade_out.finished
			intro_title_rect.visible = false
	if sequence_token != gameplay_intro_token:
		return

	await get_tree().create_timer(WORLD_INTRO_BLACK_HOLD_AFTER).timeout
	if sequence_token != gameplay_intro_token:
		return

	if fade_rect != null:
		var black_fade_out = create_tween()
		black_fade_out.set_ignore_time_scale(true)
		black_fade_out.set_trans(Tween.TRANS_SINE)
		black_fade_out.set_ease(Tween.EASE_IN_OUT)
		black_fade_out.tween_property(fade_rect, "modulate:a", 0.0, WORLD_INTRO_BLACK_FADE_OUT_DURATION)
		await black_fade_out.finished
	if sequence_token != gameplay_intro_token:
		return

	gameplay_intro_running = false
	_restore_gameplay_controls_after_intro()
	if gameplay_intro_show_story_dialog:
		_schedule_story_intro_dialog(sequence_token)
	_schedule_gameplay_audio_restore()


func _show_story_intro_dialog_async(sequence_token):
	await get_tree().create_timer(WORLD_INTRO_DIALOG_DELAY).timeout
	if sequence_token != gameplay_intro_token:
		return
	if not story_mode_active or not gameplay_active or join_pending or local_player_dead:
		return
	startup_dialog_lock_active = true
	_show_dialog_text(_pick_random_line(STORY_INTRO_DIALOG_LINES_CLEAN), 4.2)


func _restore_gameplay_audio_after_delay_async(restore_token):
	await get_tree().create_timer(WORLD_INTRO_AUDIO_DELAY).timeout
	if restore_token != gameplay_audio_restore_token:
		return
	gameplay_audio_restore_blocked = false
	if audio_unlocked and ambience != null and gameplay_active and not join_pending:
		_restore_gameplay_audio()


func _can_open_pause_menu():
	if not gameplay_active or join_pending:
		return false
	if loading_panel != null and loading_panel.visible:
		return false
	if death_screamer_rect != null and death_screamer_rect.visible:
		return false
	return true


func _set_pause_menu_visible(visible, animate_audio = true):
	if pause_active == visible:
		return
	pause_active = visible
	if visible:
		if animate_audio:
			_animate_pause_audio_mix(0.0)
		else:
			_set_pause_audio_mix(0.0)
	Engine.time_scale = 0.0 if visible else 1.0
	if not visible:
		if animate_audio:
			_animate_pause_audio_mix(1.0)
		else:
			_set_pause_audio_mix(1.0)
	if pause_menu_root != null:
		pause_menu_root.visible = visible
	if local_player != null:
		var movement_enabled = not visible and not dedicated_host_mode and not local_player_dead
		local_player.set_movement_enabled(movement_enabled)
	if visible and pause_resume_button != null:
		pause_resume_button.grab_focus()


func _toggle_pause_menu():
	if not _can_open_pause_menu() and not pause_active:
		return
	_set_pause_menu_visible(not pause_active)


func _return_to_main_menu_from_pause():
	_set_pause_menu_visible(false, false)
	gameplay_active = false
	join_pending = false
	_save_story_progress(true)
	_reset_gameplay_ui_state()
	_stop_gameplay_audio()
	_set_gameplay_visible(false)
	if multiplayer_session != null and multiplayer_session.is_network_active():
		multiplayer_session.handle_console_command("/leave")
	_show_main_menu()


func _show_main_menu():
	_set_pause_menu_visible(false, false)
	story_mode_active = false
	_cancel_world_intro_sequence()
	_cancel_pending_gameplay_audio_restore()
	_reset_echo_receiver_progress()
	_load_story_save_data()
	_stop_gameplay_audio()
	if menu_root != null:
		menu_root.visible = true
	_show_menu_panel(null)
	_show_menu_status("")
	_set_menu_enabled(true)
	_set_loading_state(false)
	_set_gameplay_visible(false)
	join_pending = false
	_start_menu_audio()


func _hide_main_menu():
	if menu_root != null:
		menu_root.visible = false
	_stop_menu_audio()


func _set_gameplay_visible(visible):
	var graphics_quality = _normalize_graphics_quality(settings_data.get("graphics_quality", GRAPHICS_QUALITY_HIGH))
	var extra_low_graphics = graphics_quality == GRAPHICS_QUALITY_EXTRA_LOW
	var no_vignette_graphics = graphics_quality == GRAPHICS_QUALITY_LOW or graphics_quality == GRAPHICS_QUALITY_EXTRA_LOW
	if world != null:
		world.visible = visible
	if local_player != null:
		local_player.visible = visible and not local_player_dead
	if leaf_overlay != null:
		leaf_overlay.visible = visible and not extra_low_graphics
		leaf_overlay.set_process(not extra_low_graphics)
	if spruce_overlay != null:
		spruce_overlay.visible = visible and not extra_low_graphics
		spruce_overlay.set_process(not extra_low_graphics)
	if leaf_overlay_two != null:
		leaf_overlay_two.visible = visible and not extra_low_graphics
		leaf_overlay_two.set_process(not extra_low_graphics)
	if rain_overlay != null:
		rain_overlay.visible = visible
	if wet_overlay_rect != null:
		wet_overlay_rect.visible = visible and not extra_low_graphics
	if vignette_rect != null:
		vignette_rect.visible = visible and not no_vignette_graphics
	if underground_dark_rect != null:
		underground_dark_rect.visible = visible
	if underground_cover_rect != null:
		underground_cover_rect.visible = visible
	if fade_rect != null:
		fade_rect.visible = visible
	if echo_receiver_ui_rect != null:
		echo_receiver_ui_rect.visible = visible and echo_receiver_carried
	if not visible:
		_reset_gameplay_ui_state()


func _start_menu_audio():
	if not menu_audio_unlocked:
		return
	if menu_music_player != null and menu_music_player.stream != null and not menu_music_player.playing:
		menu_music_player.stream = _make_looped_menu_stream(MENU_WIND_STREAM)
		menu_music_player.volume_db = _music_volume_db(-19.0)
		menu_music_player.play()
	if menu_event_timer != null and menu_event_timer.is_stopped():
		menu_event_timer.start(randf_range(15.0, 32.0))


func _stop_menu_audio():
	if menu_music_player != null:
		menu_music_player.stop()
	if menu_event_player != null:
		menu_event_player.stop()
	if menu_event_timer != null:
		menu_event_timer.stop()


func _reset_gameplay_ui_state():
	_cancel_world_intro_sequence()
	_cancel_pending_gameplay_audio_restore()
	_set_pause_menu_visible(false)
	_close_console()
	_close_chat()
	_hide_dialog()
	radiation_marker_visible = false
	if radiation_marker_panel != null:
		radiation_marker_panel.visible = false
	stone_biome_marker_visible = false
	if stone_biome_marker_panel != null:
		stone_biome_marker_panel.visible = false
	if status_label != null:
		status_label.visible = false
	if console_status_label != null:
		console_status_label.visible = false
	if death_screamer_rect != null:
		death_screamer_rect.visible = false
	if echo_receiver_ui_rect != null:
		echo_receiver_ui_rect.visible = false
	_clear_echo_receiver_world_item()
	if fade_rect != null:
		fade_rect.modulate.a = 0.0
	if intro_title_rect != null:
		intro_title_rect.visible = false
		intro_title_rect.modulate.a = 0.0


func _load_menu_night_stream():
	var night_files = DirAccess.get_files_at("res://assets/sounds/night")
	for file_name in night_files:
		if file_name.to_lower().ends_with(".mp3"):
			return load("res://assets/sounds/night/%s" % file_name)
	return null


func _make_looped_menu_stream(stream):
	if stream == null:
		return null
	if stream is AudioStreamMP3:
		var duplicate = stream.duplicate()
		duplicate.loop = true
		return duplicate
	return stream


func _music_volume_db(base_db):
	var music_volume = float(settings_data.get("music_volume", 1.0))
	if music_volume <= 0.001:
		return -80.0
	return base_db + linear_to_db(max(music_volume, 0.001))


func _sound_volume_db(base_db):
	var sound_volume = float(settings_data.get("sound_volume", 1.0))
	if sound_volume <= 0.001:
		return -80.0
	return base_db + linear_to_db(max(sound_volume, 0.001))


func _wire_scene():
	local_player.step_triggered.connect(footsteps.handle_step)
	local_player.movement_state_changed.connect(footsteps.set_player_moving)
	ambience.set_player(local_player)
	stress_controller.set_player(local_player)
	stress_controller.death_triggered.connect(_on_player_death)
	multiplayer_session.setup(self, world, stress_controller)
	world.set_profiler(performance_probe)
	local_player.set_profiler(performance_probe)
	stress_controller.set_profiler(performance_probe)
	if rain_overlay != null:
		rain_overlay.set_profiler(performance_probe)


func _set_loading_state(visible, text = "", progress = 0.0):
	if loading_panel == null:
		return
	loading_panel.visible = visible
	if loading_label != null and not text.is_empty():
		loading_label.text = text
	if loading_progress != null:
		loading_progress.value = clamp(progress, 0.0, 1.0) * 100.0


func _load_settings():
	var config = ConfigFile.new()
	if config.load(SETTINGS_CONFIG_PATH) != OK:
		return
	settings_data["screamers_enabled"] = bool(config.get_value("gameplay", "screamers_enabled", settings_data["screamers_enabled"]))
	settings_data["graphics_quality"] = _normalize_graphics_quality(config.get_value("video", "graphics_quality", settings_data["graphics_quality"]))
	settings_data["effect_opacity_scale"] = float(config.get_value("video", "effect_opacity_scale", settings_data["effect_opacity_scale"]))
	settings_data["sound_volume"] = float(config.get_value("audio", "sound_volume", settings_data["sound_volume"]))
	settings_data["music_volume"] = float(config.get_value("audio", "music_volume", settings_data["music_volume"]))


func _save_settings():
	var config = ConfigFile.new()
	config.set_value("gameplay", "screamers_enabled", bool(settings_data.get("screamers_enabled", true)))
	config.set_value("video", "graphics_quality", _normalize_graphics_quality(settings_data.get("graphics_quality", GRAPHICS_QUALITY_HIGH)))
	config.set_value("video", "effect_opacity_scale", float(settings_data.get("effect_opacity_scale", 1.0)))
	config.set_value("audio", "sound_volume", float(settings_data.get("sound_volume", 1.0)))
	config.set_value("audio", "music_volume", float(settings_data.get("music_volume", 1.0)))
	config.save(SETTINGS_CONFIG_PATH)


func _load_story_save_data():
	story_save_available = false
	story_save_data = {}
	if not FileAccess.file_exists(STORY_SAVE_PATH):
		_refresh_story_panel_state()
		return
	var file = FileAccess.open(STORY_SAVE_PATH, FileAccess.READ)
	if file == null:
		_refresh_story_panel_state()
		return
	var loaded = file.get_var(true)
	if typeof(loaded) == TYPE_DICTIONARY and int(loaded.get("version", 0)) == 1:
		story_save_data = loaded
		story_save_available = true
	_refresh_story_panel_state()


func _refresh_story_panel_state():
	if story_continue_button != null:
		story_continue_button.disabled = not story_save_available
		story_continue_button.visible = story_save_available
	if story_new_button != null:
		story_new_button.text = "New game" if story_save_available else "Start story"


func _clear_story_save_data():
	story_save_available = false
	story_save_data = {}
	if FileAccess.file_exists(STORY_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(STORY_SAVE_PATH))
	_refresh_story_panel_state()


func _build_story_save_data():
	if world == null or local_player == null or stress_controller == null:
		return {}
	return {
		"version": 1,
		"world_state": world.get_network_world_state(),
		"player_state": {
			"position": local_player.global_position,
			"velocity": local_player.velocity,
			"slot": local_player_slot,
			"dead": local_player_dead
		},
		"stress_state": stress_controller.get_story_state(),
		"echo_receiver_state": {
			"carried": echo_receiver_carried,
			"dropped": echo_receiver_drop_active,
			"drop_position": echo_receiver_drop_position
		}
	}


func _save_story_progress(force = false):
	if not story_mode_active or story_save_suspended:
		return
	if not gameplay_active or join_pending or local_player_dead:
		return
	if world == null or local_player == null or stress_controller == null:
		return
	if not force and gameplay_intro_running:
		return
	var data = _build_story_save_data()
	if data.is_empty():
		return
	var file = FileAccess.open(STORY_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_var(data, true)
	story_save_data = data
	story_save_available = true
	story_autosave_timer = 0.0
	_refresh_story_panel_state()


func _apply_story_save_data(save_data):
	if save_data.is_empty():
		return
	var world_state = save_data.get("world_state", {})
	if world_state is Dictionary and not world_state.is_empty():
		world.apply_network_world_state(world_state, false)
	var player_state = save_data.get("player_state", {})
	if player_state is Dictionary and not player_state.is_empty():
		set_local_player_slot(int(player_state.get("slot", 1)))
		set_local_player_dead(bool(player_state.get("dead", false)))
		local_player.global_position = player_state.get("position", world.get_spawn_position_for_slot(local_player_slot))
		local_player.velocity = player_state.get("velocity", Vector2.ZERO)
	if stress_controller != null:
		stress_controller.apply_story_state(save_data.get("stress_state", {}))
	_apply_echo_receiver_state(save_data.get("echo_receiver_state", {}))
	_apply_camera_rotation_state(0.0, true)
	_hide_dialog()


func _reset_echo_receiver_progress():
	echo_receiver_carried = false
	echo_receiver_drop_active = false
	echo_receiver_drop_position = Vector2.ZERO
	echo_receiver_signal_timer = 0.0
	echo_receiver_anim_timer = 0.0
	echo_receiver_anim_frame = 0
	if echo_receiver_start_player != null:
		echo_receiver_start_player.stop()
	if echo_receiver_signal_player != null:
		echo_receiver_signal_player.stop()
	_clear_echo_receiver_world_item()
	_update_echo_receiver_ui_visual()


func _clear_echo_receiver_world_item():
	if echo_receiver_lie_shadow_sprite != null and is_instance_valid(echo_receiver_lie_shadow_sprite):
		echo_receiver_lie_shadow_sprite.queue_free()
	echo_receiver_lie_shadow_sprite = null
	if echo_receiver_lie_sprite != null and is_instance_valid(echo_receiver_lie_sprite):
		echo_receiver_lie_sprite.queue_free()
	echo_receiver_lie_sprite = null


func _spawn_echo_receiver_at(position):
	if world == null or world.get_actor_layer() == null:
		return
	_set_echo_receiver_carried(false)
	_clear_echo_receiver_world_item()
	echo_receiver_drop_active = true
	echo_receiver_drop_position = world.clamp_point_to_walkable_area(position)
	echo_receiver_lie_shadow_sprite = Sprite2D.new()
	echo_receiver_lie_shadow_sprite.name = "EchoReceiverLieShadow"
	echo_receiver_lie_shadow_sprite.texture = ECHO_RECEIVER_LIE_TEXTURE
	echo_receiver_lie_shadow_sprite.centered = true
	echo_receiver_lie_shadow_sprite.position = echo_receiver_drop_position + ECHO_RECEIVER_LIE_SHADOW_OFFSET
	echo_receiver_lie_shadow_sprite.scale = ECHO_RECEIVER_LIE_SHADOW_SCALE
	echo_receiver_lie_shadow_sprite.rotation = randf_range(-0.12, 0.12)
	echo_receiver_lie_shadow_sprite.modulate = Color(0.0, 0.0, 0.0, ECHO_RECEIVER_LIE_SHADOW_ALPHA)
	world.get_actor_layer().add_child(echo_receiver_lie_shadow_sprite)
	world.apply_view_sort_to_node(
		echo_receiver_lie_shadow_sprite,
		echo_receiver_drop_position + ECHO_RECEIVER_LIE_SHADOW_OFFSET,
		-24.0
	)
	echo_receiver_lie_sprite = Sprite2D.new()
	echo_receiver_lie_sprite.name = "EchoReceiverLie"
	echo_receiver_lie_sprite.texture = ECHO_RECEIVER_LIE_TEXTURE
	echo_receiver_lie_sprite.centered = true
	echo_receiver_lie_sprite.position = echo_receiver_drop_position
	echo_receiver_lie_sprite.scale = Vector2.ONE
	echo_receiver_lie_sprite.rotation = echo_receiver_lie_shadow_sprite.rotation
	world.get_actor_layer().add_child(echo_receiver_lie_sprite)
	world.apply_view_sort_to_node(echo_receiver_lie_sprite, echo_receiver_drop_position, -12.0)
	_update_echo_receiver_world_item_visual()


func _update_echo_receiver_world_item_visual():
	if world == null or not echo_receiver_drop_active:
		return
	if echo_receiver_lie_sprite == null or not is_instance_valid(echo_receiver_lie_sprite):
		return
	var graphics_quality = _normalize_graphics_quality(settings_data.get("graphics_quality", GRAPHICS_QUALITY_HIGH))
	var shadow_factor = 1.0
	if world.has_method("_get_ground_prop_shadow_factor_for_external_item"):
		shadow_factor = float(world._get_ground_prop_shadow_factor_for_external_item(echo_receiver_drop_position))
	echo_receiver_lie_sprite.set_meta("light_shadow_factor", shadow_factor)
	echo_receiver_lie_sprite.set_meta("light_flip_x", 1.0)
	if echo_receiver_lie_sprite.material == null and world.has_method("_create_ground_prop_material_for_external_item"):
		echo_receiver_lie_sprite.material = world._create_ground_prop_material_for_external_item(shadow_factor, 1.0)
	if world.has_method("_apply_sun_to_external_ground_prop"):
		world._apply_sun_to_external_ground_prop(echo_receiver_lie_sprite)
	var daylight = 1.0
	if world.has_method("get_daylight_amount"):
		daylight = float(world.get_daylight_amount())
	var sun_direction = Vector2(0.82, -0.58)
	if world.has_method("get_sun_screen_direction"):
		sun_direction = Vector2(world.get_sun_screen_direction())
	var ground_shadow_direction = Vector2(-sun_direction.x, -sun_direction.y).normalized()
	var shadow_offset = ECHO_RECEIVER_LIE_SHADOW_OFFSET + ground_shadow_direction * 10.0
	if echo_receiver_lie_shadow_sprite != null and is_instance_valid(echo_receiver_lie_shadow_sprite):
		echo_receiver_lie_shadow_sprite.visible = (
			graphics_quality != GRAPHICS_QUALITY_LOW
			and graphics_quality != GRAPHICS_QUALITY_EXTRA_LOW
		)
		echo_receiver_lie_shadow_sprite.position = echo_receiver_drop_position + shadow_offset
		echo_receiver_lie_shadow_sprite.rotation = echo_receiver_lie_sprite.rotation
		echo_receiver_lie_shadow_sprite.modulate = Color(
			0.01,
			0.02,
			0.02,
			clamp(lerp(0.46, 0.26, daylight) + (1.0 - shadow_factor) * 0.14, 0.0, 0.72)
		)
		world.apply_view_sort_to_node(
			echo_receiver_lie_shadow_sprite,
			echo_receiver_lie_shadow_sprite.global_position,
			-24.0
		)
	world.apply_view_sort_to_node(echo_receiver_lie_sprite, echo_receiver_drop_position, -12.0)


func _spawn_echo_receiver_near_player():
	if local_player == null or world == null:
		return false
	var drop_position = local_player.global_position + Vector2(48.0, 18.0)
	_spawn_echo_receiver_at(drop_position)
	_save_story_progress(true)
	return true


func _spawn_story_start_echo_receiver():
	if local_player == null or world == null:
		return false
	_spawn_echo_receiver_at(local_player.global_position + ECHO_RECEIVER_STORY_START_OFFSET)
	return true


func _pick_echo_receiver_at(world_position):
	if not echo_receiver_drop_active or echo_receiver_lie_sprite == null or not is_instance_valid(echo_receiver_lie_sprite):
		return {}
	var distance = world_position.distance_to(echo_receiver_lie_sprite.global_position)
	if distance > ECHO_RECEIVER_PICKUP_RADIUS:
		return {}
	return {
		"type": "echo_receiver",
		"position": echo_receiver_lie_sprite.global_position,
		"distance": distance
	}


func _set_echo_receiver_carried(active):
	echo_receiver_carried = active
	echo_receiver_signal_timer = 0.0
	echo_receiver_anim_timer = 0.0
	echo_receiver_anim_frame = 1 if active else 0
	if not active and echo_receiver_signal_player != null:
		echo_receiver_signal_player.stop()
	_update_echo_receiver_ui_visual()


func _pick_up_echo_receiver():
	if not echo_receiver_drop_active:
		return false
	echo_receiver_drop_active = false
	echo_receiver_drop_position = Vector2.ZERO
	_clear_echo_receiver_world_item()
	_set_echo_receiver_carried(true)
	if echo_receiver_signal_player != null:
		echo_receiver_signal_player.stop()
	if echo_receiver_start_player != null:
		echo_receiver_start_player.stop()
		echo_receiver_start_player.play()
	_save_story_progress(true)
	return true


func _drop_echo_receiver():
	if not echo_receiver_carried or local_player == null or world == null:
		return false
	_spawn_echo_receiver_at(local_player.global_position + Vector2(52.0, 24.0))
	_save_story_progress(true)
	return true


func _apply_echo_receiver_state(state):
	_reset_echo_receiver_progress()
	if typeof(state) != TYPE_DICTIONARY or state.is_empty():
		return
	if bool(state.get("carried", false)):
		_set_echo_receiver_carried(true)
		return
	if bool(state.get("dropped", false)):
		_spawn_echo_receiver_at(state.get("drop_position", Vector2.ZERO))


func _get_echo_receiver_forest_distance():
	if world == null or local_player == null:
		return ECHO_RECEIVER_SIGNAL_DISTANCE_MAX * WORLD_UNITS_PER_GAME_METER
	if world.has_method("get_radiation_forest_distance"):
		return float(world.get_radiation_forest_distance(local_player.global_position))
	return float(
		world.get_radiation_zone_hint(local_player.global_position).get(
			"distance",
			ECHO_RECEIVER_SIGNAL_DISTANCE_MAX * WORLD_UNITS_PER_GAME_METER
		)
	)


func _world_units_to_game_meters(distance_units):
	return max(distance_units, 0.0) / WORLD_UNITS_PER_GAME_METER


func _get_echo_receiver_distance_row(distance_to_forest):
	var distance_meters = _world_units_to_game_meters(distance_to_forest)
	if distance_meters <= 99.0:
		return 0
	if distance_meters <= 249.0:
		return 1
	return 2


func _get_echo_receiver_frame_texture(row, column):
	if ECHO_RECEIVER_WORKING_TEXTURE == null:
		return null
	var atlas = AtlasTexture.new()
	atlas.atlas = ECHO_RECEIVER_WORKING_TEXTURE
	atlas.region = Rect2(
		Vector2(float(column * ECHO_RECEIVER_FRAME_SIZE.x), float(row * ECHO_RECEIVER_FRAME_SIZE.y)),
		Vector2(ECHO_RECEIVER_FRAME_SIZE)
	)
	return atlas


func _set_echo_receiver_ui_rect_layout(rect, column):
	if rect == null:
		return
	var frame_offset = ECHO_RECEIVER_FRAME_X_OFFSETS[min(column, ECHO_RECEIVER_FRAME_X_OFFSETS.size() - 1)]
	rect.offset_left = ECHO_RECEIVER_UI_MARGIN.x + frame_offset
	rect.offset_top = -ECHO_RECEIVER_FRAME_SIZE.y - ECHO_RECEIVER_UI_MARGIN.y
	rect.offset_right = ECHO_RECEIVER_UI_MARGIN.x + ECHO_RECEIVER_FRAME_SIZE.x + frame_offset
	rect.offset_bottom = -ECHO_RECEIVER_UI_MARGIN.y


func _update_echo_receiver_ui_layout(column, overlay_column = -1):
	_set_echo_receiver_ui_rect_layout(echo_receiver_ui_rect, column)
	if echo_receiver_ui_overlay_rect != null:
		if overlay_column < 0:
			overlay_column = column
		_set_echo_receiver_ui_rect_layout(echo_receiver_ui_overlay_rect, overlay_column)


func _get_echo_receiver_start_overlay_alpha():
	if echo_receiver_start_player == null or not echo_receiver_start_player.playing or echo_receiver_start_player.stream == null:
		return 0.0
	var duration = echo_receiver_start_player.stream.get_length()
	if duration <= 0.0:
		return 0.0
	var progress = clamp(
		echo_receiver_start_player.get_playback_position() / (duration / ECHO_RECEIVER_START_ANIMATION_SPEED),
		0.0,
		1.0
	)
	if progress <= 0.5:
		return clamp(progress / 0.5, 0.0, 1.0)
	return clamp((1.0 - progress) / 0.5, 0.0, 1.0)


func _update_echo_receiver_ui_visual():
	if echo_receiver_ui_rect == null:
		return
	var ui_visible = gameplay_active and echo_receiver_carried and not join_pending
	echo_receiver_ui_rect.visible = ui_visible
	if echo_receiver_ui_overlay_rect != null:
		echo_receiver_ui_overlay_rect.visible = false
		echo_receiver_ui_overlay_rect.modulate.a = 0.0
	if not ui_visible:
		return
	var row = _get_echo_receiver_distance_row(_get_echo_receiver_forest_distance())
	var start_overlay_alpha = _get_echo_receiver_start_overlay_alpha()
	var base_column = 1 if start_overlay_alpha > 0.0 else echo_receiver_anim_frame
	var overlay_column = 0 if start_overlay_alpha > 0.0 else base_column
	_update_echo_receiver_ui_layout(base_column, overlay_column)
	echo_receiver_ui_rect.texture = _get_echo_receiver_frame_texture(row, base_column)
	if echo_receiver_ui_overlay_rect != null and start_overlay_alpha > 0.0:
		echo_receiver_ui_overlay_rect.texture = _get_echo_receiver_frame_texture(row, 0)
		echo_receiver_ui_overlay_rect.visible = true
		echo_receiver_ui_overlay_rect.modulate.a = start_overlay_alpha


func _get_echo_receiver_signal_interval(distance_to_forest):
	var distance_meters = _world_units_to_game_meters(distance_to_forest)
	var steps = max(ECHO_RECEIVER_SIGNAL_DISTANCE_MAX - distance_meters, 0.0) / ECHO_RECEIVER_SIGNAL_DISTANCE_STEP
	var interval = ECHO_RECEIVER_SIGNAL_INTERVAL_MAX - steps * ECHO_RECEIVER_SIGNAL_INTERVAL_STEP
	return max(interval, ECHO_RECEIVER_SIGNAL_INTERVAL_MIN)


func _get_echo_receiver_signal_pitch_scale(distance_to_forest):
	var distance_meters = _world_units_to_game_meters(distance_to_forest)
	var steps = max(ECHO_RECEIVER_SIGNAL_DISTANCE_MAX - distance_meters, 0.0) / ECHO_RECEIVER_SIGNAL_DISTANCE_STEP
	var semitone_offset = ECHO_RECEIVER_SIGNAL_PITCH_MIN + steps * ECHO_RECEIVER_SIGNAL_PITCH_STEP
	return pow(2.0, semitone_offset / 12.0)


func _play_echo_receiver_signal(distance_to_forest):
	if echo_receiver_signal_player == null:
		return
	echo_receiver_anim_frame = 0
	echo_receiver_anim_timer = ECHO_RECEIVER_FIRST_FRAME_TICKS / TARGET_MIN_FPS
	_update_echo_receiver_ui_visual()
	echo_receiver_signal_player.stop()
	var has_signal = _get_echo_receiver_distance_row(distance_to_forest) < 2
	echo_receiver_signal_player.stream = ECHO_RECEIVER_SIGNAL_STREAM if has_signal else ECHO_RECEIVER_NO_SIGNAL_STREAM
	echo_receiver_signal_player.pitch_scale = _get_echo_receiver_signal_pitch_scale(distance_to_forest)
	echo_receiver_signal_player.play()
	if not has_signal:
		screamer_shake_strength = max(screamer_shake_strength, ECHO_RECEIVER_NO_SIGNAL_SHAKE)
		camera_shake_offset = Vector2(
			randf_range(-ECHO_RECEIVER_NO_SIGNAL_SHAKE, ECHO_RECEIVER_NO_SIGNAL_SHAKE),
			randf_range(-ECHO_RECEIVER_NO_SIGNAL_SHAKE, ECHO_RECEIVER_NO_SIGNAL_SHAKE)
		)
		_apply_camera_offsets()


func _update_echo_receiver(delta):
	if not echo_receiver_carried:
		if echo_receiver_ui_rect != null:
			echo_receiver_ui_rect.visible = false
		return
	if not gameplay_active or join_pending or local_player_dead:
		if echo_receiver_ui_rect != null:
			echo_receiver_ui_rect.visible = false
		return
	echo_receiver_ui_rect.visible = true
	var distance_to_forest = _get_echo_receiver_forest_distance()
	if echo_receiver_anim_frame == 0 and echo_receiver_anim_timer > 0.0:
		echo_receiver_anim_timer = max(echo_receiver_anim_timer - delta, 0.0)
		if echo_receiver_anim_timer <= 0.0:
			echo_receiver_anim_frame = 1
	_update_echo_receiver_ui_visual()
	if echo_receiver_start_player != null and echo_receiver_start_player.playing:
		return
	echo_receiver_signal_timer -= delta
	if echo_receiver_signal_timer <= 0.0:
		_play_echo_receiver_signal(distance_to_forest)
		echo_receiver_signal_timer = _get_echo_receiver_signal_interval(distance_to_forest)


func _apply_settings():
	var sound_volume = float(settings_data.get("sound_volume", 1.0))
	var music_volume = float(settings_data.get("music_volume", 1.0))
	settings_data["graphics_quality"] = _normalize_graphics_quality(settings_data.get("graphics_quality", GRAPHICS_QUALITY_HIGH))
	if ambience != null:
		ambience.set_mix_levels(sound_volume, music_volume)
	if footsteps != null:
		footsteps.set_sound_volume_linear(sound_volume)
	if stress_controller != null:
		stress_controller.set_sound_volume_linear(sound_volume)
	if dialog_speak_player != null:
		dialog_speak_player.volume_db = _sound_volume_db(-20.0)
	if death_scream_player != null:
		death_scream_player.volume_db = _sound_volume_db(-10.0)
	if echo_receiver_start_player != null:
		echo_receiver_start_player.volume_db = _sound_volume_db(-12.0)
	if echo_receiver_signal_player != null:
		echo_receiver_signal_player.volume_db = _sound_volume_db(-8.0)
	if menu_music_player != null:
		menu_music_player.volume_db = _music_volume_db(-19.0)
	if menu_event_player != null:
		menu_event_player.volume_db = _sound_volume_db(-22.0)
	_set_pause_audio_mix(pause_audio_mix)
	_apply_runtime_performance_profile()


func _normalize_graphics_quality(value):
	var normalized = String(value).to_lower()
	match normalized:
		GRAPHICS_QUALITY_MEDIUM:
			return GRAPHICS_QUALITY_MEDIUM
		GRAPHICS_QUALITY_LOW:
			return GRAPHICS_QUALITY_LOW
		GRAPHICS_QUALITY_EXTRA_LOW:
			return GRAPHICS_QUALITY_EXTRA_LOW
		_:
			return GRAPHICS_QUALITY_HIGH


func _unlock_audio_systems():
	if not audio_unlocked:
		audio_unlocked = true
		if ambience != null and gameplay_active and not gameplay_audio_restore_blocked:
			_restore_gameplay_audio()
	if not menu_audio_unlocked:
		menu_audio_unlocked = true
		_start_menu_audio()


func _update_runtime_performance_guard(delta):
	var fps = float(Engine.get_frames_per_second())
	if fps <= 0.0:
		return

	if fps < PERF_GUARD_CRITICAL_FPS:
		perf_guard_low_timer += delta * 2.0
		perf_guard_recover_timer = 0.0
		if perf_guard_low_timer >= 0.7 and perf_guard_level < 2:
			perf_guard_level = 2
			perf_guard_low_timer = 0.0
			_apply_runtime_performance_profile()
	elif fps < PERF_GUARD_LOW_FPS:
		perf_guard_low_timer += delta
		perf_guard_recover_timer = 0.0
		if perf_guard_low_timer >= 1.25 and perf_guard_level < 1:
			perf_guard_level = 1
			perf_guard_low_timer = 0.0
			_apply_runtime_performance_profile()
	else:
		perf_guard_low_timer = max(perf_guard_low_timer - delta * 0.5, 0.0)
		if fps >= PERF_GUARD_RECOVER_FPS:
			perf_guard_recover_timer += delta
			if perf_guard_recover_timer >= 3.5 and perf_guard_level > 0:
				perf_guard_level -= 1
				perf_guard_recover_timer = 0.0
				_apply_runtime_performance_profile()
		else:
			perf_guard_recover_timer = 0.0

	if performance_probe != null:
		performance_probe.set_context("fps", int(round(fps)))
		performance_probe.set_context("fps_guard", perf_guard_level)


func _apply_runtime_performance_profile():
	var leaf_suppression = 0.0
	var rain_density = 1.0
	var rain_interval = 0.0
	var rain_quality = "normal"
	var chunk_budget = 2
	var graphics_quality = _normalize_graphics_quality(settings_data.get("graphics_quality", GRAPHICS_QUALITY_HIGH))
	match perf_guard_level:
		2:
			leaf_suppression = 0.32
			rain_density = 0.42
			rain_interval = 0.05
			chunk_budget = 1
		1:
			leaf_suppression = 0.16
			rain_density = 0.7
			rain_interval = 0.03
			rain_quality = "low"
			chunk_budget = 1
		_:
			leaf_suppression = 0.0
			rain_density = 1.0
			rain_interval = 0.0
			rain_quality = "normal"
			chunk_budget = 2

	match graphics_quality:
		GRAPHICS_QUALITY_MEDIUM:
			leaf_suppression = max(leaf_suppression, 0.18)
			rain_density = min(rain_density, 0.85)
			rain_interval = max(rain_interval, 0.01)
		GRAPHICS_QUALITY_LOW:
			leaf_suppression = max(leaf_suppression, 0.38)
			rain_density = min(rain_density, 0.6)
			rain_interval = max(rain_interval, 0.03)
			rain_quality = "low"
			chunk_budget = min(chunk_budget, 1)
		GRAPHICS_QUALITY_EXTRA_LOW:
			leaf_suppression = 1.0
			rain_density = min(rain_density, 0.55)
			rain_interval = max(rain_interval, 0.08)
			rain_quality = "extra_low"
			chunk_budget = min(chunk_budget, 1)
		_:
			pass

	for overlay in [leaf_overlay, spruce_overlay, leaf_overlay_two]:
		if overlay != null:
			overlay.set_external_suppression(leaf_suppression)
	if rain_overlay != null:
		rain_overlay.set_quality(rain_density, rain_interval, rain_quality)
	if world != null:
		if world.has_method("set_graphics_quality"):
			world.set_graphics_quality(graphics_quality)
		world.set_chunk_load_budget(chunk_budget)
	_set_gameplay_visible(gameplay_active)


func _has_auto_boot_args():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--auto-host="):
			return true
	return false


func _on_story_mode_pressed():
	_load_story_save_data()
	if story_save_available:
		_toggle_menu_panel(story_panel)
	else:
		_start_new_story_mode()


func _on_host_pressed():
	_toggle_menu_panel(host_panel)
	if menu_current_panel == host_panel and host_port_input != null:
		host_port_input.grab_focus()


func _on_join_pressed():
	_toggle_menu_panel(join_panel)
	if menu_current_panel == join_panel and join_address_input != null:
		join_address_input.grab_focus()


func _on_settings_pressed():
	_toggle_menu_panel(settings_panel)


func _on_exit_pressed():
	get_tree().quit()


func _on_pause_resume_pressed():
	_set_pause_menu_visible(false)


func _on_pause_main_menu_pressed():
	_return_to_main_menu_from_pause()


func _on_host_confirm_pressed(_text = ""):
	_start_host_mode()


func _on_join_confirm_pressed(_text = ""):
	_start_join_mode()


func _on_new_story_mode_pressed():
	_start_new_story_mode()


func _on_continue_story_mode_pressed():
	_continue_story_mode()


func _on_screamers_toggled(enabled):
	settings_data["screamers_enabled"] = enabled
	_save_settings()
	_apply_settings()


func _on_graphics_quality_changed(value):
	settings_data["graphics_quality"] = _normalize_graphics_quality(value)
	_save_settings()
	_apply_settings()


func _on_effects_slider_changed(value):
	settings_data["effect_opacity_scale"] = value
	_save_settings()


func _on_sound_slider_changed(value):
	settings_data["sound_volume"] = value
	_save_settings()
	_apply_settings()


func _on_music_slider_changed(value):
	settings_data["music_volume"] = value
	_save_settings()
	_apply_settings()


func _on_menu_event_timer_timeout():
	if menu_root == null or not menu_root.visible:
		return
	if not menu_audio_unlocked or menu_event_player == null or menu_event_player.stream == null:
		return
	menu_event_player.stop()
	menu_event_player.volume_db = _sound_volume_db(randf_range(-22.0, -18.0))
	menu_event_player.play(randf_range(0.0, 1.1))
	menu_event_timer.start(randf_range(20.0, 42.0))


func _ensure_offline_session():
	if multiplayer_session != null and multiplayer_session.is_network_active():
		multiplayer_session.handle_console_command("/leave")


func _prepare_story_mode_start(status_text):
	if gameplay_active:
		return false
	story_mode_active = true
	story_autosave_timer = 0.0
	_set_menu_enabled(false)
	_show_menu_status(status_text)
	_reset_gameplay_ui_state()
	_hide_main_menu()
	_ensure_offline_session()
	return true


func _start_new_story_mode():
	call_deferred("_start_new_story_mode_async")


func _start_new_story_mode_async():
	if not _prepare_story_mode_start("Preparing story mode..."):
		return
	story_save_suspended = false
	_clear_story_save_data()
	_reset_echo_receiver_progress()
	await _generate_world_with_loading()
	gameplay_active = true
	_set_gameplay_visible(true)
	_set_loading_state(false)
	_save_story_progress(true)
	_play_intro_fade(true, true)


func _continue_story_mode():
	call_deferred("_continue_story_mode_async")


func _continue_story_mode_async():
	_load_story_save_data()
	if not story_save_available:
		_start_new_story_mode()
		return
	if not _prepare_story_mode_start("Restoring story..."):
		return
	story_save_suspended = false
	_reset_echo_receiver_progress()
	var save_data = story_save_data.duplicate(true)
	var world_state = save_data.get("world_state", {})
	var seed_value = int(world_state.get("seed", -1))
	await _generate_world_with_loading(seed_value)
	_apply_story_save_data(save_data)
	gameplay_active = true
	_set_gameplay_visible(true)
	_set_loading_state(false)
	_save_story_progress(true)
	_play_intro_fade(false, false)


func _start_host_mode():
	call_deferred("_start_host_mode_async")


func _start_host_mode_async():
	if gameplay_active:
		return
	story_mode_active = false
	_set_menu_enabled(false)
	var port = 7000
	if host_port_input != null and host_port_input.text.is_valid_int():
		port = int(host_port_input.text)
	_show_menu_status("Preparing host...")
	_reset_gameplay_ui_state()
	_reset_echo_receiver_progress()
	_hide_main_menu()
	_ensure_offline_session()
	await _generate_world_with_loading()
	var result = multiplayer_session.handle_console_command("/host %s" % port)
	_show_console_status(result.get("message", ""))
	if not str(result.get("message", "")).begins_with("hosting"):
		_show_main_menu()
		return
	gameplay_active = true
	_set_gameplay_visible(true)
	_set_loading_state(false)
	_play_intro_fade()


func _start_join_mode():
	call_deferred("_start_join_mode_async")


func _start_join_mode_async():
	if gameplay_active:
		return
	story_mode_active = false
	var address = "127.0.0.1:7000"
	if join_address_input != null and not join_address_input.text.strip_edges().is_empty():
		address = join_address_input.text.strip_edges()
	_set_menu_enabled(false)
	_reset_echo_receiver_progress()
	_hide_main_menu()
	_set_loading_state(true, "Connecting to %s..." % address, 0.18)
	join_pending = true
	var result = multiplayer_session.handle_console_command("/join %s" % address)
	_show_console_status(result.get("message", ""))
	if str(result.get("message", "")).begins_with("join failed"):
		join_pending = false
		_show_main_menu()


func _warmup_runtime_resources():
	var warmup_layer = CanvasLayer.new()
	warmup_layer.name = "WarmupLayer"
	add_child(warmup_layer)

	var warmup_root = Control.new()
	warmup_root.anchor_right = 1.0
	warmup_root.anchor_bottom = 1.0
	warmup_root.modulate = Color(1.0, 1.0, 1.0, 0.015)
	warmup_layer.add_child(warmup_root)

	var column_count = 6
	for index in range(WARMUP_TEXTURE_PATHS.size()):
		var warmup_path = WARMUP_TEXTURE_PATHS[index]
		var texture = _load_dialog_window_texture() if warmup_path.contains("/dialoges/") else load(warmup_path)
		if texture is Texture2D:
			var image = texture.get_image()
			if image != null:
				image.get_size()
			var rect = TextureRect.new()
			rect.texture = texture
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rect.position = Vector2(8 + (index % column_count) * 10, 8 + int(index / column_count) * 10)
			rect.custom_minimum_size = Vector2(8.0, 8.0)
			rect.size = Vector2(8.0, 8.0)
			warmup_root.add_child(rect)

	var tree_sprite = Sprite2D.new()
	tree_sprite.texture = load("res://assets/textures/trees/Namless.png")
	tree_sprite.position = Vector2(12.0, 84.0)
	tree_sprite.scale = Vector2.ONE * 0.08
	var tree_material = ShaderMaterial.new()
	tree_material.shader = TREE_LIGHT_SHADER
	tree_material.set_shader_parameter("light_direction", Vector2(0.82, -0.58))
	tree_material.set_shader_parameter("ambient_strength", 0.42)
	tree_material.set_shader_parameter("diffuse_strength", 0.28)
	tree_material.set_shader_parameter("flip_x", 1.0)
	tree_material.set_shader_parameter("shadow_coolness", Color(0.78, 0.88, 0.9, 1.0))
	tree_material.set_shader_parameter("light_warmth", Color(1.05, 0.98, 0.86, 1.0))
	tree_sprite.material = tree_material
	warmup_root.add_child(tree_sprite)

	var leaf_rect = TextureRect.new()
	leaf_rect.texture = LEAFS_TEXTURE
	leaf_rect.position = Vector2(28.0, 84.0)
	leaf_rect.custom_minimum_size = Vector2(12.0, 12.0)
	leaf_rect.size = Vector2(12.0, 12.0)
	var leaf_material = ShaderMaterial.new()
	leaf_material.shader = LEAF_LIGHT_SHADER
	leaf_material.set_shader_parameter("light_factor", 0.56)
	leaf_material.set_shader_parameter("light_direction", Vector2(0.82, -0.58))
	leaf_rect.material = leaf_material
	warmup_root.add_child(leaf_rect)

	var wet_rect = ColorRect.new()
	wet_rect.color = Color.WHITE
	wet_rect.position = Vector2(44.0, 84.0)
	wet_rect.size = Vector2(12.0, 12.0)
	var wet_material = ShaderMaterial.new()
	wet_material.shader = WET_OVERLAY_SHADER
	wet_material.set_shader_parameter("wet_noise", WET_NOISE_TEXTURE)
	wet_material.set_shader_parameter("intensity", 0.35)
	wet_material.set_shader_parameter("opacity_scale", 0.25)
	wet_rect.material = wet_material
	warmup_root.add_child(wet_rect)

	var vignette_warm = ColorRect.new()
	vignette_warm.color = Color.WHITE
	vignette_warm.position = Vector2(60.0, 84.0)
	vignette_warm.size = Vector2(12.0, 12.0)
	var vignette_material = ShaderMaterial.new()
	vignette_material.shader = VIGNETTE_SHADER
	vignette_material.set_shader_parameter("strength", 0.48)
	vignette_warm.material = vignette_material
	warmup_root.add_child(vignette_warm)

	var cattail_probe = CATTAIL_PATCH_WARMUP_SCRIPT.new()
	cattail_probe.position = Vector2(76.0, 84.0)
	cattail_probe.scale = Vector2.ONE * 0.08
	cattail_probe.setup(1)
	warmup_root.add_child(cattail_probe)

	await get_tree().process_frame
	await get_tree().process_frame
	warmup_layer.queue_free()


func _run_initial_boot():
	_set_loading_state(true, "Warming textures and shaders...", 0.02)
	await _warmup_runtime_resources()
	if _has_auto_boot_args():
		_hide_main_menu()
		await _generate_world_with_loading()
		gameplay_active = true
		_set_gameplay_visible(true)
		_handle_command_line_boot()
		_set_loading_state(false)
		_play_intro_fade()
		return
	_set_loading_state(false)
	_show_main_menu()


func _generate_world(seed_value = -1):
	if seed_value == -1:
		seed_value = randi()
	world.generate_world(seed_value)
	_bind_world_after_generation()


func _bind_world_after_generation():
	_apply_settings()
	world.attach_player(local_player)
	local_player.set_world(world)
	local_player.global_position = world.get_spawn_position_for_slot(local_player_slot)
	_reset_underground_state()
	local_player.set_dead(false)
	local_player_dead = false
	ambience.set_world(world)
	stress_controller.set_world(world)
	if world.has_method("set_day_cycle_total_duration") and ambience != null and ambience.has_method("get_music_day_cycle_duration"):
		world.set_day_cycle_total_duration(ambience.get_music_day_cycle_duration())
	leaf_overlay.set_world(world)
	leaf_overlay.set_target(local_player)
	spruce_overlay.set_world(world)
	spruce_overlay.set_target(local_player)
	leaf_overlay_two.set_world(world)
	leaf_overlay_two.set_target(local_player)
	stress_controller.reset_state()
	for peer_id in remote_players.keys():
		var remote = remote_players[peer_id]
		if is_instance_valid(remote):
			world.get_actor_layer().add_child(remote)
	_sync_camera_rotation_state()


func _reset_underground_state():
	camera_floor_offset = Vector2.ZERO
	camera_shake_offset = Vector2.ZERO
	underground_transition_target = 0.0
	underground_transition_value = 0.0
	cave_transition_overlap = false
	underground_transition_mode = ""
	underground_transition_timer = 0.0
	underground_transition_start_position = Vector2.ZERO
	underground_transition_end_position = Vector2.ZERO
	if world != null:
		if world.has_method("set_underground_active"):
			world.set_underground_active(false)
		if world.has_method("set_underground_transition"):
			world.set_underground_transition(0.0)
	if local_player != null and local_player.has_method("set_floor_visual_offset"):
		local_player.set_floor_visual_offset(Vector2.ZERO)
	if underground_dark_rect != null:
		underground_dark_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	if underground_cover_rect != null:
		underground_cover_rect.color = Color(0.02, 0.02, 0.02, 0.0)
		underground_cover_rect.offset_bottom = 0.0
	_apply_camera_offsets()


func _return_player_to_surface_cave_exit():
	if world == null or local_player == null or not world.has_method("get_stone_cave_exit_position"):
		return false
	local_player.global_position = world.get_stone_cave_exit_position()
	local_player.velocity = Vector2.ZERO
	_reset_underground_state()
	return true


func _start_underground_transition(mode):
	if world == null or local_player == null:
		return
	if mode == "enter" and not world.has_method("get_stone_cave_entry_position"):
		return
	underground_transition_mode = mode
	underground_transition_timer = 0.0
	underground_transition_duration = 1.7 if mode == "enter" else 1.35
	underground_transition_start_position = local_player.global_position
	if mode == "enter":
		underground_transition_end_position = world.get_stone_cave_underground_position() if world.has_method("get_stone_cave_underground_position") else world.get_stone_cave_entry_position() + Vector2(0.0, UNDERGROUND_LEVEL_OFFSET)
		if world.has_method("get_underground_walkable_rect"):
			var underground_rect = Rect2(world.get_underground_walkable_rect())
			underground_transition_end_position = Vector2(
				clamp(underground_transition_end_position.x, underground_rect.position.x, underground_rect.end.x),
				clamp(underground_transition_end_position.y, underground_rect.position.y, underground_rect.end.y)
			)
		underground_transition_target = 1.0
	else:
		underground_transition_end_position = world.get_stone_cave_exit_position()
		underground_transition_target = 0.0
	local_player.velocity = Vector2.ZERO
	local_player.set_movement_enabled(false)


func _generate_world_with_loading(seed_value = -1):
	if seed_value == -1:
		seed_value = randi()
	if local_player != null:
		local_player.set_movement_enabled(false)
	_set_loading_state(true, "Preparing world...", 0.04)
	world.begin_world_generation(seed_value)
	await get_tree().process_frame
	while true:
		var step_result = world.continue_world_generation()
		var raw_progress = float(step_result.get("progress", 0.0))
		var display_progress = lerp(0.1, 0.88, raw_progress)
		_set_loading_state(true, "Generating world... %d%%" % int(round(display_progress * 100.0)), display_progress)
		if bool(step_result.get("done", false)):
			break
		await get_tree().process_frame
	_set_loading_state(true, "Spawning player...", 0.94)
	_bind_world_after_generation()
	if local_player != null:
		local_player.set_movement_enabled(false)
	await get_tree().process_frame
	_set_loading_state(true, "Finalizing...", 1.0)
	await get_tree().process_frame


func _play_intro_fade(show_title = true, show_story_dialog = true):
	_start_world_intro_sequence(show_title, show_story_dialog)


func _build_death_screamer():
	death_screamer_frames.clear()
	var death_texture = DEATH_SCREAMER_TEXTURE
	if death_texture == null:
		return
	for frame_index in range(DEATH_SCREAMER_FRAME_COUNT):
		var atlas = AtlasTexture.new()
		atlas.atlas = death_texture
		atlas.region = Rect2(
			Vector2(0.0, float(frame_index * DEATH_SCREAMER_FRAME_SIZE.y)),
			Vector2(DEATH_SCREAMER_FRAME_SIZE)
		)
		death_screamer_frames.append(atlas)

	death_screamer_rect = TextureRect.new()
	death_screamer_rect.name = "DeathScreamer"
	death_screamer_rect.anchor_right = 1.0
	death_screamer_rect.anchor_bottom = 1.0
	death_screamer_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	death_screamer_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	death_screamer_rect.z_index = 3
	death_screamer_rect.visible = false
	if death_screamer_frames.size() > 0:
		death_screamer_rect.texture = death_screamer_frames[0]
	fade_layer.add_child(death_screamer_rect)

	death_scream_player = AudioStreamPlayer.new()
	death_scream_player.name = "DeathScreamPlayer"
	death_scream_player.stream = _load_spider_scream_stream()
	add_child(death_scream_player)


func _load_spider_scream_stream():
	return load(SPIDER_SCREAM_STREAM_PATH)


func _load_dialog_speak_stream():
	return load(DIALOG_SPEAK_STREAM_PATH)


func _process(delta):
	if world == null or local_player == null or vignette_rect == null:
		return
	if not gameplay_active:
		return
	if pause_active:
		return
	_update_underground_transition(delta)
	_update_runtime_performance_guard(delta)
	_update_screamer_shake(delta)
	_update_dialog_state(delta)
	_update_echo_receiver_world_item_visual()
	_update_echo_receiver(delta)
	if story_mode_active and not story_save_suspended and not local_player_dead:
		story_autosave_timer += delta
		if story_autosave_timer >= STORY_AUTOSAVE_INTERVAL:
			_save_story_progress()
	if performance_probe != null:
		performance_probe.set_context("player_pos", local_player.global_position.round())
		performance_probe.set_context("rain", world.get_rain_amount())
		performance_probe.set_context("in_water", world.get_surface_at(local_player.global_position) == "water")
		performance_probe.set_context("near_water", world.is_point_near_water(local_player.global_position, 36.0))
	var process_start_us = Time.get_ticks_usec()
	var extra_low_graphics = _normalize_graphics_quality(settings_data.get("graphics_quality", GRAPHICS_QUALITY_HIGH)) == GRAPHICS_QUALITY_EXTRA_LOW

	var light_start_us = Time.get_ticks_usec()
	var light_factor = world.get_light_factor(local_player.global_position)
	var leaf_factor = 0.0
	var spruce_factor = 0.0
	var leaf_two_factor = 0.0
	if leaf_overlay != null and leaf_overlay.visible:
		leaf_factor = leaf_overlay.get_intensity()
		if leaf_overlay.material is ShaderMaterial:
			leaf_overlay.material.set_shader_parameter("light_direction", world.get_sun_screen_direction())
	if spruce_overlay != null and spruce_overlay.visible:
		spruce_factor = spruce_overlay.get_intensity()
		if spruce_overlay.material is ShaderMaterial:
			spruce_overlay.material.set_shader_parameter("light_direction", world.get_sun_screen_direction())
	if leaf_overlay_two != null and leaf_overlay_two.visible:
		leaf_two_factor = leaf_overlay_two.get_intensity()
		if leaf_overlay_two.material is ShaderMaterial:
			leaf_overlay_two.material.set_shader_parameter("light_direction", world.get_sun_screen_direction())
	if performance_probe != null:
		performance_probe.record_section("main.light_and_cover", float(Time.get_ticks_usec() - light_start_us) / 1000.0)
	var rain_start_us = Time.get_ticks_usec()
	if rain_overlay != null:
		rain_overlay.set_intensity(world.get_rain_amount() * float(settings_data.get("effect_opacity_scale", 1.0)))
	if performance_probe != null:
		performance_probe.record_section("main.rain_overlay", float(Time.get_ticks_usec() - rain_start_us) / 1000.0)
	var wet_start_us = Time.get_ticks_usec()
	if wet_overlay_rect != null and wet_overlay_rect.visible and wet_overlay_rect.material is ShaderMaterial:
		var panic_alpha = 0.0
		var stress_factor = 0.0
		if stress_controller != null:
			panic_alpha = stress_controller.get_panic_overlay_alpha()
			stress_factor = stress_controller.get_high_stress_factor()
		var panic_factor = clamp(max(stress_factor, panic_alpha), 0.0, 1.0)
		var rain_amount = world.get_rain_amount()
		var rain_visual = rain_amount
		var stress_visual = panic_factor
		var overlay_intensity = max(rain_visual, stress_visual)
		var overlay_tint = Color(0.5, 0.66, 0.78, 1.0)
		if stress_visual >= rain_visual:
			overlay_tint = Color(0.88, 0.22, 0.34, 1.0)
		wet_overlay_alpha = max(rain_amount * 0.42, stress_visual) * float(settings_data.get("effect_opacity_scale", 1.0))
		wet_overlay_rect.material.set_shader_parameter("intensity", overlay_intensity)
		wet_overlay_rect.material.set_shader_parameter("wet_tint", overlay_tint)
		wet_overlay_rect.material.set_shader_parameter("opacity_scale", wet_overlay_alpha)
	if performance_probe != null:
		performance_probe.record_section("main.wet_overlay", float(Time.get_ticks_usec() - wet_start_us) / 1000.0)
	var audio_start_us = Time.get_ticks_usec()
	if stress_controller != null:
		stress_controller.set_cover_intensity(max(max(leaf_factor, spruce_factor), leaf_two_factor))
		stress_controller.set_nearby_player_count(_count_nearby_players(100.0))
		var muffle = stress_controller.get_audio_muffle_factor()
		ambience.set_external_muffle(muffle)
		footsteps.set_external_muffle(muffle)
	if performance_probe != null:
		performance_probe.record_section("main.audio_muffle", float(Time.get_ticks_usec() - audio_start_us) / 1000.0)

	var vignette_start_us = Time.get_ticks_usec()
	if not extra_low_graphics and vignette_rect.visible:
		var base_strength = lerp(0.94, 0.16, light_factor)
		var leaf_boost = lerp(1.0, 2.0, clamp(max(max(leaf_factor, spruce_factor), leaf_two_factor), 0.0, 1.0))
		var target_strength = clamp(base_strength * leaf_boost, 0.08, 0.96)
		vignette_strength = lerp(vignette_strength, target_strength, min(delta * 2.2, 1.0))
		vignette_rect.material.set_shader_parameter("strength", vignette_strength)
	if performance_probe != null:
		performance_probe.record_section("main.vignette", float(Time.get_ticks_usec() - vignette_start_us) / 1000.0)
	var ui_start_us = Time.get_ticks_usec()
	if console_status_label != null and console_status_label.visible:
		console_status_label.modulate.a = max(console_status_label.modulate.a - delta * 1.8, 0.0)
		if console_status_label.modulate.a <= 0.02:
			console_status_label.visible = false
	if status_label != null and status_label.visible:
		status_label.modulate.a = max(status_label.modulate.a - delta * 1.8, 0.0)
		if status_label.modulate.a <= 0.02:
			status_label.visible = false
	_update_radiation_marker()
	_update_stone_biome_marker()
	if performance_probe != null:
		performance_probe.record_section("main.ui_fades", float(Time.get_ticks_usec() - ui_start_us) / 1000.0)
		var total_ms = float(Time.get_ticks_usec() - process_start_us) / 1000.0
		performance_probe.add_bucket_ms("process", total_ms)
		performance_probe.record_section("main.process_total", total_ms)


func _update_underground_transition(delta):
	if world == null or local_player == null:
		return
	if underground_transition_mode.is_empty():
		var cave_overlap = false
		if gameplay_active and world.has_method("is_point_near_stone_cave") and not bool(world.is_underground_active()):
			cave_overlap = bool(world.is_point_near_stone_cave(local_player.global_position))
			if cave_overlap and not cave_transition_overlap:
				_start_underground_transition("enter")
		cave_transition_overlap = cave_overlap
		underground_transition_value = 1.0 if bool(world.is_underground_active()) else 0.0
		_update_underground_transition_visuals()
		return

	underground_transition_timer = min(underground_transition_timer + delta, underground_transition_duration)
	var raw_t = underground_transition_timer / max(underground_transition_duration, 0.001)
	local_player.velocity = Vector2.ZERO

	if underground_transition_mode == "enter":
		var switch_t = 0.74
		var surface_entry = world.get_stone_cave_entry_position()
		if raw_t < switch_t:
			var surface_phase = smoothstep(0.0, 1.0, raw_t / switch_t)
			local_player.global_position = underground_transition_start_position.lerp(surface_entry, surface_phase) + Vector2(0.0, lerp(0.0, 58.0, surface_phase))
			if world.has_method("set_underground_active"):
				world.set_underground_active(false)
			underground_transition_value = surface_phase * 0.78
		else:
			var underground_phase = smoothstep(0.0, 1.0, (raw_t - switch_t) / max(1.0 - switch_t, 0.001))
			if world.has_method("set_underground_active"):
				world.set_underground_active(true)
			local_player.global_position = underground_transition_end_position + Vector2(0.0, lerp(-156.0, 0.0, underground_phase))
			underground_transition_value = lerp(0.78, 1.0, underground_phase)
	else:
		var switch_t = 0.58
		if raw_t < switch_t:
			var underground_phase = smoothstep(0.0, 1.0, raw_t / switch_t)
			if world.has_method("set_underground_active"):
				world.set_underground_active(true)
			local_player.global_position = underground_transition_start_position + Vector2(0.0, lerp(0.0, -148.0, underground_phase))
			underground_transition_value = lerp(1.0, 0.8, underground_phase)
		else:
			var surface_phase = smoothstep(0.0, 1.0, (raw_t - switch_t) / max(1.0 - switch_t, 0.001))
			if surface_phase >= 0.12 and world.has_method("set_underground_active"):
				world.set_underground_active(false)
			local_player.global_position = underground_transition_end_position + Vector2(0.0, lerp(62.0, 0.0, surface_phase))
			underground_transition_value = lerp(0.8, 0.0, surface_phase)

	_update_underground_transition_visuals()

	if raw_t >= 1.0:
		if underground_transition_mode == "enter":
			local_player.global_position = underground_transition_end_position
			if world.has_method("set_underground_active"):
				world.set_underground_active(true)
			underground_transition_value = 1.0
		else:
			local_player.global_position = underground_transition_end_position
			if world.has_method("set_underground_active"):
				world.set_underground_active(false)
			underground_transition_value = 0.0
		underground_transition_mode = ""
		cave_transition_overlap = false
		local_player.set_movement_enabled(gameplay_active and not dedicated_host_mode and not local_player_dead and not pause_active and not join_pending)


func _update_underground_transition_visuals():
	var cover_progress = smoothstep(0.04, 0.82, underground_transition_value)
	camera_floor_offset = Vector2.ZERO
	if not underground_transition_mode.is_empty():
		camera_floor_offset = Vector2(0.0, -72.0 * cover_progress)
	if world != null and world.has_method("set_underground_transition"):
		world.set_underground_transition(underground_transition_value)
	if local_player != null and local_player.has_method("set_floor_visual_offset"):
		var visual_y = 0.0
		if underground_transition_mode == "enter":
			visual_y = 18.0 * cover_progress
		elif underground_transition_mode == "exit":
			visual_y = -14.0 * cover_progress
		local_player.set_floor_visual_offset(Vector2(0.0, visual_y))
	if underground_dark_rect != null:
		underground_dark_rect.color = Color(0.0, 0.0, 0.0, underground_transition_value * 0.54)
	if underground_cover_rect != null:
		var viewport_height = get_viewport_rect().size.y
		var settled_cover = 0.26 if world != null and bool(world.is_underground_active()) else 0.0
		var transition_cover = cover_progress * 0.92 if not underground_transition_mode.is_empty() else 0.0
		var cover_amount = max(settled_cover, transition_cover)
		underground_cover_rect.color = Color(0.07, 0.06, 0.05, min(cover_amount * 1.08, 0.96))
		underground_cover_rect.offset_bottom = viewport_height * cover_amount
	_apply_camera_offsets()


func _apply_camera_offsets():
	var camera = local_player.get_node_or_null("Camera2D") if local_player != null else null
	if camera != null:
		camera.offset = camera_floor_offset + camera_shake_offset


func _update_screamer_shake(delta):
	if local_player == null:
		return
	var camera = local_player.get_node_or_null("Camera2D")
	if camera == null:
		return
	if screamer_shake_strength > 0.0:
		screamer_shake_strength = max(0.0, screamer_shake_strength - delta * 24.0)
		camera_shake_offset = Vector2(
			randf_range(-screamer_shake_strength, screamer_shake_strength),
			randf_range(-screamer_shake_strength, screamer_shake_strength)
		)
	else:
		camera_shake_offset = camera_shake_offset.lerp(Vector2.ZERO, min(1.0, delta * 18.0))
	_apply_camera_offsets()


func _update_dialog_state(delta):
	if dialog_timer > 0.0:
		dialog_timer = max(0.0, dialog_timer - delta)
		if dialog_timer <= 0.0:
			_hide_dialog()
	if dialog_full_text.is_empty() or dialog_label == null:
		return
	if dialog_type_index >= dialog_full_text.length():
		return
	var char_step = _get_dialog_char_step()
	dialog_type_timer += delta
	while dialog_type_timer >= char_step and dialog_type_index < dialog_full_text.length():
		dialog_type_timer -= char_step
		dialog_type_index += 1
		dialog_label.text = dialog_full_text.substr(0, dialog_type_index)
		var current_char = dialog_full_text.substr(dialog_type_index - 1, 1)
		if dialog_speak_player != null and not _is_dialog_char_silent(current_char):
			dialog_speak_player.stop()
			dialog_speak_player.play()


func _get_dialog_char_step():
	if dialog_speak_player != null and dialog_speak_player.stream != null:
		var stream_length = dialog_speak_player.stream.get_length()
		if stream_length > 0.0:
			return max(stream_length / 1.75, 0.008)
	return 0.024


func _is_dialog_char_silent(char_value):
	var ch = str(char_value)
	return ch == " " or ch == "." or ch == "," or ch == "!" or ch == "?" or ch == ":" or ch == ";"


func get_local_player():
	return local_player


func get_local_player_slot():
	return local_player_slot


func get_local_player_network_state():
	return local_player.get_network_state()


func is_local_player_dead():
	return local_player_dead


func set_local_player_slot(slot):
	local_player_slot = slot
	if local_player != null:
		local_player.set_avatar_slot(slot)


func set_local_player_dead(value):
	local_player_dead = value
	if local_player != null:
		local_player.set_dead(value)


func respawn_local_player(position):
	set_local_player_dead(false)
	local_player.global_position = position
	local_player.velocity = Vector2.ZERO
	_reset_underground_state()
	stress_controller.reset_after_respawn()
	_restore_gameplay_audio()
	if footsteps != null:
		footsteps.hard_reset()
	_apply_camera_rotation_state(0.0, true)
	_hide_dialog()
	var camera = local_player.get_node_or_null("Camera2D")
	if camera != null:
		camera.zoom = Vector2.ONE


func generate_shared_world(seed_value):
	_generate_world(seed_value)


func apply_network_snapshot(snapshot):
	var should_play_intro = join_pending
	gameplay_active = true
	join_pending = false
	_hide_main_menu()
	_set_gameplay_visible(true)
	_set_loading_state(false)
	var world_state = snapshot.get("world", {})
	var local_peer_id = multiplayer.get_unique_id()
	var players = snapshot.get("players", [])
	var local_state = null
	for state in players:
		if int(state.get("peer_id", 0)) == local_peer_id:
			local_state = state
			break

	if local_state != null:
		set_local_player_slot(int(local_state.get("slot", 1)))

	world.apply_network_world_state(world_state, true)
	world.attach_player(local_player)
	local_player.set_world(world)
	_reset_underground_state()
	ambience.set_world(world)
	stress_controller.set_world(world)
	if world.has_method("set_day_cycle_total_duration") and ambience != null and ambience.has_method("get_music_day_cycle_duration"):
		world.set_day_cycle_total_duration(ambience.get_music_day_cycle_duration())
	leaf_overlay.set_world(world)
	spruce_overlay.set_world(world)
	leaf_overlay_two.set_world(world)
	if should_play_intro:
		if local_player != null:
			local_player.set_movement_enabled(false)
	elif audio_unlocked and ambience != null and not gameplay_audio_restore_blocked:
		_restore_gameplay_audio()
	_sync_camera_rotation_state()
	if local_state != null:
		local_player.global_position = local_state.get("position", world.get_spawn_position_for_slot(local_player_slot))
		local_player.apply_authority_correction(local_player.global_position)
	set_local_player_dead(bool(local_state.get("dead", false)) if local_state != null else false)
	apply_network_player_states(players)
	if should_play_intro:
		_play_intro_fade()


func apply_network_player_states(states):
	var seen = {}
	for state in states:
		var peer_id = int(state.get("peer_id", 0))
		if peer_id == multiplayer.get_unique_id():
			set_local_player_slot(int(state.get("slot", local_player_slot)))
			set_local_player_dead(bool(state.get("dead", false)))
			if multiplayer_session.is_client():
				local_player.apply_authority_correction(state.get("position", local_player.global_position))
			seen[peer_id] = true
			continue

		seen[peer_id] = true
		spawn_or_update_remote_player(peer_id, int(state.get("slot", 1)), state.get("position", Vector2.ZERO), state.get("velocity", Vector2.ZERO), bool(state.get("dead", false)))

	for peer_id in remote_players.keys():
		if not seen.has(peer_id):
			remove_remote_player(peer_id)


func spawn_or_update_remote_player(peer_id, slot, position, velocity, dead):
	if peer_id == multiplayer.get_unique_id():
		return
	var remote = remote_players.get(peer_id, null)
	if remote == null or not is_instance_valid(remote):
		remote = _create_player(false)
		remote.name = "RemotePlayer_%s" % peer_id
		remote_players[peer_id] = remote
		world.get_actor_layer().add_child(remote)
		remote.set_world(world)
		remote.set_view_rotation_angle(0.0)
	remote.set_avatar_slot(slot)
	remote.apply_remote_state(position, velocity, dead)


func remove_remote_player(peer_id):
	var remote = remote_players.get(peer_id, null)
	if remote != null and is_instance_valid(remote):
		remote.queue_free()
	remote_players.erase(peer_id)


func clear_remote_players():
	for peer_id in remote_players.keys():
		remove_remote_player(peer_id)


func set_remote_player_dead(peer_id, value):
	var remote = remote_players.get(peer_id, null)
	if remote != null and is_instance_valid(remote):
		remote.set_dead(value)


func reset_to_offline_mode():
	join_pending = false
	clear_remote_players()
	set_local_player_slot(1)
	set_local_player_dead(false)
	local_player.set_locally_controlled(true)
	local_player.set_world(world)
	world.attach_player(local_player)
	if chat_messages.is_empty():
		_refresh_chat_log()
	if not gameplay_active:
		_show_main_menu()


func show_status(text):
	_show_console_status(text)


func append_chat_message(sender_name, text):
	var line = "[%s] %s" % [sender_name, text]
	chat_messages.append(line)
	while chat_messages.size() > 8:
		chat_messages.remove_at(0)
	_refresh_chat_log()


func enable_dedicated_host_mode(enabled):
	dedicated_host_mode = enabled
	if local_player == null:
		return
	local_player.visible = not enabled
	local_player.set_movement_enabled(not enabled)
	if enabled:
		local_player.global_position = world.get_spawn_position_for_slot(1)
		local_player.velocity = Vector2.ZERO


func _on_player_death():
	_close_console()
	if multiplayer_session != null and multiplayer_session.handle_local_death():
		return
	if story_mode_active:
		story_save_suspended = true
		_clear_story_save_data()
	_reset_echo_receiver_progress()
	var death_mode = ""
	if stress_controller != null:
		death_mode = stress_controller.consume_death_mode()
	if death_mode == "spider":
		if ambience != null:
			ambience.hard_cut_audio()
		if footsteps != null:
			footsteps.hard_stop()
		if stress_controller != null:
			stress_controller.hard_stop_audio()
		_play_spider_screamer_sequence()
		return
	if death_mode == "stress":
		if wet_overlay_rect != null and wet_overlay_rect.material is ShaderMaterial:
			wet_overlay_rect.material.set_shader_parameter("intensity", 1.0)
			wet_overlay_rect.material.set_shader_parameter("wet_tint", Color(0.88, 0.22, 0.34, 1.0))
			wet_overlay_rect.material.set_shader_parameter("opacity_scale", 1.0)
		fade_rect.modulate.a = 0.0
		var stress_tween = create_tween()
		stress_tween.tween_property(fade_rect, "modulate:a", 1.0, 0.12)
		stress_tween.tween_callback(_restart_run)
		return
	var tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 1.0, 1.6)
	tween.tween_callback(_restart_run)


func _play_spider_screamer_sequence():
	if not bool(settings_data.get("screamers_enabled", true)):
		fade_rect.modulate.a = 0.0
		var tween = create_tween()
		tween.tween_property(fade_rect, "modulate:a", 1.0, 0.18)
		tween.tween_callback(_restart_run)
		return
	fade_rect.modulate.a = 0.0
	if death_screamer_rect == null or death_screamer_frames.size() < DEATH_SCREAMER_FRAME_COUNT:
		var spider_tween = create_tween()
		spider_tween.tween_property(fade_rect, "modulate:a", 1.0, 0.05)
		spider_tween.tween_callback(_restart_run)
		return

	death_screamer_rect.visible = true
	death_screamer_rect.modulate = Color(1.0, 1.0, 1.0, 1.0)
	if death_scream_player != null:
		death_scream_player.stop()
		death_scream_player.play()
	for frame_index in range(DEATH_SCREAMER_FRAME_COUNT):
		death_screamer_rect.texture = death_screamer_frames[frame_index]
		screamer_shake_strength = 20.0 - float(frame_index) * 4.0
		await get_tree().create_timer(0.045).timeout
	screamer_shake_strength = 10.0
	fade_rect.modulate.a = 1.0
	death_screamer_rect.visible = false
	await get_tree().create_timer(2.0).timeout
	_restart_run()


func _restart_run():
	call_deferred("_restart_run_async")


func _restart_run_async():
	_close_console()
	if story_save_suspended:
		_reset_echo_receiver_progress()
	await _generate_world_with_loading()
	ambience.set_world(world)
	ambience.set_player(local_player)
	if world.has_method("set_day_cycle_total_duration") and ambience != null and ambience.has_method("get_music_day_cycle_duration"):
		world.set_day_cycle_total_duration(ambience.get_music_day_cycle_duration())
	screamer_shake_strength = 0.0
	var camera = local_player.get_node_or_null("Camera2D") if local_player != null else null
	if camera != null:
		camera_shake_offset = Vector2.ZERO
		camera_floor_offset = Vector2.ZERO
		_apply_camera_offsets()
		camera.zoom = Vector2.ONE
	if death_screamer_rect != null:
		death_screamer_rect.visible = false
	_hide_dialog()
	fade_rect.modulate.a = 1.0
	_set_loading_state(false)
	_play_intro_fade()


func _unhandled_input(event):
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		_unlock_audio_systems()
	elif event is InputEventMouseButton and event.is_pressed():
		_unlock_audio_systems()

	if menu_root != null and menu_root.visible:
		return

	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		if event.keycode == KEY_ESCAPE and pause_active:
			_set_pause_menu_visible(false)
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_SLASH:
			_focus_chat_with_prefix("/")
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			_toggle_chat()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_Q and echo_receiver_carried and (menu_root == null or not menu_root.visible) and not pause_active:
			if _drop_echo_receiver():
				get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ESCAPE and console_panel != null and console_panel.visible:
			_close_console()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ESCAPE and chat_input != null and chat_input.has_focus():
			_close_chat()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ESCAPE and _can_open_pause_menu():
			_toggle_pause_menu()
			get_viewport().set_input_as_handled()
			return
	if (console_panel != null and console_panel.visible) or (chat_input != null and chat_input.has_focus()):
		return
	if join_pending or (loading_panel != null and loading_panel.visible):
		return
	if pause_active:
		return

	if event is InputEventKey:
		if event.is_pressed() and not event.is_echo():
			_unlock_audio_systems()
	elif event is InputEventMouseButton:
		if event.is_pressed():
			_unlock_audio_systems()
			if event.button_index == MOUSE_BUTTON_RIGHT and _handle_echo_receiver_pickup_click():
				get_viewport().set_input_as_handled()
				return
			if event.button_index == MOUSE_BUTTON_LEFT and _handle_world_inspect_click():
				get_viewport().set_input_as_handled()
				return

	if audio_unlocked:
		return


func _toggle_console(prefill_slash = false):
	if console_panel == null or console_input == null:
		return

	console_panel.visible = not console_panel.visible
	if console_panel.visible:
		if prefill_slash and console_input.text.is_empty():
			console_input.text = "/"
			console_input.caret_column = console_input.text.length()
		console_input.grab_focus()
	else:
		console_input.release_focus()


func _close_console():
	if console_panel == null or console_input == null:
		return
	console_panel.visible = false
	console_input.text = ""
	console_input.release_focus()


func _toggle_chat():
	if chat_input == null:
		return
	if chat_input.has_focus():
		_close_chat()
	else:
		chat_panel.visible = true
		chat_input.grab_focus()


func _close_chat():
	if chat_input == null:
		return
	chat_input.text = ""
	chat_input.release_focus()
	if chat_panel != null:
		chat_panel.visible = false


func _handle_world_inspect_click():
	if not gameplay_active or join_pending or (loading_panel != null and loading_panel.visible):
		return false
	if startup_dialog_lock_active:
		return false
	var inspect = _pick_inspectable_at(get_global_mouse_position())
	if inspect.is_empty():
		return false
	_show_dialog_for_inspect(inspect)
	return true


func _handle_echo_receiver_pickup_click():
	if not gameplay_active or join_pending or (loading_panel != null and loading_panel.visible):
		return false
	if echo_receiver_carried:
		return false
	if _pick_echo_receiver_at(get_global_mouse_position()).is_empty():
		return false
	return _pick_up_echo_receiver()


func _pick_inspectable_at(world_position):
	var receiver_pick = _pick_echo_receiver_at(world_position)
	if not receiver_pick.is_empty():
		return receiver_pick
	var stress_pick = stress_controller.get_inspectable_at(world_position) if stress_controller != null else {}
	if not stress_pick.is_empty():
		return stress_pick

	var player_pick = _pick_remote_player_at(world_position)
	if not player_pick.is_empty():
		return player_pick

	var world_pick = world.get_inspectable_at(world_position) if world != null else {}
	if not world_pick.is_empty() and world_pick.get("type", "") != "water":
		return world_pick
	if not world_pick.is_empty():
		return world_pick
	return {}


func _pick_remote_player_at(world_position):
	var best = {}
	var best_score = INF
	for peer_id in remote_players.keys():
		var remote = remote_players[peer_id]
		if remote == null or not is_instance_valid(remote):
			continue
		var score = world_position.distance_to(remote.global_position) / 48.0
		if score <= 1.0 and score < best_score:
			best_score = score
			best = {
				"type": "player",
				"position": remote.global_position,
				"distance": world_position.distance_to(remote.global_position)
			}
	return best


func _count_nearby_players(radius):
	var count = 0
	for peer_id in remote_players.keys():
		var remote = remote_players[peer_id]
		if remote == null or not is_instance_valid(remote):
			continue
		if local_player.global_position.distance_to(remote.global_position) <= radius:
			count += 1
	return count


func _show_dialog_for_inspect(info):
	_show_dialog_text(_build_dialog_text(info), INSPECT_DIALOG_DURATION)


func _show_dialog_text(text, min_duration = INSPECT_DIALOG_DURATION):
	if dialog_panel == null or dialog_label == null:
		return
	if not gameplay_active or join_pending or (loading_panel != null and loading_panel.visible):
		return
	if dialog_speak_player != null:
		dialog_speak_player.stream = _load_dialog_speak_stream()
	dialog_full_text = String(text)
	if dialog_full_text.strip_edges().is_empty():
		return
	dialog_type_index = 0
	dialog_type_timer = 0.0
	dialog_label.text = ""
	dialog_panel.visible = true
	dialog_timer = max(min_duration, float(dialog_full_text.length()) * _get_dialog_char_step() + 1.0)
	_set_dialog_zoom(true)


func _hide_dialog():
	dialog_timer = 0.0
	dialog_full_text = ""
	dialog_type_index = 0
	dialog_type_timer = 0.0
	startup_dialog_lock_active = false
	if dialog_panel != null:
		dialog_panel.visible = false
	_set_dialog_zoom(false)


func _set_dialog_zoom(active):
	dialog_zoom_active = active
	var camera = local_player.get_node_or_null("Camera2D") if local_player != null else null
	if camera == null:
		return
	var target_zoom = INSPECT_DIALOG_ZOOM if active else Vector2.ONE
	var tween = create_tween()
	tween.tween_property(camera, "zoom", target_zoom, 0.22)


func _build_dialog_text(info):
	match String(info.get("type", "")):
		"tree":
			match int(info.get("variant", 0)):
				1:
					return "The bark is cold and wet. Nothing here feels healthy."
				2:
					return _pick_random_line([
						"Too dense. The branches knit together like they are hiding something.",
						"The trunk looks warped, as if it grew under pressure.",
						"These trees feel older than they should."
					])
				_:
					return _pick_random_line([
						"Another tree. Another reason not to stay here long.",
						"Rain, bark, rot. The whole forest smells tired.",
						"It should feel ordinary. It does not."
					])
		"dead_tree":
			match int(info.get("variant", 0)):
				1:
					return _pick_random_line([
						"Dead wood. Dry, hollow, brittle.",
						"This tree did not die naturally. It looks drained.",
						"The trunk is standing, but only barely."
					])
				2:
					return _pick_random_line([
						"Whatever killed this tree left the shape behind.",
						"No leaves, no life, just a black skeleton.",
						"It looks burned from the inside out."
					])
				_:
					return _pick_random_line([
						"A dead tree in a living forest always feels like a warning.",
						"Every branch points nowhere.",
						"I should keep moving."
					])
		"warning_sign":
			return _pick_random_line([
				"A warning sign. Faded, but not old enough to ignore.",
				"Someone wanted people to turn back here.",
				"This sign stayed longer than whoever planted it."
			])
		"water":
			return _pick_random_line([
				"Dark water. Hard to tell how deep it goes.",
				"The surface is calm, but it feels wrong.",
				"Rainwater and mud. I do not want to step into that."
			])
		"radio_water":
			return _pick_random_line([
				"The water has a sick sheen to it.",
				"If this glow is real, I should stay away.",
				"Contaminated. Even the rain cannot wash that clean."
			])
		"player":
			return _pick_random_line([
				"A person. Still moving, still real.",
				"I am not alone out here.",
				"For now, that is either good news or terrible news."
			])
		"silhouette":
			return _pick_random_line([
				"Did something move?",
				"That shape was there a second ago. I think.",
				"I do not trust what I saw."
			])
		"spider":
			return _pick_random_line([
				"No. Absolutely not.",
				"Too many legs. Move.",
				"Run."
			])
		"sticks":
			return _pick_random_line([
				"Broken sticks soaked through with rain.",
				"They snap too loudly underfoot.",
				"Just debris. Still enough to give away my position."
			])
		"echo_receiver":
			return _pick_random_line([
				"An Echo Receiver. If it still works, it can track the radioactive forest.",
				"Old hardware, but maybe still useful.",
				"This might be the only honest thing in this forest."
			])
	return "..."


func _pick_random_line(lines):
	if lines.is_empty():
		return "..."
	return lines[randi() % lines.size()]


func _update_radiation_marker():
	if not radiation_marker_visible or radiation_marker_panel == null or radiation_marker_label == null:
		if radiation_marker_panel != null:
			radiation_marker_panel.visible = false
		return
	if world == null or local_player == null:
		radiation_marker_panel.visible = false
		return
	var info = world.get_radiation_zone_hint(local_player.global_position)
	var center = Vector2(info.get("center", Vector2.ZERO))
	var distance = float(info.get("distance", 0.0))
	if world.has_method("get_radiation_forest_distance"):
		distance = float(world.get_radiation_forest_distance(local_player.global_position))
	var distance_meters = int(round(_world_units_to_game_meters(distance)))
	var arrow = _get_direction_arrow(center - local_player.global_position)
	var inside = world.is_point_in_radiation_zone(local_player.global_position)
	radiation_marker_label.text = "RAD %s %dm" % [arrow, distance_meters]
	if inside:
		radiation_marker_label.text = "RAD inside"
	radiation_marker_panel.visible = true


func _update_stone_biome_marker():
	if not stone_biome_marker_visible or stone_biome_marker_panel == null or stone_biome_marker_label == null:
		if stone_biome_marker_panel != null:
			stone_biome_marker_panel.visible = false
		return
	if world == null or local_player == null or not world.has_method("get_stone_biome_hint"):
		stone_biome_marker_panel.visible = false
		return
	var info = world.get_stone_biome_hint(local_player.global_position)
	var center = Vector2(info.get("center", Vector2.ZERO))
	var distance = float(info.get("distance", 0.0))
	var distance_meters = int(round(_world_units_to_game_meters(distance)))
	var arrow = _get_direction_arrow(center - local_player.global_position)
	var inside = false
	if world.has_method("is_point_in_stone_biome"):
		inside = bool(world.is_point_in_stone_biome(local_player.global_position))
	stone_biome_marker_label.text = "STONE %s %dm" % [arrow, distance_meters]
	if inside:
		stone_biome_marker_label.text = "STONE inside"
	stone_biome_marker_panel.visible = true


func _get_direction_arrow(world_direction):
	if world_direction.length_squared() <= 0.0001:
		return "HERE"
	var camera = local_player.get_node_or_null("Camera2D") if local_player != null else null
	var direction = world_direction.normalized()
	if camera != null:
		direction = direction.rotated(-camera.rotation)
	var angle = direction.angle()
	var sector = int(round(angle / (PI / 4.0)))
	match posmod(sector, 8):
		0:
			return "E"
		1:
			return "SE"
		2:
			return "S"
		3:
			return "SW"
		4:
			return "W"
		5:
			return "NW"
		6:
			return "N"
		_:
			return "NE"


func _focus_chat_with_prefix(prefix):
	if chat_input == null:
		return
	if chat_panel != null:
		chat_panel.visible = true
	chat_input.grab_focus()
	chat_input.text = prefix
	chat_input.caret_column = chat_input.text.length()


func _on_console_text_submitted(text):
	var command_text = text.strip_edges()
	_close_console()
	if command_text.is_empty():
		return

	_execute_console_command(command_text)


func _on_chat_text_submitted(text):
	var message = text.strip_edges()
	_close_chat()
	if message.is_empty():
		return
	if message.begins_with("/"):
		_execute_console_command(message)
		return
	var result = multiplayer_session.send_chat_message(message)
	if not bool(result.get("ok", false)):
		_show_console_status(result.get("message", "offline"))


func _execute_console_command(command_text):
	var trimmed_command = command_text.trim_prefix("/").strip_edges().to_lower()
	if trimmed_command == "admin":
		if stress_controller == null:
			_show_console_status("admin unavailable")
			return
		stress_controller.set_invincible(not stress_controller.is_invincible())
		_show_console_status("admin %s" % ("on" if stress_controller.is_invincible() else "off"))
		return
	if trimmed_command == "rad" or trimmed_command == "radiation":
		radiation_marker_visible = true
		var receiver_state = "missing"
		if echo_receiver_carried:
			receiver_state = "carried"
		elif echo_receiver_drop_active:
			receiver_state = "dropped"
		var forest_distance_value = _get_echo_receiver_forest_distance()
		var forest_distance = int(round(_world_units_to_game_meters(forest_distance_value)))
		var forest_distance_raw = int(round(forest_distance_value))
		var direction_hint = "HERE"
		if world != null and local_player != null:
			var forest_center = Vector2(world.get_radiation_zone_hint(local_player.global_position).get("center", Vector2.ZERO))
			direction_hint = _get_direction_arrow(forest_center - local_player.global_position)
		var distance_row = _get_echo_receiver_distance_row(forest_distance_value) + 1
		var signal_interval = snappedf(_get_echo_receiver_signal_interval(forest_distance_value), 0.01)
		var signal_pitch = snappedf(_get_echo_receiver_signal_pitch_scale(forest_distance_value), 0.01)
		_show_console_status(
			"radio state=%s dir=%s dist=%dm raw=%du row=Y%d interval=%.2fs pitch=%.2f frame=X%d" %
			[receiver_state, direction_hint, forest_distance, forest_distance_raw, distance_row, signal_interval, signal_pitch, echo_receiver_anim_frame + 1]
		)
		return
	if trimmed_command == "stonebiome":
		if world == null or local_player == null or not world.has_method("get_stone_biome_hint"):
			_show_console_status("stone biome unavailable")
			return
		stone_biome_marker_visible = not stone_biome_marker_visible
		if not stone_biome_marker_visible and stone_biome_marker_panel != null:
			stone_biome_marker_panel.visible = false
		_show_console_status("stone biome %s" % ("tracker on" if stone_biome_marker_visible else "tracker off"))
		return
	if trimmed_command == "day":
		if world == null or not world.has_method("force_day_time"):
			_show_console_status("day cycle unavailable")
			return
		world.force_day_time()
		_show_console_status("time set: day")
		return
	if trimmed_command == "night":
		if world == null or not world.has_method("force_night_time"):
			_show_console_status("day cycle unavailable")
			return
		world.force_night_time()
		_show_console_status("time set: night")
		return
	if trimmed_command == "go2up":
		if underground_transition_value <= 0.001 and underground_transition_mode != "enter":
			_show_console_status("already up")
			return
		if underground_transition_mode == "exit":
			_show_console_status("already climbing")
			return
		if world != null and local_player != null and world.has_method("get_stone_cave_exit_position"):
			_start_underground_transition("exit")
			_show_console_status("climbing up")
		else:
			_show_console_status("surface return unavailable")
		return
	var logging_result = _handle_logging_command(command_text)
	if logging_result["handled"]:
		_show_console_status(logging_result["message"])
		if logging_result.has("lines"):
			for line in logging_result["lines"]:
				append_chat_message("logs", line)
		return
	var prof_result = _handle_profiler_command(command_text)
	if prof_result["handled"]:
		_show_console_status(prof_result["message"])
		if prof_result.has("lines"):
			for line in prof_result["lines"]:
				append_chat_message("prof", line)
		return
	var network_result = multiplayer_session.handle_console_command(command_text)
	if bool(network_result.get("handled", false)):
		_show_console_status(network_result.get("message", ""))
		return
	var chunk_result = _handle_chunk_budget_command(command_text)
	if chunk_result["handled"]:
		_show_console_status(chunk_result["message"])
		return

	var parts = command_text.trim_prefix("/").split(" ", false)
	if parts.size() < 2:
		_show_console_status("bad command")
		return

	if parts[0].to_lower() != "spwn":
		_show_console_status("unknown command")
		return

	var cursor_world = get_global_mouse_position()
	match parts[1].to_lower():
		"echo", "echoreceiver", "echo_receiver", "item1":
			if _spawn_echo_receiver_near_player():
				_show_console_status("spawned echo receiver")
			else:
				_show_console_status("spawn failed")
		"mob1":
			_show_console_status("mob1 disabled")
		"mob2":
			if stress_controller.spawn_debug_mob2(cursor_world):
				_show_console_status("spawned mob2")
			else:
				_show_console_status("spawn failed")
		"mob3":
			if stress_controller.spawn_debug_mob3(cursor_world):
				_show_console_status("spawned mob3")
			else:
				_show_console_status("spawn failed")
		_:
			_show_console_status("unknown mob")


func _rotate_camera(direction):
	return


func _sync_camera_rotation_state():
	_apply_camera_rotation_state(0.0, true)


func _apply_camera_rotation_state(rotation_angle, force_world_sort = false):
	if world != null:
		world.set_view_rotation_angle(rotation_angle, force_world_sort)
	if stress_controller != null:
		stress_controller.set_view_rotation_angle(rotation_angle)
	if local_player != null:
		local_player.set_view_rotation_angle(rotation_angle)
	for remote in remote_players.values():
		if remote != null and is_instance_valid(remote):
			remote.set_view_rotation_angle(rotation_angle)
	var camera = local_player.get_node_or_null("Camera2D") if local_player != null else null
	if camera != null:
		camera.ignore_rotation = false
		camera.rotation = rotation_angle


func _show_console_status(text):
	if text.is_empty():
		return
	if menu_root != null and menu_root.visible and menu_status_label != null:
		menu_status_label.text = text
	if console_status_label == null:
		print(text)
	else:
		console_status_label.text = text
		console_status_label.modulate.a = 1.0
		console_status_label.visible = true
	if status_label != null:
		status_label.text = text
		status_label.modulate.a = 1.0
		status_label.visible = true
	append_chat_message("system", text)
	print(text)


func _copy_text_to_clipboard(text):
	if text.is_empty():
		return
	DisplayServer.clipboard_set(text)


func _handle_chunk_budget_command(command_text):
	var parts = command_text.trim_prefix("/").split(" ", false)
	if parts.is_empty():
		return {"handled": false, "message": ""}
	var command_name = parts[0].to_lower()
	if command_name != "chunkload" and command_name != "chunks":
		return {"handled": false, "message": ""}
	if world == null:
		return {"handled": true, "message": "world unavailable"}
	var limits = world.get_chunk_load_budget_limits()
	var min_value = int(limits.get("min", 1))
	var max_value = int(limits.get("max", 10000))
	if parts.size() == 1:
		return {
			"handled": true,
			"message": "chunkload %d [%d..%d]" % [world.get_chunk_load_budget(), min_value, max_value]
		}
	if not parts[1].is_valid_int():
		return {
			"handled": true,
			"message": "usage: /chunkload %d..%d" % [min_value, max_value]
		}
	var budget = world.set_chunk_load_budget(int(parts[1]))
	return {
		"handled": true,
		"message": "chunkload %d [%d..%d]" % [budget, min_value, max_value]
	}


func _handle_logging_command(command_text):
	var trimmed = command_text.trim_prefix("/").strip_edges().to_lower()
	if trimmed != "startlogging" and trimmed != "showlogs":
		return {"handled": false, "message": ""}
	if performance_probe == null:
		return {"handled": true, "message": "logging unavailable"}
	if trimmed == "startlogging":
		performance_probe.start_capture()
		return {"handled": true, "message": "logging started"}
	var lines = performance_probe.get_capture_analysis_lines()
	var report_text = performance_probe.get_capture_report_text()
	_copy_text_to_clipboard(report_text)
	return {
		"handled": true,
		"message": "logging analysis copied to clipboard",
		"lines": lines
	}


func _handle_profiler_command(command_text):
	var parts = command_text.trim_prefix("/").split(" ", false)
	if parts.is_empty() or parts[0].to_lower() != "prof":
		return {"handled": false, "message": ""}
	if performance_probe == null:
		return {"handled": true, "message": "profiler unavailable"}
	if parts.size() < 2:
		return {"handled": true, "message": "usage: /prof on|off|dump|clear"}
	match parts[1].to_lower():
		"on":
			performance_probe.set_enabled(true)
			return {"handled": true, "message": "profiler on"}
		"off":
			performance_probe.set_enabled(false)
			return {"handled": true, "message": "profiler off"}
		"clear":
			performance_probe.clear_logs()
			return {"handled": true, "message": "profiler logs cleared"}
		"dump":
			return {"handled": true, "message": "profiler dump", "lines": performance_probe.get_dump_lines()}
		_:
			return {"handled": true, "message": "usage: /prof on|off|dump|clear"}


func _refresh_chat_log():
	if chat_log == null:
		return
	chat_log.clear()
	for line in chat_messages:
		chat_log.append_text(line + "\n")


func _handle_command_line_boot():
	var args = OS.get_cmdline_user_args()
	var auto_host_port = -1
	var auto_bots = 0
	for arg in args:
		if arg.begins_with("--auto-host="):
			auto_host_port = int(arg.trim_prefix("--auto-host="))
		elif arg.begins_with("--bots="):
			auto_bots = int(arg.trim_prefix("--bots="))

	if auto_host_port > 0:
		enable_dedicated_host_mode(true)
		var result = multiplayer_session.start_dedicated_test_server(auto_host_port, auto_bots)
		_show_console_status(result.get("message", ""))
