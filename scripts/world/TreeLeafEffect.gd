extends TextureRect
class_name TreeLeafEffect

const LEAF_OVERLAY = preload("res://assets/textures/Extra/leafs.png")
const LEAF_LIGHT_SHADER = preload("res://shaders/leaf_overlay_light.gdshader")

var world = null
var target = null
var elapsed = 0.0
var intensity = 0.0
var target_intensity = 0.0
var cover_method = "get_tree_cover_factor"
var tint_color = Color(0.9, 0.97, 0.88, 0.0)
var external_suppression = 0.0


func _ready():
	texture = LEAF_OVERLAY
	anchor_right = 1.0
	anchor_bottom = 1.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	modulate = tint_color
	visible = true
	var shader_material = ShaderMaterial.new()
	shader_material.shader = LEAF_LIGHT_SHADER
	material = shader_material


func configure(overlay_texture, world_cover_method, tint = Color(0.9, 0.97, 0.88, 0.0)):
	texture = overlay_texture
	cover_method = world_cover_method
	tint_color = tint
	modulate = tint


func set_world(world_generator):
	world = world_generator


func set_target(target_node):
	target = target_node


func get_intensity():
	return intensity


func set_external_suppression(value):
	external_suppression = clamp(value, 0.0, 1.0)


func _process(delta):
	elapsed += delta

	if world == null or target == null:
		target_intensity = 0.0
	else:
		var cover = 0.0
		if world.has_method(cover_method):
			cover = world.call(cover_method, target.global_position)
		target_intensity = smoothstep(0.02, 0.78, cover) * 0.88
		material.set_shader_parameter("light_factor", world.get_light_factor(target.global_position))

	target_intensity *= 1.0 - external_suppression

	var blend_speed = 1.75
	if target_intensity > intensity:
		blend_speed = 2.4
	var blend = 1.0 - exp(-delta * blend_speed)
	intensity = lerp(intensity, target_intensity, blend)

	var drift = Vector2(
		sin(elapsed * 0.38) * 12.0,
		cos(elapsed * 0.27) * 8.0
	)
	offset_left = drift.x - 18.0
	offset_top = drift.y - 12.0
	offset_right = drift.x + 18.0
	offset_bottom = drift.y + 12.0
	modulate = Color(tint_color.r, tint_color.g, tint_color.b, clamp(intensity * 0.86, 0.0, 0.86))
