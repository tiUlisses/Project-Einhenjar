class_name EfeitoAnime
extends Sprite2D
## Uma linha da prancha de efeitos do Codex (data/efeitos.json): 3 desenhos de preparo,
## 2 de contato e 3 de dissipacao. O tamanho vem em largura de mundo (a celula e escalada).
## Modos:
##   "preparo"  colunas 0-2 ao longo da duracao (o aviso do golpe)
##   "tecnica"  colunas 3-7 ao longo da duracao (contato e dissipacao)
##   "manter"   repete o contato (3-4) ate a duracao acabar e entao dissipa (5-7):
##              zonas, canalizados e auras, ate o Codex desenhar ciclos proprios

static var _dados: Dictionary = {}
static var _folha: Texture2D
static var _material: CanvasItemMaterial

var id := ""
var modo := "tecnica"
var duracao := 0.36
var _tempo := 0.0
var _linha := 0
var _dissipando := false

static func dados() -> Dictionary:
	if _dados.is_empty():
		var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/efeitos.json"))
		_dados = d if d is Dictionary else {"linhas": []}
	return _dados

static func tem(efeito: String) -> bool:
	return efeito != "" and efeito in dados().get("linhas", []) and _carregar_folha() != null

static func _carregar_folha() -> Texture2D:
	if _folha == null:
		var caminho: String = dados().get("folha", "")
		if caminho != "" and ResourceLoader.exists(caminho):
			_folha = load(caminho)
	return _folha

func montar(efeito: String, direcao: Vector2, largura: float, m: String, segundos: float) -> void:
	var d := dados()
	id = efeito
	modo = m
	_linha = d.linhas.find(efeito)
	duracao = maxf(0.01, segundos)
	texture = _carregar_folha()
	var colunas := int(d.get("colunas", 8))
	hframes = colunas
	vframes = maxi(1, texture.get_height() / int(d.get("celula", 144)))
	scale = Vector2.ONE * largura / float(d.get("celula", 144))
	if modo != "preparo":
		scale.y *= float(d.get("achatar", {}).get(efeito, 1.0))
	if efeito in d.get("espelha", []) and direcao.x < 0:
		flip_h = true
	if efeito in d.get("direcionais", []):
		rotation = direcao.angle()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 3
	if _material == null:
		_material = CanvasItemMaterial.new()
		_material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = _material
	add_to_group("efeitos_anime")
	frame = _linha * hframes + (0 if modo == "preparo" else 3)

## Encerra um efeito "manter" antes da hora (passa para a dissipacao).
func dissipar() -> void:
	if modo == "manter" and not _dissipando:
		_dissipando = true
		_tempo = 0.0

func _process(delta: float) -> void:
	_tempo += delta
	match modo:
		"preparo":
			if _tempo >= duracao:
				queue_free()
				return
			frame = _linha * hframes + mini(2, int(_tempo / duracao * 3.0))
		"tecnica":
			if _tempo >= duracao:
				queue_free()
				return
			frame = _linha * hframes + 3 + mini(4, int(_tempo / duracao * 5.0))
		"manter":
			if not _dissipando:
				if _tempo >= duracao:
					_dissipando = true
					_tempo = 0.0
				else:
					frame = _linha * hframes + 3 + int(_tempo * 8.0) % 2
				return
			if _tempo >= 0.22:
				queue_free()
				return
			frame = _linha * hframes + 5 + mini(2, int(_tempo / 0.22 * 3.0))
