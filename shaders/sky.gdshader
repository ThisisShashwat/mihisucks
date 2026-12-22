shader_type spatial;
render_mode unshaded, cull_front;
// The whole backdrop: gradient, flat anime clouds, a sun, and turning rays when things get serious.

uniform vec3 high : source_color = vec3(0.16, 0.3, 0.75);
uniform vec3 low : source_color = vec3(1.0, 0.55, 0.42);
uniform vec3 glow : source_color = vec3(1.0, 0.86, 0.5);
uniform vec3 ray_color : source_color = vec3(1.0);
uniform float rays = 0.0;
uniform float clouds = 1.0;
varying vec3 dir;

void vertex() {
	dir = VERTEX;
}

float puff(float x, float seed) {
	return abs(sin(x * 3.0 + seed)) * 0.05 + abs(sin(x * 7.3 + seed * 2.0)) * 0.03 + abs(sin(x * 17.0 + seed)) * 0.012;
}

void fragment() {
	vec3 d = normalize(dir);
	float turn = atan(d.x, -d.z);
	vec3 c = mix(glow, low, smoothstep(-0.02, 0.2, d.y));
	c = mix(c, high, smoothstep(0.12, 0.6, d.y));
	vec2 sun = vec2(turn + 0.12, d.y - 0.2);
	c = mix(c, vec3(1.0, 0.97, 0.85), step(length(sun), 0.13) * clouds);
	c = mix(c, vec3(1.0, 0.9, 0.7), smoothstep(0.3, 0.1, length(sun)) * 0.35 * clouds);
	float drift = TIME * 0.012;
	float far = step(d.y, 0.1 + puff(turn + drift, 1.0) * 1.6);
	float near = step(d.y, 0.0 + puff(turn * 1.3 - drift * 2.0, 4.0) * 1.9);
	c = mix(c, mix(low, vec3(1.0), 0.45), far * clouds);
	c = mix(c, mix(glow, vec3(1.0), 0.75), near * clouds);
	float a = atan(d.y - 0.14, turn) / 6.2832;
	float ray = step(0.5, fract(a * 14.0 + TIME * 0.5));
	c = mix(c, ray_color, ray * rays);
	ALBEDO = c;
}
