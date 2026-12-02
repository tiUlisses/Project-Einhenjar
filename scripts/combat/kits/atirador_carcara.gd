extends Invocacao
## Carcara de lata do Maquinista (kit_atirador.gd). Voa ate o alvo escolhido (o mais perto
## do mouse quando foi solto), marca ate `marcas` inimigos (o principal e os mais perto
## dele: o dono bate `valor_marca` mais forte neles) e bica do alto a cada `intervalo`.
## Se o principal cai, passa para o inimigo mais perto. No fim (tempo ou abatido) chama
## `ao_fim.call(posicao)`: no grau 3 o kit faz a explosao.
##
## Arte provisoria: a folha antiga "fauna/carcara" tingida de lata, desenhada 30 px acima
## do chao. Pedido ao Codex em docs/arte/pedidos/skills-atirador.md.

var marcas := 1
var valor_marca := 0.15
var altura_voo := 30.0
var alvo_fixo: Node = null
var ao_fim: Callable
var _remarcar := 0.0
var _acabou := false
var _marcados: Array = []

func _ready() -> void:
	voa = true
	super._ready()
	# no ar nao empurra ninguem nem fica preso nos caixotes
	collision_layer = 0
	if sprite:
		sprite.position.y = -altura_voo

func _physics_process(delta: float) -> void:
	if not alive:
		return
	duracao -= delta
	if duracao <= 0.0 or not is_instance_valid(dono):
		_fim()
		return
	_t_ataque = maxf(0.0, _t_ataque - delta)
	_remarcar -= delta
	if _remarcar <= 0.0:
		_remarcar = 0.4
		_marcar()
	var mover := Vector2.ZERO
	var alvo := _principal()
	if alvo != null and pode_agir():
		var to: Vector2 = alvo.global_position - global_position
		if to.length() > 18.0:
			mover = to.normalized()
		face(to)
		if _t_ataque <= 0.0 and to.length() <= alcance:
			_atacar(alvo, to.normalized())
	elif global_position.distance_to(dono.global_position) > distancia_dono:
		mover = (dono.global_position - global_position).normalized()
	velocity = mover * speed * mult_velocidade()
	if mover != Vector2.ZERO:
		face(mover)
	apply_knockback(delta)
	move_and_slide()

static func _vivo(a) -> bool:
	return a != null and is_instance_valid(a) and a.alive

## O alvo principal: o escolhido ou, se ele caiu, o inimigo mais perto que esteja a vista.
func _principal() -> Node:
	if _vivo(alvo_fixo):
		return alvo_fixo
	var l := Combat.nearest(get_tree(), global_position, Combat.TEAM_INIMIGO, visao, 1)
	alvo_fixo = l[0] if l.size() > 0 else null
	return alvo_fixo

## Renova a marca no principal e nos mais perto dele (marca curta, renovada a cada 0,4 s).
func _marcar() -> void:
	var alvo := _principal()
	if alvo == null:
		return
	var lista: Array = [alvo]
	if marcas > 1:
		for a in Combat.nearest(get_tree(), alvo.global_position, Combat.TEAM_INIMIGO, 240.0, marcas + 1):
			if a != alvo and lista.size() < marcas:
				lista.append(a)
	for a in lista:
		if not (a in _marcados):
			Fx.tecnica(get_parent(), "circulo", a.global_position + Vector2(0, -4), Vector2.RIGHT, 46.0, tinta)
		a.aplicar_estado("marcado", 0.6, valor_marca, dono)
	_marcados = lista

func _fim() -> void:
	if _acabou:
		return
	_acabou = true
	if ao_fim.is_valid():
		ao_fim.call(global_position)
	_sumir()

func _on_died(_killer: Node) -> void:
	_fim()
