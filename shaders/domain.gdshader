shader_type spatial;
render_mode unshaded, cull_disabled;
// The inside of Meghana's domain: a dark whirl with hundreds of staring glasses.

varying vec3 dir;

float box(vec2 p, vec2 size) {
	vec2 q = abs(p) - size;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - 0.05;
}

void vertex() {
	dir = VERTEX;
}

void fragment() {
	vec3 d = normalize(dir);
	float turn = atan(d.x, -d.z);
	float swirl = sin(atan(d.y - 0.15, turn) * 3.0 + length(vec2(turn, d.y - 0.15)) * 14.0 - TIME * 4.0);
	vec3 c = mix(vec3(0.03, 0.0, 0.07), vec3(0.2, 0.01, 0.24), step(0.2, swirl));
	c = mix(c, vec3(0.5, 0.03, 0.3), step(0.88, swirl));
	vec2 grid = vec2(turn * 3.4, d.y * 4.2);
	vec2 id = floor(grid);
	vec2 p = fract(grid) - 0.5;
	float seed = fract(sin(dot(id, vec2(12.9, 78.2))) * 43758.5);
	p *= 1.7 + seed;
	p.y += sin(TIME * 2.0 + seed * 20.0) * 0.08;
	float lens = box(vec2(abs(p.x) - 0.24, p.y), vec2(0.11, 0.07));
	float open = step(0.12, fract(seed * 7.0 + TIME * 0.35));
	c = mix(c, vec3(1.0, 0.85, 0.95), step(lens, 0.0) * open * step(0.35, seed));
	c = mix(c, vec3(1.0, 0.1, 0.4), step(length(vec2(abs(p.x) - 0.24, p.y)), 0.05) * open * step(0.35, seed));
	ALBEDO = c;
}
