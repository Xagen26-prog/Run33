shader_type canvas_item;
// Swirling magic portal at the end of the castle.

uniform vec4 color_a : source_color = vec4(0.35, 1.0, 0.85, 1.0);
uniform vec4 color_b : source_color = vec4(0.55, 0.45, 1.0, 1.0);
uniform vec4 color_c : source_color = vec4(1.0, 0.92, 0.6, 1.0);
uniform float speed = 1.4;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float swirl = sin(a * 4.0 + r * 9.0 - TIME * speed * 2.0) * 0.5 + 0.5;
	float swirl2 = sin(a * 3.0 - r * 6.0 + TIME * speed) * 0.5 + 0.5;
	float ring = smoothstep(1.0, 0.72, r) * smoothstep(0.15, 0.55, r);
	float core_glow = smoothstep(0.75, 0.0, r);
	vec3 col = mix(color_a.rgb, color_b.rgb, swirl);
	col = mix(col, color_c.rgb, swirl2 * core_glow * 0.9);
	col += color_c.rgb * core_glow * 0.8;
	float alpha = clamp(ring * 0.85 + core_glow * 0.75, 0.0, 1.0) * smoothstep(1.0, 0.9, r);
	COLOR = vec4(col, alpha);
}
