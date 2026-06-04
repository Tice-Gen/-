shader_type canvas_item;

uniform vec2 light_direction = vec2(0.82, -0.58);
uniform float ambient_strength = 0.58;
uniform float diffuse_strength = 0.38;
uniform float flip_x = 1.0;
uniform vec4 shadow_coolness : source_color = vec4(0.78, 0.88, 0.9, 1.0);
uniform vec4 light_warmth : source_color = vec4(1.05, 0.98, 0.86, 1.0);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a <= 0.01) {
		COLOR = vec4(0.0);
	} else {
		vec2 dir = normalize(light_direction);
		vec2 centered = UV - vec2(0.5, 0.42);
		centered.x *= flip_x;
		float side = dot(centered, dir);
		float side_light = smoothstep(-0.34, 0.42, side);
		float canopy_depth = smoothstep(0.2, 0.95, UV.y) * 0.16;
		float brightness = ambient_strength + side_light * diffuse_strength - canopy_depth;
		vec3 lit = tex.rgb * mix(shadow_coolness.rgb, light_warmth.rgb, side_light);
		lit *= brightness;
		COLOR = vec4(lit, tex.a);
	}
}
