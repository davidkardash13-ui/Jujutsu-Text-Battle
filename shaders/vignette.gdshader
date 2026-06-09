shader_type canvas_item;

uniform float strength : hint_range(0.0, 1.0) = 0.55;
uniform float softness : hint_range(0.0, 1.0) = 0.45;

void fragment() {
	vec2 uv = UV - 0.5;
	float dist = length(uv) * 1.4;
	float vig = smoothstep(softness, 1.0, dist);
	COLOR = vec4(0.0, 0.0, 0.0, vig * strength);
}
