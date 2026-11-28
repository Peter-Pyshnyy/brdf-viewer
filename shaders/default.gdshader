shader_type spatial;
render_mode ambient_light_disabled;

uniform vec3 base_color : source_color = vec3(0.8, 0.2, 0.2);
uniform sampler2D normal_map : hint_normal;
uniform sampler2D color_map : source_color;

void fragment() {
	ALBEDO = texture(color_map, UV).xyz;
	NORMAL_MAP = texture(normal_map, UV).xyz;
	//ALBEDO = vec3(tiled_uv, 0.0);
}

void light() {
	
	float NdotL = max(0.0, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT = LIGHT_COLOR * NdotL * ATTENUATION;
	
	vec3 halfway = normalize(LIGHT + VIEW);
	float NdotH = max(0.0, dot(NORMAL, halfway));
	float Ks = 0.2;
	float specular = Ks * pow(max(0.0, NdotH), 64.0);
	specular *= NdotL;
	SPECULAR_LIGHT = LIGHT_COLOR * specular * ATTENUATION;
}