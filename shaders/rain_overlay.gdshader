shader_type canvas_item;

uniform sampler2D rain_texture : repeat_enable;
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform vec4 rain_tint : source_color = vec4(0.86, 0.92, 0.96, 1.0);
uniform float angle_degrees = 10.0;
uniform float base_opacity = 0.22;

float sample_layer(vec2 uv, float scale, float speed, vec2 offset, float alpha_scale) {
	vec2 motion = vec2(sin(radians(angle_degrees)), cos(radians(angle_degrees)));
	vec2 layer_uv = fract(uv * scale + motion * TIME * speed + offset);
	float sample_value = texture(rain_texture, layer_uv).r;
	return sample_value * alpha_scale;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float alpha = 0.0;
	alpha += sample_layer(uv, 1.9, 0.72, vec2(0.11, 0.37), 0.32);
	alpha += sample_layer(uv, 2.8, 1.12, vec2(0.53, 0.19), 0.26);
	alpha += sample_layer(uv, 4.2, 1.74, vec2(0.77, 0.61), 0.18);
	alpha += sample_layer(uv, 5.6, 2.18, vec2(0.29, 0.83), 0.12);

	alpha *= mix(0.0, 1.0, intensity) * mix(0.26, 1.0, intensity);
	alpha = clamp(alpha, 0.0, 1.0);
	alpha = smoothstep(0.06, 0.88, alpha) * base_opacity;

	COLOR = vec4(rain_tint.rgb, alpha);
}
