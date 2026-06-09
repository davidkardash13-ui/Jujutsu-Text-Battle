shader_type canvas_item;

uniform vec4 color_top : source_color = vec4(0.04, 0.02, 0.09, 1.0);
uniform vec4 color_mid : source_color = vec4(0.12, 0.05, 0.22, 1.0);
uniform vec4 color_bot : source_color = vec4(0.03, 0.08, 0.18, 1.0);
uniform float time_scale : hint_range(0.0, 2.0) = 0.35;
uniform float pulse_strength : hint_range(0.0, 1.0) = 0.18;

void fragment() {
	vec2 uv = UV;
	float t = TIME * time_scale;

	float wave1 = sin(uv.x * 6.0 + t) * cos(uv.y * 4.0 - t * 0.7);
	float wave2 = sin((uv.x + uv.y) * 8.0 + t * 1.3);
	float energy = (wave1 + wave2) * 0.5 + 0.5;
	energy = pow(energy, 2.5) * pulse_strength;

	vec3 grad = mix(color_top.rgb, color_mid.rgb, uv.y);
	grad = mix(grad, color_bot.rgb, pow(uv.y, 1.8));

	vec3 curse = vec3(0.35, 0.15, 0.85) * energy;
	vec3 glow = vec3(0.05, 0.25, 0.55) * sin(t + uv.x * 10.0) * 0.08;

	COLOR = vec4(grad + curse + glow, 1.0);
}
