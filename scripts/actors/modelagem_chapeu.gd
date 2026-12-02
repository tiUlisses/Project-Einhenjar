extends RefCounted
## O apoio de cada peça é medido na própria pintura. As proporções físicas são
## da classe, corte, traje e direção; ficam constantes ao longo da animação.
const DADOS := "res://data/modelagem_chapeus.json"
static var _dados := {}
static var _formas := {}

static func dados() -> Dictionary:
	if _dados.is_empty():
		var registro = JSON.parse_string(FileAccess.get_file_as_string(DADOS))
		if registro is Dictionary:
			_dados = registro
	return _dados

static func tem_molde(folha: String) -> bool:
	return dados().get("moldes", {}).has(folha)

static func medidas(corpo: String, modelo: String, direcao: int) -> Dictionary:
	# Todas as poses partem de <classe>_c0_r0, inclusive a ginga.
	var id := "%s_%s_%s" % [corpo.get_slice("_", 0), corpo.get_slice("_", 1), corpo.get_slice("_", 2)]
	var chave := "%s/%s/%d" % [id, modelo, direcao]
	if _formas.has(chave):
		return _formas[chave]
	var molde: Dictionary = dados().moldes[modelo]
	var corpos: Array = dados().corpos.get(id, [])
	var cabeca: Array = corpos[direcao] if direcao < corpos.size() else [23, 28, 30]
	var arte: Array = molde.vistas[direcao]
	var limites: Array = molde.limites
	var largura_max := minf(cabeca[0] * float(limites[0]), cabeca[2] * float(limites[1]))
	var altura_max := float(cabeca[1]) * float(limites[2])
	# Arredondar para baixo impede oscilações de um pixel na borda do brim.
	var escala := minf(1.0, minf(floorf(largura_max) / float(arte[0]), floorf(altura_max) / float(arte[1])))
	var escala_y := escala
	if modelo not in ["flor", "lenco_de_jangadeiro", "capacete_de_escafandro"]:
		escala_y = minf(floorf(altura_max) / float(arte[1]), escala * 1.20)
	var forma := {"escala": Vector2(escala, escala_y), "largura": float(cabeca[0]), "altura": float(cabeca[1]),
		"pivo": Vector2(arte[2], arte[3]), "copa": float(arte[4]) * escala_y, "limite_x": largura_max, "limite_y": altura_max}
	_formas[chave] = forma
	return forma

## Centro dos olhos e do crânio já acompanharam o movimento deste quadro.
static func apoio(modelo: String, forma: Dictionary, direcao: int, rosto: Vector2, cranio: Vector2) -> Vector2:
	var perfil: float = [1.0, 0.67, 0.0, -0.67, -1.0, -0.67, 0.0, 0.67][direcao]
	var x := lerpf(rosto.x, cranio.x, 0.18) - perfil * float(forma.largura) * 0.045
	if modelo == "capacete_de_escafandro":
		return Vector2(rosto.x + perfil * float(forma.largura) * 0.12, rosto.y - float(forma.altura) * 0.075).round()
	if modelo == "flor":
		var lado: float = [0.50, -0.38, -0.39, -0.48, -0.50, 0.40, 0.40, 0.45][direcao]
		x += lado * float(forma.largura)
	var y := rosto.y - maxf(4.0, float(forma.altura) * 0.27)
	if modelo not in ["lenco_de_jangadeiro", "flor"]:
		y = minf(y, maxf(rosto.y - float(forma.altura) * 0.46, cranio.y + float(forma.copa) - 1.0))
	return Vector2(x, y).round()
