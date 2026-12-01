shader_type canvas_item;
// Tingimento estilo Ragnarok: a mascara (branco = tecido/cabelo, preto = pele)
// separa o que recebe a tinta e o que recebe o tom de pele.

uniform sampler2D mask_tex : filter_nearest;
uniform bool use_mask = false;
uniform vec4 tinta : source_color = vec4(1.0);
uniform float tinta_forca = 0.0;
uniform vec4 pele : source_color = vec4(1.0);  // multiplicador do tom de pele

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec3 rgb = c.rgb;
	if (use_mask) {
		float m = texture(mask_tex, UV).r;
		float l = dot(c.rgb, vec3(0.3, 0.59, 0.11));
		vec3 tingido = tinta.rgb * (l * 1.55 + 0.08);
		vec3 com_tinta = mix(rgb, tingido, tinta_forca);
		vec3 com_pele = rgb * pele.rgb;
		rgb = mix(com_pele, com_tinta, step(0.5, m));
	}
	COLOR = vec4(rgb, c.a) * COLOR;
}
