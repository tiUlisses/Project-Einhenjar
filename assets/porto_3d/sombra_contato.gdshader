shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float intensidade = 0.34;
void fragment() {
	float distancia = length((UV - vec2(0.5)) * 2.0);
	ALBEDO = vec3(0.095, 0.10, 0.14);
	ALPHA = intensidade * (1.0 - smoothstep(0.16, 1.0, distancia));
}
