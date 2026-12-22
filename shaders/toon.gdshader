shader_type spatial;
render_mode unshaded;
// Two flat tones, a rim, and one coloured light (the "flare") for energy attacks.

uniform float glow = 0.0;  // 1 = shines by itself.
instance uniform float flash = 0.0;
global uniform vec3 sun_dir;
global uniform vec3 sun_color;
global uniform vec3 shade_color;
global uniform vec3 rim_color;
global uniform vec3 flare_pos;
global uniform vec3 flare_color;
varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	vec3 n = normalize(world_normal);
	vec3 base = COLOR.rgb;
	float light = dot(n, normalize(sun_dir));
	vec3 c = base * mix(shade_color, sun_color, smoothstep(0.0, 0.05, light));
	vec3 to_flare = flare_pos - world_pos;
	float d = length(to_flare);
	c += (base + 0.05) * flare_color * smoothstep(0.05, 0.12, dot(n, to_flare / d)) / (1.0 + d * d * 0.08);
	float edge = 1.0 - max(dot(normalize(NORMAL), VIEW), 0.0);
	c += rim_color * smoothstep(0.62, 0.68, edge) * smoothstep(-0.4, 0.4, n.y);
	c = mix(c, base * 1.15 + 0.05, glow);
	ALBEDO = mix(c, vec3(1.0), flash);
}
