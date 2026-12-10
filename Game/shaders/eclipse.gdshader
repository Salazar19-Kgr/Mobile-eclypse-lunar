shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
// El eclipse roto en el cielo: luna oscura, corona y seis esquirlas de colores que giran despacio.

uniform vec4 corona : source_color = vec4(1.0, 0.85, 0.5, 1.0);

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	vec2 p = UV - vec2(0.5);
	float d = length(p) * 2.0;
	float disco = 1.0 - smoothstep(0.30, 0.31, d);
	float halo = exp(-pow((d - 0.31) * 7.0, 2.0)) * 0.9;
	float brillo = exp(-max(d - 0.31, 0.0) * 6.0) * 0.35;
	vec3 col = mix(corona.rgb, vec3(0.01, 0.015, 0.04), disco);
	float alfa = max(disco, clamp(halo + brillo, 0.0, 1.0));
	vec3 colores[6] = vec3[6](vec3(0.25, 0.72, 1.0), vec3(0.62, 0.91, 1.0), vec3(1.0, 0.42, 0.29), vec3(0.49, 1.0, 0.78), vec3(0.88, 0.66, 0.36), vec3(0.56, 0.89, 0.36));
	for (int i = 0; i < 6; i++) {
		float a = TIME * 0.12 + float(i) * 1.0471976;
		vec2 q = vec2(cos(a), sin(a)) * 0.36;
		float s = 1.0 - smoothstep(0.012, 0.022, length(p - q));
		col = mix(col, colores[i], s);
		alfa = max(alfa, s);
	}
	ALBEDO = col;
	ALPHA = alfa;
}
