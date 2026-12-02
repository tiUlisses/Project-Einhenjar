class_name AutomatoLume
extends Actor
## Automato de Lume do Gabinete: o chefe-tutorial da Prova de Oficio.
## "Maquina de ferro alta, caldeira no peito. Elite tanque, telegraficos em linha."
## Padroes, todos com aviso no chao:
##   Investida - risca uma linha ate o aluno e avanca por ela
##   Vapor     - jato reto e comprido saindo da caldeira
##   Pisao     - circulo em volta dele quando o aluno chega perto
## Abaixo de 15% da vida o Gabinete desliga a maquina: a Prova termina sem morte.

signal desligado

const DESLIGA_EM := 0.15

var target: Actor = null
var active := false
var xp_valor := 0
var _busy := false
var _next := 1.8
var _dash_t := 0.0
var _dash_v := Vector2.ZERO
var _ultimo_golpe: Node = null
var _i := 0
var _luz: PointLight2D

func _ready() -> void:
	team = Combat.TEAM_INIMIGO
	sprite_sheet = "automato_lume"   # reserva antiga
	atlas = "automato_de_lume"       # folha anime do Codex
	max_hp = 520
	speed = 70.0
	sprite_scale = 1.2
	resiste_controle = true
	show_hp_bar = false
	display_name = "Autômato de Lume"
	nivel = 5
	tipo_dano = "lume"
	familias = ["maquina"]
	xp_valor = Personagem.xp_do_inimigo("automato_lume")
	super._ready()
	add_to_group("inimigos")
	_luz = PointLight2D.new()
	_luz.texture = Level._light_texture()
	_luz.color = Color(0.5, 0.9, 1.0)
	_luz.energy = 0.9
	_luz.texture_scale = 0.9
	_luz.position = Vector2(0, -70)
	add_child(_luz)

func em_guarda() -> bool:
	return _busy or super.em_guarda()

func _physics_process(delta: float) -> void:
	if not alive or not active or not Session.is_world_authority():
		return
	if not pode_agir():
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var players := Combat.actors_of(get_tree(), Combat.TEAM_JOGADOR)
	target = players[0] if players.size() > 0 else null
	if target == null or not target.alive:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var to := target.global_position - global_position
	if _dash_t > 0.0:
		_dash_t -= delta
		velocity = _dash_v
		move_and_slide()
		return
	if not _busy:
		face(to)
		velocity = to.normalized() * speed if to.length() > 120.0 else Vector2.ZERO
		velocity *= mult_velocidade() if pode_andar() else 0.0  # lento e preso (Cera de Lacre, laços)
		_next -= delta
		if _next <= 0.0:
			_escolher(to)
	else:
		velocity = velocity.lerp(Vector2.ZERO, delta * 6.0)
	apply_knockback(delta)
	knockback *= 0.2  # ferro pesado quase nao e empurrado
	move_and_slide()
	Events.boss_bar.emit(display_name, float(hp) / max_hp, true)

func _escolher(to: Vector2) -> void:
	_i += 1
	if to.length() < 150.0:
		_pisao()
	elif _i % 2 == 0:
		_investida(to.normalized())
	else:
		_vapor(to.normalized())

func _tele(shape: String, d: Vector2, dur: float, on_fire: Callable) -> Telegraph:
	var t := Telegraph.new()
	t.shape = shape
	t.dir = d
	t.duration = dur
	t.color = Color(0.45, 0.85, 1.0) if shape == "line" else Color(1.0, 0.35, 0.2)
	t.on_fire = on_fire
	add_child(t)
	# preparo do Codex: a caldeira acende na boca da maquina
	Fx.preparar(t, "automato_lume", global_position + d * 20.0 + Vector2(0, -40), d, 105.0, dur)
	return t

func _investida(d: Vector2) -> void:
	_busy = true
	face(d)
	var t := _tele("line", d, 0.95, func():
		if not alive:
			return
		animar_ataque(0.54)
		_dash_v = d * 520.0
		_dash_t = 0.55
		var origem := global_position
		await get_tree().create_timer(0.3, false).timeout
		if alive:
			Fx.tecnica(get_parent(), "automato_lume", origem + d * 150.0 + Vector2(0, -14), d, 300.0)
			Combat.hit_line(get_tree(), origem, d, 300.0, 26.0, Combat.TEAM_JOGADOR, 18, self, 220.0)
			Events.screen_shake.emit(5.0)
		_fim(1.4))
	t.length = 300.0
	t.half_width = 26.0

func _vapor(d: Vector2) -> void:
	_busy = true
	face(d)
	var t := _tele("line", d, 1.05, func():
		if not alive:
			return
		animar_ataque(0.54)
		Fx.tecnica(get_parent(), "automato_lume", global_position + d * 190.0 + Vector2(0, -30), d, 380.0)
		Combat.hit_line(get_tree(), global_position, d, 380.0, 16.0, Combat.TEAM_JOGADOR, 15, self, 120.0)
		_jato(d)
		_fim(1.2))
	t.length = 380.0
	t.half_width = 16.0

func _pisao() -> void:
	_busy = true
	var t := _tele("circle", Vector2.RIGHT, 1.0, func():
		if not alive:
			return
		animar_ataque(0.4)
		Fx.tecnica(get_parent(), "onda", global_position + Vector2(0, -12), Vector2.RIGHT, 230.0, Color(1.0, 0.6, 0.3))
		Combat.hit_circle(get_tree(), global_position, 115.0, Combat.TEAM_JOGADOR, 20, self, 260.0)
		Events.screen_shake.emit(7.0)
		_fim(1.3))
	t.radius = 115.0

func _jato(d: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.amount = 40
	p.one_shot = true
	p.explosiveness = 0.7
	p.lifetime = 0.5
	p.direction = d
	p.spread = 6.0
	p.initial_velocity_min = 500.0
	p.initial_velocity_max = 760.0
	p.scale_amount_min = 3.0
	p.scale_amount_max = 6.0
	p.color = Color(0.85, 0.95, 1.0, 0.7)
	p.position = Vector2(0, -60)
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)

func _fim(cd: float) -> void:
	_busy = false
	_next = cd

func _on_damaged(_amount: int, source: Node) -> void:
	if source:
		_ultimo_golpe = source
	if alive and hp <= max_hp * DESLIGA_EM:
		_desligar()

## O Gabinete puxa a alavanca: a caldeira apaga e a maquina para. Conta como vitoria.
func _desligar() -> void:
	for c in get_children():
		if c is Telegraph:
			c.cancel()
	_dash_t = 0.0
	die(_ultimo_golpe if _ultimo_golpe else target)

func _on_died(_killer: Node) -> void:
	Events.boss_bar.emit(display_name, 0.0, false)
	desligado.emit()
	var tw := create_tween()
	tw.tween_property(_luz, "energy", 0.0, 1.2)
	tw.parallel().tween_property(self, "modulate", Color(0.55, 0.55, 0.6), 1.2)
