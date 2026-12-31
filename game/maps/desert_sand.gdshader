shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 sand_light : source_color = vec3(0.72, 0.55, 0.32);
uniform vec3 sand_shadow : source_color = vec3(0.39, 0.27, 0.15);
uniform float grain_scale = 185.0;
uniform float ripple_scale = 34.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 p = UV * 48.0;
	float broad = noise2(p * 0.13);
	float grain = noise2(p * grain_scale);
	float ripple = sin(p.y * ripple_scale + noise2(p * 0.8) * 2.4) * 0.5 + 0.5;
	float variation = broad * 0.20 + grain * 0.045 + ripple * 0.035;
	ALBEDO = mix(sand_shadow, sand_light, clamp(variation + 0.30, 0.0, 1.0));
	ROUGHNESS = 0.94;
	SPECULAR = 0.12;
}
