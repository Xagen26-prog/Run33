shader_type canvas_item;
render_mode blend_add, unshaded;
// Soft additive radial glow used behind crystals, torches, runes and the portal.

uniform vec4 glow_color : source_color = vec4(1.0, 0.85, 0.4, 1.0);
uniform float intensity = 1.0;
uniform float pulse_speed = 2.0;
uniform float pulse_amount = 0.18;
uniform float radius = 0.48;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	float falloff = smoothstep(1.0, 0.0, d);
	falloff = pow(falloff, 2.2);
	float pulse = 1.0 - pulse_amount + pulse_amount * sin(TIME * pulse_speed + p.x * 2.0);
	float core = smoothstep(radius, 0.0, d) * 0.6;
	float alpha = clamp((falloff + core) * intensity * pulse, 0.0, 1.0);
	COLOR = vec4(glow_color.rgb, alpha);
}
