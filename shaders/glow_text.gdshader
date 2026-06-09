shader_type canvas_item;

uniform vec4 glow_color : source_color = vec4(0.65, 0.35, 1.0, 1.0);
uniform float glow_size : hint_range(0.0, 0.05) = 0.012;
uniform float pulse : hint_range(0.0, 1.0) = 0.4;

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	float t = TIME * 1.5;
	float a = col.a;
	if (a > 0.01) {
		vec2 px = TEXTURE_PIXEL_SIZE * 3.0;
		float blur = 0.0;
		blur += texture(TEXTURE, UV + vec2(px.x, 0.0)).a;
		blur += texture(TEXTURE, UV - vec2(px.x, 0.0)).a;
		blur += texture(TEXTURE, UV + vec2(0.0, px.y)).a;
		blur += texture(TEXTURE, UV - vec2(0.0, px.y)).a;
		blur *= glow_size * 8.0 * (1.0 + sin(t) * pulse);
		vec3 glow = glow_color.rgb * blur;
		COLOR = vec4(col.rgb + glow, max(a, blur * 0.6));
	} else {
		COLOR = col;
	}
}
