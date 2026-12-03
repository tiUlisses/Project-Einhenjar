extends RefCounted
## A faixa e o grampo são dois pontos físicos distintos no mesmo quadro de personagem.
const DADOS := "res://data/modelagem_chapeus.json"
const PALHA := "chapeu_de_palha_de_carnauba"
static var _dados := {}
static var _formas := {}

static func dados() -> Dictionary:
	if _dados.is_empty():
		var registro = JSON.parse_string(FileAccess.get_file_as_string(DADOS))
		if registro is Dictionary:
			_dados = registro
	return _dados

static func tem_molde(modelo: String) -> bool:
	return dados().get("moldes", {}).has(modelo)

static func medidas(corpo: String, modelo: String, direcao: int) -> Dictionary:
	var id := "%s_%s_%s" % [corpo.get_slice("_", 0), corpo.get_slice("_", 1), corpo.get_slice("_", 2)]
	var chave := "%s/%s/%d" % [id, modelo, direcao]
	if _formas.has(chave):
		return _formas[chave]
	var molde: Dictionary = dados().moldes[modelo]
	var vistas: Array = dados().corpos.get(id, [])
	var cranio: Array = vistas[direcao] if direcao < vistas.size() else [23, 28]
	var arte: Array = molde.vistas[direcao]
	var limite_x := floorf(float(cranio[0]) * float(molde.limites[0]))
	var limite_y := floorf(float(cranio[1]) * float(molde.limites[1]))
	var escala := minf(1.0, minf(limite_x / float(arte[0]), limite_y / float(arte[1])))
	var forma := {"escala": Vector2.ONE * escala, "largura": float(cranio[0]), "altura": float(cranio[1]),
		"pivo": Vector2(arte[2], arte[3]), "limite_x": limite_x, "limite_y": limite_y}
	_formas[chave] = forma
	return forma

static func encaixe(corpo: String, modelo: String, direcao: int, coluna: int, reserva: Vector2) -> Vector3:
	var origem := corpo.trim_suffix("_maos") + "_equipado" if corpo.ends_with("_maos") else corpo
	var linhas: Array = dados().apoios.get(origem, [])
	var i := coluna * 5
	if direcao >= linhas.size() or i + 4 >= linhas[direcao].size():
		return Vector3(reserva.x, reserva.y, 0)
	var linha: Array = linhas[direcao]
	var k := i if modelo == PALHA else i + 2
	return Vector3(linha[k], linha[k + 1], linha[i + 4])

## Vista oeste e suas diagonais mostram a têmpora que fica do outro lado do crânio.
static func por_tras(modelo: String, direcao: int) -> bool:
	return modelo == "flor" and direcao in [3, 4, 5]
