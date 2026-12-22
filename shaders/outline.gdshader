shader_type spatial;
render_mode unshaded, cull_front;
// The ink line: the same mesh, a bit fatter, seen from inside. Equally thick at every distance.

uniform float width = 0.021;
global uniform vec3 line_color;

void vertex() {
	float far = -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z;
	VERTEX += normalize(NORMAL) * width * clamp(far / 8.0, 0.25, 3.0);
}

void fragment() {
	ALBEDO = line_color;
}
