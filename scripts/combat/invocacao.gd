class_name Invocacao
extends Actor
## Aliado que uma habilidade poe em campo (autômato de guerra, carcará de lata, cão do
## Mateiro, estandarte que luta...). Segue o dono, ataca o inimigo mais perto dentro do
## alcance e some quando o tempo acaba ou quando cai. As mortes contam para o dono (XP).
##
## Uso no kit:
##   var a := Invocacao.criar(p, "automato_de_lume", 12.0)   # dono, folha, segundos
##   a.dano = 18; a.estilo = "tiro"; a.alcance = 260.0; a.tinta = cor()
##   mundo().add_child(a); a.global_position = pos() + Vector2(40, 10)
##
## Arte: `atlas` e uma folha anime de assets/visuais (sem folha propria, use a de um
## parente tingida por `tinta`); `sprite_sheet` e a reserva antiga de assets/sprites
## (ex.: "fauna/carcara"). O que falta desenhar esta em docs/arte/pedidos/mobs.md.

var dono: Node2D
var duracao := 10.0
var alcance := 220.0
var dano := 10
var intervalo := 1.0
## Projetil (estilos de data/efeitos.json: tiro, flecha, lume, graca...); "" = golpe em cone.
var estilo := "tiro"
var velocidade_projetil := 620.0
## Efeito de data/efeitos.json no golpe corpo a corpo ("" = clarao generico).
var efeito_golpe := ""
var empurrao := 120.0
var tinta := Color.WHITE
## Passa por cima de muros e caixotes (aves, fantasmas).
var voa := false
var distancia_dono := 70.0
## Ate onde enxerga inimigos para ir atras deles.
var visao := 300.0
## Chamado a cada acerto: func(alvo: Node, dano: int) (marcar, lentidao, cura do dono...).
var ao_acertar: Callable
## Nao ataca: so fica no lugar (estandarte, totem). Use com aura.
var parado := false
## Aura: func(delta) chamada todo quadro enquanto vivo (bencao em volta, isca que provoca).
var aura: Callable
var _t_ataque := 0.3

static func criar(de: Node2D, folha: String, segundos: float, vida := 80) -> Invocacao:
	var a := Invocacao.new()
	a.dono = de
	a.atlas = folha if AnimeSprite.existe(folha) else ""
	a.sprite_sheet = folha
	a.duracao = segundos
	a.max_hp = vida
	a.team = Combat.TEAM_JOGADOR
	a.display_name = "Aliado"
	return a

func _ready() -> void:
	super._ready()
	add_to_group("invocacoes")
	if voa:
		collision_mask = 0
	if dono and "speed" in dono:
		speed = float(dono.speed) * 1.05

func _physics_process(delta: float) -> void:
	if not alive:
		return
	duracao -= delta
	if duracao <= 0.0 or not is_instance_valid(dono):
		_sumir()
		return
	if aura.is_valid():
		aura.call(delta)
	_t_ataque = maxf(0.0, _t_ataque - delta)
	var mover := Vector2.ZERO
	if not parado and pode_agir():
		var alvos := Combat.nearest(get_tree(), global_position, Combat.TEAM_INIMIGO, maxf(visao, alcance * 1.2), 1)
		if alvos.size() > 0:
			var a = alvos[0]
			var to: Vector2 = a.global_position - global_position
			var perto := alcance * (0.8 if estilo != "" else 0.35)
			if to.length() > perto:
				mover = to.normalized()
			face(to)
			if _t_ataque <= 0.0 and to.length() <= alcance:
				_atacar(a, to.normalized())
		elif global_position.distance_to(dono.global_position) > distancia_dono:
			mover = (dono.global_position - global_position).normalized()
	if not pode_andar():
		mover = Vector2.ZERO
	velocity = mover * speed * mult_velocidade()
	if mover != Vector2.ZERO:
		face(mover)
	apply_knockback(delta)
	move_and_slide()

func _process(delta: float) -> void:
	super._process(delta)
	if sprite and not vestindo_camadas():
		var m: Color = sprite.modulate
		sprite.modulate = Color(m.r * tinta.r, m.g * tinta.g, m.b * tinta.b, m.a)

func _atacar(alvo: Node, dir: Vector2) -> void:
	_t_ataque = intervalo
	animar_ataque(0.25)
	var fonte: Node = dono if is_instance_valid(dono) else self
	if estilo != "":
		var pr := Projectile.new()
		pr.team = team
		pr.damage = dano
		pr.shooter = fonte
		pr.style = estilo
		pr.velocity = dir * velocidade_projetil
		pr.lifetime = alcance * 1.2 / velocidade_projetil
		pr.color = tinta
		pr.position = global_position + dir * 16.0
		pr.height = altura() * 0.5
		if ao_acertar.is_valid():
			pr.ao_acertar = ao_acertar
		get_parent().add_child(pr)
	else:
		var atingidos := Combat.alvos_cone(get_tree(), global_position, dir, alcance, 0.8, Combat.TEAM_INIMIGO)
		for a in atingidos:
			a.take_damage(dano, fonte, false, Combat.empurrao(global_position, a, empurrao))
			if ao_acertar.is_valid():
				ao_acertar.call(a, dano)
		Fx.tecnica(get_parent(), efeito_golpe, global_position + dir * alcance * 0.5 + Vector2(0, -20), dir, alcance * 1.1, tinta)

func _sumir() -> void:
	alive = false
	collision_layer = 0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.35)
	tw.tween_callback(queue_free)

func _on_died(_killer: Node) -> void:
	_sumir()
