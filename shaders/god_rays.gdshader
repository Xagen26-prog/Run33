shader_type canvas_item;
render_mode blend_add, unshaded;
// Volumetric light beams falling through the stained glass windows.

uniform vec4 ray_color : source_color = vec4(1.0, 0.88, 0.62, 1.0);
uniform vec4 cool_color : source_color = vec4(0.55, 0.75, 1.0, 1.0);
uniform float intensity = 0.55;
uniform float beams = 7.0;
uniform float speed = 0.35;
uniform float skew = 0.55;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 uv = UV;
	// Slant the beams from upper-left windows to lower-right floor.
	float x = uv.x - uv.y * skew;
	float band = 0.0;
	// A few distinct shafts instead of an even comb.
	for (int i = 0; i < 5; i++) {
		float fi = float(i);
		float center = 0.12 + fi * 0.2 + sin(TIME * speed * 0.25 + fi) * 0.02;
		float width = 0.035 + 0.03 * hash(vec2(fi, 3.1));
		float d = abs(fract(x + 1.0) - center);
		d = min(d, abs(fract(x + 1.0) - center - 1.0));
		d = min(d, abs(fract(x + 1.0) - center + 1.0));
		band += smoothstep(width, 0.0, d);
	}
	band = clamp(band, 0.0, 1.0);
	// Vertical falloff: light is bright near the window and fades to the floor.
	float fade = smoothstep(0.0, 0.18, uv.y) * (1.0 - smoothstep(0.35, 1.15, uv.y));
	// Dust motes shimmer.
	float dust = 0.75 + 0.25 * noise(vec2(uv.x * 9.0 + TIME * speed, uv.y * 6.0 - TIME * speed * 0.4));
	float flicker = 0.9 + 0.1 * sin(TIME * 1.3 + uv.x * 14.0);
	float alpha = band * fade * dust * flicker * intensity;
	// Warm shafts on the left, cool moonlit shafts on the right.
	vec3 col = mix(ray_color.rgb, cool_color.rgb, smoothstep(0.25, 0.95, uv.x));
	COLOR = vec4(col, alpha);
}
