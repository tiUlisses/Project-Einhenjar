class_name Player
extends Actor
## Atirador (Pistoleiro). Recurso: Polvora (cargas na garrucha) com recarga ativa.
##
## Os numeros vem da ficha (autoload Personagem): atributos, nivel e habilidades
## aprendidas. As teclas seguem a barra da ficha: Espaco = posicionamento (Esquiva
## ou a variante da linha), Q/E/F = habilidades ativas, T = 4a tecla (nivel 10).
## Botao esquerdo atira, R recarrega (de novo na faixa dourada para a recarga
## perfeita), 1 Garrafada (cura), G interage.

signal ammo_changed
signal skill_used(id: String)

const BASE_SPEED := 175.0

var player_id := 1
var controls_enabled := true
var input_source := LocalInput.new()
var current_input := PlayerInput.new()

## Atributos derivados da ficha (Personagem.derivados()).
var st: Dictionary = {}
var max_ammo := 6
var fire_delay := 0.24
var reload_time := 1.3
var perfect_from := 0.45
var perfect_to := 0.68

var ammo := 6
var reloading := false
var reload_t := 0.0
var reload_tried := false
var empowered := 0  # tiros reforcados restantes
var _fire_cd := 0.0
var _aim_hold := 0.0

## Recargas por habilidade: id -> [restante, total, cargas, cargas_max].
var cds := {}
var potions := 3
var _dash_t := 0.0
var _dash_dir := Vector2.ZERO
var _dash_speed := 0.0
var respawn_point := Vector2.ZERO
var light: PointLight2D

func _ready() -> void:
	team = Combat.TEAM_JOGADOR
	sprite_sheet = "atirador"
	var conjunto = Personagem.classe_atual().get("animset")
	animset = conjunto if conjunto is String and conjunto != "" else "pistola"  # classes sem sprite ainda vem com null
	look = WorldState.aparencia()
	show_hp_bar = false
	atualizar_ficha()
	super._ready()
	ammo = max_ammo
	net_id = "player_%d" % player_id
	add_to_group("jogadores")
	respawn_point = global_position
	Personagem.mudou.connect(atualizar_ficha)
	Personagem.nivel_subiu.connect(_on_nivel_subiu)

## Le a ficha e ajusta vida, velocidade, arma e recargas.
func atualizar_ficha() -> void:
	st = Personagem.derivados()
	var antes := max_hp
	max_hp = st.vida
	speed = BASE_SPEED * st.movimento
	fire_delay = st.intervalo
	reload_time = st.tempo_recarga
	perfect_from = st.perfeita_de
	perfect_to = st.perfeita_ate
	max_ammo = maxi(1, st.cargas)
	ammo = mini(ammo, max_ammo)
	if alive and is_inside_tree() and antes > 0 and max_hp != antes:
		# mantem a fracao de vida, arredondando para baixo: mudar atributos nunca cura
		# (nem tirando e devolvendo VIT); so subir de nivel enche a vida
		hp = clampi(int(floor(float(hp) * max_hp / antes)), 1, max_hp)
	hp = mini(hp, max_hp)
	display_name = Personagem.data.nome if Personagem.data.nome != "" else Personagem.titulo_classe()
	for id in cds:
		cds[id][3] = maxi(1, int(Personagem.param(id, "cargas", 1)))

func _on_nivel_subiu(_nivel: int, _pa: int, _ph: int) -> void:
	atualizar_ficha()
	if alive:
		hp = max_hp
	Fx.burst(get_parent(), global_position, Color(1.0, 0.85, 0.35), 70.0)

func _physics_process(delta: float) -> void:
	_tick_cds(delta)
	_fire_cd = maxf(0.0, _fire_cd - delta)
	_aim_hold = maxf(0.0, _aim_hold - delta)
	if not alive:
		return
	if controls_enabled:
		current_input = input_source.poll(get_parent())
	else:
		current_input = PlayerInput.new()
		input_source.clear_target()
	var inp := current_input
	_update_reload(delta, inp)

	# esquiva / rolamento em andamento
	if _dash_t > 0.0:
		_dash_t -= delta
		velocity = _dash_dir * _dash_speed
		if _dash_t <= 0.0:
			invulnerable = false
		move_and_slide()
		return

	# movimento
	var move := inp.move
	if move == Vector2.ZERO and inp.move_target != null:
		var to: Vector2 = inp.move_target - global_position
		if to.length() > 8.0:
			move = to.normalized()
		else:
			input_source.clear_target()
	# isometrico: andar na diagonal da tela deve parecer andar "reto" no chao
	velocity = move * speed * Vector2(1.0, 0.75 if absf(move.x) > 0.1 else 1.0)
	apply_knockback(delta)
	move_and_slide()

	var aim_dir := (inp.aim - global_position).normalized()
	if _aim_hold > 0.0:
		face(aim_dir)
	elif move != Vector2.ZERO:
		face(move)

	# acoes: Espaco e as teclas de habilidade seguem a barra da ficha
	if inp.fire:
		_try_fire(aim_dir)
	var dir_mov := move if move != Vector2.ZERO else aim_dir
	for acao in ["esquiva", "hab_1", "hab_2", "hab_3", "hab_4"]:
		if inp.just(acao):
			usar_habilidade(Personagem.habilidade_no_slot(acao), dir_mov, aim_dir, inp.aim)
	if inp.just("pocao"):
		_potion()

## Dispara a habilidade pelo id. Devolve false se nao foi usada.
func usar_habilidade(id: String, dir_mov: Vector2, aim_dir: Vector2, alvo: Vector2) -> bool:
	match id:
		"":
			return false
		"esquiva":
			return _dodge(dir_mov)
		"tiro_de_rolamento":
			return _rolling_shot(dir_mov)
		"leque_de_chumbo":
			return _buckshot(aim_dir)
		"cartucho_de_lume":
			return _lume_cartridge(alvo)
		"tiro_de_pederneira":
			return _tiro_de_pederneira(aim_dir)
		"coronhada":
			return _coronhada(aim_dir)
	Events.toast.emit("%s ainda não funciona no protótipo." % Personagem.habilidade(id).get("nome", id))
	return false

# --- recargas e cargas das habilidades ----------------------------------------------
func _cd(id: String) -> Array:
	if not cds.has(id):
		var mx := maxi(1, int(Personagem.param(id, "cargas", 1)))
		cds[id] = [0.0, 1.0, mx, mx]
	return cds[id]

func _tick_cds(delta: float) -> void:
	for id in cds:
		var c: Array = cds[id]
		if c[0] > 0.0:
			c[0] = maxf(0.0, c[0] - delta)
		if c[0] <= 0.0 and c[2] < c[3]:
			c[2] += 1
			if c[2] < c[3]:
				c[0] = c[1]
		c[2] = mini(c[2], c[3])

func _recarga_de(id: String) -> float:
	if id == "pocao":
		return 1.0
	var r := float(Personagem.param(id, "recarga", 1.0))
	if id == "esquiva":
		r *= st.esquiva_recarga
	if Personagem.habilidade(id).get("escala", "") == "lume":
		r *= st.recarga_lume
	return r

## Gasta uma carga da habilidade se ela foi aprendida e esta pronta.
func _ready_cd(id: String) -> bool:
	if id != "pocao" and Personagem.grau(id) <= 0:
		return false
	var c := _cd(id)
	if c[2] <= 0:
		return false
	c[2] -= 1
	if c[0] <= 0.0:
		c[1] = _recarga_de(id)
		c[0] = c[1]
	skill_used.emit(id)
	return true

## Fracao de recarga (0 = pronta) e cargas, para o HUD.
func estado_recarga(id: String) -> Dictionary:
	var c := _cd(id)
	return {"restante": c[0], "total": c[1], "cargas": c[2], "cargas_max": c[3], "pronta": c[2] > 0}

func _aliviar_recargas(segundos: float) -> void:
	for id in cds:
		if id != "pocao" and cds[id][0] > 0.0:
			cds[id][0] = maxf(0.0, cds[id][0] - segundos)

# --- tiro e recarga -----------------------------------------------------------
func _try_fire(dir: Vector2) -> void:
	if reloading or _fire_cd > 0.0:
		return
	if ammo <= 0:
		_start_reload()
		return
	_fire_cd = fire_delay
	ammo -= 1
	_aim_hold = 0.5
	attack_anim = 0.2
	face(dir)
	var dmg := int(round(randi_range(st.dano_min, st.dano_max) * st.mult_distancia))
	var crit: bool = randf() < st.critico
	var pierce := 0
	if empowered > 0:
		empowered -= 1
		dmg = int(dmg * st.reforco_mult)
		pierce = st.reforco_atravessa
	if crit:
		dmg = int(dmg * st.dano_critico)
	_spawn_bullet(dir.rotated(randf_range(-st.dispersao, st.dispersao)), dmg, crit, pierce, empowered > 0 or pierce > 0)
	ammo_changed.emit()
	if ammo <= 0:
		_start_reload()

## Rola o critico da ficha (chance e dano critico). Devolve [dano, critico].
func _rolar_critico(dano: int) -> Array:
	if randf() < st.critico:
		return [int(dano * st.dano_critico), true]
	return [dano, false]

func _spawn_bullet(dir: Vector2, dmg: int, crit: bool, pierce: int, gold: bool, spd := 900.0, life := 0.55) -> Projectile:
	var p := Projectile.new()
	p.team = team
	p.damage = dmg
	p.crit = crit
	p.pierce = pierce
	p.shooter = self
	p.velocity = dir * spd
	p.lifetime = life
	p.color = Color(1.0, 0.75, 0.2) if gold else Color(1.0, 0.92, 0.65)
	p.position = global_position + dir * 18.0
	p.height = 26.0
	get_parent().add_child(p)
	return p

func _start_reload() -> void:
	if reloading or ammo == max_ammo:
		return
	reloading = true
	reload_t = 0.0
	reload_tried = false
	ammo_changed.emit()

func _update_reload(delta: float, inp: PlayerInput) -> void:
	if not reloading:
		if inp.just("recarregar"):
			_start_reload()
		return
	reload_t += delta / reload_time
	if inp.just("recarregar") and reload_t > 0.05 and not reload_tried:
		reload_tried = true
		if reload_t >= perfect_from and reload_t <= perfect_to:
			_finish_reload(true)
			return
		else:
			reload_t -= 0.35  # engasgou
			Events.toast.emit("Engasgou!")
	if reload_t >= 1.0:
		_finish_reload(false)

func _finish_reload(perfect: bool) -> void:
	reloading = false
	ammo = max_ammo
	if perfect:
		empowered = max_ammo
		if st.alivio_perfeita > 0.0:
			_aliviar_recargas(st.alivio_perfeita)
		Events.toast.emit("Recarga perfeita! Tiros reforçados.")
	ammo_changed.emit()

func reload_progress() -> float:
	return clampf(reload_t, 0.0, 1.0)

# --- habilidades --------------------------------------------------------------
## Espaco - Esquiva (comum a todas as classes): passo rapido e invulneravel.
func _dodge(dir: Vector2) -> bool:
	if not _ready_cd("esquiva"):
		return false
	_dash(dir, float(Personagem.param("esquiva", "velocidade", 520.0)), float(Personagem.param("esquiva", "duracao", 0.22)))
	return true

func _dash(dir: Vector2, spd: float, t: float) -> void:
	_dash_dir = dir.normalized()
	_dash_speed = spd
	_dash_t = t
	invulnerable = true
	face(dir)
	_afterimage()

func _afterimage() -> void:
	for i in 3:
		var g := LayeredSprite.new()
		g.animset = animset
		g.set_look(look)
		g.frame = sprite.frame
		g.global_position = global_position
		g.modulate = Color(0.6, 0.8, 1.0, 0.5)
		get_parent().add_child(g)
		var tw := g.create_tween()
		tw.tween_interval(0.05 * i)
		tw.tween_property(g, "modulate:a", 0.0, 0.3)
		tw.tween_callback(g.queue_free)

## Pistoleiro - Tiro de Rolamento (variante do Espaco): rola e dispara nos alvos mais proximos.
func _rolling_shot(dir: Vector2) -> bool:
	if not _ready_cd("tiro_de_rolamento"):
		return false
	_dash(dir, 420.0, 0.2)
	_rolling_fire(dir)
	return true

func _rolling_fire(dir: Vector2) -> void:
	await get_tree().create_timer(0.12, false).timeout
	if not alive:
		return
	var dano := int(round(float(Personagem.param("tiro_de_rolamento", "dano", 26)) * st.mult_distancia))
	var alvos := Combat.nearest(get_tree(), global_position, Combat.TEAM_INIMIGO, 340.0, int(Personagem.param("tiro_de_rolamento", "alvos", 3)))
	for a in alvos:
		var c := _rolar_critico(dano)
		_spawn_bullet((a.global_position - global_position).normalized(), c[0], c[1], 0, true)
	if alvos.is_empty():
		var c := _rolar_critico(dano)
		_spawn_bullet(dir.normalized(), c[0], c[1], 0, true)
	attack_anim = 0.2

## Leque de Chumbo: cone de chumbos com empurrao.
func _buckshot(dir: Vector2) -> bool:
	if not _ready_cd("leque_de_chumbo"):
		return false
	face(dir)
	attack_anim = 0.25
	_aim_hold = 0.4
	var n := int(Personagem.param("leque_de_chumbo", "chumbos", 7))
	var dano := int(round(float(Personagem.param("leque_de_chumbo", "dano", 13)) * st.mult_distancia))
	for i in n:
		var a := -0.42 + 0.84 * i / float(maxi(1, n - 1))
		var p_dir := dir.rotated(a + randf_range(-0.04, 0.04))
		var c := _rolar_critico(dano)
		_spawn_bullet(p_dir, c[0], c[1], 1, false, 760.0, 0.28)
	Combat.hit_cone(get_tree(), global_position, dir, 70.0, 0.6, Combat.TEAM_INIMIGO, 0, self,
		float(Personagem.param("leque_de_chumbo", "empurrao", 380.0)))
	Events.screen_shake.emit(4.0)
	return true

## Cartucho de Lume: arremessa uma carga que explode em area (escala com o poder de Lume).
func _lume_cartridge(target: Vector2) -> bool:
	if not _ready_cd("cartucho_de_lume"):
		return false
	var to := target - global_position
	if to.length() > 330.0:
		to = to.normalized() * 330.0
	var pos := global_position + to
	face(to)
	attack_anim = 0.25
	var raio := float(Personagem.param("cartucho_de_lume", "raio", 85.0))
	var dano := int(round(float(Personagem.param("cartucho_de_lume", "dano", 52)) * st.mult_lume))
	var segunda := float(Personagem.param("cartucho_de_lume", "segunda", 0.0))
	_explosao_lume(pos, raio, dano, 0.55)
	if segunda > 0.0:
		_explosao_lume(pos, raio * 0.7, int(dano * segunda), 0.95)
	return true

func _explosao_lume(pos: Vector2, raio: float, dano: int, atraso: float) -> void:
	var t := Telegraph.new()
	t.shape = "circle"
	t.radius = raio
	t.duration = atraso
	t.color = Color(0.4, 0.9, 1.0)
	t.position = pos
	t.on_fire = func():
		Combat.hit_circle(get_tree(), pos, raio, Combat.TEAM_INIMIGO, dano, self, 260.0)
		Events.screen_shake.emit(7.0)
		Fx.burst(get_parent(), pos, Color(0.5, 0.95, 1.0), raio)
	get_parent().add_child(t)

## Tiro de Pederneira: mira curta com faixa no chao e bala que atravessa a linha toda.
func _tiro_de_pederneira(dir: Vector2) -> bool:
	if not _ready_cd("tiro_de_pederneira"):
		return false
	face(dir)
	_aim_hold = 0.6
	var dano := int(round(float(Personagem.param("tiro_de_pederneira", "dano", 45)) * st.mult_distancia))
	var crit: bool = Personagem.param("tiro_de_pederneira", "critico", false) == true or randf() < st.critico
	if crit:
		dano = int(dano * st.dano_critico)
	var t := Telegraph.new()
	t.shape = "line"
	t.dir = dir
	t.length = 520.0
	t.half_width = 9.0
	t.duration = float(Personagem.param("tiro_de_pederneira", "mira", 0.35))
	t.color = Color(1.0, 0.8, 0.35)
	t.on_fire = func():
		if not alive:
			return
		attack_anim = 0.25
		var p := _spawn_bullet(dir, dano, crit, 99, true, 1500.0, 0.4)
		p.width = 4.0
		p.length = 26.0
		Events.screen_shake.emit(5.0)
	add_child(t)
	return true

## Coronhada: golpe curto que empurra e interrompe quem esta preparando um golpe.
func _coronhada(dir: Vector2) -> bool:
	if not _ready_cd("coronhada"):
		return false
	face(dir)
	attack_anim = 0.2
	_aim_hold = 0.3
	var dano := int(round(float(Personagem.param("coronhada", "dano", 20)) * st.mult_corpo))
	var empurrao: float = float(Personagem.param("coronhada", "empurrao", 520.0)) * st.empurrao_corpo
	for a in Combat.actors_of(get_tree(), Combat.TEAM_INIMIGO):
		var to: Vector2 = a.global_position - global_position
		if to.length() <= 74.0 + a.hit_radius and absf(dir.angle_to(to)) <= 0.95:
			a.take_damage(dano, self, false, to.normalized() * empurrao)
			if a.has_method("interromper"):
				a.interromper()
	var cargas := int(Personagem.param("coronhada", "devolve_cargas", 0))
	if cargas > 0 and not reloading:
		ammo = mini(max_ammo, ammo + cargas)
		ammo_changed.emit()
	Fx.burst(get_parent(), global_position + dir * 40.0, Color(1.0, 0.9, 0.7), 34.0)
	Events.screen_shake.emit(3.0)
	return true

func _potion() -> void:
	if potions <= 0 or hp >= max_hp:
		return
	if not _ready_cd("pocao"):
		return
	potions -= 1
	heal(int(max_hp * 0.4 * st.cura_recebida))
	Events.toast.emit("Garrafada! (%d restantes)" % potions)

# --- dano, morte e volta ---------------------------------------------------------
## A Vitalidade reduz o dano recebido (defesa).
func take_damage(amount: int, source: Node = null, crit: bool = false, push: Vector2 = Vector2.ZERO) -> void:
	if amount > 0:
		amount = maxi(1, int(round(amount * (1.0 - st.get("defesa", 0.0)))))
	super.take_damage(amount, source, crit, push)

func _on_damaged(amount: int, _source: Node) -> void:
	Events.screen_shake.emit(minf(8.0, 2.0 + amount * 0.15))

func _on_died(_killer: Node) -> void:
	Events.toast.emit("Você caiu... levantando no último ponto seguro.")
	await get_tree().create_timer(2.2, false).timeout
	revive()

func revive() -> void:
	global_position = respawn_point
	hp = max_hp
	alive = true
	potions = maxi(potions, 2)
	collision_layer = Combat.LAYER_JOGADOR
	modulate.a = 1.0
	invulnerable = true
	await get_tree().create_timer(1.5, false).timeout
	invulnerable = false
