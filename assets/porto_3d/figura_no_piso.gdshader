shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha, diffuse_lambert, specular_disabled;

uniform sampler2D folha : source_color, filter_nearest, repeat_disable;
// Cobre o relevo da rosa dos ventos (0,053 m) e a sombra de contato (0,061 m).
uniform float altura_contato = 0.065;

void vertex() {
	// A figura segue a câmera ortográfica e conserva a escala da célula em pixels.
	mat4 frente = mat4(
		INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
		INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz),
		INV_VIEW_MATRIX[2],
		MODEL_MATRIX[3]
	);
	MODELVIEW_MATRIX = VIEW_MATRIX * frente;
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	vec4 tinta = texture(folha, UV) * COLOR;
	ALBEDO = tinta.rgb;
	ALPHA = tinta.a;
	float altura = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y;
	// A sola desenhada abaixo do pivô avança sobre o piso. Aproximar apenas
	// esses fragmentos ao longo do raio mantém os pixels no mesmo lugar da tela.
	float avanco = max(altura_contato - altura, 0.0) / max(INV_VIEW_MATRIX[2].y, 0.001);
	vec4 clip = PROJECTION_MATRIX * vec4(VERTEX + vec3(0.0, 0.0, avanco), 1.0);
	float z = clip.z / clip.w;
	DEPTH = OUTPUT_IS_SRGB ? z * 0.5 + 0.5 : z;
}
