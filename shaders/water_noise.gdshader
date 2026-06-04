shader_type canvas_item;

uniform sampler2D noise_texture : repeat_enable;
uniform vec4 deep_tint : source_color = vec4(0.12, 0.26, 0.33, 0.96);
uniform vec4 shallow_tint : source_color = vec4(0.42, 0.66, 0.68, 0.94);
uniform float flow_speed = 0.095;
uniform float glint_strength = 0.38;
varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 world_uv = world_pos * 0.0068;
	vec2 uv_a = vec2(world_uv.x * 0.9 + TIME * flow_speed, world_uv.y * 1.2 + sin(world_uv.x * 1.15 + TIME * 0.28) * 0.08);
	vec2 uv_b = vec2(world_uv.x * 1.32 - TIME * flow_speed * 0.72, world_uv.y * 0.92 + cos(world_uv.x * 0.64 - TIME * 0.18) * 0.05);
	float n1 = texture(noise_texture, fract(uv_a)).r;
	float n2 = texture(noise_texture, fract(uv_b)).r;
	float noise_value = mix(n1, n2, 0.45);
	float bank = min(UV.y, 1.0 - UV.y);
	float bank_fade = smoothstep(0.015, 0.16, bank);
	float center = 1.0 - abs(UV.y * 2.0 - 1.0);
	float depth_mix = smoothstep(0.08, 0.88, center);
	float tone = smoothstep(0.04, 0.96, noise_value);
	float colored_noise = clamp(tone * 0.88 + depth_mix * 0.22, 0.0, 1.0);
	vec3 tint = mix(deep_tint.rgb * 0.74, shallow_tint.rgb * 1.12, colored_noise);
	float value = mix(0.82, 1.22, tone);
	float highlight = smoothstep(0.78, 0.98, noise_value) * glint_strength;
	float drift = sin((world_uv.x * 7.2 + world_uv.y * 2.4) - TIME * flow_speed * 14.0) * 0.5 + 0.5;
	vec3 color = tint * value;
	color += shallow_tint.rgb * highlight * 1.35;
	color += vec3(drift * 0.02);
	float alpha = 0.98 * bank_fade;
	COLOR = vec4(color, alpha);
}
