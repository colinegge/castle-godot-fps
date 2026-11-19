shader_type spatial;

group_uniforms Surface;
uniform sampler2D main_texture : source_color, filter_nearest, repeat_enable;
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_energy : hint_range(0.0, 16.0) = 1.0;
uniform float hue_shift : hint_range(0.0, 1.0) = 0.0;

group_uniforms Bands;
uniform int band_count : hint_range(2, 3) = 3;
uniform float lit_threshold : hint_range(0.0, 1.0) = 0.5;
uniform float mid_threshold : hint_range(0.0, 1.0) = 0.15;
uniform float mid_brightness : hint_range(0.0, 1.0) = 0.45;
uniform float band_softness : hint_range(0.0, 0.2) = 0.0;
uniform bool dither_softness = false;
uniform int dither_pixel_size : hint_range(1, 8) = 1;

group_uniforms Light;
uniform bool override_light_color = false;
uniform vec4 light_color : source_color = vec4(1.0);
uniform bool real_color_on_lit_band = false;
group_uniforms;

vec3 shift_hue(vec3 c, float shift) {
	vec4 k = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, k.wz), vec4(c.gb, k.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	vec3 hsv = vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1.0e-10)), d / (q.x + 1.0e-10), q.x);
	hsv.x = fract(hsv.x + shift);
	vec3 rgb = clamp(abs(fract(hsv.xxx + vec3(1.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
	return hsv.z * mix(vec3(1.0), rgb, hsv.y);
}

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

float dither_threshold(vec2 frag_coord) {
	ivec2 cell = ivec2(mod(floor(frag_coord / float(dither_pixel_size)), 4.0));
	return (BAYER[cell.y * 4 + cell.x] + 0.5) / 16.0;
}

float band_step(float x, float edge, vec2 frag_coord) {
	if (band_softness <= 0.0) {
		return step(edge, x);
	}
	float t = smoothstep(edge - band_softness, edge + band_softness, x);
	if (dither_softness) {
		return step(dither_threshold(frag_coord), t);
	}
	return t;
}

void fragment() {
	vec3 tex = shift_hue(texture(main_texture, UV).rgb, hue_shift);
	ALBEDO = tex * albedo_color.rgb;
	EMISSION = tex * emission_color.rgb * emission_energy;
}

void light() {
	float intensity = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float lit = band_step(intensity, lit_threshold, FRAGCOORD.xy);
	float lower = 0.0;
	if (band_count == 3) {
		lower = mid_brightness * band_step(intensity, mid_threshold, FRAGCOORD.xy);
	}
	vec3 actual = LIGHT_COLOR / PI;
	vec3 tinted = actual;
	vec3 top = actual;
	if (override_light_color) {
		tinted = light_color.rgb * max(actual.r, max(actual.g, actual.b));
		if (!real_color_on_lit_band) {
			top = tinted;
		}
	}
	DIFFUSE_LIGHT += mix(tinted * lower, top, lit);
}
