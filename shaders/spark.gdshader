shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
// Flat drawn effects that face the camera. kind: 0 star burst, 1 ring, 2 glint, 3 slash, 4 flame aura, 5 cracks and shadow on the floor.

instance uniform int kind = 0;
instance uniform float t = 0.0;  // 0 to 1 over its life.
instance uniform float roll = 0.0;
instance uniform float mirror = 1.0;
instance uniform vec4 tint : source_color = vec4(1.0, 0.8, 0.2, 1.0);

float hash(float n) {
	return fract(sin(n * 91.7) * 4375.5);
}

void vertex() {
	if (kind != 5) {
		vec3 size = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), 1.0);
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * size.x, INV_VIEW_MATRIX[1] * size.y, INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	}
}

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * vec2(mirror, -1.0);
	float s = sin(roll);
	float k = cos(roll);
	p = mat2(vec2(k, s), vec2(-s, k)) * p;
	float r = length(p);
	float a = atan(p.y, p.x) / 6.2832 + 0.5;
	vec3 c = tint.rgb;
	float alpha = 0.0;
	if (kind == 0) {
		float n = floor(a * 13.0);
		float spike = 1.0 - abs(fract(a * 13.0) - 0.5) * 2.0;
		float reach = (0.35 + 0.65 * spike * (0.5 + 0.5 * hash(n))) * (1.0 - pow(1.0 - t, 4.0));
		alpha = step(r, reach) * step(max(t - 0.45, 0.0) * 1.8, r);
		c = mix(c, vec3(1.0), step(r, reach * 0.66));
		c = mix(c, vec3(0.08, 0.03, 0.1), step(reach - 0.05, r));
	} else if (kind == 1) {
		float at = 1.0 - pow(1.0 - t, 3.0);
		alpha = step(abs(r - at * 0.88), 0.055 * (1.0 - t));
		c = mix(c, vec3(1.0), step(abs(r - at * 0.88), 0.028 * (1.0 - t)));
	} else if (kind == 2) {
		float size = sin(t * 3.1416);
		alpha = step(sqrt(abs(p.x)) + sqrt(abs(p.y)), size);
	} else if (kind == 3) {
		float along = clamp((a - 0.12) / 0.62, 0.0, 1.0);
		float head = min(t * 3.0, 1.0);
		float tail = clamp(t * 1.8 - 0.8, 0.0, 1.0);
		float thick = 0.36 * sin(clamp((along - tail) / max(head - tail, 0.01), 0.0, 1.0) * 3.1416);
		alpha = step(tail, along) * step(along, head) * step(0.92 - thick, r) * step(r, 0.92);
		c = mix(c, vec3(1.0), step(0.92 - thick * 0.55, r));
	} else if (kind == 4) {
		float up = p.y * 0.5 + 0.5;
		float wave = sin(p.x * 9.0 + TIME * 9.0) * 0.05 + sin(p.x * 17.0 - TIME * 14.0) * 0.05;
		float tongue = abs(fract(p.x * 3.5 + sin(TIME * 5.0 + up * 5.0) * 0.12) - 0.5);
		float body = (0.92 - tongue * 0.75 + wave) * (1.0 - p.x * p.x * 0.75);
		float wide = 0.62 + 0.3 * sqrt(max(1.0 - up, 0.0));
		float inside = step(up, body) * step(abs(p.x), wide + wave);
		float core = step(up, body * 0.78) * step(abs(p.x), wide * 0.72 + wave);
		alpha = inside * mix(0.5, 0.75, core) * tint.a;
		c = mix(c, vec3(1.0), core * 0.55);
	} else {
		float n = floor(a * 11.0);
		float spike = 1.0 - abs(fract(a * 11.0) - 0.5) * 2.0;
		alpha = tint.a * mix(step(r, 0.95), step(r, 0.2 + 0.75 * pow(spike, 3.0) * hash(n + 3.0)), step(0.5, t));
	}
	ALBEDO = c;
	ALPHA = alpha;
}
