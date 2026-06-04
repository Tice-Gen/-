extends Node2D
class_name WorldGenerator

const GROUND_TEXTURE = preload("res://assets/textures/ground.png")
const GROUND2_TEXTURE = preload("res://assets/textures/ground2.png")
const GROUND3_TEXTURE = preload("res://assets/textures/ground3.png")
const CAVE_TEXTURE = preload("res://assets/textures/cave.png")
const ROOTS_TEXTURE = preload("res://assets/textures/roots.png")
const COBBLESTONE_TEXTURES = [
	preload("res://assets/textures/Cobblestone1.png"),
	preload("res://assets/textures/Cobblestone2.png"),
	preload("res://assets/textures/Cobblestone3.png")
]
const TREE_TEXTURES = [
	preload("res://assets/textures/trees/Namless.png"),
	preload("res://assets/textures/trees/NamlessONE.png"),
	preload("res://assets/textures/trees/NamlessTWO.png")
]
const DEAD_TREE_TEXTURES = [
	preload("res://assets/textures/trees/DeadNamless.png"),
	preload("res://assets/textures/trees/DeadNamlessONE.png"),
	preload("res://assets/textures/trees/DeadNamlessTWO.png")
]
const STICK_TEXTURES = [
	preload("res://assets/textures/sticks1.png"),
	preload("res://assets/textures/sticks2.png"),
	preload("res://assets/textures/sticks3.png"),
	preload("res://assets/textures/sticks4.png")
]
const ATTENTION_TEXTURE = preload("res://assets/textures/Attention.png")
const CATTAIL_PATCH_SCRIPT = preload("res://scripts/world/CattailPatch.gd")
const WATER_RENDERER_SCRIPT = preload("res://scripts/world/WaterRenderer.gd")
const TREE_LIGHT_SHADER = preload("res://shaders/tree_side_light.gdshader")

const CHUNK_SIZE = 960.0
const WORLD_CHUNK_SIZE = Vector2i(50, 50)
const WORLD_EDGE_RING_CHUNKS = 2
const WORLD_RECT = Rect2(
	Vector2(-float(WORLD_CHUNK_SIZE.x) * CHUNK_SIZE * 0.5, -float(WORLD_CHUNK_SIZE.y) * CHUNK_SIZE * 0.5),
	Vector2(float(WORLD_CHUNK_SIZE.x) * CHUNK_SIZE, float(WORLD_CHUNK_SIZE.y) * CHUNK_SIZE)
)
const ACTIVE_CHUNK_RADIUS = 2
const VISIBILITY_ZONE_MULTIPLIER = 2.5
const CHUNK_ACTIVE_MARGIN = (CHUNK_SIZE + 240.0) * VISIBILITY_ZONE_MULTIPLIER
const CHUNK_RETENTION_MARGIN = CHUNK_SIZE * 3.5
const CHUNK_PRELOAD_ENTER_DISTANCE = 280.0
const CHUNK_PRELOAD_RELEASE_DISTANCE = 480.0
const GROUND_TILE_WORLD_SIZE = 100.0
const TREE_SLOW_RADIUS = 64.0
const TREE_OVERLAY_RADIUS = 124.0
const TREE_WATER_BUFFER = 15.0
const STREAM_SAMPLE_STEP = 180.0
const STREAM_RENDER_HALF_SPAN = 9200.0
const STREAM_UPDATE_DISTANCE = 1200.0
const STREAM_PROP_UPDATE_DISTANCE = 2200.0
const STREAM_PROP_VISIBILITY_MARGIN = 1200.0
const STREAM_SECONDARY_CHANNEL_COUNT = 1
const STREAM_SECONDARY_MIN_SEPARATION = 1700.0
const STREAM_SECONDARY_SEPARATION_STEP = 1200.0
const STREAM_SECONDARY_VERTICAL_MARGIN = 420.0
const DRAW_UPDATE_DISTANCE = 480.0
const RADIATION_ZONE_OFFSET = 5000.0
const RADIATION_ZONE_SIZE = Vector2(2600.0, 2600.0)
const RADIATION_ZONE_BLEND_DISTANCE = 260.0
const RADIATION_SIGN_SPACING = 440.0
const RADIATION_TREE_SPAWN_MULTIPLIER = 0.33333334
const RADIATION_SIGN_BORDER_OFFSET = 46.0
const RADIATION_STREAM_MARGIN = 140.0
const STONE_BIOME_OFFSET = 3600.0
const STONE_BIOME_SIZE = Vector2(2500.0, 1560.0)
const STONE_BIOME_BLEND_DISTANCE = 220.0
const STONE_GROUND_TILE_SIZE = 50.0
const STONE_GROUND_VARIATION_COUNT = 3
const STONE_CAVE_TRIGGER_RADIUS = 92.0
const STONE_CAVE_MOUTH_HALF_WIDTH = 94.0
const STONE_CAVE_MOUTH_DEPTH = 148.0
const STONE_CAVE_COLLISION_RADIUS = 154.0
const STONE_COBBLESTONE_COLLISION_RADIUS = 78.0
const SURFACE_CAVE_SCALE = 1.38
const UNDERGROUND_CAVE_SCALE = 1.32
const STONE_BIOME_COBBLESTONE_MIN_COUNT = 8
const STONE_BIOME_COBBLESTONE_MAX_COUNT = 16
const UNDERGROUND_ROOT_BASE_SCALE = 0.72
const UNDERGROUND_ROOT_SPACING_SCALE = 0.72
const UNDERGROUND_ROOT_TOP_OFFSET = -18.0
const UNDERGROUND_LEVEL_OFFSET = 3200.0
const UNDERGROUND_RESERVED_HEIGHT = 1560.0
const UNDERGROUND_SURFACE_GAP = 260.0
const DAWN_DURATION = 42.0
const DAY_DURATION = 180.0
const DUSK_DURATION = 48.0
const NIGHT_DURATION = 300.0
const RAIN_ENABLED = false
const DAYLIGHT_CYCLE_DURATION = DAWN_DURATION + DAY_DURATION + DUSK_DURATION
const DAY_CYCLE_DURATION = DAWN_DURATION + DAY_DURATION + DUSK_DURATION + NIGHT_DURATION
const GRAPHICS_QUALITY_HIGH = "high"
const GRAPHICS_QUALITY_MEDIUM = "medium"
const GRAPHICS_QUALITY_LOW = "low"
const GRAPHICS_QUALITY_EXTRA_LOW = "extra_low"
const VIEW_SORT_ROTATION_STEP = PI / 20.0
const DEFAULT_CHUNK_LOAD_BUDGET = 2
const MIN_CHUNK_LOAD_BUDGET = 1
const MAX_CHUNK_LOAD_BUDGET = 10000
const SUN_APPLY_FRAME_BUDGET_MS = 2.0
const SUN_APPLY_MAX_ITEMS_PER_FRAME = 96

var rng = RandomNumberGenerator.new()
var terrain_noise = FastNoiseLite.new()
var world_seed = 0
var river_phase_a = 0.0
var river_phase_b = 0.0
var river_phase_c = 0.0
var river_width_phase = 0.0
var spawn_position = Vector2.ZERO
var radiation_zone_rect = Rect2()
var radiation_zone_corner = 0
var stone_biome_rect = Rect2()
var stone_biome_corner = 0
var stone_biome_center = Vector2.ZERO
var stone_biome_radius = Vector2.ONE
var stone_biome_rotation = 0.0
var stone_biome_lobes = []
var stone_biome_cave_position = Vector2.ZERO
var focus_position = Vector2.ZERO
var view_focus_position = Vector2.ZERO
var current_chunk = Vector2i.ZERO
var player_ref = null
var last_stream_center_x = INF
var last_stream_prop_center_x = INF
var last_draw_focus = Vector2(9999999.0, 9999999.0)
var last_sort_refresh_focus = Vector2(9999999.0, 9999999.0)
var time_of_day = 0.0
var hold_sunset = false
var waiting_for_night_hold = false
var daylight_amount = 0.72
var sun_beam_amount = 0.42
var global_ground_brightness = 0.82
var global_shadow_strength = 0.72
var sun_screen_direction = Vector2(0.82, -0.58)
var sun_ground_direction = Vector2(-0.78, 0.62)
var sun_color = Color(0.82, 0.77, 0.58, 0.075)
var sky_tint = Color(0.63, 0.71, 0.67, 0.06)
var last_sun_refresh_bucket = -999
var rain_amount = 0.0
var rain_target = 0.0
var weather_timer = 0.0
var weather_duration = 36.0
var resolved_omen_sites = {}
var simulate_world_state = true
var graphics_quality = GRAPHICS_QUALITY_HIGH
var day_cycle_time_scale = 1.0

var water_renderer = null
var shadow_layer = null
var light_layer = null
var prop_layer = null
var tree_layer = null
var ceiling_layer = null
var shared_tree_materials = {}
var pooled_tree_sprites = []
var pooled_tree_cast_shadows = []
var pooled_tree_shadows = []
var pooled_ground_props = []
var pooled_ground_prop_shadows = []
var pooled_ceiling_props = []
var pooled_cattails = []

var active_chunks = {}
var active_tree_entries = []
var active_cattails = []
var active_cattail_map = {}
var active_clearings = []
var active_world_obstacles = []
var light_patches = []
var sun_shafts = []
var stream_channels = []

var stream_points = []
var stream_widths = []
var stream_segments = []
var stream_left_bank_points = []
var stream_right_bank_points = []
var stream_polygon = PackedVector2Array()
var stream_uv = PackedVector2Array()
var stream_bank_polygon = PackedVector2Array()
var stream_bank_uv = PackedVector2Array()
var light_disk_texture = null
var light_shaft_texture = null
var light_visual_sprites = []
var profiler = null
var redraw_requests = 0
var view_rotation_angle = 0.0
var sort_rotation_angle = 0.0
var pending_initial_chunks = []
var pending_initial_chunk_total = 0
var pending_runtime_chunks = []
var pending_runtime_desired = {}
var runtime_chunk_refresh_active = false
var chunk_load_budget = DEFAULT_CHUNK_LOAD_BUDGET
var world_chunk_min = Vector2i.ZERO
var world_chunk_max = Vector2i.ZERO
var walkable_world_rect = WORLD_RECT
var sun_apply_pending = false
var sun_apply_tree_entries = []
var sun_apply_cattail_entries = []
var sun_apply_tree_index = 0
var sun_apply_cattail_index = 0
var sun_apply_ground_chunk_keys = []
var sun_apply_ground_chunk_index = 0
var sun_apply_ground_prop_index = 0
var sun_apply_shadow_vector = Vector2.ZERO
var sun_apply_cast_shadow_color = Color(0.01, 0.02, 0.02, 0.12)
var sun_apply_shadow_color = Color(0.03, 0.04, 0.03, 0.22)
var sun_apply_requires_manual_sort = false
var underground_active = false
var underground_transition = 0.0
var camera_floor_offset = Vector2.ZERO


func _ready():
	_ensure_layers()


func set_graphics_quality(value):
	var normalized = _normalize_graphics_quality(value)
	if graphics_quality == normalized:
		if water_renderer != null and water_renderer.has_method("set_graphics_quality"):
			water_renderer.set_graphics_quality(graphics_quality)
			water_renderer.set_daylight(daylight_amount, sun_color)
		_apply_graphics_quality_visuals()
		return
	graphics_quality = normalized
	if water_renderer != null and water_renderer.has_method("set_graphics_quality"):
		water_renderer.set_graphics_quality(graphics_quality)
		water_renderer.set_daylight(daylight_amount, sun_color)
	_apply_graphics_quality_visuals()
	_refresh_light_features()
	_refresh_light_visuals()
	_schedule_sun_apply(true)
	_request_redraw("graphics_quality")


func set_day_cycle_total_duration(total_duration):
	if total_duration <= 0.0:
		day_cycle_time_scale = 1.0
		return
	day_cycle_time_scale = DAYLIGHT_CYCLE_DURATION / total_duration


func set_profiler(probe):
	profiler = probe
	if water_renderer != null:
		water_renderer.set_profiler(probe)


func _record_profiler_section(section_name: String, start_us: int):
	if profiler != null:
		profiler.record_section(section_name, float(Time.get_ticks_usec() - start_us) / 1000.0)


func _schedule_sun_apply(immediate = false):
	_refresh_tree_materials()
	if immediate:
		sun_apply_pending = false
		sun_apply_tree_entries.clear()
		sun_apply_cattail_entries.clear()
		sun_apply_ground_chunk_keys.clear()
		_apply_sun_to_scene_immediate()
		return
	sun_apply_pending = true
	sun_apply_tree_entries.clear()
	sun_apply_cattail_entries.clear()
	sun_apply_tree_index = 0
	sun_apply_cattail_index = 0
	sun_apply_ground_chunk_keys.clear()
	sun_apply_ground_chunk_index = 0
	sun_apply_ground_prop_index = 0
	sun_apply_shadow_vector = sun_ground_direction.normalized()
	sun_apply_cast_shadow_color = Color(0.01, 0.02, 0.02, 0.08 + global_shadow_strength * 0.14)
	sun_apply_shadow_color = Color(0.03, 0.04, 0.03, 0.14 + global_shadow_strength * 0.2)
	sun_apply_requires_manual_sort = abs(sort_rotation_angle) > 0.001
	var target_rect = _get_buffered_visible_rect(240.0)
	if player_ref == null:
		target_rect = WORLD_RECT
	for entry in active_tree_entries:
		var entry_position = Vector2(entry.get("position", Vector2.ZERO))
		if target_rect.has_point(entry_position):
			sun_apply_tree_entries.append(entry)
	for patch in active_cattails:
		if is_instance_valid(patch) and target_rect.has_point(patch.global_position):
			sun_apply_cattail_entries.append(patch)
	for key in active_chunks.keys():
		var chunk_data = active_chunks[key]
		if bool(chunk_data.get("active", true)) and target_rect.intersects(_get_chunk_rect(Vector2i(chunk_data["coord"]))):
			sun_apply_ground_chunk_keys.append(key)


func _process_pending_sun_apply():
	if not sun_apply_pending:
		return
	var apply_start_us = Time.get_ticks_usec()
	var deadline_us = apply_start_us + int(SUN_APPLY_FRAME_BUDGET_MS * 1000.0)
	var processed_items = 0
	var max_items = _get_sun_apply_item_budget()

	while sun_apply_tree_index < sun_apply_tree_entries.size() and Time.get_ticks_usec() < deadline_us and processed_items < max_items:
		_apply_sun_to_tree_entry(sun_apply_tree_entries[sun_apply_tree_index])
		sun_apply_tree_index += 1
		processed_items += 1

	while sun_apply_cattail_index < sun_apply_cattail_entries.size() and Time.get_ticks_usec() < deadline_us and processed_items < max_items:
		_apply_sun_to_cattail(sun_apply_cattail_entries[sun_apply_cattail_index])
		sun_apply_cattail_index += 1
		processed_items += 1

	while sun_apply_ground_chunk_index < sun_apply_ground_chunk_keys.size() and Time.get_ticks_usec() < deadline_us and processed_items < max_items:
		var chunk_key = sun_apply_ground_chunk_keys[sun_apply_ground_chunk_index]
		if not active_chunks.has(chunk_key):
			sun_apply_ground_chunk_index += 1
			sun_apply_ground_prop_index = 0
			continue
		var chunk_data = active_chunks[chunk_key]
		if not bool(chunk_data.get("active", true)):
			sun_apply_ground_chunk_index += 1
			sun_apply_ground_prop_index = 0
			continue
		var ground_props = chunk_data.get("ground_props", [])
		while sun_apply_ground_prop_index < ground_props.size() and Time.get_ticks_usec() < deadline_us and processed_items < max_items:
			_apply_sun_to_ground_prop(ground_props[sun_apply_ground_prop_index])
			sun_apply_ground_prop_index += 1
			processed_items += 1
		if sun_apply_ground_prop_index >= ground_props.size():
			sun_apply_ground_chunk_index += 1
			sun_apply_ground_prop_index = 0

	if (
		sun_apply_tree_index >= sun_apply_tree_entries.size()
		and sun_apply_cattail_index >= sun_apply_cattail_entries.size()
		and sun_apply_ground_chunk_index >= sun_apply_ground_chunk_keys.size()
	):
		sun_apply_pending = false
		sun_apply_tree_entries.clear()
		sun_apply_cattail_entries.clear()
		sun_apply_ground_chunk_keys.clear()

	_record_profiler_section("world.day_cycle.sun_apply", apply_start_us)


func set_chunk_load_budget(value):
	chunk_load_budget = clampi(int(value), MIN_CHUNK_LOAD_BUDGET, MAX_CHUNK_LOAD_BUDGET)
	return chunk_load_budget


func get_chunk_load_budget():
	return chunk_load_budget


func _get_sun_apply_item_budget():
	match graphics_quality:
		GRAPHICS_QUALITY_MEDIUM:
			return 72
		GRAPHICS_QUALITY_LOW:
			return 56
		GRAPHICS_QUALITY_EXTRA_LOW:
			return 40
		_:
			return SUN_APPLY_MAX_ITEMS_PER_FRAME


func get_chunk_load_budget_limits():
	return {
		"min": MIN_CHUNK_LOAD_BUDGET,
		"max": MAX_CHUNK_LOAD_BUDGET
	}


func _process(delta):
	var process_start_us = Time.get_ticks_usec()
	if simulate_world_state:
		_update_day_cycle(delta)
		_update_weather(delta)
	if player_ref == null:
		if profiler != null:
			var idle_ms = float(Time.get_ticks_usec() - process_start_us) / 1000.0
			profiler.add_bucket_ms("process", idle_ms)
			profiler.record_section("world.process_total", idle_ms)
		return

	focus_position = player_ref.global_position
	view_focus_position = _get_view_focus_position()
	_process_pending_sun_apply()
	var did_chunk_update := false
	var did_stream_update := false
	var did_prop_update := false
	var next_chunk = _get_runtime_chunk_center()
	var visible_chunk_load_start_us = Time.get_ticks_usec()
	if _load_missing_visible_chunks():
		did_chunk_update = true
	if profiler != null:
		profiler.record_section("world.visible_chunk_load", float(Time.get_ticks_usec() - visible_chunk_load_start_us) / 1000.0)
	if next_chunk != current_chunk or _is_chunk_target_outdated(next_chunk):
		current_chunk = next_chunk
		_schedule_runtime_chunk_refresh()

	if runtime_chunk_refresh_active:
		var chunk_start_us = Time.get_ticks_usec()
		did_chunk_update = _process_runtime_chunk_refresh() or did_chunk_update
		if profiler != null and did_chunk_update:
			profiler.record_section("world.chunk_update", float(Time.get_ticks_usec() - chunk_start_us) / 1000.0)

	if did_chunk_update:
		var sort_start_us = Time.get_ticks_usec()
		_refresh_visible_sorting()
		last_sort_refresh_focus = focus_position
		if profiler != null:
			profiler.record_section("world.sort_refresh", float(Time.get_ticks_usec() - sort_start_us) / 1000.0)

	if abs(view_focus_position.x - last_stream_center_x) > _get_stream_update_distance():
		var stream_start_us = Time.get_ticks_usec()
		_refresh_stream_visual(view_focus_position.x)
		water_renderer.render_river(_build_river_visual_data())
		water_renderer.set_daylight(daylight_amount, sun_color)
		did_stream_update = true
		if profiler != null:
			profiler.record_section("world.stream_update", float(Time.get_ticks_usec() - stream_start_us) / 1000.0)

	if abs(view_focus_position.x - last_stream_prop_center_x) > _get_stream_prop_update_distance():
		var prop_start_us = Time.get_ticks_usec()
		last_stream_prop_center_x = view_focus_position.x
		_refresh_river_props()
		did_prop_update = true
		if profiler != null:
			profiler.record_section("world.stream_props_update", float(Time.get_ticks_usec() - prop_start_us) / 1000.0)

	if view_focus_position.distance_to(last_draw_focus) > _get_draw_update_distance():
		var redraw_start_us = Time.get_ticks_usec()
		last_draw_focus = view_focus_position
		_request_redraw("focus")
		if profiler != null:
			profiler.record_section("world.redraw_request", float(Time.get_ticks_usec() - redraw_start_us) / 1000.0)
	if profiler != null:
		profiler.set_counter("trees", active_tree_entries.size())
		profiler.set_counter("stream_segments", stream_segments.size())
		profiler.set_counter("stream_channels", stream_channels.size())
		profiler.set_counter("clearings", active_clearings.size())
		profiler.set_counter("light_patches", light_patches.size())
		profiler.set_counter("cattails", active_cattails.size())
		profiler.set_counter("redraws", redraw_requests)
		profiler.set_context("chunk_update", did_chunk_update)
		profiler.set_context("stream_update", did_stream_update)
		profiler.set_context("prop_update", did_prop_update)
		var total_ms = float(Time.get_ticks_usec() - process_start_us) / 1000.0
		profiler.add_bucket_ms("process", total_ms)
		profiler.record_section("world.process_total", total_ms)
	redraw_requests = 0


func _ensure_layers():
	if water_renderer != null:
		return

	water_renderer = WATER_RENDERER_SCRIPT.new()
	water_renderer.name = "WaterRenderer"
	water_renderer.z_as_relative = false
	water_renderer.z_index = 200
	add_child(water_renderer)
	if water_renderer.has_method("set_graphics_quality"):
		water_renderer.set_graphics_quality(graphics_quality)
	if profiler != null:
		water_renderer.set_profiler(profiler)

	shadow_layer = Node2D.new()
	shadow_layer.name = "ShadowLayer"
	shadow_layer.y_sort_enabled = true
	shadow_layer.z_as_relative = false
	shadow_layer.z_index = 240
	add_child(shadow_layer)

	light_layer = Node2D.new()
	light_layer.name = "LightLayer"
	light_layer.z_as_relative = false
	light_layer.z_index = 260
	add_child(light_layer)

	prop_layer = Node2D.new()
	prop_layer.name = "PropLayer"
	prop_layer.y_sort_enabled = true
	prop_layer.z_as_relative = false
	prop_layer.z_index = 300
	add_child(prop_layer)

	tree_layer = Node2D.new()
	tree_layer.name = "TreeLayer"
	tree_layer.y_sort_enabled = true
	tree_layer.z_as_relative = false
	tree_layer.z_index = 300
	add_child(tree_layer)

	ceiling_layer = Node2D.new()
	ceiling_layer.name = "CeilingLayer"
	ceiling_layer.z_as_relative = false
	ceiling_layer.z_index = 360
	add_child(ceiling_layer)

	_ensure_light_textures()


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


func _use_full_sun_graphics():
	return graphics_quality == GRAPHICS_QUALITY_HIGH


func _use_world_shadows():
	return graphics_quality == GRAPHICS_QUALITY_HIGH or graphics_quality == GRAPHICS_QUALITY_MEDIUM


func _apply_graphics_quality_visuals():
	if light_layer != null:
		light_layer.visible = _use_full_sun_graphics()
	if shadow_layer != null:
		shadow_layer.visible = _use_world_shadows()
	if water_renderer != null:
		water_renderer.visible = not underground_active


func generate_world(seed_value):
	begin_world_generation(seed_value)
	while not pending_initial_chunks.is_empty():
		continue_world_generation(pending_initial_chunks.size())


func begin_world_generation(seed_value):
	_ensure_layers()
	player_ref = null
	_configure_world_bounds()
	world_seed = seed_value
	rng.seed = seed_value
	terrain_noise.seed = seed_value
	terrain_noise.frequency = 0.0016
	terrain_noise.fractal_octaves = 4
	terrain_noise.fractal_gain = 0.52
	river_phase_a = rng.randf_range(0.0, TAU)
	river_phase_b = rng.randf_range(0.0, TAU)
	river_phase_c = rng.randf_range(0.0, TAU)
	river_width_phase = rng.randf_range(0.0, TAU)
	time_of_day = 0.0
	waiting_for_night_hold = false
	last_sun_refresh_bucket = -999
	rain_amount = 0.0
	rain_target = 0.0
	weather_timer = 0.0
	weather_duration = rng.randf_range(32.0, 70.0)
	resolved_omen_sites.clear()
	underground_active = false
	underground_transition = 0.0
	camera_floor_offset = Vector2.ZERO
	stone_biome_center = Vector2.ZERO
	stone_biome_radius = Vector2.ONE
	stone_biome_rotation = 0.0
	stone_biome_lobes.clear()
	_apply_day_cycle(true)

	_clear_loaded_content()
	spawn_position = _pick_spawn_position()
	_pick_radiation_zone()
	focus_position = spawn_position
	view_focus_position = spawn_position
	current_chunk = _world_to_chunk(spawn_position)
	last_draw_focus = view_focus_position
	_refresh_stream_visual(spawn_position.x)
	_pick_stone_biome()
	last_stream_center_x = view_focus_position.x
	last_stream_prop_center_x = view_focus_position.x
	last_sort_refresh_focus = focus_position
	pending_initial_chunks = _build_initial_chunk_queue()
	pending_initial_chunk_total = pending_initial_chunks.size()


func continue_world_generation(max_chunks = -1):
	var chunk_budget = chunk_load_budget if max_chunks <= 0 else max_chunks
	chunk_budget = clampi(int(chunk_budget), MIN_CHUNK_LOAD_BUDGET, MAX_CHUNK_LOAD_BUDGET)
	var generated = 0
	while generated < chunk_budget and not pending_initial_chunks.is_empty():
		var chunk_coord = pending_initial_chunks.pop_front()
		active_chunks[_chunk_key(chunk_coord)] = _populate_chunk(chunk_coord)
		generated += 1

	var done = pending_initial_chunks.is_empty()
	if done:
		_rebuild_active_chunk_lists()
		_refresh_light_features()
		_refresh_light_visuals()
		water_renderer.render_river(_build_river_visual_data())
		water_renderer.set_daylight(daylight_amount, sun_color)
		_refresh_river_props()
		_apply_sun_to_scene()
		_request_redraw("generate_world")

	var total = max(pending_initial_chunk_total, 1)
	var progress = 1.0 - float(pending_initial_chunks.size()) / float(total)
	return {
		"done": done,
		"progress": clamp(progress, 0.0, 1.0),
		"remaining_chunks": pending_initial_chunks.size(),
		"total_chunks": pending_initial_chunk_total
	}


func _schedule_runtime_chunk_refresh(force_refresh = false):
	pending_runtime_desired = _build_desired_chunk_map(current_chunk)
	pending_runtime_chunks.clear()
	for chunk_coord in _build_chunk_coord_queue(current_chunk):
		var key = _chunk_key(chunk_coord)
		if force_refresh or not active_chunks.has(key) or not bool(active_chunks[key].get("active", true)):
			pending_runtime_chunks.append(chunk_coord)
	runtime_chunk_refresh_active = true
	if pending_runtime_chunks.is_empty():
		_finalize_runtime_chunk_refresh()


func _process_runtime_chunk_refresh():
	if not runtime_chunk_refresh_active:
		return false

	var did_work = false
	var generated = 0
	var chunk_budget = clampi(chunk_load_budget, MIN_CHUNK_LOAD_BUDGET, MAX_CHUNK_LOAD_BUDGET)
	while generated < chunk_budget and not pending_runtime_chunks.is_empty():
		var chunk_coord = pending_runtime_chunks.pop_front()
		active_chunks[_chunk_key(chunk_coord)] = _populate_chunk(chunk_coord)
		generated += 1
		did_work = true

	if did_work:
		var rebuild_lists_start_us = Time.get_ticks_usec()
		_rebuild_active_chunk_lists()
		_record_profiler_section("world.chunk_update.rebuild_lists", rebuild_lists_start_us)

	if pending_runtime_chunks.is_empty():
		var finalize_start_us = Time.get_ticks_usec()
		_finalize_runtime_chunk_refresh()
		_record_profiler_section("world.chunk_update.finalize_total", finalize_start_us)
		did_work = true

	return did_work


func _finalize_runtime_chunk_refresh():
	var deactivate_start_us = Time.get_ticks_usec()
	var retention_desired = _build_chunk_map_for_rect(_get_chunk_retention_rect())
	var existing_keys = active_chunks.keys()
	for key in existing_keys:
		var chunk_data = active_chunks[key]
		if not bool(chunk_data.get("active", true)):
			continue
		if not pending_runtime_desired.has(key) and not retention_desired.has(key):
			_set_chunk_active(chunk_data, false)
	_record_profiler_section("world.chunk_update.finalize.deactivate", deactivate_start_us)
	var rebuild_lists_start_us = Time.get_ticks_usec()
	_rebuild_active_chunk_lists()
	_record_profiler_section("world.chunk_update.finalize.rebuild_lists", rebuild_lists_start_us)
	var light_features_start_us = Time.get_ticks_usec()
	_refresh_light_features()
	_record_profiler_section("world.chunk_update.finalize.light_features", light_features_start_us)
	var light_visuals_start_us = Time.get_ticks_usec()
	_refresh_light_visuals()
	_record_profiler_section("world.chunk_update.finalize.light_visuals", light_visuals_start_us)
	var redraw_start_us = Time.get_ticks_usec()
	_request_redraw("chunk")
	_record_profiler_section("world.chunk_update.finalize.redraw", redraw_start_us)
	pending_runtime_desired.clear()
	runtime_chunk_refresh_active = false


func attach_player(player):
	_ensure_layers()
	player_ref = player
	if player.get_parent() != null:
		player.get_parent().remove_child(player)
	tree_layer.add_child(player)


func get_spawn_position():
	return spawn_position


func get_spawn_position_for_slot(slot):
	match slot:
		2:
			return spawn_position + Vector2(46.0, 22.0)
		3:
			return spawn_position + Vector2(-46.0, 24.0)
		_:
			return spawn_position


func get_inspectable_at(world_position):
	var best = {}
	var best_score = INF

	for entry in active_tree_entries:
		var score = world_position.distance_to(entry["canopy_center"]) / max(entry.get("overlay_radius", TREE_OVERLAY_RADIUS), 1.0)
		if score <= 1.0 and score < best_score:
			best_score = score
			best = {
				"type": "dead_tree" if entry.get("dead", false) else "tree",
				"variant": int(entry.get("texture_index", 0)),
				"position": entry["position"],
				"distance": world_position.distance_to(entry["position"])
			}

	for chunk_data in active_chunks.values():
		if not bool(chunk_data.get("active", true)):
			continue
		for sprite in chunk_data.get("ground_props", []):
			if not is_instance_valid(sprite):
				continue
			var score = world_position.distance_to(sprite.global_position) / 44.0
			if score <= 1.0 and score < best_score:
				best_score = score
				var inspect_type = String(sprite.get_meta("inspect_type", "sticks"))
				best = {
					"type": inspect_type,
					"position": sprite.global_position,
					"distance": world_position.distance_to(sprite.global_position)
				}

	if is_point_near_water(world_position, 42.0):
		var water_score = 0.95
		if water_score < best_score:
			best_score = water_score
			best = {
				"type": "radio_water" if is_point_in_radioactive_water(world_position) else "water",
				"position": world_position,
				"distance": 0.0
			}

	return best


func get_world_rect():
	return walkable_world_rect


func get_full_world_rect():
	return WORLD_RECT


func get_surface_walkable_rect():
	return Rect2(
		walkable_world_rect.position,
		Vector2(
			walkable_world_rect.size.x,
			max(walkable_world_rect.size.y - UNDERGROUND_RESERVED_HEIGHT - UNDERGROUND_SURFACE_GAP, 1000.0)
		)
	)


func get_underground_walkable_rect():
	var surface_rect = get_surface_walkable_rect()
	return Rect2(
		Vector2(surface_rect.position.x, surface_rect.end.y + UNDERGROUND_SURFACE_GAP),
		Vector2(surface_rect.size.x, UNDERGROUND_RESERVED_HEIGHT)
	)


func clamp_point_to_walkable_area(point):
	var rect = get_surface_walkable_rect()
	if underground_active:
		rect = get_underground_walkable_rect()
	return Vector2(
		clamp(point.x, rect.position.x, rect.end.x),
		clamp(point.y, rect.position.y, rect.end.y)
	)


func is_point_in_underground_world(point):
	var underground_rect = get_underground_walkable_rect()
	return underground_rect.has_point(point)


func resolve_player_world_collision(point, actor_radius = 10.0):
	if underground_active:
		return clamp_point_to_walkable_area(point)
	var resolved = clamp_point_to_walkable_area(point)
	for obstacle in active_world_obstacles:
		match String(obstacle.get("type", "")):
			"circle":
				var center = Vector2(obstacle.get("center", Vector2.ZERO))
				var total_radius = float(obstacle.get("radius", 0.0)) + actor_radius
				var offset = resolved - center
				var distance = offset.length()
				if distance < total_radius:
					if distance <= 0.001:
						offset = Vector2.DOWN
						distance = 1.0
					resolved = center + offset / distance * total_radius
			"cave":
				if _is_point_in_cave_mouth(resolved):
					continue
				var cave_center = Vector2(obstacle.get("center", Vector2.ZERO))
				var local = resolved - cave_center
				var radius_x = float(obstacle.get("radius_x", STONE_CAVE_COLLISION_RADIUS * 0.94)) + actor_radius
				var radius_y = float(obstacle.get("radius_y", STONE_CAVE_COLLISION_RADIUS * 0.82)) + actor_radius
				var ellipse_metric = (local.x * local.x) / max(radius_x * radius_x, 0.001) + (local.y * local.y) / max(radius_y * radius_y, 0.001)
				if ellipse_metric < 1.0:
					if local.length_squared() <= 0.001:
						local = Vector2.UP
					var push = 1.0 / sqrt(max(ellipse_metric, 0.0001))
					resolved = cave_center + Vector2(local.x * push, local.y * push)
	return clamp_point_to_walkable_area(resolved)


func is_point_in_radiation_zone(point):
	return radiation_zone_rect.has_point(point)


func _get_radiation_zone_blend(point, feather_distance = RADIATION_ZONE_BLEND_DISTANCE):
	if radiation_zone_rect == Rect2():
		return 0.0
	var feather = max(feather_distance, 0.001)
	if radiation_zone_rect.has_point(point):
		var edge_distance = min(
			point.x - radiation_zone_rect.position.x,
			radiation_zone_rect.end.x - point.x,
			point.y - radiation_zone_rect.position.y,
			radiation_zone_rect.end.y - point.y
		)
		return clamp(0.5 + 0.5 * smoothstep(0.0, feather, edge_distance), 0.0, 1.0)
	var dx = max(
		radiation_zone_rect.position.x - point.x,
		0.0,
		point.x - radiation_zone_rect.end.x
	)
	var dy = max(
		radiation_zone_rect.position.y - point.y,
		0.0,
		point.y - radiation_zone_rect.end.y
	)
	var outside_distance = Vector2(dx, dy).length()
	return clamp(0.5 - 0.5 * smoothstep(0.0, feather, outside_distance), 0.0, 1.0)


func get_radiation_forest_distance(from_position = Vector2.ZERO):
	if radiation_zone_rect == Rect2():
		return 0.0
	if radiation_zone_rect.has_point(from_position):
		return 0.0
	var dx = max(
		radiation_zone_rect.position.x - from_position.x,
		0.0,
		from_position.x - radiation_zone_rect.end.x
	)
	var dy = max(
		radiation_zone_rect.position.y - from_position.y,
		0.0,
		from_position.y - radiation_zone_rect.end.y
	)
	return Vector2(dx, dy).length()


func get_radiation_zone_hint(from_position = Vector2.ZERO):
	if radiation_zone_rect == Rect2():
		return {
			"corner": "unknown",
			"center": Vector2.ZERO,
			"distance": 0.0,
			"direction": Vector2.ZERO
		}
	var center = radiation_zone_rect.position + radiation_zone_rect.size * 0.5
	var corner_name = "unknown"
	match radiation_zone_corner:
		0:
			corner_name = "north-west"
		1:
			corner_name = "north-east"
		2:
			corner_name = "south-west"
		3:
			corner_name = "south-east"
	return {
		"corner": corner_name,
		"center": center,
		"distance": from_position.distance_to(center),
		"direction": (center - from_position).normalized()
	}


func is_point_in_stone_biome(point):
	if stone_biome_rect == Rect2():
		return false
	return _get_stone_biome_shape_distance(point) <= 1.0


func _get_stone_biome_blend(point, feather_distance = STONE_BIOME_BLEND_DISTANCE):
	if stone_biome_rect == Rect2():
		return 0.0
	var shape_distance = _get_stone_biome_shape_distance(point)
	var radial_scale = max(stone_biome_rect.size.x, stone_biome_rect.size.y) * 0.5
	if shape_distance <= 1.0:
		var inside_distance = (1.0 - shape_distance) * radial_scale
		return smoothstep(0.0, feather_distance, inside_distance)
	var outside_distance = (shape_distance - 1.0) * radial_scale
	return 1.0 - smoothstep(0.0, feather_distance, outside_distance)


func get_stone_biome_hint(from_position = Vector2.ZERO):
	if stone_biome_rect == Rect2():
		return {
			"center": Vector2.ZERO,
			"distance": 0.0,
			"direction": Vector2.ZERO
		}
	return {
		"center": stone_biome_center,
		"distance": from_position.distance_to(stone_biome_center),
		"direction": (stone_biome_center - from_position).normalized()
	}


func _get_stone_cave_mouth_depth():
	return STONE_CAVE_MOUTH_DEPTH * SURFACE_CAVE_SCALE


func _get_stone_cave_mouth_half_width():
	return STONE_CAVE_MOUTH_HALF_WIDTH * SURFACE_CAVE_SCALE


func _get_stone_cave_trigger_radius():
	return STONE_CAVE_TRIGGER_RADIUS * lerp(1.0, SURFACE_CAVE_SCALE, 0.72)


func get_stone_cave_position():
	return stone_biome_cave_position


func get_stone_cave_entry_position():
	return stone_biome_cave_position + Vector2(0.0, _get_stone_cave_mouth_depth() * 0.74)


func get_stone_cave_underground_position():
	var underground_rect = get_underground_walkable_rect()
	return Vector2(
		clamp(stone_biome_cave_position.x, underground_rect.position.x + 180.0, underground_rect.end.x - 180.0),
		underground_rect.position.y + 240.0
	)


func get_stone_cave_exit_position():
	var surface_rect = get_surface_walkable_rect()
	var target = get_stone_cave_entry_position() + Vector2(0.0, 132.0 + (_get_stone_cave_mouth_depth() - STONE_CAVE_MOUTH_DEPTH) * 0.18)
	return Vector2(
		clamp(target.x, surface_rect.position.x, surface_rect.end.x),
		clamp(target.y, surface_rect.position.y, surface_rect.end.y)
	)


func is_point_near_stone_cave(point, radius = -1.0):
	if stone_biome_rect == Rect2():
		return false
	if underground_active:
		return false
	if not _is_point_in_cave_mouth(point):
		return false
	var resolved_radius = radius if radius > 0.0 else _get_stone_cave_trigger_radius()
	return point.distance_to(get_stone_cave_entry_position()) <= resolved_radius


func _get_stone_biome_shape_distance(point):
	var local = (point - stone_biome_center).rotated(-stone_biome_rotation)
	if stone_biome_lobes.is_empty():
		var nx = local.x / max(stone_biome_radius.x, 0.001)
		var ny = local.y / max(stone_biome_radius.y, 0.001)
		return Vector2(nx, ny).length()
	var best_distance = INF
	for lobe in stone_biome_lobes:
		var lobe_center = Vector2(lobe.get("center", Vector2.ZERO))
		var lobe_radius = Vector2(lobe.get("radius", stone_biome_radius))
		var lobe_local = local - lobe_center
		var nx = lobe_local.x / max(lobe_radius.x, 0.001)
		var ny = lobe_local.y / max(lobe_radius.y, 0.001)
		var angle = atan2(ny, nx)
		var waviness = 1.0 + sin(angle * 2.8 + float(world_seed % 11)) * 0.11 + cos(angle * 4.6 + float(world_seed % 17)) * 0.07
		best_distance = min(best_distance, Vector2(nx, ny).length() / max(waviness, 0.68))
	return best_distance


func _is_point_in_cave_mouth(point):
	var local = point - stone_biome_cave_position
	var mouth_depth = _get_stone_cave_mouth_depth()
	if local.y < 34.0 or local.y > mouth_depth:
		return false
	var mouth_progress = smoothstep(34.0, mouth_depth, local.y)
	var half_width = lerp(_get_stone_cave_mouth_half_width() * 0.34, _get_stone_cave_mouth_half_width(), mouth_progress)
	return abs(local.x) <= half_width


func set_underground_active(value):
	if underground_active == value:
		return
	underground_active = value
	for chunk_data in active_chunks.values():
		if not bool(chunk_data.get("active", true)):
			continue
		_apply_visual_state_to_chunk(chunk_data)
	_apply_graphics_quality_visuals()
	_request_redraw("underground_active")


func is_underground_active():
	return underground_active


func set_underground_transition(value):
	var clamped = clamp(value, 0.0, 1.0)
	if is_equal_approx(underground_transition, clamped):
		return
	underground_transition = clamped
	for chunk_data in active_chunks.values():
		if not bool(chunk_data.get("active", true)):
			continue
		_apply_ceiling_prop_visuals(chunk_data)
	_request_redraw("underground_transition")


func is_point_in_radioactive_water(point):
	return is_point_in_radiation_zone(point) and is_point_in_water(point)


func get_radiation_gain_rate(point):
	if not is_point_in_radiation_zone(point):
		return 0.0
	return 0.6 if is_point_in_radioactive_water(point) else 0.1


func set_network_simulation_enabled(enabled):
	simulate_world_state = enabled


func get_network_world_state():
	return {
		"seed": world_seed,
		"time_of_day": time_of_day,
		"rain_amount": rain_amount,
		"rain_target": rain_target,
		"weather_timer": weather_timer,
		"weather_duration": weather_duration,
		"resolved_omen_site_ids": resolved_omen_sites.keys()
	}


func apply_network_world_state(state, regenerate = false):
	var incoming_seed = int(state.get("seed", world_seed))
	if regenerate or incoming_seed != world_seed:
		generate_world(incoming_seed)

	time_of_day = float(state.get("time_of_day", time_of_day))
	if RAIN_ENABLED:
		rain_amount = float(state.get("rain_amount", rain_amount))
		rain_target = float(state.get("rain_target", rain_target))
		weather_timer = float(state.get("weather_timer", weather_timer))
		weather_duration = float(state.get("weather_duration", weather_duration))
	else:
		rain_amount = 0.0
		rain_target = 0.0
		weather_timer = 0.0
		weather_duration = 999999.0
	resolved_omen_sites.clear()
	for site_id in state.get("resolved_omen_site_ids", []):
		resolved_omen_sites[site_id] = true

	_apply_day_cycle(true)
	if water_renderer != null:
		water_renderer.set_daylight(daylight_amount, sun_color)
	_request_redraw("network_world_state")


func set_sunset_hold(active):
	hold_sunset = active


func set_time_of_day(value):
	time_of_day = wrapf(value, 0.0, DAY_CYCLE_DURATION)
	waiting_for_night_hold = false
	_apply_day_cycle(true)
	if water_renderer != null:
		water_renderer.set_daylight(daylight_amount, sun_color)
	_request_redraw("manual_time_of_day")


func force_day_time():
	set_time_of_day(DAWN_DURATION + DAY_DURATION * 0.48)


func force_night_time():
	set_time_of_day(DAWN_DURATION + DAY_DURATION + DUSK_DURATION + NIGHT_DURATION * 0.35)


func is_waiting_for_night_hold():
	return waiting_for_night_hold


func is_night():
	return time_of_day >= DAWN_DURATION + DAY_DURATION + DUSK_DURATION


func get_daylight_amount():
	return daylight_amount


func get_rain_amount():
	return 0.0 if not RAIN_ENABLED else rain_amount


func is_raining():
	return false if not RAIN_ENABLED else rain_amount > 0.16


func get_sky_tint():
	return sky_tint


func get_sun_screen_direction():
	return sun_screen_direction


func get_actor_layer():
	return tree_layer


func _get_ground_prop_shadow_factor_for_external_item(point):
	return _get_nearby_tree_shadow_factor(point)


func _create_ground_prop_material_for_external_item(shadow_factor, flip_x = 1.0):
	return _make_ground_prop_material(shadow_factor, flip_x)


func _apply_sun_to_external_ground_prop(sprite):
	_apply_sun_to_ground_prop(sprite)


func apply_view_sort_to_node(node, world_position, bias = 0.0):
	if node == null or not is_instance_valid(node):
		return
	var resolved_bias = bias + float(node.get_meta("sort_bias", 0.0))
	if abs(sort_rotation_angle) <= 0.001:
		var fallback_z = int(round(resolved_bias))
		if node.z_index != fallback_z:
			node.z_index = fallback_z
		return
	var sort_position = world_position + Vector2(node.get_meta("sort_anchor_offset", Vector2.ZERO))
	var sort_metric = _get_view_sort_metric(sort_position)
	var focus_metric = _get_view_sort_metric(focus_position)
	node.z_index = int(round(sort_metric - focus_metric + resolved_bias))


func set_view_rotation_index(index):
	set_view_rotation_angle(float(posmod(index, 8)) * (PI / 4.0), true)


func set_view_rotation_angle(angle, force_sort = false):
	if is_equal_approx(view_rotation_angle, angle) and not force_sort:
		return
	view_rotation_angle = angle
	var should_resort = force_sort or abs(view_rotation_angle - sort_rotation_angle) >= VIEW_SORT_ROTATION_STEP
	if should_resort:
		sort_rotation_angle = view_rotation_angle
	_apply_view_rotation_to_scene(should_resort)


func get_tree_one_cover_factor(point):
	if underground_active:
		return 0.0
	var profile = _get_nearest_overlay_profile(point)
	if profile["type"] != 1:
		return 0.0
	return profile["strength"]


func get_tree_zero_cover_factor(point):
	if underground_active:
		return 0.0
	var profile = _get_nearest_overlay_profile(point)
	if profile["type"] != 0:
		return 0.0
	return profile["strength"]


func get_tree_two_cover_factor(point):
	if underground_active:
		return 0.0
	var profile = _get_nearest_overlay_profile(point)
	if profile["type"] != 2:
		return 0.0
	return profile["strength"]


func get_active_omen_sites():
	var sites = []
	for clearing in active_clearings:
		if clearing.get("is_omen", false) and not resolved_omen_sites.has(clearing["site_id"]):
			sites.append(clearing)
	return sites


func resolve_omen_site(site_id):
	resolved_omen_sites[site_id] = true


func is_in_safe_clearing(point):
	for clearing in active_clearings:
		if clearing.get("is_omen", false):
			continue
		if point.distance_to(clearing["center"]) <= clearing["inner_radius"] * 0.96:
			return true
	return false


func get_surface_at(point):
	if underground_active:
		return "ground"
	if is_point_in_water(point):
		return "water"
	return "ground"


func get_tree_speed_factor(point):
	if underground_active:
		return 1.0
	var strongest = 0.0

	for entry in active_tree_entries:
		var distance = point.distance_to(entry["slow_center"])
		var radius = entry["slow_radius"]
		if distance >= radius:
			continue
		var local = 1.0 - smoothstep(radius * 0.34, radius, distance)
		strongest = max(strongest, local)

	return lerp(1.0, 0.2, strongest)


func get_tree_cover_factor(point):
	if underground_active:
		return 0.0
	var accumulated = 0.0

	for entry in active_tree_entries:
		if entry.get("dead", false):
			continue
		if entry["texture_index"] == 1:
			continue
		var distance = point.distance_to(entry["canopy_center"])
		var radius = entry["overlay_radius"]
		if distance >= radius:
			continue
		var local = 1.0 - smoothstep(radius * 0.16, radius, distance)
		accumulated += local * 0.48

	return clamp(accumulated, 0.0, 1.0)


func _get_nearest_overlay_profile(point):
	var best_score = INF
	var best_strength = 0.0
	var best_type = -1
	for entry in active_tree_entries:
		if entry.get("dead", false):
			continue
		var distance = point.distance_to(entry["canopy_center"])
		var radius = entry["overlay_radius"] * (1.04 if entry["texture_index"] == 1 else 1.0)
		if distance >= radius:
			continue
		var inner = radius * (0.12 if entry["texture_index"] == 1 else 0.16)
		var local = 1.0 - smoothstep(inner, radius, distance)
		var score = distance / max(radius, 0.001)
		if score < best_score:
			best_score = score
			best_strength = local
			best_type = entry["texture_index"]
	return {
		"type": best_type,
		"strength": clamp(best_strength, 0.0, 1.0)
	}


func get_tree_shadow_factor(point):
	var strongest = 0.0
	for entry in active_tree_entries:
		var distance = point.distance_to(entry["canopy_center"])
		var radius = entry["overlay_radius"] * 0.92
		if distance >= radius:
			continue
		var local = 1.0 - smoothstep(radius * 0.2, radius, distance)
		strongest = max(strongest, local)
	return 1.0 - clamp(strongest * 0.82, 0.0, 0.82)


func _get_nearby_tree_shadow_factor(point):
	var strongest = 0.0
	var center_chunk = _world_to_chunk(point)
	for chunk_x in range(center_chunk.x - 1, center_chunk.x + 2):
		for chunk_y in range(center_chunk.y - 1, center_chunk.y + 2):
			var chunk_coord = Vector2i(chunk_x, chunk_y)
			if not _is_chunk_inside_world(chunk_coord):
				continue
			var key = _chunk_key(chunk_coord)
			if not active_chunks.has(key):
				continue
			var chunk_data = active_chunks[key]
			if not bool(chunk_data.get("active", true)):
				continue
			for entry in chunk_data.get("trees", []):
				var distance = point.distance_to(entry["canopy_center"])
				var radius = entry["overlay_radius"] * 0.92
				if distance >= radius:
					continue
				var local = 1.0 - smoothstep(radius * 0.2, radius, distance)
				strongest = max(strongest, local)
	return 1.0 - clamp(strongest * 0.82, 0.0, 0.82)


func _get_cached_shadow_factor(node, point):
	if node != null and node.has_meta("light_shadow_factor"):
		return float(node.get_meta("light_shadow_factor"))
	var shadow_factor = _get_nearby_tree_shadow_factor(point)
	if node != null:
		node.set_meta("light_shadow_factor", shadow_factor)
	return shadow_factor


func _apply_sun_to_tree_entry(entry):
	if entry == null:
		return
	var sprite = entry.get("sprite", null)
	var cast_shadow = entry.get("cast_shadow", null)
	var shadow = entry.get("shadow", null)
	if not is_instance_valid(sprite) or not is_instance_valid(cast_shadow) or not is_instance_valid(shadow):
		return
	var shadows_enabled = _use_world_shadows()
	cast_shadow.visible = shadows_enabled
	shadow.visible = shadows_enabled
	if shadows_enabled:
		cast_shadow.position = entry["position"] + sun_apply_shadow_vector * 56.0 + Vector2(0, 42 + entry.get("layering_offset", 0.0))
		cast_shadow.modulate = sun_apply_cast_shadow_color
		shadow.position = entry["position"] + (sun_apply_shadow_vector * 30.0 + Vector2(0, 28 + entry.get("layering_offset", 0.0)))
		shadow.modulate = sun_apply_shadow_color
	if sprite.material is ShaderMaterial and not bool(sprite.get_meta("shared_tree_material", false)):
		var material = sprite.material
		material.set_shader_parameter("light_direction", sun_screen_direction)
		if graphics_quality == GRAPHICS_QUALITY_LOW or graphics_quality == GRAPHICS_QUALITY_EXTRA_LOW:
			material.set_shader_parameter("ambient_strength", 0.42)
			material.set_shader_parameter("diffuse_strength", 0.0)
		else:
			material.set_shader_parameter("ambient_strength", lerp(0.03, 0.58, daylight_amount))
			material.set_shader_parameter("diffuse_strength", lerp(0.0, 0.38, daylight_amount))
		material.set_shader_parameter("flip_x", -1.0 if sprite.scale.x < 0.0 else 1.0)
	if sun_apply_requires_manual_sort or abs(sort_rotation_angle) > 0.001:
		apply_view_sort_to_node(sprite, sprite.global_position)
		if shadows_enabled:
			apply_view_sort_to_node(cast_shadow, cast_shadow.global_position)
			apply_view_sort_to_node(shadow, shadow.global_position)


func _apply_sun_to_cattail(patch):
	if not is_instance_valid(patch):
		return
	var shadow_factor = _get_cached_shadow_factor(patch, patch.position)
	if patch.material is ShaderMaterial:
		patch.material.set_shader_parameter("light_direction", sun_screen_direction)
	patch.set_shadow_factor(shadow_factor * lerp(0.45, 1.0, daylight_amount))
	if sun_apply_requires_manual_sort or abs(sort_rotation_angle) > 0.001:
		apply_view_sort_to_node(patch, patch.global_position)


func _apply_sun_to_ground_prop(sprite):
	if not is_instance_valid(sprite):
		return
	if sprite.material is ShaderMaterial:
		var ground_material = sprite.material
		var shadow_factor = _get_cached_shadow_factor(sprite, sprite.global_position)
		ground_material.set_shader_parameter("light_direction", sun_screen_direction)
		if graphics_quality == GRAPHICS_QUALITY_LOW or graphics_quality == GRAPHICS_QUALITY_EXTRA_LOW:
			ground_material.set_shader_parameter("ambient_strength", 0.4)
			ground_material.set_shader_parameter("diffuse_strength", 0.0)
		else:
			ground_material.set_shader_parameter("ambient_strength", lerp(0.02, 0.58, shadow_factor * lerp(0.25, 1.0, daylight_amount)))
			ground_material.set_shader_parameter("diffuse_strength", lerp(0.0, 0.34, shadow_factor * lerp(0.2, 1.0, daylight_amount)))
		ground_material.set_shader_parameter("flip_x", float(sprite.get_meta("light_flip_x", 1.0)))
	apply_view_sort_to_node(sprite, sprite.global_position)
	_update_ground_prop_shadow(sprite)


func _apply_sun_to_scene_immediate():
	sun_apply_shadow_vector = sun_ground_direction.normalized()
	sun_apply_cast_shadow_color = Color(0.01, 0.02, 0.02, 0.08 + global_shadow_strength * 0.14)
	sun_apply_shadow_color = Color(0.03, 0.04, 0.03, 0.14 + global_shadow_strength * 0.2)
	sun_apply_requires_manual_sort = abs(sort_rotation_angle) > 0.001
	for entry in active_tree_entries:
		_apply_sun_to_tree_entry(entry)
	for patch in active_cattails:
		_apply_sun_to_cattail(patch)
	for chunk_data in active_chunks.values():
		if not bool(chunk_data.get("active", true)):
			continue
		for sprite in chunk_data.get("ground_props", []):
			_apply_sun_to_ground_prop(sprite)


func is_point_in_water(point):
	if underground_active:
		return false
	return is_point_near_water(point, 0.0)


func is_point_near_water(point, extra_margin = 0.0):
	if underground_active:
		return false
	for segment in stream_segments:
		if point.x < segment["min_x"] - segment["max_half_width"] - extra_margin:
			continue
		if point.x > segment["max_x"] + segment["max_half_width"] + extra_margin:
			continue
		var distance = _closest_point_on_segment(point, segment["from"], segment["to"]).distance_to(point)
		var width = lerp(segment["width_from"], segment["width_to"], _segment_progress(point, segment))
		if distance < width * 0.48 + extra_margin:
			return true
	return false


func get_water_audio_factor(point):
	if underground_active:
		return 0.0
	var nearest = INF
	for segment in stream_segments:
		if point.x < segment["min_x"] - 900.0:
			continue
		if point.x > segment["max_x"] + 900.0:
			continue
		var closest = _closest_point_on_segment(point, segment["from"], segment["to"])
		nearest = min(nearest, closest.distance_to(point))

	var factor = clamp(1.0 - (nearest / 820.0), 0.0, 1.0)
	return pow(factor, 1.22)


func get_light_factor(point):
	if underground_active:
		var cave_falloff = 0.0
		if stone_biome_rect != Rect2():
			var underground_entry = get_stone_cave_underground_position()
			cave_falloff = 1.0 - smoothstep(STONE_CAVE_TRIGGER_RADIUS * 1.0, STONE_CAVE_TRIGGER_RADIUS * 4.4, point.distance_to(underground_entry))
		return clamp(0.03 + cave_falloff * 0.09, 0.0, 0.12)
	var factor = daylight_amount * 0.36
	if not _use_full_sun_graphics():
		return clamp(factor, 0.0, 1.0)

	for patch in light_patches:
		var radius = patch["radius"]
		var dist = point.distance_to(patch["center"])
		if dist < radius:
			factor = max(factor, lerp(daylight_amount * 0.48, 1.0, 1.0 - dist / radius))

	for shaft in sun_shafts:
		var closest = _closest_point_on_segment(point, shaft["origin"], shaft["end"])
		var lateral = closest.distance_to(point)
		if lateral < shaft["half_width"]:
			var local = 1.0 - lateral / shaft["half_width"]
			factor = max(factor, local * 0.86 * sun_beam_amount)

	return clamp(factor, 0.0, 1.0)


func _update_day_cycle(delta):
	var next_time = time_of_day + delta * day_cycle_time_scale
	var night_start = DAWN_DURATION + DAY_DURATION + DUSK_DURATION
	waiting_for_night_hold = false

	time_of_day = wrapf(next_time, 0.0, DAY_CYCLE_DURATION)

	_apply_day_cycle()


func _update_weather(delta):
	if not RAIN_ENABLED:
		rain_amount = 0.0
		rain_target = 0.0
		weather_timer = 0.0
		weather_duration = 999999.0
		return
	weather_timer += delta
	if weather_timer >= weather_duration:
		weather_timer = 0.0
		if rain_target > 0.4:
			rain_target = 0.0
			weather_duration = randf_range(180.0, 600.0)
		else:
			rain_target = randf_range(0.55, 1.0)
			weather_duration = randf_range(180.0, 600.0)

	var weather_blend = min(delta * 0.18, 1.0)
	rain_amount = lerp(rain_amount, rain_target, weather_blend)


func _apply_day_cycle(force = false):
	var prev_daylight = daylight_amount
	var prev_direction = sun_screen_direction
	var night_start = DAWN_DURATION + DAY_DURATION + DUSK_DURATION

	if time_of_day < DAWN_DURATION:
		var t = time_of_day / DAWN_DURATION
		daylight_amount = lerp(0.14, 0.78, t)
		sun_beam_amount = lerp(0.14, 0.58, t)
		global_ground_brightness = lerp(0.48, 0.9, t)
		global_shadow_strength = lerp(0.92, 0.68, t)
		sun_screen_direction = Vector2(0.96, -0.22).lerp(Vector2(0.44, -0.9), t).normalized()
		sun_color = Color(0.94, 0.68, 0.44, lerp(0.028, 0.052, t))
		sky_tint = Color(0.8, 0.58, 0.45, lerp(0.1, 0.05, t))
	elif time_of_day < DAWN_DURATION + DAY_DURATION:
		var t = (time_of_day - DAWN_DURATION) / DAY_DURATION
		daylight_amount = lerp(0.78, 1.0, t)
		sun_beam_amount = lerp(0.58, 0.3, t)
		global_ground_brightness = lerp(0.9, 1.0, t)
		global_shadow_strength = lerp(0.68, 0.56, t)
		sun_screen_direction = Vector2(0.44, -0.9).lerp(Vector2(-0.08, -1.0), t).normalized()
		sun_color = Color(0.88, 0.82, 0.66, lerp(0.052, 0.032, t))
		sky_tint = Color(0.64, 0.72, 0.68, lerp(0.05, 0.03, t))
	elif time_of_day < night_start:
		var t = (time_of_day - DAWN_DURATION - DAY_DURATION) / DUSK_DURATION
		daylight_amount = lerp(0.94, 0.16, t)
		sun_beam_amount = lerp(0.3, 0.08, t)
		global_ground_brightness = lerp(0.96, 0.5, t)
		global_shadow_strength = lerp(0.58, 0.9, t)
		sun_screen_direction = Vector2(-0.08, -1.0).lerp(Vector2(-0.95, -0.26), t).normalized()
		sun_color = Color(0.93, 0.56, 0.36, lerp(0.04, 0.024, t))
		sky_tint = Color(0.72, 0.46, 0.34, lerp(0.06, 0.11, t))
	else:
		var t = (time_of_day - night_start) / NIGHT_DURATION
		daylight_amount = lerp(0.1, 0.12, sin(t * PI) * 0.24)
		sun_beam_amount = 0.0
		global_ground_brightness = 0.32
		global_shadow_strength = 1.0
		sun_screen_direction = Vector2(-0.9, -0.3)
		sun_color = Color(0.36, 0.42, 0.54, 0.0)
		sky_tint = Color(0.1, 0.14, 0.18, 0.05)

	sun_ground_direction = Vector2(-sun_screen_direction.x, -sun_screen_direction.y).normalized()

	var refresh_bucket = int(floor(time_of_day / 6.0))
	var direction_delta = prev_direction.distance_to(sun_screen_direction)
	if force or refresh_bucket != last_sun_refresh_bucket or abs(prev_daylight - daylight_amount) > 0.035 or direction_delta > 0.06:
		var day_cycle_start_us = Time.get_ticks_usec()
		last_sun_refresh_bucket = refresh_bucket
		var uses_dynamic_lighting = _use_full_sun_graphics() or _use_world_shadows()
		if uses_dynamic_lighting:
			var rebuild_lighting_start_us = Time.get_ticks_usec()
			_rebuild_active_chunk_lighting()
			_record_profiler_section("world.day_cycle.lighting_rebuild", rebuild_lighting_start_us)
			var light_features_start_us = Time.get_ticks_usec()
			_refresh_light_features()
			_record_profiler_section("world.day_cycle.light_features", light_features_start_us)
			var light_visuals_start_us = Time.get_ticks_usec()
			_refresh_light_visuals()
			_record_profiler_section("world.day_cycle.light_visuals", light_visuals_start_us)
			_schedule_sun_apply(force or player_ref == null)
		else:
			_record_profiler_section("world.day_cycle.lighting_rebuild", Time.get_ticks_usec())
			_record_profiler_section("world.day_cycle.light_features", Time.get_ticks_usec())
			_record_profiler_section("world.day_cycle.light_visuals", Time.get_ticks_usec())
		if water_renderer != null:
			water_renderer.set_daylight(daylight_amount, sun_color)
		var redraw_start_us = Time.get_ticks_usec()
		_request_redraw("day_cycle")
		_record_profiler_section("world.day_cycle.redraw", redraw_start_us)
		_record_profiler_section("world.day_cycle.total", day_cycle_start_us)


func _draw():
	var draw_start_us = Time.get_ticks_usec()
	var tiles_start_us = Time.get_ticks_usec()
	if graphics_quality == GRAPHICS_QUALITY_EXTRA_LOW:
		_draw_ground_tiles_extra_low()
	else:
		_draw_ground_tiles()
	if profiler != null:
		profiler.record_section("world.draw.tiles", float(Time.get_ticks_usec() - tiles_start_us) / 1000.0)
	var overlays_ms = 0.0
	var clearings_ms = 0.0
	if graphics_quality != GRAPHICS_QUALITY_EXTRA_LOW:
		var overlays_start_us = Time.get_ticks_usec()
		_draw_ground_overlays()
		overlays_ms = float(Time.get_ticks_usec() - overlays_start_us) / 1000.0
		var clearings_start_us = Time.get_ticks_usec()
		_draw_clearings()
		clearings_ms = float(Time.get_ticks_usec() - clearings_start_us) / 1000.0
	if profiler != null:
		profiler.record_section("world.draw.overlays", overlays_ms)
		profiler.record_section("world.draw.clearings", clearings_ms)
		var total_ms = float(Time.get_ticks_usec() - draw_start_us) / 1000.0
		profiler.add_bucket_ms("draw", total_ms)
		profiler.record_section("world.draw.total", total_ms)


func _request_redraw(reason: String):
	redraw_requests += 1
	if profiler != null:
		profiler.set_context("last_redraw_reason", reason)
	queue_redraw()


func _draw_ground_tiles():
	var draw_rect = _get_visible_world_rect().intersection(WORLD_RECT)
	if draw_rect.size.x <= 0.0 or draw_rect.size.y <= 0.0:
		return
	var underground_rect = get_underground_walkable_rect()
	var tile_world_size = _get_ground_tile_draw_size()
	var tile_size = Vector2(tile_world_size, tile_world_size)
	if graphics_quality != GRAPHICS_QUALITY_HIGH:
		_draw_ground_tiles_reduced(draw_rect, underground_rect, tile_size)
		return
	var start_x = floor(draw_rect.position.x / tile_size.x) * tile_size.x
	var start_y = floor(draw_rect.position.y / tile_size.y) * tile_size.y
	var end_x = draw_rect.end.x + tile_size.x
	var end_y = draw_rect.end.y + tile_size.y

	var y = start_y
	while y <= end_y:
		var x = start_x
		while x <= end_x:
			var pos = Vector2(x, y)
			var center = pos + tile_size * 0.5
			if underground_transition > 0.001 and underground_rect.has_point(center):
				x += tile_size.x
				continue
			var noise = terrain_noise.get_noise_2dv(center)
			var moisture = terrain_noise.get_noise_2d(center.x * 0.53, center.y * 0.53)
			var tint = Color(0.25, 0.26, 0.21).lerp(Color(0.43, 0.43, 0.34), (noise + 1.0) * 0.5)
			tint = tint.lerp(Color(0.33, 0.39, 0.3), (moisture + 1.0) * 0.16)
			var radiation_blend = _get_radiation_zone_blend(center)
			var radiation_tint = tint.lerp(Color(0.34, 0.43, 0.28), 0.34)
			var day_mix = smoothstep(0.22, 0.72, daylight_amount)
			tint = tint.lerp(tint * global_ground_brightness, day_mix)
			tint = tint.lerp(sky_tint, sky_tint.a * 0.55 * day_mix)
			radiation_tint = radiation_tint.lerp(radiation_tint * global_ground_brightness, day_mix)
			radiation_tint = radiation_tint.lerp(sky_tint, sky_tint.a * 0.55 * day_mix)
			var stone_blend = _get_stone_biome_blend(center)
			var fully_in_stone_biome = is_point_in_stone_biome(center)
			if not fully_in_stone_biome:
				draw_texture_rect_region(
					GROUND_TEXTURE,
					Rect2(pos, tile_size),
					Rect2(Vector2.ZERO, GROUND_TEXTURE.get_size()),
					tint
				)
				if radiation_blend > 0.001:
					draw_texture_rect_region(
						GROUND2_TEXTURE,
						Rect2(pos, tile_size),
						Rect2(Vector2.ZERO, GROUND2_TEXTURE.get_size()),
						Color(radiation_tint.r, radiation_tint.g, radiation_tint.b, radiation_blend)
					)
			if fully_in_stone_biome:
				_draw_ground3_tile(pos, tile_size, center, 1.0, false)
			elif stone_blend > 0.001:
				_draw_ground3_tile(pos, tile_size, center, stone_blend, false)
			x += tile_size.x
		y += tile_size.y
	if underground_transition > 0.001:
		_draw_underground_tiles(_get_visible_world_rect(), tile_size)


func _draw_ground_tiles_extra_low():
	var draw_rect = _get_visible_world_rect().intersection(WORLD_RECT)
	if draw_rect.size.x <= 0.0 or draw_rect.size.y <= 0.0:
		return
	var underground_rect = get_underground_walkable_rect()
	var tile_size = Vector2(200.0, 200.0)
	var start_x = floor(draw_rect.position.x / tile_size.x) * tile_size.x
	var start_y = floor(draw_rect.position.y / tile_size.y) * tile_size.y
	var end_x = draw_rect.end.x + tile_size.x
	var end_y = draw_rect.end.y + tile_size.y

	var y = start_y
	while y <= end_y:
		var x = start_x
		while x <= end_x:
			var pos = Vector2(x, y)
			var center = pos + tile_size * 0.5
			if underground_transition > 0.001 and underground_rect.has_point(center):
				x += tile_size.x
				continue
			if is_point_in_stone_biome(center):
				var source_rect = Rect2(
					Vector2(0.0, float(_get_ground3_variation(center)) * STONE_GROUND_TILE_SIZE),
					Vector2(STONE_GROUND_TILE_SIZE, STONE_GROUND_TILE_SIZE)
				)
				draw_texture_rect_region(
					GROUND3_TEXTURE,
					Rect2(pos, tile_size),
					source_rect,
					Color(0.24, 0.25, 0.25, 1.0)
				)
			else:
				var tint = Color(0.29, 0.31, 0.25, 1.0)
				if is_point_in_radiation_zone(center):
					tint = Color(0.3, 0.36, 0.24, 1.0)
				draw_texture_rect_region(
					GROUND_TEXTURE,
					Rect2(pos, tile_size),
					Rect2(Vector2.ZERO, GROUND_TEXTURE.get_size()),
					tint
				)
			x += tile_size.x
		y += tile_size.y
	if underground_transition > 0.001:
		_draw_underground_tiles(_get_visible_world_rect(), tile_size)


func _draw_ground_tiles_reduced(draw_rect, underground_rect, tile_size):
	var start_x = floor(draw_rect.position.x / tile_size.x) * tile_size.x
	var start_y = floor(draw_rect.position.y / tile_size.y) * tile_size.y
	var end_x = draw_rect.end.x + tile_size.x
	var end_y = draw_rect.end.y + tile_size.y
	var base_ground_tint = Color(0.3, 0.32, 0.27, 1.0)
	var radiation_ground_tint = Color(0.3, 0.36, 0.24, 1.0)
	var stone_ground_tint = Color(0.25, 0.26, 0.26, 1.0)

	var y = start_y
	while y <= end_y:
		var x = start_x
		while x <= end_x:
			var pos = Vector2(x, y)
			var center = pos + tile_size * 0.5
			if underground_transition > 0.001 and underground_rect.has_point(center):
				x += tile_size.x
				continue
			if is_point_in_stone_biome(center):
				var source_rect = Rect2(
					Vector2(0.0, float(_get_ground3_variation(center)) * STONE_GROUND_TILE_SIZE),
					Vector2(STONE_GROUND_TILE_SIZE, STONE_GROUND_TILE_SIZE)
				)
				draw_texture_rect_region(
					GROUND3_TEXTURE,
					Rect2(pos, tile_size),
					source_rect,
					stone_ground_tint
				)
			else:
				var tint = base_ground_tint
				if is_point_in_radiation_zone(center):
					tint = radiation_ground_tint
				draw_texture_rect_region(
					GROUND_TEXTURE,
					Rect2(pos, tile_size),
					Rect2(Vector2.ZERO, GROUND_TEXTURE.get_size()),
					tint
				)
			x += tile_size.x
		y += tile_size.y
	if underground_transition > 0.001:
		_draw_underground_tiles(_get_visible_world_rect(), tile_size)


func _get_ground_tile_draw_size():
	match graphics_quality:
		GRAPHICS_QUALITY_MEDIUM:
			return 180.0
		GRAPHICS_QUALITY_LOW:
			return 220.0
		GRAPHICS_QUALITY_EXTRA_LOW:
			return 200.0
		_:
			return GROUND_TILE_WORLD_SIZE


func _draw_ground3_tile(pos, tile_size, center, blend, underground):
	var variation = _get_ground3_variation(center)
	var source_rect = Rect2(
		Vector2(0.0, float(variation) * STONE_GROUND_TILE_SIZE),
		Vector2(STONE_GROUND_TILE_SIZE, STONE_GROUND_TILE_SIZE)
	)
	var noise = terrain_noise.get_noise_2dv(center * 0.92)
	var moisture = terrain_noise.get_noise_2d(center.x * 0.0048, center.y * 0.0048)
	var tint = Color(0.26, 0.27, 0.26).lerp(Color(0.44, 0.45, 0.43), (noise + 1.0) * 0.5)
	tint = tint.lerp(Color(0.32, 0.34, 0.35), (moisture + 1.0) * 0.18)
	tint = tint.lerp(Color(0.24, 0.25, 0.25), 0.16)
	if underground:
		tint = tint.lerp(Color(0.07, 0.07, 0.08), 0.72)
		tint *= 0.58
	else:
		var shadow_factor = _get_nearby_tree_shadow_factor(center)
		var day_mix = smoothstep(0.22, 0.72, daylight_amount)
		var night_factor = lerp(0.38, 1.0, clamp(daylight_amount * 1.12, 0.0, 1.0))
		tint *= night_factor
		tint = tint.lerp(tint * global_ground_brightness * 0.58, day_mix)
		tint = tint.lerp(sky_tint, sky_tint.a * 0.48 * day_mix)
		tint *= lerp(0.34, 1.0, shadow_factor)
	tint.a = blend
	draw_texture_rect_region(
		GROUND3_TEXTURE,
		Rect2(pos, tile_size),
		source_rect,
		tint
	)


func _draw_underground_tiles(visible_rect, tile_size):
	var underground_rect = visible_rect.intersection(get_underground_walkable_rect())
	if underground_rect.size.x <= 0.0 or underground_rect.size.y <= 0.0:
		return
	var start_x = floor(underground_rect.position.x / tile_size.x) * tile_size.x
	var start_y = floor(underground_rect.position.y / tile_size.y) * tile_size.y
	var end_x = underground_rect.end.x + tile_size.x
	var end_y = underground_rect.end.y + tile_size.y
	var y = start_y
	while y <= end_y:
		var x = start_x
		while x <= end_x:
			var draw_pos = Vector2(x, y)
			var center = draw_pos + tile_size * 0.5
			_draw_ground3_tile(draw_pos, tile_size, center, underground_transition, true)
			x += tile_size.x
		y += tile_size.y
	draw_rect(underground_rect, Color(0.0, 0.0, 0.0, 0.34 * underground_transition), true)
	var ceiling_rect = Rect2(
		Vector2(underground_rect.position.x, underground_rect.position.y - 24.0),
		Vector2(underground_rect.size.x, 230.0)
	)
	draw_rect(ceiling_rect, Color(0.01, 0.01, 0.01, 0.5 * underground_transition), true)


func _get_ground3_variation(point):
	var tile_x = int(floor(point.x / STONE_GROUND_TILE_SIZE))
	var tile_y = int(floor(point.y / STONE_GROUND_TILE_SIZE))
	var hash_value = abs(tile_x * 92821 + tile_y * 68917 + int(world_seed))
	return hash_value % STONE_GROUND_VARIATION_COUNT


func _get_underground_ceiling_y(world_x):
	var underground_rect = get_underground_walkable_rect()
	var y = underground_rect.position.y + UNDERGROUND_ROOT_TOP_OFFSET
	y += sin((world_x + float(world_seed) * 13.0) * 0.0021) * 14.0
	y += sin((world_x + float(world_seed) * 7.0) * 0.0014) * 8.0
	return y


func _generate_underground_ceiling_props(local_rng, chunk_origin, chunk_data):
	var underground_rect = get_underground_walkable_rect()
	var chunk_rect = Rect2(chunk_origin, Vector2.ONE * CHUNK_SIZE)
	if not chunk_rect.intersects(underground_rect):
		return
	var spacing = ROOTS_TEXTURE.get_width() * UNDERGROUND_ROOT_BASE_SCALE * UNDERGROUND_ROOT_SPACING_SCALE
	var start_x = floor((chunk_rect.position.x - spacing) / spacing) * spacing
	var end_x = chunk_rect.end.x + spacing
	var x = start_x
	while x <= end_x:
		var sway = sin((x + float(world_seed) * 13.0) * 0.0021) * 14.0
		var anchor_x = x + sway
		var sample_seed = _hash_position(Vector2(anchor_x, underground_rect.position.y))
		var root_rng = RandomNumberGenerator.new()
		root_rng.seed = sample_seed + 4901
		var scale = UNDERGROUND_ROOT_BASE_SCALE + sin((x + float(world_seed) * 7.0) * 0.0014) * 0.08
		scale += root_rng.randf_range(-0.04, 0.04)
		var root = _acquire_pooled_sprite(pooled_ceiling_props, ceiling_layer)
		root.texture = ROOTS_TEXTURE
		root.centered = false
		root.position = Vector2(anchor_x, _get_underground_ceiling_y(anchor_x))
		root.offset = Vector2(-ROOTS_TEXTURE.get_width() * 0.5, 0.0)
		root.scale = Vector2.ONE * max(scale, 0.56)
		root.rotation = root_rng.randf_range(-0.035, 0.035)
		root.modulate = Color(0.18, 0.15, 0.12, 0.86)
		root.z_as_relative = false
		root.z_index = 12
		chunk_data["ceiling_props"].append(root)
		x += spacing


func _draw_ground_overlays():
	if underground_active and underground_transition >= 0.98:
		return
	var draw_rect = _get_visible_world_rect().intersection(WORLD_RECT)
	if draw_rect.size.x <= 0.0 or draw_rect.size.y <= 0.0:
		return
	var overlay_chunk_start_x = maxi(int(floor(draw_rect.position.x / CHUNK_SIZE)) - 1, world_chunk_min.x)
	var overlay_chunk_end_x = mini(int(floor(draw_rect.end.x / CHUNK_SIZE)) + 1, world_chunk_max.x)
	var overlay_chunk_start_y = maxi(int(floor(draw_rect.position.y / CHUNK_SIZE)) - 1, world_chunk_min.y)
	var overlay_chunk_end_y = mini(int(floor(draw_rect.end.y / CHUNK_SIZE)) + 1, world_chunk_max.y)

	for chunk_x in range(overlay_chunk_start_x, overlay_chunk_end_x + 1):
		for chunk_y in range(overlay_chunk_start_y, overlay_chunk_end_y + 1):
			var overlay_rng = RandomNumberGenerator.new()
			overlay_rng.seed = _chunk_seed(Vector2i(chunk_x, chunk_y)) + 17
			for index in range(5):
				var center = Vector2(
					chunk_x * CHUNK_SIZE + overlay_rng.randf_range(80.0, CHUNK_SIZE - 80.0),
					chunk_y * CHUNK_SIZE + overlay_rng.randf_range(80.0, CHUNK_SIZE - 80.0)
				)
				var radius = overlay_rng.randf_range(120.0, 280.0)
				var alpha = 0.045
				if index % 2 == 0:
					alpha = 0.072
				var color = Color(0.16, 0.22, 0.17, alpha)
				if index == 0:
					color = Color(0.81, 0.76, 0.62, 0.038 * daylight_amount * daylight_amount)
				else:
					color.a *= lerp(0.22, 1.0, daylight_amount)
				if light_disk_texture != null:
					for layer in range(3):
						var offset = Vector2(
							overlay_rng.randf_range(-radius * 0.2, radius * 0.2),
							overlay_rng.randf_range(-radius * 0.18, radius * 0.18)
						)
						var size = Vector2(
							radius * overlay_rng.randf_range(1.5, 2.1),
							radius * overlay_rng.randf_range(1.25, 1.9)
						)
						var rect = Rect2(center + offset - size * 0.5, size)
						var layer_alpha = color.a * (0.72 - float(layer) * 0.18)
						draw_texture_rect(light_disk_texture, rect, false, Color(color.r, color.g, color.b, layer_alpha))
				else:
					draw_colored_polygon(_make_blob(overlay_rng, center, radius, 8, 0.26), color)

	draw_rect(draw_rect, Color(0.82, 0.78, 0.66, 0.018 * daylight_amount), true)
	draw_rect(draw_rect, Color(0.03, 0.05, 0.04, lerp(0.12, 0.08, daylight_amount)), true)


func _draw_clearings():
	if underground_active and underground_transition >= 0.98:
		return
	for clearing in active_clearings:
		_draw_soft_clearing(clearing)


func _clear_loaded_content():
	pending_initial_chunks.clear()
	pending_initial_chunk_total = 0
	pending_runtime_chunks.clear()
	pending_runtime_desired.clear()
	runtime_chunk_refresh_active = false
	sun_apply_pending = false
	sun_apply_tree_entries.clear()
	sun_apply_cattail_entries.clear()
	sun_apply_ground_chunk_keys.clear()
	sun_apply_tree_index = 0
	sun_apply_cattail_index = 0
	sun_apply_ground_chunk_index = 0
	sun_apply_ground_prop_index = 0
	for chunk_key in active_chunks.keys():
		_free_chunk(active_chunks[chunk_key])
	active_chunks.clear()
	active_tree_entries.clear()
	_clear_cattails()
	active_clearings.clear()
	active_world_obstacles.clear()
	light_patches.clear()
	sun_shafts.clear()
	_clear_light_visuals()
	stream_points.clear()
	stream_widths.clear()
	stream_segments.clear()
	stream_left_bank_points.clear()
	stream_right_bank_points.clear()
	stream_polygon = PackedVector2Array()
	stream_uv = PackedVector2Array()
	stream_bank_polygon = PackedVector2Array()
	stream_bank_uv = PackedVector2Array()
	_clear_sprite_pool(pooled_tree_sprites)
	_clear_sprite_pool(pooled_tree_cast_shadows)
	_clear_sprite_pool(pooled_tree_shadows)
	_clear_sprite_pool(pooled_ground_props)
	_clear_sprite_pool(pooled_ground_prop_shadows)
	_clear_sprite_pool(pooled_ceiling_props)
	_clear_cattail_pool()


func _configure_world_bounds():
	world_chunk_min = Vector2i(-int(floor(float(WORLD_CHUNK_SIZE.x) * 0.5)), -int(floor(float(WORLD_CHUNK_SIZE.y) * 0.5)))
	world_chunk_max = world_chunk_min + WORLD_CHUNK_SIZE - Vector2i.ONE
	var boundary_margin = CHUNK_SIZE * float(WORLD_EDGE_RING_CHUNKS)
	walkable_world_rect = WORLD_RECT.grow(-boundary_margin)


func _clear_sprite_pool(pool):
	for sprite in pool:
		if is_instance_valid(sprite):
			sprite.free()
	pool.clear()


func _acquire_pooled_sprite(pool, parent_node):
	var sprite = pool.pop_back() if not pool.is_empty() else Sprite2D.new()
	if sprite.get_parent() != parent_node:
		if sprite.get_parent() != null:
			sprite.get_parent().remove_child(sprite)
		parent_node.add_child(sprite)
	sprite.visible = true
	sprite.centered = true
	sprite.position = Vector2.ZERO
	sprite.rotation = 0.0
	sprite.scale = Vector2.ONE
	sprite.skew = 0.0
	sprite.offset = Vector2.ZERO
	sprite.modulate = Color.WHITE
	if sprite.has_meta("light_shadow_factor"):
		sprite.remove_meta("light_shadow_factor")
	if sprite.has_meta("sort_bias"):
		sprite.remove_meta("sort_bias")
	if sprite.has_meta("sort_anchor_offset"):
		sprite.remove_meta("sort_anchor_offset")
	if sprite.has_meta("view_billboard"):
		sprite.remove_meta("view_billboard")
	if sprite.has_meta("ground_shadow_sprite"):
		sprite.remove_meta("ground_shadow_sprite")
	if sprite.has_meta("ground_shadow_offset"):
		sprite.remove_meta("ground_shadow_offset")
	if sprite.has_meta("ground_shadow_scale"):
		sprite.remove_meta("ground_shadow_scale")
	return sprite


func _release_pooled_sprite(sprite, pool):
	if not is_instance_valid(sprite):
		return
	if sprite.get_parent() != null:
		sprite.get_parent().remove_child(sprite)
	sprite.visible = false
	sprite.texture = null
	sprite.material = null
	sprite.position = Vector2.ZERO
	sprite.rotation = 0.0
	sprite.scale = Vector2.ONE
	sprite.skew = 0.0
	sprite.offset = Vector2.ZERO
	sprite.modulate = Color(1.0, 1.0, 1.0, 0.0)
	if sprite.has_meta("light_shadow_factor"):
		sprite.remove_meta("light_shadow_factor")
	if sprite.has_meta("sort_bias"):
		sprite.remove_meta("sort_bias")
	if sprite.has_meta("sort_anchor_offset"):
		sprite.remove_meta("sort_anchor_offset")
	if sprite.has_meta("view_billboard"):
		sprite.remove_meta("view_billboard")
	if sprite.has_meta("ground_shadow_sprite"):
		sprite.remove_meta("ground_shadow_sprite")
	if sprite.has_meta("ground_shadow_offset"):
		sprite.remove_meta("ground_shadow_offset")
	if sprite.has_meta("ground_shadow_scale"):
		sprite.remove_meta("ground_shadow_scale")
	pool.append(sprite)


func _attach_ground_prop_shadow(sprite, texture, shadow_scale, shadow_offset):
	if sprite == null or not is_instance_valid(sprite) or texture == null:
		return
	var shadow = _acquire_pooled_sprite(pooled_ground_prop_shadows, shadow_layer)
	shadow.texture = texture
	shadow.centered = true
	shadow.scale = shadow_scale
	shadow.rotation = sprite.rotation
	shadow.modulate = Color(0.03, 0.04, 0.03, 0.22)
	shadow.set_meta("sort_bias", -18.0)
	shadow.set_meta("sort_anchor_offset", Vector2(0.0, texture.get_height() * shadow_scale.y * 0.18))
	sprite.set_meta("ground_shadow_sprite", shadow)
	sprite.set_meta("ground_shadow_offset", shadow_offset)
	sprite.set_meta("ground_shadow_scale", shadow_scale)
	_update_ground_prop_shadow(sprite)


func _update_ground_prop_shadow(sprite):
	if sprite == null or not is_instance_valid(sprite):
		return
	var shadow = sprite.get_meta("ground_shadow_sprite", null)
	if shadow == null or not is_instance_valid(shadow):
		return
	var shadows_enabled = _use_world_shadows() and not underground_active and sprite.visible
	shadow.visible = shadows_enabled
	if not shadows_enabled:
		return
	var base_offset = Vector2(sprite.get_meta("ground_shadow_offset", Vector2.ZERO))
	var shadow_scale = Vector2(sprite.get_meta("ground_shadow_scale", shadow.scale))
	var shadow_factor = float(sprite.get_meta("light_shadow_factor", 0.82))
	shadow.position = sprite.position + base_offset + sun_apply_shadow_vector * 18.0
	shadow.scale = shadow_scale
	shadow.rotation = sprite.rotation
	shadow.modulate = Color(0.03, 0.04, 0.03, clamp(lerp(0.1, 0.26, global_shadow_strength) * shadow_factor, 0.0, 0.34))
	apply_view_sort_to_node(shadow, shadow.global_position)


func _release_ground_prop(sprite):
	if not is_instance_valid(sprite):
		return
	var shadow = sprite.get_meta("ground_shadow_sprite", null)
	if shadow != null and is_instance_valid(shadow):
		_release_pooled_sprite(shadow, pooled_ground_prop_shadows)
	_release_pooled_sprite(sprite, pooled_ground_props)


func _apply_ceiling_prop_visuals(chunk_data):
	for sprite in chunk_data.get("ceiling_props", []):
		if not is_instance_valid(sprite):
			continue
		sprite.visible = bool(chunk_data.get("active", true)) and underground_transition > 0.001
		sprite.modulate.a = 0.86 * underground_transition


func _acquire_pooled_cattail():
	var patch = pooled_cattails.pop_back() if not pooled_cattails.is_empty() else CATTAIL_PATCH_SCRIPT.new()
	if patch.get_parent() != tree_layer:
		if patch.get_parent() != null:
			patch.get_parent().remove_child(patch)
		tree_layer.add_child(patch)
	patch.visible = true
	if patch.has_meta("light_shadow_factor"):
		patch.remove_meta("light_shadow_factor")
	return patch


func _release_pooled_cattail(patch):
	if not is_instance_valid(patch):
		return
	if patch.get_parent() != null:
		patch.get_parent().remove_child(patch)
	patch.visible = false
	patch.position = Vector2.ZERO
	patch.rotation = 0.0
	patch.scale = Vector2.ONE
	patch.modulate = Color(1.0, 1.0, 1.0, 0.0)
	if patch.has_meta("light_shadow_factor"):
		patch.remove_meta("light_shadow_factor")
	pooled_cattails.append(patch)


func _clear_cattail_pool():
	for patch in pooled_cattails:
		if is_instance_valid(patch):
			patch.free()
	pooled_cattails.clear()


func _set_chunk_active(chunk_data, is_active):
	if chunk_data == null:
		return
	chunk_data["active"] = is_active
	for entry in chunk_data.get("trees", []):
		for node in [entry.get("sprite", null), entry.get("cast_shadow", null), entry.get("shadow", null)]:
			if node != null and is_instance_valid(node):
				node.visible = is_active and not underground_active
	for sprite in chunk_data.get("ground_props", []):
		if is_instance_valid(sprite):
			sprite.visible = is_active
			var shadow = sprite.get_meta("ground_shadow_sprite", null)
			if shadow != null and is_instance_valid(shadow):
				shadow.visible = is_active and _use_world_shadows() and not underground_active
	_apply_ceiling_prop_visuals(chunk_data)


func _is_chunk_inside_world(chunk_coord):
	return (
		chunk_coord.x >= world_chunk_min.x
		and chunk_coord.x <= world_chunk_max.x
		and chunk_coord.y >= world_chunk_min.y
		and chunk_coord.y <= world_chunk_max.y
	)


func _is_boundary_chunk(chunk_coord):
	if not _is_chunk_inside_world(chunk_coord):
		return false
	return (
		chunk_coord.x <= world_chunk_min.x + WORLD_EDGE_RING_CHUNKS - 1
		or chunk_coord.x >= world_chunk_max.x - WORLD_EDGE_RING_CHUNKS + 1
		or chunk_coord.y <= world_chunk_min.y + WORLD_EDGE_RING_CHUNKS - 1
		or chunk_coord.y >= world_chunk_max.y - WORLD_EDGE_RING_CHUNKS + 1
	)


func _refresh_chunks(force_refresh):
	var desired = _build_desired_chunk_map(current_chunk)
	for chunk_coord in _build_chunk_coord_queue(current_chunk):
		var key = _chunk_key(chunk_coord)
		if force_refresh or not active_chunks.has(key) or not bool(active_chunks[key].get("active", true)):
			active_chunks[key] = _populate_chunk(chunk_coord)

	var existing_keys = active_chunks.keys()
	for key in existing_keys:
		var chunk_data = active_chunks[key]
		if not bool(chunk_data.get("active", true)):
			continue
		if not desired.has(key):
			_set_chunk_active(chunk_data, false)
	_rebuild_active_chunk_lists()


func _rebuild_active_chunk_lists():
	active_tree_entries.clear()
	active_clearings.clear()
	active_world_obstacles.clear()
	for chunk_data in active_chunks.values():
		if not bool(chunk_data.get("active", true)):
			continue
		for entry in chunk_data["trees"]:
			active_tree_entries.append(entry)
		for clearing in chunk_data["clearings"]:
			active_clearings.append(clearing)
		for obstacle in chunk_data.get("obstacles", []):
			active_world_obstacles.append(obstacle)


func _build_initial_chunk_queue():
	var queue = []
	for entry in _build_chunk_coord_queue(current_chunk):
		queue.append(entry)
	return queue


func _build_chunk_coord_queue(center_chunk):
	var chunk_entries = []
	var anchor_position = _get_chunk_queue_anchor()
	var visible_rect = _get_buffered_visible_rect(160.0)
	for chunk_coord in _get_chunk_coords_for_rect(_get_chunk_active_rect()):
		var chunk_rect = _get_chunk_rect(chunk_coord)
		var chunk_center = chunk_rect.position + chunk_rect.size * 0.5
		chunk_entries.append({
			"coord": chunk_coord,
			"distance": chunk_center.distance_to(view_focus_position if player_ref != null else Vector2(center_chunk) * CHUNK_SIZE),
			"anchor_distance_sq": chunk_center.distance_squared_to(anchor_position),
			"visible_priority": 0 if visible_rect.intersects(chunk_rect) else 1
		})
	chunk_entries.sort_custom(func(a, b):
		if int(a["visible_priority"]) != int(b["visible_priority"]):
			return int(a["visible_priority"]) < int(b["visible_priority"])
		if not is_equal_approx(float(a["anchor_distance_sq"]), float(b["anchor_distance_sq"])):
			return float(a["anchor_distance_sq"]) < float(b["anchor_distance_sq"])
		return float(a["distance"]) < float(b["distance"])
	)
	var queue = []
	for entry in chunk_entries:
		queue.append(entry["coord"])
	return queue


func _build_desired_chunk_map(center_chunk):
	return _build_chunk_map_for_rect(_get_chunk_active_rect())


func _build_chunk_map_for_rect(world_rect):
	var desired = {}
	for chunk_coord in _get_chunk_coords_for_rect(world_rect):
		desired[_chunk_key(chunk_coord)] = true
	return desired


func _generate_chunk(chunk_coord):
	var generate_total_start_us = Time.get_ticks_usec()
	var local_rng = RandomNumberGenerator.new()
	local_rng.seed = _chunk_seed(chunk_coord)
	var chunk_origin = Vector2(chunk_coord.x * CHUNK_SIZE, chunk_coord.y * CHUNK_SIZE)
	var generation_context = _build_chunk_generation_context(chunk_origin)
	var underground_chunk = bool(generation_context.get("underground", false))
	var clearings_start_us = Time.get_ticks_usec()
	var local_clearings = [] if underground_chunk else _generate_chunk_clearings(local_rng, chunk_origin)
	_record_profiler_section("world.chunk_update.generate.clearings", clearings_start_us)
	var chunk_data = {
		"coord": chunk_coord,
		"active": true,
		"trees": [],
		"ground_props": [],
		"ceiling_props": [],
		"obstacles": [],
		"clearings": [],
		"light_patches": [],
		"sun_shafts": []
	}
	chunk_data["clearings"] = local_clearings

	var local_positions = []
	if not underground_chunk:
		var grid_trees_start_us = Time.get_ticks_usec()
		_generate_chunk_grid_trees(local_rng, chunk_origin, local_clearings, chunk_data, local_positions, generation_context)
		_record_profiler_section("world.chunk_update.generate.trees_grid", grid_trees_start_us)
		var cluster_trees_start_us = Time.get_ticks_usec()
		_generate_chunk_cluster_trees(local_rng, chunk_origin, local_clearings, chunk_data, local_positions, generation_context)
		_record_profiler_section("world.chunk_update.generate.trees_cluster", cluster_trees_start_us)
		var boundary_trees_start_us = Time.get_ticks_usec()
		_generate_boundary_wall_trees(local_rng, chunk_coord, chunk_origin, chunk_data, local_positions, generation_context)
		_record_profiler_section("world.chunk_update.generate.trees_boundary", boundary_trees_start_us)
		if chunk_origin.distance_to(spawn_position) < CHUNK_SIZE * 1.8:
			var spawn_support_start_us = Time.get_ticks_usec()
			_generate_spawn_support_trees(local_rng, chunk_origin, local_clearings, chunk_data, local_positions, generation_context)
			_record_profiler_section("world.chunk_update.generate.trees_spawn_support", spawn_support_start_us)
		var ground_props_start_us = Time.get_ticks_usec()
		_generate_ground_sticks(local_rng, chunk_origin, local_clearings, chunk_data, local_positions, generation_context)
		_record_profiler_section("world.chunk_update.generate.props_ground", ground_props_start_us)
		var stone_props_start_us = Time.get_ticks_usec()
		_generate_stone_biome_props(local_rng, chunk_origin, local_clearings, chunk_data, local_positions, generation_context)
		_record_profiler_section("world.chunk_update.generate.props_stone_biome", stone_props_start_us)
	if not underground_chunk:
		var signs_start_us = Time.get_ticks_usec()
		_generate_radiation_signs(chunk_origin, chunk_data, generation_context)
		_record_profiler_section("world.chunk_update.generate.props_signs", signs_start_us)
		var lighting_start_us = Time.get_ticks_usec()
		_generate_chunk_lighting(local_rng, chunk_origin, local_clearings, chunk_data)
		_record_profiler_section("world.chunk_update.generate.light", lighting_start_us)
	else:
		_generate_underground_ceiling_props(local_rng, chunk_origin, chunk_data)
	_record_profiler_section("world.chunk_update.generate", generate_total_start_us)
	return chunk_data


func _populate_chunk(chunk_coord):
	var populate_total_start_us = Time.get_ticks_usec()
	var key = _chunk_key(chunk_coord)
	if active_chunks.has(key):
		var cached_chunk = active_chunks[key]
		var cache_start_us = Time.get_ticks_usec()
		_set_chunk_active(cached_chunk, true)
		_record_profiler_section("world.chunk_update.cache", cache_start_us)
		var apply_visuals_start_us = Time.get_ticks_usec()
		_apply_visual_state_to_chunk(cached_chunk)
		_record_profiler_section("world.chunk_update.apply_visuals", apply_visuals_start_us)
		_record_profiler_section("world.chunk_update.populate_total", populate_total_start_us)
		return cached_chunk
	var chunk_data = _generate_chunk(chunk_coord)
	var apply_new_visuals_start_us = Time.get_ticks_usec()
	_apply_visual_state_to_chunk(chunk_data)
	_record_profiler_section("world.chunk_update.apply_visuals", apply_new_visuals_start_us)
	_record_profiler_section("world.chunk_update.populate_total", populate_total_start_us)
	return chunk_data


func _load_missing_visible_chunks(max_chunks = -1):
	var visible_rect = _get_buffered_visible_rect(96.0)
	var anchor_position = _get_chunk_queue_anchor()
	var missing_chunks = []
	var visible_budget = max_chunks if max_chunks > 0 else max(chunk_load_budget, 1)
	for chunk_coord in _get_chunk_coords_for_rect(visible_rect):
		var key = _chunk_key(chunk_coord)
		if active_chunks.has(key) and bool(active_chunks[key].get("active", true)):
			continue
		if not pending_runtime_desired.is_empty() and not pending_runtime_desired.has(key):
			continue
		var chunk_rect = _get_chunk_rect(chunk_coord)
		var chunk_center = chunk_rect.position + chunk_rect.size * 0.5
		missing_chunks.append({
			"coord": chunk_coord,
			"anchor_distance_sq": chunk_center.distance_squared_to(anchor_position)
		})

	if missing_chunks.is_empty():
		return false

	missing_chunks.sort_custom(func(a, b):
		return float(a["anchor_distance_sq"]) < float(b["anchor_distance_sq"])
	)
	var generated = 0
	for entry in missing_chunks:
		var chunk_coord = entry["coord"]
		var key = _chunk_key(chunk_coord)
		if active_chunks.has(key):
			continue
		active_chunks[key] = _populate_chunk(chunk_coord)
		pending_runtime_chunks.erase(chunk_coord)
		generated += 1
		if generated >= visible_budget:
			break

	if generated <= 0:
		return false

	_rebuild_active_chunk_lists()
	_request_redraw("visible_chunk")
	return true


func _generate_chunk_clearings(local_rng, chunk_origin):
	var local_clearings = []
	var clearing_count = 0
	if local_rng.randf() < 0.18:
		clearing_count += 1
	if local_rng.randf() < 0.08:
		clearing_count += 1

	for index in range(clearing_count):
		var center = chunk_origin + Vector2(
			local_rng.randf_range(180.0, CHUNK_SIZE - 180.0),
			local_rng.randf_range(180.0, CHUNK_SIZE - 180.0)
		)
		var radius = local_rng.randf_range(120.0, 210.0)
		local_clearings.append({
			"center": center,
			"radius": radius,
			"inner_radius": radius * local_rng.randf_range(0.42, 0.58),
			"site_id": "%s:%s:%s" % [chunk_origin.x, chunk_origin.y, index],
			"is_omen": local_rng.randf() < 0.12,
			"tint": Color(
				local_rng.randf_range(0.34, 0.42),
				local_rng.randf_range(0.39, 0.47),
				local_rng.randf_range(0.28, 0.34),
				local_rng.randf_range(0.06, 0.1)
			),
			"ring": Color(
				local_rng.randf_range(0.72, 0.82),
				local_rng.randf_range(0.68, 0.76),
				local_rng.randf_range(0.54, 0.62),
				local_rng.randf_range(0.01, 0.02)
			)
		})
	return local_clearings


func _generate_chunk_grid_trees(local_rng, chunk_origin, local_clearings, chunk_data, local_positions, generation_context: Dictionary = {}):
	var cells = 6
	var cell_size = CHUNK_SIZE / float(cells)

	for gx in range(cells):
		for gy in range(cells):
			var cell_center = chunk_origin + Vector2((gx + 0.5) * cell_size, (gy + 0.5) * cell_size)
			var density = _tree_density_at(cell_center, generation_context)
			var spawn_boost = 0.0
			if cell_center.distance_to(spawn_position) < 420.0:
				spawn_boost = 0.24

			var placement_chance = clamp(0.34 + density * 0.76 + spawn_boost, 0.18, 0.98) * _get_tree_spawn_multiplier(cell_center)
			if local_rng.randf() > placement_chance:
				continue

			var candidate = cell_center + Vector2(
				local_rng.randf_range(-cell_size * 0.34, cell_size * 0.34),
				local_rng.randf_range(-cell_size * 0.34, cell_size * 0.34)
			)
			if _can_place_tree(candidate, local_positions, local_clearings, generation_context):
				_add_tree_entry(local_rng, candidate, chunk_data, local_positions)


func _generate_chunk_cluster_trees(local_rng, chunk_origin, local_clearings, chunk_data, local_positions, generation_context: Dictionary = {}):
	var cluster_count = 2
	if local_rng.randf() > 0.42:
		cluster_count += 1

	for cluster_index in range(cluster_count):
		var cluster_center = chunk_origin + Vector2(local_rng.randf_range(80.0, CHUNK_SIZE - 80.0), local_rng.randf_range(80.0, CHUNK_SIZE - 80.0))
		var cluster_radius = local_rng.randf_range(140.0, 300.0)
		var tree_count = local_rng.randi_range(8, 14)

		for tree_index in range(tree_count):
			var offset = Vector2.RIGHT.rotated(local_rng.randf_range(0.0, TAU)) * local_rng.randf_range(18.0, cluster_radius)
			var candidate = cluster_center + offset
			if local_rng.randf() > _get_tree_spawn_multiplier(candidate):
				continue
			if _can_place_tree(candidate, local_positions, local_clearings, generation_context):
				_add_tree_entry(local_rng, candidate, chunk_data, local_positions)


func _generate_spawn_support_trees(local_rng, _chunk_origin, local_clearings, chunk_data, local_positions, generation_context: Dictionary = {}):
	for cluster_index in range(3):
		var angle = cluster_index * (TAU / 3.0) + local_rng.randf_range(-0.28, 0.28)
		var cluster_center = spawn_position + Vector2.RIGHT.rotated(angle) * local_rng.randf_range(180.0, 320.0)
		var cluster_radius = local_rng.randf_range(110.0, 180.0)
		var tree_count = local_rng.randi_range(8, 13)

		for tree_index in range(tree_count):
			var offset = Vector2.RIGHT.rotated(local_rng.randf_range(0.0, TAU)) * local_rng.randf_range(12.0, cluster_radius)
			var candidate = cluster_center + offset
			if local_rng.randf() > _get_tree_spawn_multiplier(candidate):
				continue
			if _can_place_tree(candidate, local_positions, local_clearings, generation_context):
				_add_tree_entry(local_rng, candidate, chunk_data, local_positions)


func _generate_boundary_wall_trees(local_rng, chunk_coord, chunk_origin, chunk_data, local_positions, generation_context: Dictionary = {}):
	if not _is_boundary_chunk(chunk_coord):
		return
	var wall_rows = 4
	var wall_spacing = 74.0
	var margin = 28.0
	var local_clearings = chunk_data.get("clearings", [])
	var world_left = WORLD_RECT.position.x
	var world_right = WORLD_RECT.end.x
	var world_top = WORLD_RECT.position.y
	var world_bottom = WORLD_RECT.end.y

	var emit_wall = func(from_point, axis, inward, length):
		var steps = int(floor(length / wall_spacing))
		for row in range(wall_rows):
			for step in range(steps + 1):
				var candidate = from_point + axis * (float(step) * wall_spacing + local_rng.randf_range(-12.0, 12.0))
				candidate += inward * (float(row) * wall_spacing + local_rng.randf_range(-10.0, 10.0))
				if _can_place_tree(candidate, local_positions, local_clearings, generation_context):
					_add_tree_entry(local_rng, candidate, chunk_data, local_positions)

	if chunk_coord.x <= world_chunk_min.x + WORLD_EDGE_RING_CHUNKS - 1:
		emit_wall.call(Vector2(world_left + margin, chunk_origin.y + margin), Vector2.DOWN, Vector2.RIGHT, CHUNK_SIZE - margin * 2.0)
	if chunk_coord.x >= world_chunk_max.x - WORLD_EDGE_RING_CHUNKS + 1:
		emit_wall.call(Vector2(world_right - margin, chunk_origin.y + margin), Vector2.DOWN, Vector2.LEFT, CHUNK_SIZE - margin * 2.0)
	if chunk_coord.y <= world_chunk_min.y + WORLD_EDGE_RING_CHUNKS - 1:
		emit_wall.call(Vector2(chunk_origin.x + margin, world_top + margin), Vector2.RIGHT, Vector2.DOWN, CHUNK_SIZE - margin * 2.0)
	if chunk_coord.y >= world_chunk_max.y - WORLD_EDGE_RING_CHUNKS + 1:
		emit_wall.call(Vector2(chunk_origin.x + margin, world_bottom - margin), Vector2.RIGHT, Vector2.UP, CHUNK_SIZE - margin * 2.0)


func _generate_ground_sticks(local_rng, chunk_origin, local_clearings, chunk_data, local_positions, generation_context: Dictionary = {}):
	var stick_count = local_rng.randi_range(4, 16)
	if local_rng.randf() < 0.56:
		stick_count += 4
	for stick_index in range(stick_count):
		var position = chunk_origin + Vector2(
			local_rng.randf_range(70.0, CHUNK_SIZE - 70.0),
			local_rng.randf_range(70.0, CHUNK_SIZE - 70.0)
		)
		if not _can_place_ground_stick(position, local_clearings, local_positions, generation_context):
			continue
		var sprite = _acquire_pooled_sprite(pooled_ground_props, prop_layer)
		sprite.texture = STICK_TEXTURES[local_rng.randi_range(0, STICK_TEXTURES.size() - 1)]
		sprite.position = position
		sprite.centered = true
		sprite.rotation = local_rng.randf_range(-TAU, TAU)
		sprite.scale = Vector2.ONE * local_rng.randf_range(0.78, 1.16)
		var flip_prop = local_rng.randf() < 0.5
		sprite.set_meta("inspect_type", "sticks")
		sprite.set_meta("light_flip_x", -1.0 if flip_prop else 1.0)
		sprite.set_meta("billboard_base_scale", sprite.scale.x)
		sprite.set_meta("billboard_base_rotation", sprite.rotation)
		sprite.set_meta("billboard_base_facing", -1.0 if flip_prop else 1.0)
		sprite.set_meta("view_billboard", true)
		sprite.modulate = Color(
			local_rng.randf_range(0.34, 0.41),
			local_rng.randf_range(0.31, 0.38),
			local_rng.randf_range(0.26, 0.33),
			local_rng.randf_range(0.82, 0.96)
		)
		var shadow_factor = _get_tree_shadow_factor_in_entries(position, chunk_data.get("trees", []))
		sprite.set_meta("light_shadow_factor", shadow_factor)
		sprite.material = _make_ground_prop_material(shadow_factor, float(sprite.get_meta("light_flip_x", 1.0)))
		prop_layer.add_child(sprite)
		_apply_billboard_to_prop(sprite)
		chunk_data["ground_props"].append(sprite)


func _generate_stone_biome_props(local_rng, chunk_origin, local_clearings, chunk_data, local_positions, generation_context: Dictionary = {}):
	if stone_biome_rect == Rect2():
		return
	var chunk_rect = Rect2(chunk_origin, Vector2.ONE * CHUNK_SIZE)
	if chunk_rect.intersects(stone_biome_rect):
		var cobblestone_count = local_rng.randi_range(STONE_BIOME_COBBLESTONE_MIN_COUNT, STONE_BIOME_COBBLESTONE_MAX_COUNT)
		for _index in range(cobblestone_count):
			var position = chunk_origin + Vector2(
				local_rng.randf_range(60.0, CHUNK_SIZE - 60.0),
				local_rng.randf_range(60.0, CHUNK_SIZE - 60.0)
			)
			if position.distance_to(stone_biome_cave_position) < 128.0:
				continue
			if not _can_place_stone_biome_prop(position, local_clearings, local_positions, generation_context):
				continue
			local_positions.append(position)
			var cobble = _acquire_pooled_sprite(pooled_ground_props, tree_layer)
			cobble.texture = COBBLESTONE_TEXTURES[local_rng.randi_range(0, COBBLESTONE_TEXTURES.size() - 1)]
			cobble.position = position
			cobble.centered = true
			cobble.rotation = local_rng.randf_range(-0.24, 0.24)
			cobble.scale = Vector2.ONE * local_rng.randf_range(0.84, 1.08)
			cobble.set_meta("inspect_type", "cobblestone")
			cobble.set_meta("light_flip_x", 1.0)
			cobble.set_meta("sort_anchor_offset", Vector2(0.0, cobble.texture.get_height() * cobble.scale.y * 0.36))
			cobble.modulate = Color(
				local_rng.randf_range(0.56, 0.68),
				local_rng.randf_range(0.55, 0.66),
				local_rng.randf_range(0.54, 0.64),
				local_rng.randf_range(0.84, 0.96)
			)
			var cobble_shadow = clamp(_get_tree_shadow_factor_in_entries(position, chunk_data.get("trees", [])) * 0.92, 0.52, 0.94)
			cobble.set_meta("light_shadow_factor", cobble_shadow)
			cobble.material = _make_ground_prop_material(cobble_shadow, 1.0)
			tree_layer.add_child(cobble)
			_attach_ground_prop_shadow(
				cobble,
				cobble.texture,
				Vector2(cobble.scale.x * 1.06, cobble.scale.y * 0.78),
				Vector2(0.0, cobble.texture.get_height() * cobble.scale.y * 0.18)
			)
			chunk_data["ground_props"].append(cobble)
			chunk_data["obstacles"].append({
				"type": "circle",
				"center": position,
				"radius": STONE_COBBLESTONE_COLLISION_RADIUS * cobble.scale.x / 0.96
			})

		if chunk_rect.has_point(stone_biome_cave_position):
			_add_cave_sprite(stone_biome_cave_position, chunk_data, false, local_rng)
			chunk_data["obstacles"].append({
				"type": "cave",
				"center": stone_biome_cave_position,
				"radius_x": STONE_CAVE_COLLISION_RADIUS * lerp(0.92, SURFACE_CAVE_SCALE, 0.42),
				"radius_y": STONE_CAVE_COLLISION_RADIUS * lerp(0.78, SURFACE_CAVE_SCALE, 0.18)
			})

	if bool(generation_context.get("underground", false)):
		var underground_cave_position = get_stone_cave_underground_position()
		if chunk_rect.has_point(underground_cave_position):
			_add_cave_sprite(underground_cave_position, chunk_data, true)


func _add_cave_sprite(position, chunk_data, underground, local_rng = null):
	var cave = _acquire_pooled_sprite(pooled_ground_props, tree_layer)
	cave.texture = CAVE_TEXTURE
	cave.position = position
	cave.centered = false
	cave.offset = Vector2(-CAVE_TEXTURE.get_width() * 0.5, -CAVE_TEXTURE.get_height() * 0.82)
	cave.rotation = 0.0 if local_rng == null else local_rng.randf_range(-0.04, 0.04)
	cave.scale = Vector2.ONE * (UNDERGROUND_CAVE_SCALE if underground else SURFACE_CAVE_SCALE)
	cave.set_meta("inspect_type", "cave")
	cave.set_meta("light_flip_x", 1.0)
	cave.set_meta("view_billboard", false)
	cave.set_meta("sort_bias", 260.0 if underground else 160.0)
	cave.set_meta("sort_anchor_offset", Vector2(0.0, _get_stone_cave_mouth_depth() * 0.92 if not underground else CAVE_TEXTURE.get_height() * UNDERGROUND_CAVE_SCALE * 0.64))
	cave.set_meta("light_shadow_factor", 0.94)
	cave.material = _make_ground_prop_material(0.94, 1.0)
	cave.modulate = Color(0.26, 0.26, 0.28, 0.98) if underground else Color(0.88, 0.86, 0.82, 1.0)
	tree_layer.add_child(cave)
	chunk_data["ground_props"].append(cave)


func _generate_chunk_lighting(local_rng, chunk_origin, local_clearings, chunk_data):
	if is_point_in_underground_world(chunk_origin + Vector2(CHUNK_SIZE * 0.5, CHUNK_SIZE * 0.5)):
		return
	if not _use_full_sun_graphics():
		return
	if daylight_amount < 0.18 or local_rng.randf() > lerp(0.08, 0.34, daylight_amount):
		return

	var clearing_center = chunk_origin + Vector2(local_rng.randf_range(220.0, CHUNK_SIZE - 220.0), local_rng.randf_range(220.0, CHUNK_SIZE - 220.0))
	if local_clearings.size() > 0:
		clearing_center = local_clearings[0]["center"]

	var patch_radius = local_rng.randf_range(180.0, 320.0)
	chunk_data["light_patches"].append({
		"points": _make_blob(local_rng, clearing_center, patch_radius, 10, 0.22),
		"color": Color(sun_color.r, sun_color.g, sun_color.b, sun_color.a * lerp(0.5, 1.0, daylight_amount)),
		"center": clearing_center,
		"radius": patch_radius * 1.15
	})

	if sun_beam_amount <= 0.02 or local_rng.randf() > lerp(0.22, 0.52, sun_beam_amount):
		return

	var light_direction = -sun_ground_direction.normalized()
	var perpendicular = Vector2(-light_direction.y, light_direction.x)
	var width = local_rng.randf_range(220.0, 360.0)
	var length = local_rng.randf_range(1200.0, 2200.0)
	var origin = clearing_center - light_direction * local_rng.randf_range(160.0, 360.0)
	origin += perpendicular * local_rng.randf_range(-120.0, 120.0)
	var end = origin + light_direction * length
	var half_width = width * 0.5
	var left_points = []
	var right_points = []
	var colors = []

	for sample in range(12):
		var t = float(sample) / 11.0
		var center_point = origin.lerp(end, t)
		var waviness = sin(t * TAU * 1.25 + local_rng.randf_range(-0.12, 0.12)) * 20.0
		var current_half_width = lerp(half_width, half_width * 0.48, t) + waviness
		left_points.append(center_point + perpendicular * current_half_width)
		right_points.append(center_point - perpendicular * current_half_width)

	var polygon_points = []
	for point in left_points:
		polygon_points.append(point)
	for index in range(right_points.size() - 1, -1, -1):
		polygon_points.append(right_points[index])

	for sample in range(left_points.size()):
		var t = float(sample) / float(left_points.size() - 1)
		var alpha = smoothstep(0.04, 0.42, t) * sun_color.a * sun_beam_amount
		colors.append(Color(sun_color.r, sun_color.g, sun_color.b, alpha))
	for sample in range(right_points.size() - 1, -1, -1):
		var t = float(sample) / float(right_points.size() - 1)
		var alpha = smoothstep(0.04, 0.42, t) * sun_color.a * sun_beam_amount
		colors.append(Color(sun_color.r, sun_color.g, sun_color.b, alpha))

	chunk_data["sun_shafts"].append({
		"points": PackedVector2Array(polygon_points),
		"colors": PackedColorArray(colors),
		"origin": origin,
		"end": end,
		"half_width": half_width * 0.7
	})


func _add_tree_entry(local_rng, position, chunk_data, local_positions):
	local_positions.append(position)
	var is_dead = is_point_in_radiation_zone(position)
	var tint = Color(0.56, 0.68, 0.55).lerp(Color(0.8, 0.87, 0.74), local_rng.randf() * 0.42)
	if is_dead:
		tint = Color(0.56, 0.62, 0.5).lerp(Color(0.74, 0.78, 0.66), local_rng.randf() * 0.28)
	var texture_index = local_rng.randi_range(0, TREE_TEXTURES.size() - 1)
	var texture = DEAD_TREE_TEXTURES[texture_index] if is_dead else TREE_TEXTURES[texture_index]
	var scale_value = local_rng.randf_range(1.0, 1.34)
	var flip_tree = local_rng.randf() < 0.5
	var shadow_vector = sun_ground_direction.normalized()
	var layering_offset = local_rng.randf_range(-0.18, 0.18)

	var cast_shadow = _acquire_pooled_sprite(pooled_tree_cast_shadows, shadow_layer)
	cast_shadow.texture = texture
	cast_shadow.position = position + shadow_vector * 56.0 + Vector2(0, 42 + layering_offset)
	cast_shadow.centered = true
	cast_shadow.scale = Vector2(scale_value * 1.18, scale_value * 1.72)
	cast_shadow.flip_h = flip_tree
	cast_shadow.modulate = Color(0.01, 0.02, 0.02, 0.12 + global_shadow_strength * 0.1)
	cast_shadow.offset = Vector2(0, -texture.get_height() * 0.1)
	shadow_layer.add_child(cast_shadow)

	var shadow = _acquire_pooled_sprite(pooled_tree_shadows, shadow_layer)
	shadow.texture = texture
	shadow.position = position + (shadow_vector * 30.0 + Vector2(0, 28 + layering_offset))
	shadow.centered = true
	shadow.scale = Vector2(scale_value * 1.12, scale_value * 1.24)
	shadow.flip_h = flip_tree
	shadow.modulate = Color(0.03, 0.04, 0.03, 0.18 + global_shadow_strength * 0.18)
	shadow.offset = Vector2(0, -texture.get_height() * 0.14)
	shadow_layer.add_child(shadow)

	var sprite = _acquire_pooled_sprite(pooled_tree_sprites, tree_layer)
	sprite.texture = texture
	sprite.position = position + Vector2(0, layering_offset)
	sprite.centered = true
	sprite.scale = Vector2.ONE * scale_value
	sprite.modulate = tint
	sprite.offset = Vector2(0, -texture.get_height() * 0.22)
	sprite.set_meta("shared_tree_material", true)
	sprite.material = _make_tree_material(-1.0 if flip_tree else 1.0)
	tree_layer.add_child(sprite)

	var canopy_center = position + Vector2(0, -texture.get_height() * 0.1 * scale_value)
	var slow_center = position + Vector2(0, 18.0 * scale_value)
	var slow_radius = (TREE_SLOW_RADIUS + texture.get_width() * 0.05) * scale_value
	var overlay_radius = (TREE_OVERLAY_RADIUS + texture.get_width() * 0.08) * scale_value

	chunk_data["trees"].append({
		"position": position,
		"sprite": sprite,
		"cast_shadow": cast_shadow,
		"shadow": shadow,
		"canopy_center": canopy_center,
		"slow_center": slow_center,
		"slow_radius": slow_radius,
		"overlay_radius": overlay_radius,
		"texture_index": texture_index,
		"dead": is_dead,
		"flip_tree": flip_tree,
		"layering_offset": layering_offset,
		"base_scale": scale_value,
		"base_facing": -1.0 if flip_tree else 1.0
	})
	_apply_billboard_to_sprite(sprite, scale_value, -1.0 if flip_tree else 1.0)


func _refresh_light_features():
	light_patches.clear()
	sun_shafts.clear()
	if not _use_full_sun_graphics():
		return

	for chunk_data in active_chunks.values():
		if not bool(chunk_data.get("active", true)):
			continue
		for patch in chunk_data["light_patches"]:
			light_patches.append(patch)
		for shaft in chunk_data["sun_shafts"]:
			sun_shafts.append(shaft)


func _rebuild_active_chunk_lighting():
	for chunk_data in active_chunks.values():
		if not bool(chunk_data.get("active", true)):
			continue
		chunk_data["light_patches"] = []
		chunk_data["sun_shafts"] = []
		var local_rng = RandomNumberGenerator.new()
		local_rng.seed = _chunk_seed(chunk_data["coord"]) + 99173
		var chunk_origin = Vector2(chunk_data["coord"].x * CHUNK_SIZE, chunk_data["coord"].y * CHUNK_SIZE)
		_generate_chunk_lighting(local_rng, chunk_origin, chunk_data["clearings"], chunk_data)


func _apply_sun_to_scene():
	_refresh_tree_materials()
	_apply_sun_to_scene_immediate()


func _apply_visual_state_to_chunk(chunk_data):
	for entry in chunk_data.get("trees", []):
		var sprite = entry.get("sprite", null)
		var cast_shadow = entry.get("cast_shadow", null)
		var shadow = entry.get("shadow", null)
		if not is_instance_valid(sprite) or not is_instance_valid(cast_shadow) or not is_instance_valid(shadow):
			continue
		if underground_active:
			sprite.visible = false
			cast_shadow.visible = false
			shadow.visible = false
			continue
		var shadow_vector = sun_ground_direction.normalized()
		var shadows_enabled = _use_world_shadows()
		cast_shadow.visible = shadows_enabled
		shadow.visible = shadows_enabled
		if shadows_enabled:
			cast_shadow.position = entry["position"] + shadow_vector * 56.0 + Vector2(0, 42 + entry.get("layering_offset", 0.0))
			cast_shadow.modulate = Color(0.01, 0.02, 0.02, 0.08 + global_shadow_strength * 0.14)
			shadow.position = entry["position"] + (shadow_vector * 30.0 + Vector2(0, 28 + entry.get("layering_offset", 0.0)))
			shadow.modulate = Color(0.03, 0.04, 0.03, 0.14 + global_shadow_strength * 0.2)
		sprite.position = entry["position"] + Vector2(0, entry.get("layering_offset", 0.0))
		_apply_billboard_to_sprite(sprite, float(entry.get("base_scale", 1.0)), float(entry.get("base_facing", 1.0)))
		if sprite.material is ShaderMaterial and not bool(sprite.get_meta("shared_tree_material", false)):
			var material = sprite.material
			material.set_shader_parameter("light_direction", sun_screen_direction)
			if graphics_quality == GRAPHICS_QUALITY_LOW or graphics_quality == GRAPHICS_QUALITY_EXTRA_LOW:
				material.set_shader_parameter("ambient_strength", 0.42)
				material.set_shader_parameter("diffuse_strength", 0.0)
			else:
				material.set_shader_parameter("ambient_strength", lerp(0.03, 0.58, daylight_amount))
				material.set_shader_parameter("diffuse_strength", lerp(0.0, 0.38, daylight_amount))
		apply_view_sort_to_node(sprite, sprite.global_position)
		if shadows_enabled:
			apply_view_sort_to_node(cast_shadow, cast_shadow.global_position)
			apply_view_sort_to_node(shadow, shadow.global_position)

	for sprite in chunk_data.get("ground_props", []):
		if not is_instance_valid(sprite):
			continue
		if bool(sprite.get_meta("view_billboard", false)):
			_apply_billboard_to_prop(sprite)
		_apply_sun_to_ground_prop(sprite)
	_apply_ceiling_prop_visuals(chunk_data)


func _refresh_visible_sorting():
	var visible_rect = _get_buffered_visible_rect(220.0)

	if player_ref != null and is_instance_valid(player_ref):
		apply_view_sort_to_node(player_ref, player_ref.global_position)

	for entry in active_tree_entries:
		var position = entry.get("position", Vector2.ZERO)
		if not visible_rect.has_point(position):
			continue
		if entry.has("sprite") and is_instance_valid(entry["sprite"]):
			apply_view_sort_to_node(entry["sprite"], entry["sprite"].global_position)
		if entry.has("cast_shadow") and is_instance_valid(entry["cast_shadow"]):
			apply_view_sort_to_node(entry["cast_shadow"], entry["cast_shadow"].global_position)
		if entry.has("shadow") and is_instance_valid(entry["shadow"]):
			apply_view_sort_to_node(entry["shadow"], entry["shadow"].global_position)

	for chunk_data in active_chunks.values():
		if not bool(chunk_data.get("active", true)):
			continue
		for sprite in chunk_data.get("ground_props", []):
			if not is_instance_valid(sprite):
				continue
			if not visible_rect.has_point(sprite.global_position):
				continue
			apply_view_sort_to_node(sprite, sprite.global_position)
			_update_ground_prop_shadow(sprite)

	for patch in active_cattails:
		if not is_instance_valid(patch):
			continue
		if not visible_rect.has_point(patch.global_position):
			continue
		apply_view_sort_to_node(patch, patch.global_position)


func _apply_view_rotation_to_scene(update_sort = true):
	for entry in active_tree_entries:
		if not entry.has("sprite") or not is_instance_valid(entry["sprite"]):
			continue
		_apply_billboard_to_sprite(entry["sprite"], float(entry.get("base_scale", 1.0)), float(entry.get("base_facing", 1.0)))
		if update_sort:
			apply_view_sort_to_node(entry["sprite"], entry["sprite"].global_position)
			apply_view_sort_to_node(entry["cast_shadow"], entry["cast_shadow"].global_position)
			apply_view_sort_to_node(entry["shadow"], entry["shadow"].global_position)

	for chunk_data in active_chunks.values():
		if not bool(chunk_data.get("active", true)):
			continue
		for sprite in chunk_data.get("ground_props", []):
			if sprite == null or not is_instance_valid(sprite):
				continue
			if bool(sprite.get_meta("view_billboard", false)):
				_apply_billboard_to_prop(sprite)
			if update_sort:
				apply_view_sort_to_node(sprite, sprite.global_position)
				_update_ground_prop_shadow(sprite)

	for patch in active_cattails:
		if patch != null and is_instance_valid(patch):
			patch.set_view_rotation_angle(view_rotation_angle)
			if update_sort:
				apply_view_sort_to_node(patch, patch.global_position)


func _apply_billboard_to_prop(sprite):
	_apply_billboard_to_sprite(
		sprite,
		float(sprite.get_meta("billboard_base_scale", 1.0)),
		float(sprite.get_meta("billboard_base_facing", 1.0)),
		float(sprite.get_meta("billboard_base_rotation", 0.0))
	)


func _apply_billboard_to_sprite(sprite, base_scale, base_facing, base_rotation = 0.0):
	if sprite == null or not is_instance_valid(sprite):
		return
	sprite.scale = Vector2(base_scale * base_facing, base_scale)
	sprite.rotation = base_rotation + view_rotation_angle
	sprite.skew = 0.0
	sprite.set_meta("light_flip_x", base_facing)
	if sprite.material is ShaderMaterial and not bool(sprite.get_meta("shared_tree_material", false)):
		sprite.material.set_shader_parameter("flip_x", base_facing)


func _get_view_sort_metric(world_position):
	var angle = -sort_rotation_angle
	var screen_down = Vector2.DOWN.rotated(angle)
	return world_position.dot(screen_down)


func _refresh_light_visuals():
	if not _use_full_sun_graphics():
		for sprite in light_visual_sprites:
			if is_instance_valid(sprite):
				sprite.visible = false
		return
	var visual_index = 0

	for patch in light_patches:
		var glow = _acquire_light_visual(visual_index)
		visual_index += 1
		glow.texture = light_disk_texture
		glow.position = patch["center"]
		glow.modulate = Color(patch["color"].r, patch["color"].g, patch["color"].b, patch["color"].a * 0.62)
		glow.scale = Vector2(patch["radius"] * 3.6 / 128.0, patch["radius"] * 3.0 / 128.0)
		glow.visible = true

		var bloom = _acquire_light_visual(visual_index)
		visual_index += 1
		bloom.texture = light_disk_texture
		bloom.position = patch["center"]
		bloom.modulate = Color(patch["color"].r, patch["color"].g, patch["color"].b, patch["color"].a * 0.24)
		bloom.scale = Vector2(patch["radius"] * 4.8 / 128.0, patch["radius"] * 4.0 / 128.0)
		bloom.visible = true

	for shaft in sun_shafts:
		var direction = shaft["end"] - shaft["origin"]
		var perpendicular = Vector2(-direction.normalized().y, direction.normalized().x)
		for step in range(7):
			var t = float(step) / 6.0
			var point = shaft["origin"].lerp(shaft["end"], t)
			var sprite = _acquire_light_visual(visual_index)
			visual_index += 1
			sprite.texture = light_disk_texture
			sprite.position = point + perpendicular * sin(t * PI) * shaft["half_width"] * 0.08
			sprite.modulate = Color(sun_color.r, sun_color.g, sun_color.b, (0.018 + sin(t * PI) * 0.018) * sun_beam_amount)
			sprite.scale = Vector2(
				lerp(shaft["half_width"] * 2.6, shaft["half_width"] * 1.2, t) / 128.0,
				lerp(shaft["half_width"] * 4.8, shaft["half_width"] * 2.2, t) / 128.0
			)
			sprite.visible = true
	for i in range(visual_index, light_visual_sprites.size()):
		if is_instance_valid(light_visual_sprites[i]):
			light_visual_sprites[i].visible = false


func _refresh_stream_visual(center_x):
	last_stream_center_x = center_x
	stream_points.clear()
	stream_widths.clear()
	stream_segments.clear()
	stream_left_bank_points.clear()
	stream_right_bank_points.clear()
	stream_channels.clear()

	var sample_start_x = floor((center_x - STREAM_RENDER_HALF_SPAN) / STREAM_SAMPLE_STEP) * STREAM_SAMPLE_STEP
	var sample_end_x = ceil((center_x + STREAM_RENDER_HALF_SPAN) / STREAM_SAMPLE_STEP) * STREAM_SAMPLE_STEP
	sample_start_x = max(sample_start_x, WORLD_RECT.position.x)
	sample_end_x = min(sample_end_x, WORLD_RECT.end.x)
	if sample_end_x <= sample_start_x:
		return
	var sample_count = int(ceil((sample_end_x - sample_start_x) / STREAM_SAMPLE_STEP)) + 1
	var main_channel = _build_stream_channel(sample_start_x, sample_count, 0.0, 1.0, 0.0)
	stream_channels.append(main_channel)
	for segment in main_channel["segments"]:
		stream_segments.append(segment)
	_append_secondary_stream_channels(sample_start_x, sample_end_x)
	var radiation_channel = _build_radiation_stream_channel(sample_start_x, sample_end_x)
	if not radiation_channel.is_empty():
		stream_channels.append(radiation_channel)
		for segment in radiation_channel["segments"]:
			stream_segments.append(segment)
	if stream_channels.size() > 0:
		stream_points = stream_channels[0]["points"].duplicate()
		stream_widths = stream_channels[0]["widths"].duplicate()
		stream_left_bank_points = stream_channels[0]["left_bank_points"].duplicate()
		stream_right_bank_points = stream_channels[0]["right_bank_points"].duplicate()
		stream_polygon = stream_channels[0]["polygon"]
		stream_uv = stream_channels[0]["uv"]
		stream_bank_polygon = stream_channels[0]["bank_polygon"]
		stream_bank_uv = stream_channels[0]["bank_uv"]


func _build_stream_channel(sample_start_x, sample_count, y_offset, width_scale, phase_shift):
	var local_points = []
	var local_widths = []
	for sample_index in range(sample_count):
		var x = sample_start_x + sample_index * STREAM_SAMPLE_STEP
		local_points.append(Vector2(x, _river_center_y(x, y_offset, phase_shift)))
		local_widths.append(_river_width(x, width_scale, phase_shift))
	return _assemble_stream_channel(local_points, local_widths)


func _append_secondary_stream_channels(sample_start_x, sample_end_x):
	if graphics_quality == GRAPHICS_QUALITY_EXTRA_LOW:
		return
	for channel_index in range(STREAM_SECONDARY_CHANNEL_COUNT):
		var channel = _build_secondary_stream_channel(sample_start_x, sample_end_x, channel_index)
		if channel.is_empty():
			continue
		stream_channels.append(channel)
		for segment in channel["segments"]:
			stream_segments.append(segment)


func _build_secondary_stream_channel(sample_start_x, sample_end_x, channel_index):
	var channel_rng = RandomNumberGenerator.new()
	channel_rng.seed = int(world_seed) * 83492791 + channel_index * 17713 + 918273
	var side = 1.0 if channel_index % 2 == 0 else -1.0
	if STREAM_SECONDARY_CHANNEL_COUNT == 1:
		side = 1.0 if channel_rng.randf() < 0.5 else -1.0
	var lane = int(channel_index / 2)
	var base_separation = STREAM_SECONDARY_MIN_SEPARATION + STREAM_SECONDARY_SEPARATION_STEP * lane + channel_rng.randf_range(0.0, 220.0)
	var separation_wave_a = channel_rng.randf_range(100.0, 180.0)
	var separation_wave_b = channel_rng.randf_range(40.0, 88.0)
	var wobble_a = channel_rng.randf_range(70.0, 120.0)
	var wobble_b = channel_rng.randf_range(24.0, 54.0)
	var width_scale = channel_rng.randf_range(0.58, 0.8)
	var phase_a = channel_rng.randf_range(0.0, TAU)
	var phase_b = channel_rng.randf_range(0.0, TAU)
	var width_phase = channel_rng.randf_range(0.0, TAU)
	var local_points = []
	var local_widths = []
	var sample_count = int(ceil((sample_end_x - sample_start_x) / STREAM_SAMPLE_STEP)) + 1
	for sample_index in range(sample_count):
		var x = sample_start_x + sample_index * STREAM_SAMPLE_STEP
		if x > sample_end_x + 0.01:
			break
		var main_y = _river_center_y(x, 0.0, 0.0)
		var separation = base_separation
		separation += sin(x * 0.00042 + phase_a) * separation_wave_a
		separation += sin(x * 0.00097 + phase_b) * separation_wave_b
		separation = max(separation, STREAM_SECONDARY_MIN_SEPARATION + STREAM_SECONDARY_SEPARATION_STEP * lane * 0.92)
		var y = main_y + separation * side
		y += sin(x * 0.00058 + phase_a * 0.63) * wobble_a
		y += sin(x * 0.00146 + phase_b * 0.81) * wobble_b
		y = clamp(y, WORLD_RECT.position.y + STREAM_SECONDARY_VERTICAL_MARGIN, WORLD_RECT.end.y - STREAM_SECONDARY_VERTICAL_MARGIN)
		local_points.append(Vector2(x, y))
		local_widths.append(_river_width(x, width_scale, width_phase) * 0.9)
	if local_points.size() < 3:
		return {}
	return _assemble_stream_channel(local_points, local_widths)


func _build_radiation_stream_channel(sample_start_x, sample_end_x):
	if radiation_zone_rect == Rect2():
		return {}
	var left = radiation_zone_rect.position.x + RADIATION_STREAM_MARGIN
	var right = radiation_zone_rect.end.x - RADIATION_STREAM_MARGIN
	if right <= sample_start_x or left >= sample_end_x:
		return {}

	var start_x = floor(max(sample_start_x, left) / STREAM_SAMPLE_STEP) * STREAM_SAMPLE_STEP
	var end_x = ceil(min(sample_end_x, right) / STREAM_SAMPLE_STEP) * STREAM_SAMPLE_STEP
	if end_x - start_x < STREAM_SAMPLE_STEP * 2.0:
		return {}

	var channel_rng = RandomNumberGenerator.new()
	channel_rng.seed = int(world_seed) * 1720413743 + radiation_zone_corner * 8191 + 4049
	var zone_center = radiation_zone_rect.position + radiation_zone_rect.size * 0.5
	var vertical_span = radiation_zone_rect.size.y * 0.24
	var base_y = zone_center.y + channel_rng.randf_range(-vertical_span * 0.3, vertical_span * 0.3)
	var slope = channel_rng.randf_range(-0.18, 0.18)
	var wave_a = channel_rng.randf_range(90.0, 160.0)
	var wave_b = channel_rng.randf_range(34.0, 76.0)
	var width_scale = channel_rng.randf_range(0.58, 0.76)
	var phase_a = channel_rng.randf_range(0.0, TAU)
	var phase_b = channel_rng.randf_range(0.0, TAU)
	var local_points = []
	var local_widths = []
	var sample_count = int(ceil((end_x - start_x) / STREAM_SAMPLE_STEP)) + 1
	for sample_index in range(sample_count):
		var x = start_x + sample_index * STREAM_SAMPLE_STEP
		if x > end_x + 0.01:
			break
		var local_t = clamp((x - left) / max(right - left, 1.0), 0.0, 1.0)
		var bend = sin(local_t * TAU * 1.1 + phase_a) * wave_a
		var ripple = sin(local_t * TAU * 2.6 + phase_b) * wave_b
		var y = base_y + (local_t - 0.5) * radiation_zone_rect.size.y * slope + bend + ripple
		y = clamp(y, radiation_zone_rect.position.y + 170.0, radiation_zone_rect.end.y - 170.0)
		local_points.append(Vector2(x, y))
		local_widths.append(_river_width(x, width_scale, phase_a * 0.5) * 0.82)
	if local_points.size() < 3:
		return {}
	return _assemble_stream_channel(local_points, local_widths)


func _assemble_stream_channel(local_points, local_widths):
	var local_segments = []
	for segment_index in range(local_points.size() - 1):
		var width_from = local_widths[segment_index]
		var width_to = local_widths[segment_index + 1]
		local_segments.append({
			"from": local_points[segment_index],
			"to": local_points[segment_index + 1],
			"width_from": width_from,
			"width_to": width_to,
			"min_x": min(local_points[segment_index].x, local_points[segment_index + 1].x),
			"max_x": max(local_points[segment_index].x, local_points[segment_index + 1].x),
			"max_half_width": max(width_from, width_to) * 0.5
		})

	var left_bank = []
	var right_bank = []
	var left_outer = []
	var right_outer = []
	var distances = []
	var running_distance = 0.0

	for i in range(local_points.size()):
		if i > 0:
			running_distance += local_points[i].distance_to(local_points[i - 1])
		distances.append(running_distance)

		var tangent = Vector2.ZERO
		if i == 0:
			tangent = local_points[i + 1] - local_points[i]
		elif i == local_points.size() - 1:
			tangent = local_points[i] - local_points[i - 1]
		else:
			tangent = local_points[i + 1] - local_points[i - 1]

		var normal = Vector2(-tangent.normalized().y, tangent.normalized().x)
		var half_width = local_widths[i] * 0.5
		left_bank.append(local_points[i] + normal * half_width)
		right_bank.append(local_points[i] - normal * half_width)
		left_outer.append(local_points[i] + normal * (half_width + 28.0))
		right_outer.append(local_points[i] - normal * (half_width + 28.0))

	var polygon_points = []
	var polygon_uv = []
	for i in range(left_bank.size()):
		polygon_points.append(left_bank[i])
		polygon_uv.append(Vector2(distances[i] / 220.0, 0.0))
	for i in range(right_bank.size() - 1, -1, -1):
		polygon_points.append(right_bank[i])
		polygon_uv.append(Vector2(distances[i] / 220.0, 1.0))

	var bank_points = []
	var bank_uv = []
	for i in range(left_outer.size()):
		bank_points.append(left_outer[i])
		bank_uv.append(Vector2(distances[i] / 220.0, 0.0))
	for i in range(right_outer.size() - 1, -1, -1):
		bank_points.append(right_outer[i])
		bank_uv.append(Vector2(distances[i] / 220.0, 1.0))

	return {
		"points": local_points,
		"widths": local_widths,
		"segments": local_segments,
		"polygon": PackedVector2Array(polygon_points),
		"uv": PackedVector2Array(polygon_uv),
		"bank_polygon": PackedVector2Array(bank_points),
		"bank_uv": PackedVector2Array(bank_uv),
		"left_bank_points": left_bank.duplicate(),
		"right_bank_points": right_bank.duplicate()
	}


func _build_river_visual_data():
	var channels = []
	for channel in stream_channels:
		var total_width = 0.0
		for width in channel["widths"]:
			total_width += width
		var average_width = total_width / float(channel["widths"].size()) if channel["widths"].size() > 0 else 0.0
		var radioactive = false
		for point in channel["points"]:
			if is_point_in_radiation_zone(point):
				radioactive = true
				break
		channels.append({
			"center_points": PackedVector2Array(channel["points"]),
			"water_width": average_width,
			"bank_width": average_width + 34.0,
			"polygon": channel["polygon"],
			"uv": channel["uv"],
			"bank_polygon": channel["bank_polygon"],
			"bank_uv": channel["bank_uv"],
			"left_bank_points": PackedVector2Array(channel["left_bank_points"]),
			"right_bank_points": PackedVector2Array(channel["right_bank_points"]),
			"radioactive": radioactive,
			"deep_tint": Color(0.18, 0.34, 0.36, 0.94) if not radioactive else Color(0.42, 0.26, 0.08, 0.96),
			"shallow_tint": Color(0.52, 0.72, 0.69, 0.9) if not radioactive else Color(0.63, 0.82, 0.24, 0.94),
			"flow_speed": 0.11,
			"glint_strength": 0.34
		})
	return {"channels": channels}


func _refresh_river_props():
	if underground_active:
		_clear_cattails()
		return
	if graphics_quality == GRAPHICS_QUALITY_EXTRA_LOW:
		_clear_cattails()
		return
	if stream_channels.is_empty():
		_clear_cattails()
		return
	var desired_ids = {}
	var prop_rect = _get_visible_world_rect().grow(STREAM_PROP_VISIBILITY_MARGIN).intersection(WORLD_RECT)

	for channel in stream_channels:
		if channel["points"].size() < 3:
			continue
		var is_radioactive_channel = false
		for point in channel["points"]:
			if is_point_in_radiation_zone(point):
				is_radioactive_channel = true
				break
		if is_radioactive_channel:
			continue
		for i in range(1, channel["points"].size() - 1):
			var center = channel["points"][i]
			if not prop_rect.has_point(center):
				continue
			var base_seed = _hash_position(center)
			var gate_rng = RandomNumberGenerator.new()
			gate_rng.seed = base_seed + 701
			if gate_rng.randf() > 0.68:
				continue

			var tangent = (channel["points"][i + 1] - channel["points"][i - 1]).normalized()
			var normal = Vector2(-tangent.y, tangent.x)
			var half_width = channel["widths"][i] * 0.5

			for side in [-1.0, 1.0]:
				var side_rng = RandomNumberGenerator.new()
				side_rng.seed = base_seed + int(side) * 977
				if side_rng.randf() > 0.76:
					continue

				var edge = center + normal * half_width * side
				var outward = normal * side
				var patch_position = edge + outward * side_rng.randf_range(8.0, 18.0) + tangent * side_rng.randf_range(-22.0, 22.0)
				if is_point_in_water(patch_position):
					patch_position += outward * 18.0
				if not prop_rect.has_point(patch_position):
					continue
				var patch_seed = _hash_position(patch_position)
				var patch_id = "%s:%s:%s:%s" % [str(base_seed), str(i), str(int(side)), str(int(round(channel["widths"][i])))]
				desired_ids[patch_id] = true
				var patch = active_cattail_map.get(patch_id, null)
				var shadow_factor = _get_nearby_tree_shadow_factor(patch_position)
				if patch == null or not is_instance_valid(patch):
					patch = _acquire_pooled_cattail()
					patch.position = patch_position
					patch.setup(patch_seed, side_rng.randf_range(1.0, 1.28))
					patch.set_view_rotation_angle(view_rotation_angle)
					active_cattail_map[patch_id] = patch
				else:
					patch.position = patch_position
					patch.setup(patch_seed, side_rng.randf_range(1.0, 1.28))
					patch.set_view_rotation_angle(view_rotation_angle)
				if patch.material is ShaderMaterial:
					patch.material.set_shader_parameter("light_direction", sun_screen_direction)
				else:
					patch.material = _make_reed_material(shadow_factor)
				patch.set_meta("light_shadow_factor", shadow_factor)
				patch.set_shadow_factor(shadow_factor * lerp(0.45, 1.0, daylight_amount))
	var existing_ids = active_cattail_map.keys()
	for patch_id in existing_ids:
		if desired_ids.has(patch_id):
			continue
		var stale_patch = active_cattail_map[patch_id]
		if is_instance_valid(stale_patch):
			_release_pooled_cattail(stale_patch)
		active_cattail_map.erase(patch_id)
	active_cattails = []
	for patch in active_cattail_map.values():
		if is_instance_valid(patch):
			active_cattails.append(patch)


func _pick_spawn_position():
	var river_center = Vector2(0.0, _river_center_y(0.0))
	var tangent = Vector2(1.0, _river_center_y(STREAM_SAMPLE_STEP) - river_center.y).normalized()
	var normal = Vector2(-tangent.y, tangent.x)
	var side = 1.0
	if rng.randf() < 0.5:
		side = -1.0
	var clearance = _river_width(0.0) * 0.5 + 230.0
	return clamp_point_to_walkable_area(river_center + normal * clearance * side)


func _pick_radiation_zone():
	var corners = [
		Vector2(-1.0, -1.0),
		Vector2(1.0, -1.0),
		Vector2(-1.0, 1.0),
		Vector2(1.0, 1.0)
	]
	radiation_zone_corner = rng.randi_range(0, corners.size() - 1)
	var surface_rect = get_surface_walkable_rect()
	var playable_center = surface_rect.position + surface_rect.size * 0.5
	var corner_margin = RADIATION_ZONE_SIZE * 0.72
	var target_corner = Vector2(
		surface_rect.position.x + corner_margin.x if corners[radiation_zone_corner].x < 0.0 else surface_rect.end.x - corner_margin.x,
		surface_rect.position.y + corner_margin.y if corners[radiation_zone_corner].y < 0.0 else surface_rect.end.y - corner_margin.y
	)
	var offset_target = spawn_position + corners[radiation_zone_corner] * RADIATION_ZONE_OFFSET
	var zone_center = playable_center.lerp(target_corner, 0.84).lerp(offset_target, 0.3)
	zone_center = Vector2(
		clamp(zone_center.x, surface_rect.position.x + RADIATION_ZONE_SIZE.x * 0.5 + 240.0, surface_rect.end.x - RADIATION_ZONE_SIZE.x * 0.5 - 240.0),
		clamp(zone_center.y, surface_rect.position.y + RADIATION_ZONE_SIZE.y * 0.5 + 240.0, surface_rect.end.y - RADIATION_ZONE_SIZE.y * 0.5 - 240.0)
	)
	radiation_zone_rect = Rect2(zone_center - RADIATION_ZONE_SIZE * 0.5, RADIATION_ZONE_SIZE)


func _pick_stone_biome():
	var corners = [
		Vector2(-1.0, -1.0),
		Vector2(1.0, -1.0),
		Vector2(-1.0, 1.0),
		Vector2(1.0, 1.0)
	]
	var candidates = []
	for index in range(corners.size()):
		if index != radiation_zone_corner:
			candidates.append(index)
	if candidates.is_empty():
		candidates = [0, 1, 2, 3]
	stone_biome_corner = candidates[rng.randi_range(0, candidates.size() - 1)]
	var surface_rect = get_surface_walkable_rect()
	var playable_center = surface_rect.position + surface_rect.size * 0.5
	var corner_margin = STONE_BIOME_SIZE * 0.72
	var target_corner = Vector2(
		surface_rect.position.x + corner_margin.x if corners[stone_biome_corner].x < 0.0 else surface_rect.end.x - corner_margin.x,
		surface_rect.position.y + corner_margin.y if corners[stone_biome_corner].y < 0.0 else surface_rect.end.y - corner_margin.y
	)
	var offset_target = spawn_position + corners[stone_biome_corner] * STONE_BIOME_OFFSET
	var zone_center = playable_center.lerp(target_corner, 0.74).lerp(offset_target, 0.42)
	zone_center = Vector2(
		clamp(zone_center.x, surface_rect.position.x + STONE_BIOME_SIZE.x * 0.5 + 220.0, surface_rect.end.x - STONE_BIOME_SIZE.x * 0.5 - 220.0),
		clamp(zone_center.y, surface_rect.position.y + STONE_BIOME_SIZE.y * 0.5 + 220.0, surface_rect.end.y - STONE_BIOME_SIZE.y * 0.5 - 260.0)
	)
	stone_biome_center = zone_center
	stone_biome_radius = STONE_BIOME_SIZE * 0.5
	stone_biome_rotation = rng.randf_range(-0.48, 0.48)
	stone_biome_lobes = [
		{
			"center": Vector2.ZERO,
			"radius": Vector2(stone_biome_radius.x * 0.82, stone_biome_radius.y * 0.9)
		},
		{
			"center": Vector2(stone_biome_radius.x * 0.52, -stone_biome_radius.y * 0.08),
			"radius": Vector2(stone_biome_radius.x * 0.56, stone_biome_radius.y * 0.62)
		},
		{
			"center": Vector2(-stone_biome_radius.x * 0.4, stone_biome_radius.y * 0.3),
			"radius": Vector2(stone_biome_radius.x * 0.6, stone_biome_radius.y * 0.56)
		}
	]
	var max_extent = Vector2.ZERO
	for lobe in stone_biome_lobes:
		var lobe_center = Vector2(lobe.get("center", Vector2.ZERO))
		var lobe_radius = Vector2(lobe.get("radius", stone_biome_radius))
		max_extent.x = max(max_extent.x, abs(lobe_center.x) + lobe_radius.x)
		max_extent.y = max(max_extent.y, abs(lobe_center.y) + lobe_radius.y)
	stone_biome_rect = Rect2(stone_biome_center - max_extent, max_extent * 2.0)
	stone_biome_cave_position = _pick_stone_biome_cave_position()


func _pick_stone_biome_cave_position():
	var cave_rng = RandomNumberGenerator.new()
	cave_rng.seed = int(world_seed) * 64121 + 1777
	var fallback = stone_biome_center
	for _attempt in range(28):
		var candidate = stone_biome_rect.position + Vector2(
			cave_rng.randf_range(180.0, stone_biome_rect.size.x - 180.0),
			cave_rng.randf_range(180.0, stone_biome_rect.size.y - 180.0)
		)
		if not is_point_in_stone_biome(candidate):
			continue
		if is_point_near_water(candidate, 110.0):
			continue
		if radiation_zone_rect != Rect2() and radiation_zone_rect.has_point(candidate):
			continue
		return clamp_point_to_walkable_area(candidate)
	return clamp_point_to_walkable_area(fallback)


func _generate_radiation_signs(chunk_origin, chunk_data, generation_context: Dictionary = {}):
	if radiation_zone_rect == Rect2():
		return
	if is_point_in_underground_world(chunk_origin + Vector2(CHUNK_SIZE * 0.5, CHUNK_SIZE * 0.5)):
		return
	var near_water = true
	if not generation_context.is_empty():
		near_water = bool(generation_context.get("near_water", true))
	var chunk_rect = Rect2(chunk_origin, Vector2.ONE * CHUNK_SIZE)
	var candidates = []
	var left = radiation_zone_rect.position.x
	var right = radiation_zone_rect.end.x
	var top = radiation_zone_rect.position.y
	var bottom = radiation_zone_rect.end.y
	var x = left + 120.0
	while x <= right - 120.0:
		candidates.append({"position": Vector2(x, top - RADIATION_SIGN_BORDER_OFFSET)})
		candidates.append({"position": Vector2(x, bottom + RADIATION_SIGN_BORDER_OFFSET)})
		x += RADIATION_SIGN_SPACING
	var y = top + 120.0
	while y <= bottom - 120.0:
		candidates.append({"position": Vector2(left - RADIATION_SIGN_BORDER_OFFSET, y)})
		candidates.append({"position": Vector2(right + RADIATION_SIGN_BORDER_OFFSET, y)})
		y += RADIATION_SIGN_SPACING
	for candidate in candidates:
		var position = candidate["position"]
		if not chunk_rect.has_point(position):
			continue
		if near_water and is_point_near_water(position, 18.0):
			continue
		var sprite = _acquire_pooled_sprite(pooled_ground_props, tree_layer)
		sprite.texture = ATTENTION_TEXTURE
		sprite.position = position
		sprite.centered = true
		sprite.rotation = 0.0
		sprite.scale = Vector2.ONE * 0.92
		sprite.modulate = Color(0.92, 0.9, 0.84, 0.98)
		sprite.set_meta("inspect_type", "warning_sign")
		sprite.set_meta("light_flip_x", 1.0)
		sprite.set_meta("billboard_base_scale", 0.92)
		sprite.set_meta("billboard_base_rotation", 0.0)
		sprite.set_meta("billboard_base_facing", 1.0)
		sprite.set_meta("view_billboard", true)
		var shadow_factor = _get_tree_shadow_factor_in_entries(position, chunk_data.get("trees", []))
		sprite.set_meta("light_shadow_factor", shadow_factor)
		sprite.material = _make_ground_prop_material(shadow_factor, 1.0)
		tree_layer.add_child(sprite)
		_apply_billboard_to_prop(sprite)
		chunk_data["ground_props"].append(sprite)


func _free_chunk(chunk_data):
	for entry in chunk_data["trees"]:
		_release_pooled_sprite(entry["cast_shadow"], pooled_tree_cast_shadows)
		_release_pooled_sprite(entry["sprite"], pooled_tree_sprites)
		_release_pooled_sprite(entry["shadow"], pooled_tree_shadows)
	for sprite in chunk_data.get("ground_props", []):
		_release_ground_prop(sprite)
	for sprite in chunk_data.get("ceiling_props", []):
		_release_pooled_sprite(sprite, pooled_ceiling_props)


func _clear_cattails():
	for patch in active_cattail_map.values():
		if is_instance_valid(patch):
			_release_pooled_cattail(patch)
	active_cattails.clear()
	active_cattail_map.clear()


func _build_chunk_generation_context(chunk_origin):
	var chunk_rect = Rect2(chunk_origin, Vector2.ONE * CHUNK_SIZE)
	return {
		"near_water": _rect_has_nearby_water(chunk_rect, 260.0),
		"underground": is_point_in_underground_world(chunk_origin + Vector2.ONE * CHUNK_SIZE * 0.5)
	}


func _rect_has_nearby_water(world_rect, extra_margin = 0.0):
	var expanded_rect = world_rect.grow(extra_margin)
	for segment in stream_segments:
		var segment_min_y = min(float(segment["from"].y), float(segment["to"].y))
		var segment_max_y = max(float(segment["from"].y), float(segment["to"].y))
		var segment_rect = Rect2(
			Vector2(float(segment["min_x"]), segment_min_y),
			Vector2(float(segment["max_x"]) - float(segment["min_x"]), segment_max_y - segment_min_y)
		)
		segment_rect = segment_rect.grow(float(segment["max_half_width"]) + extra_margin)
		if expanded_rect.intersects(segment_rect):
			return true
	return false


func _tree_density_at(point, generation_context: Dictionary = {}):
	var base = terrain_noise.get_noise_2dv(point * 0.6)
	var broad = terrain_noise.get_noise_2d(point.x * 0.0011, point.y * 0.0011)
	var river_factor = 0.0
	var near_water = true
	if not generation_context.is_empty():
		near_water = bool(generation_context.get("near_water", true))
	if near_water:
		river_factor = get_water_audio_factor(point)
	var density = 0.52 + base * 0.34 + broad * 0.18 - river_factor * 0.42
	if point.distance_to(spawn_position) < 520.0:
		density += 0.18
	density += _get_world_edge_density_boost(point)
	return clamp(density, 0.0, 1.0)


func _get_tree_spawn_multiplier(point):
	if is_point_in_stone_biome(point):
		return 0.0
	var multiplier = RADIATION_TREE_SPAWN_MULTIPLIER if is_point_in_radiation_zone(point) else 1.0
	return multiplier + _get_world_edge_density_boost(point) * 0.9


func _get_world_edge_density_boost(point):
	var edge_distance = min(
		min(point.x - WORLD_RECT.position.x, WORLD_RECT.end.x - point.x),
		min(point.y - WORLD_RECT.position.y, WORLD_RECT.end.y - point.y)
	)
	var edge_band = CHUNK_SIZE * float(WORLD_EDGE_RING_CHUNKS + 1)
	if edge_distance >= edge_band:
		return 0.0
	return (1.0 - smoothstep(0.0, edge_band, edge_distance)) * 0.52


func _get_tree_shadow_factor_in_entries(point, tree_entries):
	var strongest = 0.0
	for entry in tree_entries:
		var distance = point.distance_to(entry["canopy_center"])
		var radius = entry["overlay_radius"] * 0.92
		if distance >= radius:
			continue
		var local = 1.0 - smoothstep(radius * 0.2, radius, distance)
		strongest = max(strongest, local)
	return 1.0 - clamp(strongest * 0.82, 0.0, 0.82)


func _tree_intersects_water(position, generation_context: Dictionary = {}):
	if not generation_context.is_empty() and not bool(generation_context.get("near_water", true)):
		return false
	return is_point_near_water(position + Vector2(0.0, 22.0), TREE_WATER_BUFFER + 30.0)


func _can_place_stone_biome_prop(position, local_clearings, local_positions, generation_context: Dictionary = {}):
	if not is_point_in_stone_biome(position):
		return false
	var near_water = bool(generation_context.get("near_water", true))
	if near_water and is_point_near_water(position, 18.0):
		return false
	for clearing in local_clearings:
		if position.distance_to(clearing["center"]) < clearing["radius"] * 0.72:
			return false
	for existing_position in local_positions:
		if existing_position.distance_to(position) < 68.0:
			return false
	return true


func _can_place_tree(position, local_positions, local_clearings, generation_context: Dictionary = {}):
	if is_point_in_underground_world(position):
		return false
	if is_point_in_stone_biome(position):
		return false
	if _tree_intersects_water(position, generation_context):
		return false
	for clearing in local_clearings:
		if position.distance_to(clearing["center"]) <= clearing["radius"]:
			return false
	if position.distance_to(spawn_position) < 90.0:
		return false

	for existing_position in local_positions:
		if existing_position.distance_to(position) < 54.0:
			return false
	return true


func _can_place_ground_stick(position, local_clearings, local_positions, generation_context: Dictionary = {}):
	if is_point_in_underground_world(position):
		return false
	if is_point_in_stone_biome(position):
		return false
	var near_water = true
	if not generation_context.is_empty():
		near_water = bool(generation_context.get("near_water", true))
	if near_water:
		if is_point_near_water(position, 18.0):
			return false
	if position.distance_to(spawn_position) < 100.0:
		return false
	for clearing in local_clearings:
		if position.distance_to(clearing["center"]) <= clearing["inner_radius"] * 0.8:
			return false
	for existing_position in local_positions:
		if existing_position.distance_to(position) < 42.0:
			return false
	return true


func _make_tree_material(flip_x = 1.0):
	var key = -1 if flip_x < 0.0 else 1
	if shared_tree_materials.has(key):
		return shared_tree_materials[key]
	var material = ShaderMaterial.new()
	material.shader = TREE_LIGHT_SHADER
	material.set_shader_parameter("flip_x", float(key))
	_configure_tree_material(material)
	shared_tree_materials[key] = material
	return material


func _configure_tree_material(material):
	if material == null:
		return
	material.set_shader_parameter("light_direction", sun_screen_direction)
	material.set_shader_parameter("ambient_strength", lerp(0.03, 0.58, daylight_amount))
	material.set_shader_parameter("diffuse_strength", lerp(0.0, 0.38, daylight_amount))
	material.set_shader_parameter("shadow_coolness", Color(0.78, 0.88, 0.9, 1.0))
	material.set_shader_parameter("light_warmth", Color(1.05, 0.98, 0.86, 1.0))


func _refresh_tree_materials():
	for material in shared_tree_materials.values():
		_configure_tree_material(material)


func _make_ground_prop_material(shadow_factor, flip_x = 1.0):
	var material = ShaderMaterial.new()
	material.shader = TREE_LIGHT_SHADER
	material.set_shader_parameter("light_direction", sun_screen_direction)
	material.set_shader_parameter("ambient_strength", lerp(0.02, 0.58, shadow_factor * lerp(0.25, 1.0, daylight_amount)))
	material.set_shader_parameter("diffuse_strength", lerp(0.0, 0.34, shadow_factor * lerp(0.2, 1.0, daylight_amount)))
	material.set_shader_parameter("flip_x", flip_x)
	material.set_shader_parameter("shadow_coolness", Color(0.78, 0.88, 0.9, 1.0))
	material.set_shader_parameter("light_warmth", Color(1.05, 0.98, 0.86, 1.0))
	return material


func _make_reed_material(shadow_factor):
	var material = ShaderMaterial.new()
	material.shader = TREE_LIGHT_SHADER
	material.set_shader_parameter("light_direction", sun_screen_direction)
	material.set_shader_parameter("ambient_strength", lerp(0.02, 0.58, shadow_factor * lerp(0.25, 1.0, daylight_amount)))
	material.set_shader_parameter("diffuse_strength", lerp(0.0, 0.34, shadow_factor * lerp(0.2, 1.0, daylight_amount)))
	material.set_shader_parameter("flip_x", 1.0)
	material.set_shader_parameter("shadow_coolness", Color(0.74, 0.84, 0.82, 1.0))
	material.set_shader_parameter("light_warmth", Color(1.02, 0.98, 0.88, 1.0))
	return material


func _world_to_chunk(world_position):
	return Vector2i(
		int(floor(world_position.x / CHUNK_SIZE)),
		int(floor(world_position.y / CHUNK_SIZE))
	)


func _get_view_focus_position():
	if player_ref == null:
		return focus_position
	var camera = player_ref.get_node_or_null("Camera2D")
	if camera != null and camera.has_method("get_screen_center_position"):
		return camera.get_screen_center_position()
	return focus_position


func _get_view_zoom():
	if player_ref == null:
		return Vector2.ONE
	var camera = player_ref.get_node_or_null("Camera2D")
	if camera == null:
		return Vector2.ONE
	return camera.zoom


func _get_visible_world_margin():
	match graphics_quality:
		GRAPHICS_QUALITY_MEDIUM:
			return Vector2(360.0, 360.0)
		GRAPHICS_QUALITY_LOW:
			return Vector2(220.0, 220.0)
		GRAPHICS_QUALITY_EXTRA_LOW:
			return Vector2(140.0, 140.0)
		_:
			return Vector2(520.0, 520.0)


func _get_stream_update_distance():
	match graphics_quality:
		GRAPHICS_QUALITY_LOW:
			return STREAM_UPDATE_DISTANCE * 1.35
		GRAPHICS_QUALITY_EXTRA_LOW:
			return STREAM_UPDATE_DISTANCE * 1.9
		_:
			return STREAM_UPDATE_DISTANCE


func _get_stream_prop_update_distance():
	match graphics_quality:
		GRAPHICS_QUALITY_LOW:
			return STREAM_PROP_UPDATE_DISTANCE * 1.4
		GRAPHICS_QUALITY_EXTRA_LOW:
			return STREAM_PROP_UPDATE_DISTANCE * 2.2
		_:
			return STREAM_PROP_UPDATE_DISTANCE


func _get_draw_update_distance():
	match graphics_quality:
		GRAPHICS_QUALITY_LOW:
			return DRAW_UPDATE_DISTANCE * 1.5
		GRAPHICS_QUALITY_EXTRA_LOW:
			return DRAW_UPDATE_DISTANCE * 2.4
		_:
			return DRAW_UPDATE_DISTANCE


func _get_chunk_active_margin():
	match graphics_quality:
		GRAPHICS_QUALITY_LOW:
			return CHUNK_ACTIVE_MARGIN * 0.9
		GRAPHICS_QUALITY_EXTRA_LOW:
			return CHUNK_ACTIVE_MARGIN * 0.72
		_:
			return CHUNK_ACTIVE_MARGIN


func _get_chunk_retention_margin():
	match graphics_quality:
		GRAPHICS_QUALITY_LOW:
			return CHUNK_RETENTION_MARGIN * 0.82
		GRAPHICS_QUALITY_EXTRA_LOW:
			return CHUNK_RETENTION_MARGIN * 0.6
		_:
			return CHUNK_RETENTION_MARGIN


func _get_visibility_margin_scale():
	match graphics_quality:
		GRAPHICS_QUALITY_LOW:
			return VISIBILITY_ZONE_MULTIPLIER * 0.88
		GRAPHICS_QUALITY_EXTRA_LOW:
			return VISIBILITY_ZONE_MULTIPLIER * 0.68
		_:
			return VISIBILITY_ZONE_MULTIPLIER


func _get_chunk_rect(chunk_coord):
	return Rect2(Vector2(chunk_coord) * CHUNK_SIZE, Vector2.ONE * CHUNK_SIZE)


func _get_chunk_active_rect():
	return _get_visible_world_rect().grow(_get_chunk_active_margin()).intersection(WORLD_RECT)


func _get_chunk_retention_rect():
	return _get_visible_world_rect().grow(_get_chunk_active_margin() + _get_chunk_retention_margin()).intersection(WORLD_RECT)


func _get_buffered_visible_rect(base_margin):
	return _get_visible_world_rect().grow(float(base_margin) * _get_visibility_margin_scale()).intersection(WORLD_RECT)


func _get_chunk_coords_for_rect(world_rect):
	var coords = []
	if world_rect.size.x <= 0.0 or world_rect.size.y <= 0.0:
		return coords
	var start_x = maxi(int(floor(world_rect.position.x / CHUNK_SIZE)), world_chunk_min.x)
	var end_x = mini(int(floor((world_rect.end.x - 0.001) / CHUNK_SIZE)), world_chunk_max.x)
	var start_y = maxi(int(floor(world_rect.position.y / CHUNK_SIZE)), world_chunk_min.y)
	var end_y = mini(int(floor((world_rect.end.y - 0.001) / CHUNK_SIZE)), world_chunk_max.y)
	for chunk_x in range(start_x, end_x + 1):
		for chunk_y in range(start_y, end_y + 1):
			coords.append(Vector2i(chunk_x, chunk_y))
	return coords


func _is_chunk_target_outdated(_next_chunk):
	var desired = _build_desired_chunk_map(current_chunk)
	var target_map = pending_runtime_desired if runtime_chunk_refresh_active else {}
	if target_map.is_empty():
		for key in active_chunks.keys():
			if bool(active_chunks[key].get("active", true)):
				target_map[key] = true
	if target_map.size() != desired.size():
		return true
	for key in desired.keys():
		if not target_map.has(key):
			return true
	return false


func _get_chunk_queue_anchor():
	if player_ref == null:
		return view_focus_position
	var velocity = player_ref.velocity
	if velocity.length_squared() <= 1.0:
		return view_focus_position
	return view_focus_position + velocity.normalized() * CHUNK_SIZE * 0.75


func _get_runtime_chunk_center():
	var actual_chunk = _world_to_chunk(clamp_point_to_walkable_area(view_focus_position))
	var velocity = player_ref.velocity if player_ref != null else Vector2.ZERO
	var local_x = view_focus_position.x - float(actual_chunk.x) * CHUNK_SIZE
	var local_y = view_focus_position.y - float(actual_chunk.y) * CHUNK_SIZE
	var resolved = Vector2i(
		_resolve_runtime_chunk_axis(actual_chunk.x, current_chunk.x, local_x, velocity.x),
		_resolve_runtime_chunk_axis(actual_chunk.y, current_chunk.y, local_y, velocity.y)
	)
	return Vector2i(
		clampi(resolved.x, world_chunk_min.x, world_chunk_max.x),
		clampi(resolved.y, world_chunk_min.y, world_chunk_max.y)
	)


func _resolve_runtime_chunk_axis(actual_axis, loaded_axis, local_position, axis_velocity):
	# Hold a small preload lead ahead of movement and release it with hysteresis to avoid chunk thrashing.
	if abs(loaded_axis - actual_axis) > 1:
		return actual_axis

	var clamped_local = clamp(local_position, 0.0, CHUNK_SIZE)
	var distance_to_left = clamped_local
	var distance_to_right = CHUNK_SIZE - clamped_local

	if loaded_axis == actual_axis:
		if axis_velocity > 0.0 and distance_to_right <= CHUNK_PRELOAD_ENTER_DISTANCE:
			return actual_axis + 1
		if axis_velocity < 0.0 and distance_to_left <= CHUNK_PRELOAD_ENTER_DISTANCE:
			return actual_axis - 1
		return actual_axis

	if loaded_axis == actual_axis + 1:
		if axis_velocity <= 0.0 and distance_to_right >= CHUNK_PRELOAD_RELEASE_DISTANCE:
			return actual_axis
		return loaded_axis

	if loaded_axis == actual_axis - 1:
		if axis_velocity >= 0.0 and distance_to_left >= CHUNK_PRELOAD_RELEASE_DISTANCE:
			return actual_axis
		return loaded_axis

	return actual_axis


func _chunk_key(chunk_coord):
	return "%s:%s" % [chunk_coord.x, chunk_coord.y]


func _chunk_seed(chunk_coord):
	var hash_value = int(world_seed)
	hash_value = hash_value * 73856093 ^ chunk_coord.x * 19349663 ^ chunk_coord.y * 83492791
	if hash_value < 0:
		hash_value = -hash_value
	return hash_value + 1


func _hash_position(position):
	return int(abs(position.x * 31.0 + position.y * 17.0 + float(world_seed)))


func _river_center_y(x, y_offset = 0.0, phase_shift = 0.0):
	return y_offset + sin(x * 0.00045 + river_phase_a + phase_shift) * 980.0 + sin(x * 0.0012 + river_phase_b + phase_shift * 0.7) * 310.0 + sin(x * 0.00016 + river_phase_c + phase_shift * 0.35) * 190.0


func _river_width(x, width_scale = 1.0, phase_shift = 0.0):
	return (205.0 + sin(x * 0.00072 + river_width_phase + phase_shift) * 34.0 + sin(x * 0.0019 + river_phase_b * 0.7 + phase_shift * 0.4) * 16.0) * width_scale


func _get_visible_world_rect():
	var viewport_size = get_viewport_rect().size
	var zoom = _get_view_zoom()
	var margin = _get_visible_world_margin()
	var half = viewport_size * zoom * 0.5 + margin
	return Rect2(view_focus_position - half, half * 2.0)


func _segment_progress(point, segment):
	var ab = segment["to"] - segment["from"]
	var ap = point - segment["from"]
	var length_sq = max(ab.length_squared(), 0.001)
	return clamp(ap.dot(ab) / length_sq, 0.0, 1.0)


func _closest_point_on_segment(point, segment_start, segment_end):
	var segment = segment_end - segment_start
	var length_sq = max(segment.length_squared(), 0.001)
	var t = clamp((point - segment_start).dot(segment) / length_sq, 0.0, 1.0)
	return segment_start + segment * t


func _make_blob(local_rng, center, radius, points_count, jitter):
	var points = PackedVector2Array()
	for i in range(points_count):
		var angle = (TAU * float(i) / float(points_count)) + local_rng.randf_range(-0.16, 0.16)
		var local_radius = radius * local_rng.randf_range(1.0 - jitter, 1.0 + jitter)
		points.append(center + Vector2.RIGHT.rotated(angle) * local_radius)
	return points


func _make_soft_blob(center, radius, points_count, jitter, seed_offset):
	var local_rng = RandomNumberGenerator.new()
	local_rng.seed = _hash_position(center) + seed_offset
	var points = PackedVector2Array()
	for i in range(points_count):
		var angle = (TAU * float(i) / float(points_count)) + local_rng.randf_range(-0.08, 0.08)
		var local_radius = radius * local_rng.randf_range(1.0 - jitter, 1.0 + jitter)
		points.append(center + Vector2.RIGHT.rotated(angle) * local_radius)
	return points


func _ensure_light_textures():
	if light_disk_texture == null:
		var disk_image = Image.create(256, 256, false, Image.FORMAT_RGBA8)
		for y in range(256):
			for x in range(256):
				var uv = Vector2(float(x) / 255.0, float(y) / 255.0) * 2.0 - Vector2.ONE
				var dist = uv.length()
				var alpha = exp(-dist * dist * 3.1)
				alpha = pow(alpha, 1.85)
				disk_image.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
		light_disk_texture = ImageTexture.create_from_image(disk_image)

	if light_shaft_texture == null:
		var shaft_image = Image.create(256, 128, false, Image.FORMAT_RGBA8)
		for y in range(128):
			for x in range(256):
				var uv = Vector2(float(x) / 255.0, float(y) / 127.0)
				var across = abs(uv.y * 2.0 - 1.0)
				var along = abs(uv.x * 2.0 - 1.0)
				var alpha = 1.0 - smoothstep(0.0, 1.0, across)
				alpha *= 1.0 - smoothstep(0.15, 1.0, along)
				alpha = pow(alpha, 2.6)
				shaft_image.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
		light_shaft_texture = ImageTexture.create_from_image(shaft_image)


func _clear_light_visuals():
	if light_layer == null:
		return
	for child in light_visual_sprites:
		if is_instance_valid(child):
			child.visible = false


func _acquire_light_visual(index):
	while light_visual_sprites.size() <= index:
		var sprite = Sprite2D.new()
		sprite.visible = false
		light_layer.add_child(sprite)
		light_visual_sprites.append(sprite)
	return light_visual_sprites[index]


func _draw_soft_polygon(points, base_color, layers, scale_step, alpha_scale):
	var center = _polygon_center(points)
	for layer in range(layers, 0, -1):
		var factor = 1.0 + float(layer) * scale_step
		var color = Color(base_color.r, base_color.g, base_color.b, base_color.a * alpha_scale / float(layer))
		draw_colored_polygon(_scale_polygon_from_center(points, center, factor), color)
	draw_colored_polygon(points, base_color)


func _polygon_center(points):
	var center = Vector2.ZERO
	if points.size() == 0:
		return center
	for point in points:
		center += point
	return center / float(points.size())


func _scale_polygon_from_center(points, center, scale_amount):
	var scaled = PackedVector2Array()
	for point in points:
		scaled.append(center + (point - center) * scale_amount)
	return scaled


func _draw_soft_clearing(clearing):
	if light_disk_texture == null:
		return

	var center = clearing["center"]
	var radius = clearing["radius"]
	var inner_radius = clearing["inner_radius"]
	var tint = clearing["tint"]
	var local_rng = RandomNumberGenerator.new()
	local_rng.seed = _hash_position(center) + 401

	for layer in range(6):
		var offset = Vector2(
			local_rng.randf_range(-radius * 0.18, radius * 0.18),
			local_rng.randf_range(-radius * 0.16, radius * 0.16)
		)
		var size = Vector2(
			radius * local_rng.randf_range(1.38, 1.9),
			radius * local_rng.randf_range(1.06, 1.58)
		)
		var rect = Rect2(center + offset - size * 0.5, size)
		var layer_alpha = tint.a * (0.82 - layer * 0.11) * daylight_amount * daylight_amount
		var layer_color = Color(tint.r, tint.g, tint.b, layer_alpha)
		draw_texture_rect(light_disk_texture, rect, false, layer_color)

	var core_size = Vector2(inner_radius * 1.84, inner_radius * 1.54)
	var core_rect = Rect2(center - core_size * 0.5, core_size)
	draw_texture_rect(
		light_disk_texture,
		core_rect,
		false,
		Color(tint.r, tint.g, tint.b, tint.a * 0.72 * daylight_amount * daylight_amount)
	)
