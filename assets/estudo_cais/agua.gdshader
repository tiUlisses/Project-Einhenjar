shader_type spatial;
render_mode unshaded;

uniform vec4 agua : source_color = vec4(0.12, 0.31, 0.34, 1.0);
uniform vec4 reflexo : source_color = vec4(0.26, 0.46, 0.47, 1.0);
varying vec2 superficie;

void vertex() {
	superficie = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float ondulacao = sin(superficie.y * 6.0 + sin(superficie.x * 1.6 + TIME) + TIME);
	float trecho = sin(superficie.x * 2.7 + superficie.y + TIME * 0.4);
	float brilho = smoothstep(0.89, 0.98, ondulacao) * smoothstep(0.5, 0.95, trecho);
	ALBEDO = mix(agua.rgb, reflexo.rgb, brilho * 0.52);
}
