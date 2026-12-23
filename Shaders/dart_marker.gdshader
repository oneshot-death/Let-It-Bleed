shader_type spatial;
//Round glowing marker that shows where a dart landed, drawn on a flat quad.
//Every colour value can be changed in the Inspector on dart_marker.tscn
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec3 centre_color : source_color = vec3(1.0, 0.8, 0.0);
uniform vec3 edge_color : source_color = vec3(1.0, 0.1, 0.0);
uniform float centre_brightness : hint_range(0.0, 16.0) = 9.0;
uniform float edge_brightness : hint_range(0.0, 16.0) = 2.5;
uniform float glow_amount : hint_range(0.0, 2.0) = 0.5;
//size of the solid dot compared to the whole quad, the rest is glow
uniform float dot_size : hint_range(0.1, 0.95) = 0.5;
//where the centre colour changes to the edge colour, compared to the dot
uniform float edge_start : hint_range(0.0, 1.0) = 0.6;

void fragment() {
	float dist = length(UV - vec2(0.5)) * 2.0;
	float aa = fwidth(dist);
	float dot_mask = 1.0 - smoothstep(dot_size - aa, dot_size + aa, dist);
	float edge = smoothstep(edge_start - 0.1, edge_start + 0.1, dist / dot_size);
	float fade = clamp((1.0 - dist) / (1.0 - dot_size), 0.0, 1.0);
	vec3 dot_part = mix(centre_color * centre_brightness, edge_color * edge_brightness, edge) * dot_mask;
	vec3 glow_part = edge_color * edge_brightness * fade * fade * glow_amount * (1.0 - dot_mask);
	ALBEDO = dot_part + glow_part;
	ALPHA = dot_mask;
}
