shader_type spatial;
render_mode ambient_light_disabled;

uniform vec3 base_color : source_color = vec3(0.8, 0.2, 0.2);
uniform float ambient_strength : hint_range(0.0, 1.0, 0.1) = 0.5;
uniform float Ks : hint_range(0.0, 1.0, 0.1) = 0.2;
uniform sampler2D normal_map : hint_normal;
uniform sampler2D color : source_color;
uniform samplerCube cubemap : hint_default_white;

void fragment() {
	ALBEDO = texture(color, UV).xyz;
	NORMAL_MAP = texture(normal_map, UV).xyz;
}

void light() {
	// NORMAL_MAP is applied after fragment() finishes
	// because there's only 1 light source, it's okay to calculate here
	vec3 n_world = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 ambient = texture(cubemap, n_world).rgb * ambient_strength;;
	
	
	float NdotL = max(0.0, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT = LIGHT_COLOR * NdotL * ATTENUATION + ambient;
	
	vec3 halfway = normalize(LIGHT + VIEW);
	float NdotH = max(0.0, dot(NORMAL, halfway));
	float specular = Ks * pow(max(0.0, NdotH), 64.0);
	specular *= NdotL;
	SPECULAR_LIGHT = LIGHT_COLOR * specular * ATTENUATION;
}