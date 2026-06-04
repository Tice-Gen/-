extends Sprite2D
class_name CattailPatch

const ROOT_TEXTURE_EXCLUSIONS = [
	"Attention.png",
	"ground.png",
	"ground2.png",
	"sticks1.png",
	"sticks2.png",
	"sticks3.png",
	"sticks4.png",
	"cattail.png"
]

static var cattail_texture_cache = null

var base_scale_value = 1.0
var base_rotation_value = 0.0
var base_facing_sign = 1.0
var view_rotation_angle = 0.0


func setup(seed_value, density_scale = 1.0):
	var local_rng = RandomNumberGenerator.new()
	local_rng.seed = seed_value

	texture = _get_cattail_texture()
	if texture == null:
		visible = false
		return

	centered = true
	flip_h = local_rng.randf() < 0.5
	base_facing_sign = -1.0 if flip_h else 1.0
	base_rotation_value = local_rng.randf_range(-0.12, 0.12)
	base_scale_value = local_rng.randf_range(0.98, 1.34) * density_scale
	modulate = Color(
		local_rng.randf_range(0.92, 1.04),
		local_rng.randf_range(0.94, 1.06),
		local_rng.randf_range(0.82, 0.94),
		local_rng.randf_range(0.94, 1.0)
	)
	offset = Vector2(0.0, -8.0)
	_apply_view_rotation()


func set_view_rotation_index(index):
	set_view_rotation_angle(float(posmod(index, 8)) * (PI / 4.0))


func set_view_rotation_angle(angle):
	if is_equal_approx(view_rotation_angle, angle):
		return
	view_rotation_angle = angle
	_apply_view_rotation()


func set_shadow_factor(value):
	if material is ShaderMaterial:
		material.set_shader_parameter("ambient_strength", lerp(0.22, 0.58, value))
		material.set_shader_parameter("diffuse_strength", lerp(0.12, 0.34, value))


func _apply_view_rotation():
	scale = Vector2(base_scale_value * base_facing_sign, base_scale_value)
	rotation = base_rotation_value + view_rotation_angle
	skew = 0.0


func _get_cattail_texture():
	if cattail_texture_cache != null:
		return cattail_texture_cache
	for file_name in DirAccess.get_files_at("res://assets/textures"):
		if not file_name.to_lower().ends_with(".png"):
			continue
		if ROOT_TEXTURE_EXCLUSIONS.has(file_name):
			continue
		var loaded = load("res://assets/textures/%s" % file_name)
		if loaded != null:
			cattail_texture_cache = loaded
			return cattail_texture_cache
	return null
