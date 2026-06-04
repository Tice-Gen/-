shader_type canvas_item;

uniform float strength = 0.72;

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float dist = dot(uv, uv);
	float vignette = smoothstep(0.1, 0.94, dist);
	vignette = pow(vignette, 1.12);
	COLOR = vec4(0.0, 0.0, 0.0, clamp(vignette * strength, 0.0, 1.0));
}
