shader_type canvas_item;
// Subtle vignette and gentle colour grade on top of the whole scene.

uniform float strength = 0.55;
uniform float radius = 0.72;
uniform vec4 tint : source_color = vec4(0.03, 0.02, 0.08, 1.0);
uniform vec4 flash_color : source_color = vec4(1.0, 0.95, 0.8, 1.0);
uniform float flash = 0.0;

void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.15, 1.0);
	float d = length(p);
	float v = smoothstep(radius * 0.55, radius * 1.15, d) * strength;
	vec3 col = tint.rgb;
	col = mix(col, flash_color.rgb, clamp(flash, 0.0, 1.0));
	float alpha = clamp(v + flash * 0.35, 0.0, 1.0);
	COLOR = vec4(col, alpha);
}
