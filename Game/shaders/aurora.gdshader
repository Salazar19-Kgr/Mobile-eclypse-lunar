shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
// Cinta de luz ondulante para el cielo (auroras y cintas de viento).

uniform vec4 c1 : source_color = vec4(0.4, 1.0, 0.7, 1.0);
uniform vec4 c2 : source_color = vec4(0.4, 0.9, 1.0, 1.0);
uniform float intensidad = 0.4;

void fragment() {
	float h = 1.0 - UV.y;
	float bandas = 0.55 + 0.45 * sin(UV.x * 14.0 + TIME * 0.6 + sin(UV.x * 5.0 + TIME * 0.3) * 2.0);
	float fade = smoothstep(0.0, 0.15, h) * (1.0 - smoothstep(0.5, 1.0, h));
	vec3 col = mix(c1.rgb, c2.rgb, h);
	ALBEDO = col * bandas * fade * 1.3 * intensidad;
	ALPHA = bandas * fade;
}
