extends Sprite2D
## Cada linha tem três desenhos de preparo, dois de contato e três de dissipação.
## Posição e tamanho são expressos no mesmo espaço isométrico das colisões.
const FOLHA := preload("res://assets/visuais/efeitos_anime.png")
const IDS := [
	&"estocada", &"guarda", &"corte", &"feixe", &"onda", &"ignicao",
	&"perfurante", &"triplo", &"chuva", &"prece", &"repulsao", &"circulo",
	&"rolamento", &"leque", &"cartucho", &"capanga", &"capanga_rifle", &"devedor",
	&"fuliginoso", &"automato_lume", &"cobranca", &"juros", &"assinatura", &"credores"
]
const DIRECIONAIS := [
	&"estocada", &"feixe", &"perfurante", &"triplo", &"rolamento", &"leque",
	&"repulsao", &"capanga", &"capanga_rifle", &"devedor", &"fuliginoso", &"automato_lume", &"assinatura"
]
static var _tinta: CanvasItemMaterial
var tecnica: StringName
var preparo := false
var duracao := 0.32
var _tempo := 0.0
var _linha := 0

func montar(id: StringName, direcao: Vector2, largura: float, aviso: bool, segundos: float) -> void:
	tecnica = id
	_linha = IDS.find(id)
	assert(_linha >= 0, "Técnica sem animação: " + str(id))
	preparo = aviso
	duracao = maxf(0.01, segundos)
	texture = FOLHA
	hframes = 8
	vframes = IDS.size()
	scale = Vector2.ONE * largura / (texture.get_width() / float(hframes))
	if not aviso:
		# A lâmina triangular da pintura se alonga até o fim da faixa de dano.
		match id:
			&"feixe": scale.y *= 0.28
			&"assinatura", &"automato_lume", &"devedor": scale.y *= 0.55
			&"estocada", &"onda": scale.y *= 0.70
	if id == &"guarda" and direcao.x < 0:
		flip_h = true
	if id in DIRECIONAIS:
		rotation = direcao.angle()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 3
	if _tinta == null:
		_tinta = CanvasItemMaterial.new()
		_tinta.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = _tinta
	add_to_group("efeitos_anime")
	frame = _linha * hframes + (0 if preparo else 3)

func _process(delta: float) -> void:
	_tempo += delta
	if _tempo >= duracao:
		queue_free()
		return
	var progresso := _tempo / duracao
	if preparo:
		frame = _linha * hframes + mini(2, int(progresso * 3.0))
	else:
		frame = _linha * hframes + 3 + mini(4, int(progresso * 5.0))
