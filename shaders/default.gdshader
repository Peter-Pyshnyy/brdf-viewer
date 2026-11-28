shader_type spatial;

uniform vec3 base_color : source_color = vec3(0.8, 0.2, 0.2);
uniform float metallic : hint_range(0.0, 1.0) = 0.0;
uniform float roughness : hint_range(0.01, 1.0) = 0.4;
uniform sampler2D normal_map : hint_normal;
uniform sampler2D color_map;


float distribution_ggx(float NdotH, float alpha) {
	float a2 = alpha * alpha;
	float denom = (NdotH * NdotH * (a2 - 1.0) + 1.0);
	return a2 / max(PI * denom * denom, 1e-6);
}

float geometry_schlick_ggx(float NdotX, float k) {
	return NdotX / max(NdotX * (1.0 - k) + k, 1e-6);
}

float geometry_smith(float NdotV, float NdotL, float r) {
	float k = ((r + 1.0) * (r + 1.0)) / 8.0;
	return geometry_schlick_ggx(NdotV, k) * geometry_schlick_ggx(NdotL, k);
}

vec3 fresnel_schlick(float cos_theta, vec3 F0) {
	return F0 + (1.0 - F0) * pow(clamp(1.0 - cos_theta, 0.0, 1.0), 5.0);
}

void fragment() {
	ALBEDO = base_color;
	METALLIC = metallic;
	ROUGHNESS = roughness;
}

void light() {
	float NdotL = max(0.0, dot(NORMAL, LIGHT));
	vec3 halfway = normalize(LIGHT + VIEW);
	float NdotH = max(0.0, dot(NORMAL, halfway));
	float Ks = 0.2;
	float specular = Ks * pow(max(0.0, NdotH), 64.0);
	specular *= NdotL;
	
	DIFFUSE_LIGHT = LIGHT_COLOR * NdotL * ATTENUATION;
	SPECULAR_LIGHT = LIGHT_COLOR * specular;
}