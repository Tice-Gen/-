shader_type canvas_item;

uniform float opacity = 0.18;
uniform float blur_amount = 0.012;
uniform float jitter_strength = 0.006;

void fragment() {
	float band = step(0.82, sin(TIME * 7.2 + UV.y * 54.0) * 0.5 + 0.5);
	vec2 jitter = vec2(
		sin(TIME * 5.3 + UV.y * 16.0),
		0.0
	) * jitter_strength * 0.45;
	jitter.x += band * blur_amount * 0.55;
	vec4 base = texture(TEXTURE, UV + jitter);
	float alpha = step(0.12, base.a) * opacity;
	float stripe = step(0.92, sin(TIME * 10.0 + UV.y * 110.0) * 0.5 + 0.5);
	float edge_flash = step(0.9, sin(TIME * 8.4 + UV.y * 72.0 + UV.x * 14.0) * 0.5 + 0.5) * 0.03;
	float brightness = 0.11 + stripe * 0.025 + edge_flash;
	COLOR = vec4(vec3(brightness), alpha);
}
