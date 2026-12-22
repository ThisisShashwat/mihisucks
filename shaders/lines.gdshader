shader_type canvas_item;
// Manga speed lines, towards a point or sideways.

uniform float amount = 0.0;
uniform float sideways = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec2 middle = vec2(0.5, 0.5);

float hash(float n) {
	return fract(sin(n * 57.3) * 4375.5);
}

void fragment() {
	vec2 p = (UV - middle) * vec2(1.78, 1.0);
	float frame = floor(TIME * 18.0);
	float a = atan(p.y, p.x) * 24.0;
	float n = floor(a);
	float thin = 1.0 - abs(fract(a) - 0.5) * 2.0;
	float start = 0.42 + 0.5 * hash(n + frame * 3.1) + (1.0 - amount) * 0.7;
	float radial = step(1.0 - (length(p) - start) * 1.6, thin) * step(0.45, hash(n * 1.7 + frame));
	float row = floor(UV.y * 60.0);
	float run = fract(UV.x * 0.5 + hash(row) + TIME * (2.0 + 3.0 * hash(row + 9.0)));
	float flat_ = step(1.0 - amount * 0.3, hash(row * 3.0 + floor(TIME * 9.0))) * step(run, 0.55) * step(0.28, abs(UV.y - 0.5));
	COLOR = vec4(tint.rgb, tint.a * mix(radial, flat_, sideways) * step(0.01, amount));
}
