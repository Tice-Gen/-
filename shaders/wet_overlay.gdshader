shader_type canvas_item;

uniform sampler2D wet_noise : repeat_enable;
uniform float intensity = 0.0;
uniform float opacity_scale = 0.0;
uniform vec4 wet_tint : source_color = vec4(0.5, 0.66, 0.78, 1.0);

void fragment() {
	vec2 uv = UV * vec2(1.2, 1.05) + vec2(0.0, -TIME * 0.02);
	float noise_a = texture(wet_noise, fract(uv)).r;
	float noise_b = texture(wet_noise, fract(uv * 0.74 + vec2(0.23, 0.41))).r;
	float noise_c = texture(wet_noise, fract(uv * 1.58 + vec2(0.61, 0.17))).r;
	float merged = mix(noise_a, noise_b, 0.46);
	merged = mix(merged, noise_c, 0.22);
	float broad = smoothstep(0.26, 0.88, merged);
	float droplets = smoothstep(0.62, 0.96, merged);
	float mask = mix(broad * 0.46, droplets, 0.42) * intensity;
	vec3 tint = mix(vec3(0.72, 0.78, 0.84), wet_tint.rgb, 0.58);
	COLOR = vec4(tint, mask * opacity_scale);
}
