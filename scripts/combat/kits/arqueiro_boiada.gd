extends Node2D
## Estouro da Boiada do Aboiador (kit_arqueiro.gd): a manada corre do ponto deste no ao
## longo de `dir` por `comprimento` px, numa faixa de 2 x `meia_largura`. Cada inimigo que
## a frente da manada alcanca chama ao_atropelar.call(alvo, sentido) uma vez por passada.
## Com `volta`, a manada vira no fim e passa de novo, no sentido contrario.
##
## Arte provisoria: bois feitos da folha antiga do bode (fauna/bode), tingidos e maiores,
## e poeira do efeito "rolamento". Pedido ao Codex em docs/arte/pedidos/skills-arqueiro.md.

const FOLHA := preload("res://assets/sprites/fauna/bode.png")
const PE := Vector2(48, 116)
const PELAGENS := [Color(0.55, 0.38, 0.26), Color(0.42, 0.3, 0.22), Color(0.75, 0.62, 0.45), Color(0.3, 0.24, 0.2)]

var dir := Vector2.RIGHT
var comprimento := 640.0
var meia_largura := 65.0
var velocidade := 900.0
var volta := false
var ao_atropelar: Callable
var _frente := 0.0
var _passada := 0
var _atingidos := {}
var _bois: Array = []   # [Sprite2D, lado (-1..1), atraso em px]
var _t := 0.0
var _poeira := 0.0
var _acabou := false

func _ready() -> void:
	z_index = 1
	for i in 7:
		var s := Sprite2D.new()
		s.texture = FOLHA
		s.hframes = 8
		s.vframes = 8
		s.centered = false
		s.offset = -PE
		s.scale = Vector2.ONE * randf_range(1.25, 1.5)
		s.modulate = PELAGENS[i % PELAGENS.size()]
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(s)
		var lado := -0.85 + 1.7 * float(i) / 6.0 + randf_range(-0.08, 0.08)
		_bois.append([s, lado, randf_range(0.0, 70.0)])

func _physics_process(delta: float) -> void:
	if _acabou:
		return
	_t += delta
	_frente += velocidade * delta
	var sentido := dir if _passada == 0 else -dir
	var base := global_position if _passada == 0 else global_position + dir * comprimento
	for a in Combat.actors_of(get_tree(), Combat.TEAM_INIMIGO):
		if _atingidos.has(a):
			continue
		var to: Vector2 = a.global_position - base
		var ao_longo := to.dot(sentido)
		var lado := absf(to.dot(sentido.orthogonal()))
		if ao_longo <= _frente + a.hit_radius and ao_longo >= -a.hit_radius and lado <= meia_largura + a.hit_radius:
			_atingidos[a] = true
			if ao_atropelar.is_valid():
				ao_atropelar.call(a, sentido)
	var linha := Combat.dir_index(sentido)
	for i in _bois.size():
		var b: Array = _bois[i]
		var s: Sprite2D = b[0]
		var ao := clampf(_frente - float(b[2]), 0.0, comprimento)
		s.position = (base - global_position) + sentido * ao + sentido.orthogonal() * float(b[1]) * meia_largura
		s.frame = linha * 8 + 1 + (int(_t * 14.0) + i) % 4
		s.z_index = int(s.position.y / 8.0)
	_poeira -= delta
	if _poeira <= 0.0:
		_poeira = 0.1
		var atras := base + sentido * maxf(0.0, _frente - 90.0) + sentido.orthogonal() * randf_range(-1.0, 1.0) * meia_largura
		Fx.tecnica(get_parent(), "rolamento", atras + Vector2(0, -10), sentido, 92.0, Color("#c9a46a"))
	if _frente >= comprimento + 70.0:
		if volta and _passada == 0:
			_passada = 1
			_frente = 0.0
			_atingidos.clear()
		else:
			_acabou = true
			var tw := create_tween()
			tw.tween_property(self, "modulate:a", 0.0, 0.3)
			tw.tween_callback(queue_free)
