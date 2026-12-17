shader_type canvas_item;
// Faceted sparkling gem used for the three Royal Stones.

uniform vec4 tint : source_color = vec4(1.0, 0.42, 0.72, 1.0);
uniform vec4 highlight : source_color = vec4(1.0, 0.96, 1.0, 1.0);
uniform float shine_speed = 1.6;

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	// Diamond silhouette.
	float d = abs(uv.x) * 1.15 + abs(uv.y) * 0.92;
	float body = smoothstep(1.0, 0.93, d);
	vec3 col = tint.rgb;
	if (uv.y < 0.05) {
		// Upper crown facets catch the light.
		col = mix(col, highlight.rgb, 0.55 - uv.x * 0.3);
	} else {
		// Lower pavilion is darker with a bright inner heart.
		col *= 0.58 + 0.22 * (1.0 - abs(uv.x));
		float inner = smoothstep(0.5, 0.05, abs(uv.x) + abs(uv.y - 0.18));
		col += highlight.rgb * inner * 0.4;
	}
	// Girdle line.
	float girdle = smoothstep(0.07, 0.0, abs(uv.y - 0.05));
	col = mix(col, highlight.rgb, girdle * 0.45);
	// Centre facet line.
	float facet = smoothstep(0.05, 0.0, abs(uv.x + uv.y * 0.25));
	col += highlight.rgb * facet * 0.18;
	// Animated diagonal sparkle.
	float sweep = sin(TIME * shine_speed) * 1.3;
	float shine = smoothstep(0.16, 0.0, abs(uv.x + uv.y * 0.6 - sweep));
	col += vec3(1.0) * shine * 0.45;
	// Gentle pulsing brightness.
	col *= 0.9 + 0.1 * sin(TIME * 2.4);
	COLOR = vec4(col, body);
}
