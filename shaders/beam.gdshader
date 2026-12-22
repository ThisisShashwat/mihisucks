shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
// Rolling rainbow gas. The mesh is a tube along its own y axis.

uniform float core = 0.0;
varying vec3 at;

void vertex() {
	at = VERTEX;
	float ripple = sin(VERTEX.y * 14.0 - TIME * 40.0) * 0.12 + sin(VERTEX.y * 31.0 - TIME * 60.0) * 0.06;
	VERTEX.xz *= 1.0 + ripple * (1.0 - core * 0.6);
}

void fragment() {
	float band = floor(fract(at.y * 2.5 - TIME * 3.0 + atan(at.x, at.z) * 0.16) * 7.0) / 7.0;
	vec3 rainbow = 0.5 + 0.5 * cos(6.2832 * (band + vec3(0.0, 0.67, 0.33)));
	vec3 gas = mix(vec3(0.35, 0.95, 0.1), rainbow, 0.5 + 0.3 * sin(at.y * 9.0 - TIME * 25.0));
	ALBEDO = mix(gas, vec3(1.0, 1.0, 0.9), core);
	ALPHA = mix(0.78, 1.0, core);
}
