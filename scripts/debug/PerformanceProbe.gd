extends Node
class_name PerformanceProbe

const SECTION_WARN_MS = 4.0
const HITCH_MS = 8.0
const HEAVY_HITCH_MS = 12.0
const MAX_LOGS = 64
const TARGET_FRAME_MS = 1000.0 / 60.0
const CAPTURE_HITCH_FRAME_MS = 25.0
const CAPTURE_HEAVY_FRAME_MS = 40.0
const MAX_CAPTURE_SNAPSHOTS = 24
const TRACKED_CAPTURE_SECTIONS = [
	"world.process_total",
	"world.visible_chunk_load",
	"world.chunk_update",
	"world.chunk_update.populate_total",
	"world.chunk_update.generate",
	"world.chunk_update.generate.clearings",
	"world.chunk_update.generate.trees_grid",
	"world.chunk_update.generate.trees_cluster",
	"world.chunk_update.generate.trees_boundary",
	"world.chunk_update.generate.trees_spawn_support",
	"world.chunk_update.generate.props_ground",
	"world.chunk_update.generate.props_signs",
	"world.chunk_update.generate.light",
	"world.chunk_update.cache",
	"world.chunk_update.apply_visuals",
	"world.chunk_update.rebuild_lists",
	"world.chunk_update.finalize_total",
	"world.chunk_update.finalize.deactivate",
	"world.chunk_update.finalize.rebuild_lists",
	"world.chunk_update.finalize.light_features",
	"world.chunk_update.finalize.light_visuals",
	"world.chunk_update.finalize.redraw",
	"world.sort_refresh",
	"world.stream_update",
	"world.stream_props_update",
	"world.day_cycle.total",
	"world.day_cycle.lighting_rebuild",
	"world.day_cycle.light_features",
	"world.day_cycle.light_visuals",
	"world.day_cycle.sun_apply",
	"world.day_cycle.redraw",
	"world.draw.total",
	"world.draw.tiles",
	"world.draw.overlays",
	"world.draw.clearings",
	"world.redraw_request",
	"water.render_river",
	"water.render_channels",
	"rain.draw",
	"main.process_total",
	"main.light_and_cover",
	"main.rain_overlay",
	"main.wet_overlay",
	"main.audio_muffle",
	"main.vignette",
	"main.ui_fades",
	"stress.process_total",
	"stress.attackers",
	"stress.spiders",
	"stress.false_footsteps",
	"stress.omen_audio",
	"stress.high_stress_audio",
	"stress.suspended_audio",
	"player.remote_physics",
	"player.disabled_physics",
	"player.physics_total",
	"player.world_queries_pre_move",
	"player.move_and_slide",
	"player.world_queries_post_move"
]
const SUMMARY_CAPTURE_SECTIONS = [
	"world.process_total",
	"world.chunk_update",
	"world.chunk_update.generate",
	"world.chunk_update.apply_visuals",
	"world.chunk_update.rebuild_lists",
	"world.chunk_update.finalize.light_features",
	"world.chunk_update.finalize.light_visuals",
	"world.day_cycle.total",
	"world.day_cycle.sun_apply",
	"world.draw.total",
	"world.visible_chunk_load",
	"world.sort_refresh",
	"world.stream_update",
	"world.stream_props_update",
	"world.redraw_request",
	"main.process_total",
	"main.light_and_cover",
	"main.rain_overlay",
	"main.wet_overlay",
	"main.audio_muffle",
	"main.vignette",
	"main.ui_fades",
	"stress.process_total",
	"stress.attackers",
	"stress.spiders",
	"stress.false_footsteps",
	"stress.omen_audio",
	"stress.high_stress_audio",
	"player.physics_total",
	"player.world_queries_pre_move",
	"player.move_and_slide",
	"player.world_queries_post_move",
	"rain.draw",
	"water.render_river",
	"water.render_channels"
]

var enabled := false
var panel: PanelContainer = null
var label: Label = null
var current_frame_id := -1
var last_frame_start_us := 0
var frame_ms := 0.0
var worst_section_name := ""
var worst_section_ms := 0.0
var bucket_ms := {
	"process": 0.0,
	"physics": 0.0,
	"draw": 0.0
}
var latest_sections := {}
var counters := {}
var contexts := {}
var logs: Array = []
var capture_active := false
var capture_started_us := 0
var capture_frame_count := 0
var capture_total_frame_ms := 0.0
var capture_slow_frame_count := 0
var capture_hitch_frame_count := 0
var capture_heavy_frame_count := 0
var capture_worst_frame_ms := 0.0
var capture_worst_frame := {}
var capture_bucket_totals := {
	"process": 0.0,
	"physics": 0.0,
	"draw": 0.0
}
var capture_section_totals := {}
var capture_section_stats := {}
var capture_snapshots: Array = []


func attach_overlay(parent: Node):
	if panel != null:
		return
	panel = PanelContainer.new()
	panel.name = "PerformanceProbeOverlay"
	panel.visible = false
	panel.offset_left = 16.0
	panel.offset_top = 90.0
	panel.offset_right = 470.0
	panel.offset_bottom = 250.0
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if panel is CanvasItem:
		panel.z_index = 20
	parent.add_child(panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)

	label = Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.text = ""
	margin.add_child(label)


func set_enabled(value: bool):
	enabled = value
	if panel != null:
		panel.visible = value
	if not enabled:
		if not capture_active:
			_reset_frame_state()
		_refresh_overlay()


func clear_logs():
	logs.clear()


func start_capture():
	capture_active = true
	capture_started_us = Time.get_ticks_usec()
	capture_frame_count = 0
	capture_total_frame_ms = 0.0
	capture_slow_frame_count = 0
	capture_hitch_frame_count = 0
	capture_heavy_frame_count = 0
	capture_worst_frame_ms = 0.0
	capture_worst_frame.clear()
	capture_bucket_totals["process"] = 0.0
	capture_bucket_totals["physics"] = 0.0
	capture_bucket_totals["draw"] = 0.0
	capture_section_totals.clear()
	capture_section_stats.clear()
	capture_snapshots.clear()
	clear_logs()
	current_frame_id = -1
	last_frame_start_us = 0
	frame_ms = 0.0
	_reset_frame_state()


func stop_capture():
	capture_active = false
	if not enabled:
		_reset_frame_state()


func is_capture_active():
	return capture_active


func get_capture_report_lines() -> Array:
	var lines: Array = []
	if capture_frame_count <= 0:
		lines.append("logging: no captured frames yet")
		return lines

	var duration_ms = max(capture_total_frame_ms, 0.001)
	var average_frame_ms = duration_ms / float(capture_frame_count)
	var average_fps = 1000.0 / average_frame_ms if average_frame_ms > 0.0 else 0.0
	lines.append("logging %.1fs | frames %d | avg %.2fms | avg fps %.1f" % [
		duration_ms / 1000.0,
		capture_frame_count,
		average_frame_ms,
		average_fps
	])
	lines.append("slow>%0.2fms %d | hitch>%0.2fms %d | heavy>%0.2fms %d" % [
		TARGET_FRAME_MS,
		capture_slow_frame_count,
		CAPTURE_HITCH_FRAME_MS,
		capture_hitch_frame_count,
		CAPTURE_HEAVY_FRAME_MS,
		capture_heavy_frame_count
	])

	if not capture_worst_frame.is_empty():
		lines.append("worst frame %.2fms | worst section %s %.2fms" % [
			float(capture_worst_frame.get("frame_ms", 0.0)),
			str(capture_worst_frame.get("worst_section_name", "-")),
			float(capture_worst_frame.get("worst_section_ms", 0.0))
		])
		lines.append("worst context %s" % str(capture_worst_frame.get("context", "-")))

	lines.append("avg buckets physics %.2f | process %.2f | draw %.2f" % [
		float(capture_bucket_totals.get("physics", 0.0)) / float(capture_frame_count),
		float(capture_bucket_totals.get("process", 0.0)) / float(capture_frame_count),
		float(capture_bucket_totals.get("draw", 0.0)) / float(capture_frame_count)
	])
	lines.append("tracked world sections:")
	for section_name in TRACKED_CAPTURE_SECTIONS:
		if not capture_section_stats.has(section_name):
			lines.append("%s avg 0.00ms max 0.00ms hits 0" % section_name)
			continue
		var stats = capture_section_stats[section_name]
		lines.append("%s avg %.2fms max %.2fms hits %d" % [
			section_name,
			float(stats.get("total_ms", 0.0)) / float(capture_frame_count),
			float(stats.get("max_ms", 0.0)),
			int(stats.get("hits", 0))
		])

	var section_pairs = []
	for section_name in capture_section_totals.keys():
		section_pairs.append({
			"name": section_name,
			"total_ms": float(capture_section_totals[section_name])
		})
	section_pairs.sort_custom(func(a, b):
		return float(a["total_ms"]) > float(b["total_ms"])
	)
	lines.append("top sections:")
	for index in range(min(section_pairs.size(), 6)):
		var pair = section_pairs[index]
		lines.append("%d. %s total %.2fms avg %.3fms/frame" % [
			index + 1,
			str(pair["name"]),
			float(pair["total_ms"]),
			float(pair["total_ms"]) / float(capture_frame_count)
		])

	if not capture_snapshots.is_empty():
		lines.append("slow snapshots:")
		for index in range(min(capture_snapshots.size(), 8)):
			var snapshot = capture_snapshots[index]
			lines.append("%d. %.2fms | %s %.2fms | %s" % [
				index + 1,
				float(snapshot.get("frame_ms", 0.0)),
				str(snapshot.get("worst_section_name", "-")),
				float(snapshot.get("worst_section_ms", 0.0)),
				str(snapshot.get("context", "-"))
			])

	return lines


func get_capture_analysis_lines() -> Array:
	var lines: Array = []
	if capture_frame_count <= 0:
		lines.append("logging: no captured frames yet")
		return lines
	lines.append("avg frame %.2fms | avg fps %.1f" % [
		capture_total_frame_ms / float(capture_frame_count),
		1000.0 / max(capture_total_frame_ms / float(capture_frame_count), 0.001)
	])
	lines.append("slow %d | hitch %d | heavy %d" % [
		capture_slow_frame_count,
		capture_hitch_frame_count,
		capture_heavy_frame_count
	])
	for section_name in SUMMARY_CAPTURE_SECTIONS:
		if capture_section_stats.has(section_name):
			var stats = capture_section_stats[section_name]
			lines.append("%s avg %.2fms max %.2fms" % [
				section_name,
				float(stats.get("total_ms", 0.0)) / float(capture_frame_count),
				float(stats.get("max_ms", 0.0))
			])
	var peak_section_pairs = []
	for section_name in capture_section_stats.keys():
		var stats = capture_section_stats[section_name]
		peak_section_pairs.append({
			"name": section_name,
			"max_ms": float(stats.get("max_ms", 0.0))
		})
	peak_section_pairs.sort_custom(func(a, b):
		return float(a["max_ms"]) > float(b["max_ms"])
	)
	lines.append("peak sections:")
	for index in range(min(peak_section_pairs.size(), 8)):
		var pair = peak_section_pairs[index]
		lines.append("%d. %s max %.2fms" % [
			index + 1,
			str(pair["name"]),
			float(pair["max_ms"])
		])
	return lines


func get_capture_report_text() -> String:
	return "\n".join(get_capture_report_lines())


func add_bucket_ms(bucket_name: String, ms: float):
	if not _is_tracking():
		return
	_ensure_frame()
	bucket_ms[bucket_name] = float(bucket_ms.get(bucket_name, 0.0)) + ms


func set_counter(name: String, value):
	if not _is_tracking():
		return
	_ensure_frame()
	counters[name] = value


func set_context(name: String, value):
	if not _is_tracking():
		return
	_ensure_frame()
	contexts[name] = value


func record_section(section_name: String, ms: float, extra_context = {}):
	if not _is_tracking():
		return
	_ensure_frame()
	latest_sections[section_name] = ms
	if ms > worst_section_ms:
		worst_section_ms = ms
		worst_section_name = section_name
	if ms >= SECTION_WARN_MS:
		_push_log(section_name, ms, extra_context)


func get_dump_lines() -> Array:
	var lines: Array = []
	lines.append("frame %.2fms physics %.2f process %.2f draw %.2f" % [
		frame_ms,
		float(bucket_ms.get("physics", 0.0)),
		float(bucket_ms.get("process", 0.0)),
		float(bucket_ms.get("draw", 0.0))
	])
	lines.append("worst %s %.2fms" % [worst_section_name if not worst_section_name.is_empty() else "-", worst_section_ms])
	for entry in logs:
		lines.append("[%s] %.2fms %s %s" % [
			entry["level"],
			entry["ms"],
			entry["section"],
			entry["context"]
		])
	return lines


func _ensure_frame():
	var frame_id = Engine.get_process_frames()
	if frame_id == current_frame_id:
		return
	current_frame_id = frame_id
	var now_us = Time.get_ticks_usec()
	if last_frame_start_us > 0:
		frame_ms = float(now_us - last_frame_start_us) / 1000.0
		_finalize_frame_capture()
	last_frame_start_us = now_us
	_reset_frame_state()
	_refresh_overlay()


func _reset_frame_state():
	worst_section_name = ""
	worst_section_ms = 0.0
	bucket_ms["process"] = 0.0
	bucket_ms["physics"] = 0.0
	bucket_ms["draw"] = 0.0
	latest_sections.clear()
	counters.clear()
	contexts.clear()


func _push_log(section_name: String, ms: float, extra_context = {}):
	var level := "warn"
	if ms >= HEAVY_HITCH_MS:
		level = "heavy"
	elif ms >= HITCH_MS:
		level = "hitch"
	var context_text := _compose_context_text(extra_context)
	logs.append({
		"level": level,
		"ms": ms,
		"section": section_name,
		"context": context_text
	})
	while logs.size() > MAX_LOGS:
		logs.remove_at(0)


func _compose_context_text(extra_context := {}) -> String:
	var merged := {}
	for key in contexts.keys():
		merged[key] = contexts[key]
	for key in extra_context.keys():
		merged[key] = extra_context[key]
	var parts: Array[String] = []
	for key in merged.keys():
		parts.append("%s=%s" % [str(key), str(merged[key])])
	return " ".join(parts)


func _refresh_overlay():
	if label == null:
		return
	if not enabled:
		label.text = ""
		return
	var lines: Array[String] = []
	lines.append("frame %.2fms | physics %.2f | process %.2f | draw %.2f" % [
		frame_ms,
		float(bucket_ms.get("physics", 0.0)),
		float(bucket_ms.get("process", 0.0)),
		float(bucket_ms.get("draw", 0.0))
	])
	lines.append("worst %s %.2fms" % [worst_section_name if not worst_section_name.is_empty() else "-", worst_section_ms])
	if contexts.has("player_pos"):
		lines.append("player %s | water %s | near_water %s | rain %.2f" % [
			str(contexts.get("player_pos")),
			str(contexts.get("in_water", false)),
			str(contexts.get("near_water", false)),
			float(contexts.get("rain", 0.0))
		])
	if counters.size() > 0:
		lines.append("counts trees=%s segs=%s channels=%s clearings=%s lights=%s cattails=%s rain=%s redraw=%s" % [
			str(counters.get("trees", 0)),
			str(counters.get("stream_segments", 0)),
			str(counters.get("stream_channels", 0)),
			str(counters.get("clearings", 0)),
			str(counters.get("light_patches", 0)),
			str(counters.get("cattails", 0)),
			str(counters.get("rain_streaks", 0)),
			str(counters.get("redraws", 0))
		])
	label.text = "\n".join(lines)


func _is_tracking():
	return enabled or capture_active


func _finalize_frame_capture():
	if not capture_active:
		return
	capture_frame_count += 1
	capture_total_frame_ms += frame_ms
	if frame_ms >= TARGET_FRAME_MS:
		capture_slow_frame_count += 1
	if frame_ms >= CAPTURE_HITCH_FRAME_MS:
		capture_hitch_frame_count += 1
	if frame_ms >= CAPTURE_HEAVY_FRAME_MS:
		capture_heavy_frame_count += 1

	for bucket_name in capture_bucket_totals.keys():
		capture_bucket_totals[bucket_name] = float(capture_bucket_totals[bucket_name]) + float(bucket_ms.get(bucket_name, 0.0))
	for section_name in latest_sections.keys():
		var section_ms = float(latest_sections[section_name])
		capture_section_totals[section_name] = float(capture_section_totals.get(section_name, 0.0)) + section_ms
		var section_stats = capture_section_stats.get(section_name, {
			"total_ms": 0.0,
			"max_ms": 0.0,
			"hits": 0
		})
		section_stats["total_ms"] = float(section_stats.get("total_ms", 0.0)) + section_ms
		section_stats["max_ms"] = max(float(section_stats.get("max_ms", 0.0)), section_ms)
		section_stats["hits"] = int(section_stats.get("hits", 0)) + 1
		capture_section_stats[section_name] = section_stats

	var snapshot = {
		"frame_ms": frame_ms,
		"worst_section_name": worst_section_name if not worst_section_name.is_empty() else "-",
		"worst_section_ms": worst_section_ms,
		"context": _compose_context_text(),
		"counters": counters.duplicate(true)
	}
	if frame_ms > capture_worst_frame_ms:
		capture_worst_frame_ms = frame_ms
		capture_worst_frame = snapshot.duplicate(true)

	if frame_ms >= CAPTURE_HITCH_FRAME_MS or worst_section_ms >= SECTION_WARN_MS:
		capture_snapshots.append(snapshot)
		capture_snapshots.sort_custom(func(a, b):
			return float(a["frame_ms"]) > float(b["frame_ms"])
		)
		while capture_snapshots.size() > MAX_CAPTURE_SNAPSHOTS:
			capture_snapshots.remove_at(capture_snapshots.size() - 1)
