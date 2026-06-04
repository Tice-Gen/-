shader_type canvas_item;

uniform float light_factor = 0.2;
uniform vec2 light_direction = vec2(0.82, -0.58);

void fragment() {
	vec4 tex = texture(TEXTURE, UV) * COLOR;
	vec2 screen_dir = normalize((UV - vec2(0.5)) * vec2(1.0, 1.15) + vec2(0.0001, 0.0001));
	float side = clamp(dot(screen_dir, normalize(light_direction)) * 0.5 + 0.5, 0.0, 1.0);
	float ambient = mix(0.34, 0.7, light_factor);
	float direct = mix(0.72, 1.16, light_factor);
	vec3 shadow_tint = vec3(0.5, 0.57, 0.46);
	vec3 lit_tint = vec3(0.96, 1.0, 0.9);
	vec3 shaded = mix(tex.rgb * shadow_tint * ambient, tex.rgb * lit_tint * direct, side);
	COLOR = vec4(shaded, tex.a);
}
