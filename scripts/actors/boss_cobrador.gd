class_name BossCobrador
extends Actor
## O COBRADOR, Faminto da Avareza. Homem de fraque sem rosto com um livro-caixa
## onde escreve nomes. Padroes (todos com aviso no chao):
##   Cobranca   - marca 3 circulos onde o jogador esta, em sequencia
##   Juros      - aneis de moedas que se espalham
##   Assinatura - risca uma linha e avanca por ela
##   Credores   - em 60% e 30% de vida chama Devedores

signal defeated

var target: Actor = null
var _busy := false
var _next := 1.6
var _summons_done := {}
var _pattern_i := 0
var active := false
var xp_valor := 0
var _dash_t := 0.0
var _dash_v := Vector2.ZERO
var _selos: Array[Telegraph] = []

func _ready() -> void:
	team = Combat.TEAM_INIMIGO
	sprite_sheet = "cobrador"
	xp_valor = Personagem.xp_do_inimigo("cobrador")
	max_hp = 950
	speed = 95.0
	sprite_scale = 1.0
	show_hp_bar = false
	resiste_controle = true
	display_name = "O Cobrador"
	nivel = 5
	tipo_dano = "lume"
	familias = ["faminto"]
	super._ready()
	net_id = "boss_cobrador"
	var l := PointLight2D.new()
	l.texture = Level._light_texture()
	l.color = Color(0.8, 0.5, 1.0)
	l.energy = 0.8
	l.texture_scale = 1.3
	l.position = Vector2(0, -40)
	add_child(l)
	add_to_group("inimigos")

func em_guarda() -> bool:
	return (active and _busy) or super.em_guarda()

func _physics_process(delta: float) -> void:
	if not alive or not active or not Session.is_world_authority():
		return
	if not pode_agir():
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var players := Combat.actors_of(get_tree(), Combat.TEAM_JOGADOR)
	target = players[0] if players.size() > 0 else null
	if target == null:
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
		velocity = to.normalized() * speed if to.length() > 150.0 else to.normalized().orthogonal() * speed * 0.7
		velocity *= mult_velocidade() if pode_andar() else 0.0  # lento e preso (Cera de Lacre, laços)
		_next -= delta
		if _next <= 0.0:
			face(to)
			_choose_pattern()
	else:
		velocity = velocity.lerp(Vector2.ZERO, delta * 6.0)
	apply_knockback(delta)
	knockback *= 0.3  # chefe quase nao e empurrado
	move_and_slide()
	if not _busy:
		face(get_position_delta())
	Events.boss_bar.emit(display_name, float(hp) / max_hp, true)

func _choose_pattern() -> void:
	var ratio := float(hp) / max_hp
	for th in [0.6, 0.3]:
		if ratio <= th and not _summons_done.has(th):
			_summons_done[th] = true
			_credores()
			return
	var seq := ["cobranca", "juros", "assinatura", "juros", "cobranca", "assinatura"]
	var p: String = seq[_pattern_i % seq.size()]
	_pattern_i += 1
	match p:
		"cobranca": _cobranca()
		"juros": _juros()
		"assinatura": _assinatura()

func _done(wait: float) -> void:
	_busy = false
	_next = wait * (0.75 if hp < max_hp * 0.3 else 1.0)

func _cobranca() -> void:
	_busy = true
	animar_ataque(0.4)
	Events.toast.emit("O Cobrador escreve o seu nome no livro...")
	for i in 3:
		if not alive or target == null:
			break
		var pos := target.global_position
		var t := Telegraph.new()
		t.shape = "circle"
		t.radius = 72.0
		t.duration = 0.9
		t.color = Color(0.95, 0.75, 0.2)
		t.position = pos
		t.on_fire = func():
			if not alive:
				return
			_selos.erase(t)
			Combat.hit_circle(get_tree(), pos, 72.0, Combat.TEAM_JOGADOR, 30, self, 220.0)
			Fx.tecnica(get_parent(), "cobranca", pos, Vector2.RIGHT, 130.0)
			Events.screen_shake.emit(5.0)
		get_parent().add_child(t)
		_selos.append(t)
		Fx.preparar(t, "cobranca", pos, Vector2.RIGHT, 115.0, t.duration)
		await get_tree().create_timer(0.55, false).timeout
	_done(1.4)

func _juros() -> void:
	_busy = true
	Fx.preparar(self, "juros", global_position + Vector2(0, -30), Vector2.RIGHT, 95.0, 0.55)
	await get_tree().create_timer(0.55, false).timeout
	for wave in 3:
		if not alive:
			break
		animar_ataque(0.3)
		Fx.tecnica(get_parent(), "juros", global_position + Vector2(0, -30), Vector2.RIGHT, 118.0, Color(1.0, 0.82, 0.3))
		var n := 14
		for i in n:
			var a := TAU * i / n + wave * 0.22
			var p := Projectile.new()
			p.team = team
			p.style = "moeda"
			p.damage = 14
			p.shooter = self
			p.velocity = Vector2.from_angle(a) * Vector2(1.0, 0.6) * 230.0
			p.lifetime = 2.4
			p.color = Color(1.0, 0.82, 0.3)
			p.position = global_position
			p.height = 30.0
			get_parent().add_child(p)
		await get_tree().create_timer(0.6, false).timeout
	_done(1.2)

func _assinatura() -> void:
	_busy = true
	var dir := (target.global_position - global_position).normalized()
	face(dir)
	var t := Telegraph.new()
	t.shape = "line"
	t.dir = dir
	t.length = 380.0
	t.half_width = 34.0
	t.duration = 1.0
	t.on_fire = func():
		if not alive:
			return
		animar_ataque(0.3)
		Fx.tecnica(get_parent(), "assinatura", global_position + dir * 74.0 + Vector2(0, -18), dir, 145.0, Color(0.7, 0.5, 1.0))
		Combat.hit_line(get_tree(), global_position, dir, 380.0, 34.0, Combat.TEAM_JOGADOR, 36, self, 300.0)
		_dash_v = dir * 1500.0
		_dash_t = 0.22  # avanca com colisao (nao atravessa muros)
		Events.screen_shake.emit(6.0)
	add_child(t)
	Fx.preparar(t, "assinatura", global_position + Vector2(0, -24), dir, 84.0, t.duration)
	await get_tree().create_timer(1.5, false).timeout
	_done(1.3)

func _credores() -> void:
	_busy = true
	Events.toast.emit("\"Toda dívida é cobrada.\" Os Devedores se levantam do chão.")
	var pontos := PackedVector2Array()
	for i in 3:
		var pos := global_position + Vector2.from_angle(TAU * i / 3.0) * Vector2(90, 50)
		if Level.current:
			var caminho := Level.current.find_path(global_position, pos)
			if not caminho.is_empty():
				pos = caminho[-1]
		pontos.append(pos)
		Fx.preparar(get_parent(), "credores", pos, Vector2.RIGHT, 84.0, 0.58)
	await get_tree().create_timer(0.58, false).timeout
	if not alive:
		return
	animar_ataque(0.5)
	for pos in pontos:
		var e := Enemy.new()
		e.kind = "devedor"
		e.loot_table = "devedor"
		e.always_aggro = true
		e.position = pos
		get_parent().add_child(e)
		Fx.tecnica(get_parent(), "credores", pos, Vector2.RIGHT, 118.0, Color(0.6, 0.3, 1.0))
	await get_tree().create_timer(1.0, false).timeout
	_done(1.0)

func _on_died(killer: Node) -> void:
	Events.boss_bar.emit(display_name, 0.0, false)
	for selo in _selos:
		if is_instance_valid(selo):
			selo.cancel()
	_selos.clear()
	for t in get_children():
		if t is Telegraph:
			t.cancel()
	Loot.drop(get_parent(), global_position, "cobrador")
	defeated.emit()
	var tw := create_tween()
	tw.tween_property(self, "modulate", Color(1, 0.8, 0.3, 0.0), 1.6)
	tw.tween_callback(queue_free)
