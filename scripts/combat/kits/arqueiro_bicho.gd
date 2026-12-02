extends Invocacao
## Cao de caca e carcara do Mateiro (kit_arqueiro.gd).
##   Companheiro (caca_t = 0): segue o dono e nao ataca. O carcara paira sobre
##   `pairar_em` (o ultimo alvo marcado); o cao e o kit que manda segurar quem chega perto.
##   Matilha (caca_t > 0): corre ate `alvo_fixo` e morde ou bica a cada `intervalo`. Com
##   `trocar`, se o alvo cai, pula no inimigo mais perto. Acabou a caca: volta a ser
##   companheiro, ou some, se `temporario` (Matilha sem a mecanica Cao e Carcara).
##
## Arte provisoria: folhas antigas de fauna (fauna/cachorro, fauna/carcara). Pedido ao
## Codex em docs/arte/pedidos/skills-arqueiro.md.

var alvo_fixo: Node = null
var caca_t := 0.0
var trocar := false
var temporario := false
var pairar_em: Node = null
## Quanto o carcara voa acima do chao (desenho).
var altura_voo := 0.0
## Multiplica a velocidade enquanto caca.
var arrancada := 1.9

func _ready() -> void:
	super._ready()
	show_hp_bar = true
	if voa:
		# no ar nao empurra ninguem: pairando em cima do alvo, o corpo dele empurraria o inimigo
		collision_layer = 0
	if altura_voo > 0.0 and sprite:
		sprite.position.y = -altura_voo

func cacando() -> bool:
	return caca_t > 0.0

func _physics_process(delta: float) -> void:
	if not alive:
		return
	duracao -= delta
	if duracao <= 0.0 or not is_instance_valid(dono):
		_sumir()
		return
	_t_ataque = maxf(0.0, _t_ataque - delta)
	if caca_t > 0.0:
		caca_t -= delta
		if caca_t <= 0.0:
			alvo_fixo = null
			if temporario:
				_sumir()
				return
	var mover := Vector2.ZERO
	var ritmo := 1.0
	var alvo = _alvo()
	if alvo != null and pode_agir():
		var to: Vector2 = alvo.global_position - global_position
		var perto := 24.0 if caca_t > 0.0 else 6.0
		if caca_t > 0.0:
			ritmo = arrancada
		if to.length() > perto:
			mover = to.normalized()
		face(to)
		if caca_t > 0.0 and _t_ataque <= 0.0 and to.length() <= alcance:
			_atacar(alvo, to.normalized())
	elif global_position.distance_to(dono.global_position) > distancia_dono:
		mover = (dono.global_position - global_position).normalized()
	if not pode_andar():
		mover = Vector2.ZERO
	velocity = mover * speed * ritmo * mult_velocidade()
	if mover != Vector2.ZERO:
		face(mover)
	apply_knockback(delta)
	move_and_slide()

func _alvo():
	if caca_t > 0.0:
		if _vivo(alvo_fixo):
			return alvo_fixo
		if trocar:
			var l := Combat.nearest(get_tree(), global_position, Combat.TEAM_INIMIGO, visao, 1)
			alvo_fixo = l[0] if l.size() > 0 else null
			return alvo_fixo
		caca_t = 0.0  # o alvo caiu e a matilha nao troca: a caca acabou
		alvo_fixo = null
		return null
	if _vivo(pairar_em):
		return pairar_em
	return null

static func _vivo(a) -> bool:
	return a != null and is_instance_valid(a) and a.alive
