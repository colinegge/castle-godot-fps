shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;

uniform samplerCube sky_cubemap : source_color, filter_linear_mipmap;
uniform float yaw_degrees = 0.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform float energy = 1.0;

void fragment() {
	vec3 dir = normalize((INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz);
	float a = radians(yaw_degrees);
	dir.xz = mat2(vec2(cos(a), -sin(a)), vec2(sin(a), cos(a))) * dir.xz;
	ALBEDO = texture(sky_cubemap, dir).rgb * tint * energy;
}
