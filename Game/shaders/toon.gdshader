shader_type spatial;
render_mode diffuse_toon, specular_disabled;

uniform vec4 tint : source_color = vec4(1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.35;
uniform float emission_boost : hint_range(0.0, 4.0) = 0.0;

void fragment() {
	ALBEDO = COLOR.rgb * tint.rgb;
	ROUGHNESS = 1.0;
	RIM = rim_strength;
	RIM_TINT = 0.6;
	EMISSION = tint.rgb * emission_boost;
}
