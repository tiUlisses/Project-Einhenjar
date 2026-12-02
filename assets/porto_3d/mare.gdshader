shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec2 pos_mar;
void vertex() {
	pos_mar = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
void fragment() {
	float ondula = sin(pos_mar.x * 3.7 + pos_mar.y * 1.4 + TIME * 0.74 + sin(pos_mar.y * 4.2));
	float recorte = sin(pos_mar.y * 12.8 + sin(pos_mar.x * 2.5) + TIME * 0.43);
	float crista = smoothstep(0.86, 0.98, ondula) * smoothstep(0.70, 0.97, recorte);
	float faixa = 0.5 + 0.5 * sin(pos_mar.x * 1.13 - pos_mar.y * 0.62);
	vec3 agua = mix(vec3(0.038, 0.195, 0.238), vec3(0.087, 0.304, 0.325), faixa);
	ALBEDO = agua + crista * vec3(0.29, 0.34, 0.29);
}
