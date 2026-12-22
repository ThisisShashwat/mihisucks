shader_type canvas_item;
// Impact frames: for a moment the picture is pure ink. ink 1 = two tones, 2 = the same inverted.

uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform int ink = 0;
uniform float split = 0.0;
uniform vec3 paper : source_color = vec3(1.0);

void fragment() {
	vec2 off = (SCREEN_UV - 0.5) * split;
	vec3 c = vec3(texture(screen, SCREEN_UV + off).r, texture(screen, SCREEN_UV).g, texture(screen, SCREEN_UV - off).b);
	if (ink > 0) {
		float b = step(0.4, dot(c, vec3(0.3, 0.59, 0.11)));
		b = ink == 2 ? 1.0 - b : b;
		c = mix(vec3(0.03, 0.0, 0.05), paper, b);
	}
	COLOR = vec4(c, 1.0);
}
