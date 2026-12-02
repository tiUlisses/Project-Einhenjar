shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D folha : filter_nearest, repeat_disable;
uniform float intensidade = 0.20;
void fragment() {
	ALBEDO = vec3(0.10, 0.105, 0.15);
	ALPHA = texture(folha, UV).a * intensidade;
}
