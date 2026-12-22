shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;

uniform sampler2D picture : source_color, filter_linear_mipmap;
instance uniform float flash = 0.0;
global uniform vec3 sun_color;
global uniform vec3 shade_color;

void fragment() {
	vec4 t = texture(picture, UV);
	float white = smoothstep(0.8, 0.95, min(t.r, min(t.g, t.b)));  // Eyes and glinting glasses never go dark.
	ALBEDO = mix(t.rgb * mix(mix(shade_color, sun_color, 0.8), vec3(1.0), white), vec3(1.0), flash);
	ALPHA = t.a;
}
