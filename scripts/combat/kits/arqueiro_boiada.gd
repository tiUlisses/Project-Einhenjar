extends Node2D
## Estouro da Boiada do Aboiador (kit_arqueiro.gd): a manada corre do ponto deste no ao
## longo de `dir` por `comprimento` px, numa faixa de 2 x `meia_largura`. Cada inimigo que
## a frente da manada alcanca chama ao_atropelar.call(alvo, sentido) uma vez por passada.
## Com `volta`, a manada vira no fim e passa de novo, no sentido contrario.
##
## Cada boi tem a mesma folha de seis passadas, colorida pela pelagem individual.

const PELAGENS := [Color.WHITE, Color("#d6b69d"), Color("#ebcbac"), Color("#b79a82")]

class BoiDeManada extends Node2D:
	var figura := AnimeSprite.new()
	var no_porto_3d := false

	func _ready() -> void:
		add_child(figura)
		figura.usar("boi_manada")

	func sprite_exibido() -> Sprite2D:
		return figura

func figuras_da_manada() -> Array:
	return get_children()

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
		var s := BoiDeManada.new()
		add_child(s)
		s.figura.scale = Vector2.ONE * randf_range(0.78, 0.92)
		s.figura.modulate = PELAGENS[i % PELAGENS.size()]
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
		var s: BoiDeManada = b[0]
		var ao := clampf(_frente - float(b[2]), 0.0, comprimento)
		s.position = (base - global_position) + sentido * ao + sentido.orthogonal() * float(b[1]) * meia_largura
		s.figura.facing = linha
		s.figura.tocar("andar", delta, 1.6, fmod(_t * 2.1 + i / 7.0, 1.0))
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
