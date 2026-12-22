shader_type spatial;
render_mode unshaded;
// A giant bar of chocolate.

global uniform vec3 sun_color;
global uniform vec3 shade_color;
global uniform vec3 flare_pos;
global uniform vec3 flare_color;
uniform vec3 dark : source_color = vec3(0.3, 0.16, 0.1);
uniform vec3 light : source_color = vec3(0.52, 0.3, 0.18);
varying vec3 at;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 cell = abs(fract(at.xz / vec2(2.6, 2.0)) - 0.5);
	float edge = max(cell.x, cell.y);
	vec3 c = mix(light, light * 0.86, step(0.36, edge));
	vec2 side = fract(at.xz / vec2(2.6, 2.0)) - 0.5;
	c = mix(c, light * 1.3, step(0.36, edge) * step(0.36, -side.y));
	c = mix(c, dark, step(0.46, edge));
	c *= mix(shade_color, sun_color, 0.85);
	float d = distance(at, flare_pos);
	c += (light + 0.1) * flare_color * (step(d, 7.0) * 0.12 + step(d, 4.5) * 0.18 + step(d, 2.5) * 0.35);
	ALBEDO = c;
}
