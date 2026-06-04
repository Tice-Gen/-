extends Node2D
class_name WaterRenderer

const WATER_NOISE = preload("res://assets/textures/Extra/noise/WaterNoise.png")
const WATER_SHADER = preload("res://shaders/water_noise.gdshader")
const GRAPHICS_QUALITY_HIGH = "high"
const GRAPHICS_QUALITY_MEDIUM = "medium"
const GRAPHICS_QUALITY_LOW = "low"
const GRAPHICS_QUALITY_EXTRA_LOW = "extra_low"

var water_line = null
var bank_line = null
var channel_bank_lines = []
var channel_water_lines = []
var profiler = null
var graphics_quality = GRAPHICS_QUALITY_HIGH


func set_profiler(probe):
	profiler = probe


func set_graphics_quality(value):
	var normalized = _normalize_graphics_quality(value)
	if graphics_quality == normalized:
		return
	graphics_quality = normalized
	_apply_graphics_quality_to_lines()


func render_river(river_data):
	var render_start_us = Time.get_ticks_usec()
	if river_data.has("channels"):
		_render_channels(river_data["channels"])
		if profiler != null:
			var total_ms = float(Time.get_ticks_usec() - render_start_us) / 1000.0
			profiler.record_section("water.render_river", total_ms, {"channels": river_data["channels"].size()})
		return
	if river_data.is_empty():
		if bank_line != null:
			bank_line.queue_free()
			bank_line = null
		if water_line != null:
			water_line.queue_free()
			water_line = null
		if profiler != null:
			profiler.record_section("water.render_river", float(Time.get_ticks_usec() - render_start_us) / 1000.0, {"channels": 0})
		return

	if bank_line == null or not is_instance_valid(bank_line):
		bank_line = Line2D.new()
		bank_line.joint_mode = Line2D.LINE_JOINT_ROUND
		bank_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		bank_line.end_cap_mode = Line2D.LINE_CAP_ROUND
		bank_line.antialiased = true
		bank_line.z_index = -2
		add_child(bank_line)
	bank_line.points = river_data["center_points"]
	bank_line.width = river_data["bank_width"]
	bank_line.default_color = Color(0.16, 0.2, 0.17, 0.26)

	if water_line == null or not is_instance_valid(water_line):
		water_line = Line2D.new()
		water_line.joint_mode = Line2D.LINE_JOINT_ROUND
		water_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		water_line.end_cap_mode = Line2D.LINE_CAP_ROUND
		water_line.antialiased = true
		water_line.z_index = 0
		add_child(water_line)
	water_line.points = river_data["center_points"]
	water_line.width = river_data["water_width"]
	_apply_water_line_quality(water_line, river_data)
	if water_line.material is ShaderMaterial:
		water_line.material.set_shader_parameter("deep_tint", river_data["deep_tint"])
		water_line.material.set_shader_parameter("shallow_tint", river_data["shallow_tint"])
		water_line.material.set_shader_parameter("flow_speed", river_data["flow_speed"])
		water_line.material.set_shader_parameter("glint_strength", river_data["glint_strength"])
	if profiler != null:
		profiler.record_section("water.render_river", float(Time.get_ticks_usec() - render_start_us) / 1000.0, {"channels": 1})


func _render_channels(channels):
	var render_start_us = Time.get_ticks_usec()
	while channel_bank_lines.size() < channels.size():
		var local_bank = Line2D.new()
		local_bank.joint_mode = Line2D.LINE_JOINT_ROUND
		local_bank.begin_cap_mode = Line2D.LINE_CAP_ROUND
		local_bank.end_cap_mode = Line2D.LINE_CAP_ROUND
		local_bank.antialiased = true
		local_bank.z_index = -2
		add_child(local_bank)
		channel_bank_lines.append(local_bank)

		var local_water = Line2D.new()
		local_water.joint_mode = Line2D.LINE_JOINT_ROUND
		local_water.begin_cap_mode = Line2D.LINE_CAP_ROUND
		local_water.end_cap_mode = Line2D.LINE_CAP_ROUND
		local_water.antialiased = true
		local_water.z_index = 0
		add_child(local_water)
		channel_water_lines.append(local_water)

	for i in range(channel_bank_lines.size()):
		var enabled = i < channels.size()
		channel_bank_lines[i].visible = enabled
		channel_water_lines[i].visible = enabled
		if not enabled:
			continue
		var channel = channels[i]
		var local_bank = channel_bank_lines[i]
		local_bank.points = channel["center_points"]
		local_bank.width = channel["bank_width"]
		local_bank.default_color = Color(0.16, 0.2, 0.17, 0.26)

		var local_water = channel_water_lines[i]
		local_water.points = channel["center_points"]
		local_water.width = channel["water_width"]
		_apply_water_line_quality(local_water, channel)
		if local_water.material is ShaderMaterial:
			local_water.material.set_shader_parameter("deep_tint", channel["deep_tint"])
			local_water.material.set_shader_parameter("shallow_tint", channel["shallow_tint"])
			local_water.material.set_shader_parameter("flow_speed", channel["flow_speed"])
			local_water.material.set_shader_parameter("glint_strength", channel["glint_strength"])
	if profiler != null:
		profiler.set_counter("water_line_nodes", channel_water_lines.size())
		profiler.record_section("water.render_channels", float(Time.get_ticks_usec() - render_start_us) / 1000.0, {"channels": channels.size()})


func set_daylight(light_factor, sun_tint):
	if get_child_count() == 0:
		return
	for child in get_children():
		if not (child is Line2D):
			continue
		if graphics_quality == GRAPHICS_QUALITY_EXTRA_LOW:
			if child.z_index < 0:
				child.default_color = Color(0.1, 0.14, 0.12, 0.18 + light_factor * 0.02)
			else:
				child.default_color = Color(0.28, 0.58, 0.78, 0.92)
			continue
		if child is Line2D and child.material is ShaderMaterial:
			child.material.set_shader_parameter("deep_tint", Color(0.1, 0.18, 0.2).lerp(Color(0.18, 0.34, 0.36), light_factor))
			child.material.set_shader_parameter("shallow_tint", Color(0.28, 0.38, 0.42).lerp(Color(0.52, 0.72, 0.69), light_factor))
			child.material.set_shader_parameter("glint_strength", lerp(0.12, 0.34, light_factor))
		elif child is Line2D:
			child.default_color = Color(
				lerp(0.08, 0.16, light_factor),
				lerp(0.11, 0.2, light_factor),
				lerp(0.1, 0.17, light_factor),
				0.22 + light_factor * 0.04
			).lerp(Color(sun_tint.r, sun_tint.g, sun_tint.b, 0.28), sun_tint.a * 0.8)


func _make_material(deep_tint, shallow_tint, flow_speed, glint_strength):
	var material = ShaderMaterial.new()
	material.shader = WATER_SHADER
	material.set_shader_parameter("noise_texture", WATER_NOISE)
	material.set_shader_parameter("deep_tint", deep_tint)
	material.set_shader_parameter("shallow_tint", shallow_tint)
	material.set_shader_parameter("flow_speed", flow_speed)
	material.set_shader_parameter("glint_strength", glint_strength)
	return material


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


func _apply_water_line_quality(line, channel):
	if line == null or not is_instance_valid(line):
		return
	if graphics_quality == GRAPHICS_QUALITY_EXTRA_LOW:
		line.texture = WATER_NOISE
		line.texture_mode = Line2D.LINE_TEXTURE_TILE
		line.material = null
		line.default_color = Color(0.28, 0.58, 0.78, 0.92)
		return
	line.texture = WATER_NOISE
	line.texture_mode = Line2D.LINE_TEXTURE_TILE
	if line.material == null:
		line.material = _make_material(
			channel["deep_tint"],
			channel["shallow_tint"],
			channel["flow_speed"],
			channel["glint_strength"]
		)


func _apply_graphics_quality_to_lines():
	if water_line != null and is_instance_valid(water_line):
		_apply_water_line_quality(water_line, {
			"deep_tint": Color(0.18, 0.34, 0.36),
			"shallow_tint": Color(0.52, 0.72, 0.69),
			"flow_speed": 1.0,
			"glint_strength": 0.22
		})
	for line in channel_water_lines:
		if is_instance_valid(line):
			_apply_water_line_quality(line, {
				"deep_tint": Color(0.18, 0.34, 0.36),
				"shallow_tint": Color(0.52, 0.72, 0.69),
				"flow_speed": 1.0,
				"glint_strength": 0.22
			})
