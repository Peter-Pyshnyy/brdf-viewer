shader_type spatial;
render_mode ambient_light_disabled;

uniform vec3 base_color : source_color = vec3(0.8, 0.2, 0.2);
uniform float ambient_strength : hint_range(0.0, 1.0, 0.1) = 0.5;
uniform float shininess : hint_range(0.0, 1.0, 0.1) = 0.2;
uniform sampler2D normal_map : hint_normal;
uniform sampler2D color : source_color;
uniform samplerCube cubemap : hint_default_white;

void fragment() {
	ALBEDO = texture(color, UV).xyz;
	NORMAL_MAP = texture(normal_map, UV).xyz;
}

vec3 blinn_phong(vec3 N, vec3 V, vec3 L, vec3 albedo) {
	// Cubemap ambient
	//vec3 n_world = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	//vec3 ambient = texture(cubemap, n_world).rgb * ambient_strength;

	vec3 halfway = normalize(L + V);
	float NdotL = max(0.0, dot(N, L));
	float NdotH = max(0.0, dot(N, halfway));
	vec3 diffuse = albedo; // we leave NdotL out, as it will be appliead later
	vec3 specular_col = vec3(1.0);
	float specular_term = shininess * pow(max(0.0, NdotH), 64.0);
	specular_term *= NdotL; // to prevent specular leaking under sharp angles

	// NdotL is left out for the diffuse part,
	return albedo + specular_col * specular_term;
}

void light() {
	// NORMAL_MAP is applied after fragment() finishes
	// because there's only 1 light source, it's okay to calculate here
	float NdotL = max(0.0, dot(NORMAL, LIGHT));
	vec3 L_i = LIGHT_COLOR * ATTENUATION;
	vec3 f_r = blinn_phong(NORMAL, VIEW, LIGHT, ALBEDO); // "BRDF"

	vec3 L_o = f_r * L_i * NdotL;

	// After light() finishes:
	// vec3 final_color = DIFFUSE_LIGHT * ALBEDO + SPECULAR_LIGHT + EMISSION;
	// -> we can apply our model to SPECULAR_LIGHT alone
	SPECULAR_LIGHT = L_o;
}