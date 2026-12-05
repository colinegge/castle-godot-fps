shader_type canvas_item;

uniform vec4 color : source_color = vec4(0.75, 0.0, 0.0, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float inner_radius : hint_range(0.0, 1.0) = 0.35;
uniform float outer_radius : hint_range(0.0, 1.5) = 1.0;

void fragment() {
	float d = length(UV - 0.5) * 1.41421356;
	COLOR = vec4(color.rgb, color.a * intensity * smoothstep(inner_radius, outer_radius, d));
}
