shader_type spatial;
render_mode diffuse_toon, specular_disabled;

uniform vec4 tint : source_color = vec4(1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.2;
uniform float emission_boost : hint_range(0.0, 4.0) = 0.0;

void fragment() {
	// Los colores de vertice vienen en sRGB: se pasan a lineal para que no se vean lavados.
	vec3 c = COLOR.rgb;
	vec3 lin = mix(pow((c + vec3(0.055)) / vec3(1.055), vec3(2.4)), c / vec3(12.92), step(c, vec3(0.04045)));
	ALBEDO = lin * tint.rgb;
	ROUGHNESS = 1.0;
	RIM = rim_strength;
	RIM_TINT = 0.6;
	EMISSION = tint.rgb * emission_boost;
}
