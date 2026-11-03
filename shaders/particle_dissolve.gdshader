shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_lambert, specular_disabled;

group_uniforms noise;
uniform sampler2D noise_texture : hint_default_white, filter_nearest, repeat_enable;
uniform float noise_scale = 1.0;
uniform vec2 noise_scroll = vec2(0.0, 0.15);
uniform bool use_triplanar = false;
uniform float triplanar_sharpness = 4.0;
uniform bool randomize_per_particle = true;

group_uniforms color;
uniform sampler2D color_gradient : source_color, hint_default_white, repeat_disable;
uniform bool use_vertex_color = true;
uniform float emission_strength : hint_range(0.0, 16.0) = 1.0;
uniform float backlight : hint_range(0.0, 1.0) = 0.0;

group_uniforms dissolve;
uniform bool dissolve_from_vertex_alpha = true;
uniform float dissolve_amount : hint_range(0.0, 1.0) = 0.0;
uniform float edge_softness : hint_range(0.0, 0.5) = 0.0;

group_uniforms burn;
uniform bool burn_edges = false;
uniform sampler2D burn_gradient : source_color, hint_default_black, repeat_disable;
uniform float burn_width : hint_range(0.0, 0.5) = 0.1;
uniform float burn_emission : hint_range(0.0, 16.0) = 2.0;

varying float life;
varying vec2 seed_offset;
varying vec3 obj_pos;
varying vec3 obj_normal;

vec2 hash2(float n) {
	return fract(sin(vec2(n, n + 1.0)) * vec2(43758.5453, 22578.1459));
}

void vertex() {
	life = INSTANCE_CUSTOM.w > 0.0 ? INSTANCE_CUSTOM.y / INSTANCE_CUSTOM.w : INSTANCE_CUSTOM.y;
	seed_offset = randomize_per_particle ? hash2(float(INSTANCE_ID)) : vec2(0.0);
	obj_pos = VERTEX;
	obj_normal = NORMAL;
}

float sample_noise(vec2 uv) {
	vec2 scroll = noise_scroll * TIME + seed_offset;
	if (!use_triplanar) {
		return texture(noise_texture, uv * noise_scale + scroll).r;
	}
	vec3 w = pow(abs(normalize(obj_normal)), vec3(triplanar_sharpness));
	w /= w.x + w.y + w.z;
	vec3 p = obj_pos * noise_scale;
	return texture(noise_texture, p.zy + scroll).r * w.x
		+ texture(noise_texture, p.xz + scroll).r * w.y
		+ texture(noise_texture, p.xy + scroll).r * w.z;
}

void fragment() {
	float noise = sample_noise(UV);

	float dissolve = dissolve_amount;
	if (dissolve_from_vertex_alpha) {
		dissolve = clamp(dissolve + 1.0 - COLOR.a, 0.0, 1.0);
	}

	float burn = burn_edges ? burn_width : 0.0;
	float softness = max(edge_softness, 0.0001);
	float threshold = mix(-burn - softness, 1.0, dissolve);
	float alpha = smoothstep(threshold, threshold + softness, noise);
	if (alpha <= 0.0) {
		discard;
	}

	vec4 base = texture(color_gradient, vec2(life, 0.5));
	vec3 color = base.rgb;
	if (use_vertex_color) {
		color *= COLOR.rgb;
	}

	vec3 emission = color * emission_strength;
	if (burn_edges && burn_width > 0.0) {
		float edge = clamp((noise - threshold - softness) / burn_width, 0.0, 1.0);
		vec4 burn_color = texture(burn_gradient, vec2(edge, 0.5));
		float amount = burn_color.a * (1.0 - step(1.0, edge));
		color = mix(color, burn_color.rgb, amount);
		emission = mix(emission, burn_color.rgb * burn_emission, amount);
	}

	ALBEDO = color;
	EMISSION = emission;
	BACKLIGHT = vec3(backlight);
	ALPHA = alpha * base.a;
}
