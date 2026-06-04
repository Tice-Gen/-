extends Control
class_name RainOverlay

const QUALITY_NORMAL = "normal"
const QUALITY_LOW = "low"
const QUALITY_EXTRA_LOW = "extra_low"

var intensity = 0.0
var elapsed = 0.0
var profiler = null
var density_scale = 1.0
var redraw_interval = 0.0
var redraw_accumulator = 0.0
var quality_mode = QUALITY_NORMAL


func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_right = 1.0
	anchor_bottom = 1.0
	set_process(false)


func set_intensity(value):
	var previous = intensity
	intensity = clamp(value, 0.0, 1.0)
	_refresh_process_state()
	if intensity <= 0.01 and previous > 0.01:
		redraw_accumulator = 0.0
		queue_redraw()
	elif absf(intensity - previous) > 0.02 and intensity > 0.01:
		queue_redraw()


func set_profiler(probe):
	profiler = probe


func set_quality(density, interval_seconds = 0.0, quality = QUALITY_NORMAL):
	density_scale = clamp(density, 0.15, 1.0)
	redraw_interval = max(interval_seconds, 0.0)
	quality_mode = str(quality)
	_refresh_process_state()


func _refresh_process_state():
	set_process(visible and intensity > 0.01)


func _notification(what):
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		_refresh_process_state()


func _process(delta):
	elapsed += delta
	if intensity > 0.01:
		redraw_accumulator += delta
		if redraw_interval <= 0.0 or redraw_accumulator >= redraw_interval:
			redraw_accumulator = 0.0
			queue_redraw()


func _draw():
	var draw_start_us = Time.get_ticks_usec()
	if intensity <= 0.01:
		if profiler != null:
			profiler.set_counter("rain_streaks", 0)
			profiler.record_section("rain.draw", float(Time.get_ticks_usec() - draw_start_us) / 1000.0)
		return

	var size = get_viewport_rect().size
	if quality_mode == QUALITY_EXTRA_LOW:
		draw_rect(
			Rect2(Vector2.ZERO, size),
			Color(0.72, 0.84, 0.92, lerp(0.015, 0.065, intensity) * density_scale),
			true
		)
		if profiler != null:
			var tint_ms = float(Time.get_ticks_usec() - draw_start_us) / 1000.0
			profiler.set_counter("rain_streaks", 0)
			profiler.add_bucket_ms("draw", tint_ms)
			profiler.record_section("rain.draw", tint_ms, {"streaks": 0, "mode": quality_mode})
		return

	var streak_count = int(lerp(180.0, 560.0, intensity) * density_scale)
	if quality_mode == QUALITY_LOW:
		streak_count = int(float(streak_count) * 0.45)
	var total_segments = 0
	var rain_dir = Vector2(sin(deg_to_rad(10.0)), cos(deg_to_rad(10.0)))
	for index in range(streak_count):
		var seed = float(index) + 1.0
		var cluster_x = _hash01(seed * 9.17) * (size.x + 260.0) - 130.0
		var cluster_y = _hash01(seed * 41.83) * (size.y + 360.0) - 180.0
		var cluster_drift = Vector2(
			sin(elapsed * lerp(0.7, 1.6, _hash01(seed * 0.23)) + seed * 0.41) * lerp(6.0, 20.0, _hash01(seed * 0.53)),
			fposmod(elapsed * lerp(540.0, 1460.0, _hash01(seed * 0.37)) + seed * 81.7, size.y + 440.0) - (size.y * 0.5 + 220.0)
		)
		var cluster_center = Vector2(cluster_x, cluster_y) + cluster_drift
		var local_segment_count = 1 + int(floor(_hash01(seed * 2.47) * (1.0 if quality_mode == QUALITY_LOW else 3.0)))
		for seg in range(local_segment_count):
			var seg_seed = seed * (1.0 + float(seg) * 0.731)
			var side_offset = Vector2(-rain_dir.y, rain_dir.x) * lerp(-18.0, 18.0, _hash01(seg_seed * 1.17))
			var along_offset = rain_dir * lerp(-26.0, 22.0, _hash01(seg_seed * 1.93))
			var start = cluster_center + side_offset + along_offset
			var length = lerp(6.0, 16.0 if quality_mode == QUALITY_LOW else 20.0, _hash01(seg_seed * 0.61)) * lerp(1.0, 1.55 if quality_mode == QUALITY_LOW else 1.7, intensity)
			var thickness = lerp(1.0, 1.4 if quality_mode == QUALITY_LOW else 1.9, _hash01(seg_seed * 0.21))
			var alpha = lerp(0.08, 0.18 if quality_mode == QUALITY_LOW else 0.24, intensity) * lerp(0.6, 1.0, _hash01(seg_seed * 0.91))
			if _hash01(seg_seed * 2.83) > (0.36 if quality_mode == QUALITY_LOW else 0.18):
				var end = start + rain_dir * length
				draw_line(start, end, Color(0.86, 0.92, 0.96, alpha), thickness, true)
				total_segments += 1
	if profiler != null:
		var total_ms = float(Time.get_ticks_usec() - draw_start_us) / 1000.0
		profiler.set_counter("rain_streaks", total_segments)
		profiler.add_bucket_ms("draw", total_ms)
		profiler.record_section("rain.draw", total_ms, {"streaks": total_segments, "mode": quality_mode})


func _hash01(value):
	return abs(fmod(sin(value * 91.173) * 43758.5453, 1.0))
