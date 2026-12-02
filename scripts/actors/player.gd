class_name Player
extends Actor
## Jogador das cinco escolas de Fortaleza. A seleção de classe determina o kit,
## o recurso de combate e os dois atlas do figurino atual.

signal aparencia_alterada

const CLASSES := preload("res://scripts/combat/escolas.gd").CLASSES
const ENERGIA_MAXIMA := 100.0
var classe_id := "atirador"
var energia_classe := ENERGIA_MAXIMA
var _tempo_escudo := 0.0

const ARQUIVO_FIGURINO := "user://figurino.cfg"
var cabelo := 0
var roupa := 0
var retrato: Texture2D
var _livre: Texture2D
var _equipado: Texture2D

signal ammo_changed
signal skill_used(slot: String)

const MAX_AMMO := 6
const FIRE_DELAY := 0.24
const RELOAD_TIME := 1.3
const PERFECT_FROM := 0.45
const PERFECT_TO := 0.68

var player_id := 1
var controls_enabled := true
var input_source := LocalInput.new()
var current_input := PlayerInput.new()

var ammo := MAX_AMMO
var reloading := false
var reload_t := 0.0
var reload_tried := false
var empowered := 0  # tiros reforcados restantes
var _fire_cd := 0.0
var _aim_hold := 0.0

## Recargas e cargas disponíveis, por ID de habilidade.
var cds := {}
var st: Dictionary = {}
var fire_delay := FIRE_DELAY
var reload_time := RELOAD_TIME
var perfect_from := PERFECT_FROM
var perfect_to := PERFECT_TO
var max_ammo := MAX_AMMO
const TECNICAS_ATIRADOR := ["tiro_de_rolamento", "leque_de_chumbo", "cartucho_de_lume"]

var potions := 3
var _dash_t := 0.0
var _dash_dir := Vector2.ZERO
var _dash_speed := 0.0
var respawn_point := Vector2.ZERO
var light: PointLight2D

func _ready() -> void:
	team = Combat.TEAM_JOGADOR
	sprite_sheet = "atirador"
	max_hp = CLASSES[classe_id].vida
	speed = CLASSES[classe_id].velocidade
	show_hp_bar = false
	display_name = CLASSES[classe_id].nome
	super._ready()
	var preferencias := ConfigFile.new()
	if FileAccess.file_exists(ARQUIVO_FIGURINO) and preferencias.load(ARQUIVO_FIGURINO) == OK:
		cabelo = int(preferencias.get_value("figurino", "cabelo", 0)) & 1
		roupa = int(preferencias.get_value("figurino", "roupa", 0)) & 1
	_carregar_figurino()
	net_id = "player_%d" % player_id
	add_to_group("jogadores")
	respawn_point = global_position
	Personagem.mudou.connect(atualizar_ficha)
	Personagem.nivel_subiu.connect(_on_nivel_subiu)
	atualizar_ficha()

func configurar_classe(id: String, novo_cabelo: int, nova_roupa: int) -> void:
	classe_id = id if CLASSES.has(id) else "atirador"
	sprite_sheet = classe_id
	empowered = 0
	reloading = false
	reload_t = 0.0
	_tempo_escudo = 0.0
	_dash_t = 0.0
	_fire_cd = 0.0
	_aim_hold = 0.0
	_guarda_restante = 0.0
	attack_anim = 0.0
	sentado = false
	cds.clear()
	atualizar_ficha()
	hp = max_hp
	ammo = max_ammo
	energia_classe = energia_maxima()
	cabelo = clampi(novo_cabelo, 0, 1)
	roupa = clampi(nova_roupa, 0, 1)
	_carregar_figurino()

func atualizar_ficha() -> void:
	st = Personagem.derivados()
	var antes := max_hp
	max_hp = st.vida
	speed = CLASSES[classe_id].velocidade * st.movimento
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

func energia_maxima() -> float:
	return ENERGIA_MAXIMA * float(st.get("recurso_mult", 1.0))

func _on_nivel_subiu(_nivel: int, _pa: int, _ph: int) -> void:
	atualizar_ficha()
	if alive:
		hp = max_hp
	Fx.tecnica(get_parent(), &"prece", global_position + Vector2(0, -32), Vector2.UP, 78.0)

func escolher_figurino(novo_cabelo: int, nova_roupa: int) -> void:
	cabelo = clampi(novo_cabelo, 0, 1)
	roupa = clampi(nova_roupa, 0, 1)
	_carregar_figurino()
	# A cena de estudo antiga compartilha o figurino da Atiradora. A demo guarda
	# as escolhas das demais classes no save do respectivo personagem.
	if classe_id != "atirador" or WorldState.ensaio:
		return
	var preferencias := ConfigFile.new()
	preferencias.set_value("figurino", "cabelo", cabelo)
	preferencias.set_value("figurino", "roupa", roupa)
	if preferencias.save(ARQUIVO_FIGURINO) != OK:
		push_warning("Não foi possível salvar o figurino nesta sessão.")

func _carregar_figurino() -> void:
	var prefixo := "res://assets/visuais/%s_c%d_r%d" % [classe_id, cabelo, roupa]
	_livre = carregar_textura(prefixo + "_livre.png")
	_equipado = carregar_textura(prefixo + "_equipado.png")
	retrato = carregar_textura(prefixo + "_rosto.png")
	if retrato == null:
		var quadro := AtlasTexture.new()
		quadro.atlas = _livre
		quadro.region = Rect2(32, 128 + 8, 64, 64)
		retrato = quadro
	_atualizar_equipamento()
	aparencia_alterada.emit()

func _atualizar_equipamento() -> void:
	usar_atlas(_equipado if em_guarda() or attack_anim > 0.0 else _livre)

func em_guarda() -> bool:
	return reloading or _tempo_escudo > 0.0 or super.em_guarda()

func _update_anim(delta: float) -> void:
	_atualizar_equipamento()
	super._update_anim(delta)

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
	if controls_enabled and Input.is_action_just_pressed("sentar"):
		sentado = not sentado
	if inp.fire or inp.move != Vector2.ZERO or inp.move_target != null or inp.just("esquiva") or inp.just("recarregar"):
		sentado = false
	_tempo_escudo = maxf(0.0, _tempo_escudo - delta)
	if classe_id == "atirador":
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

	_recuperar_recurso(delta, move)
	# acoes
	if inp.fire:
		_try_fire(aim_dir)
	var dir_mov := move if move != Vector2.ZERO else aim_dir
	for acao in ["esquiva", "hab_1", "hab_2", "hab_3", "hab_4"]:
		if inp.just(acao):
			sentado = false
			usar_habilidade(habilidade_no_slot(acao), dir_mov, aim_dir, inp.aim)
	if inp.just("pocao"):
		_potion()

func habilidade_no_slot(acao: String) -> String:
	if WorldState.ensaio and classe_id == "atirador":
		match acao:
			"esquiva": return "esquiva"
			"hab_1": return TECNICAS_ATIRADOR[0]
			"hab_2": return TECNICAS_ATIRADOR[1]
			"hab_3": return TECNICAS_ATIRADOR[2]
	return Personagem.habilidade_no_slot(acao)

func indice_arte(id: String) -> int:
	var tecnicas: Array = TECNICAS_ATIRADOR if classe_id == "atirador" else CLASSES[classe_id].acoes
	var i := tecnicas.find(id)
	return CLASSES[classe_id].icone + i if i >= 0 else -1

func usar_habilidade(id: String, dir_mov: Vector2, aim_dir: Vector2, alvo: Vector2) -> bool:
	dir_mov = _direcao_valida(dir_mov)
	aim_dir = _direcao_valida(aim_dir)
	if classe_id != "atirador":
		var i: int = CLASSES[classe_id].acoes.find(id)
		if i >= 0:
			return _usar_habilidade(i, aim_dir, alvo)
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

func _ready_cd(id: String) -> bool:
	if id != "pocao" and Personagem.grau(id) <= 0 and not (WorldState.ensaio and classe_id == "atirador" and id in TECNICAS_ATIRADOR):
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

func estado_recarga(id: String) -> Dictionary:
	var c := _cd(id)
	return {"restante": c[0], "total": c[1], "cargas": c[2], "cargas_max": c[3], "pronta": c[2] > 0}

func _aliviar_recargas(segundos: float) -> void:
	for id in cds:
		if id != "pocao" and cds[id][0] > 0.0:
			cds[id][0] = maxf(0.0, cds[id][0] - segundos)

func _try_fire(dir: Vector2) -> void:
	dir = _direcao_valida(dir)
	if classe_id != "atirador":
		_ataque_da_escola(dir)
		return
	if reloading or _fire_cd > 0.0:
		return
	if ammo <= 0:
		_start_reload()
		return
	_fire_cd = fire_delay
	ammo -= 1
	_aim_hold = 0.5
	animar_ataque(0.2)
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

func _rolar_critico(dano: int) -> Array:
	if randf() < st.critico:
		return [int(dano * st.dano_critico), true]
	return [dano, false]

func _spawn_bullet(dir: Vector2, dmg: int, crit: bool, pierce: int, gold: bool, spd := 900.0, life := 0.55, estilo := "tiro") -> Projectile:
	var p := Projectile.new()
	p.style = estilo
	p.team = team
	p.damage = dmg
	p.crit = crit
	p.pierce = pierce
	p.shooter = self
	p.velocity = dir * spd
	p.lifetime = life
	p.color = Color(1.0, 0.75, 0.2) if gold else Color(1.0, 0.92, 0.65)
	if estilo != "tiro":
		p.color = CLASSES[classe_id].cor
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

func _dodge(dir: Vector2) -> bool:
	if not _ready_cd("esquiva"):
		return false
	if classe_id == "espadachim":
		energia_classe = maxf(0.0, energia_classe - 8.0)
	_dash(_direcao_valida(dir), float(Personagem.param("esquiva", "velocidade", 520.0)), float(Personagem.param("esquiva", "duracao", 0.22)))
	return true

func _dash(dir: Vector2, spd: float, t: float) -> void:
	_dash_dir = dir.normalized()
	_dash_speed = spd
	_dash_t = t
	invulnerable = true
	face(dir)
	_afterimage()

func _afterimage() -> void:
	# Amostras da posição e do quadro efetivamente atingidos durante o rolamento.
	for i in 3:
		if i > 0:
			await get_tree().create_timer(0.05, false).timeout
		if not alive or not is_inside_tree():
			return
		var fonte := sprite_exibido()
		var eco: Node2D
		if fonte == sprite:
			var copia := Sprite2D.new()
			copia.texture = fonte.texture
			copia.hframes = fonte.hframes
			copia.vframes = fonte.vframes
			copia.frame = fonte.frame
			copia.centered = fonte.centered
			copia.offset = fonte.offset
			eco = copia
		else:
			var camadas := LayeredSprite.new()
			camadas.set_look(look)
			camadas.frame = _camadas.frame
			eco = camadas
		eco.scale = fonte.scale
		eco.position = position
		eco.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		eco.modulate = Color(0.7, 0.84, 0.91, 0.34)
		get_parent().add_child(eco)
		var tw := eco.create_tween()
		tw.tween_property(eco, "modulate:a", 0.0, 0.18)
		tw.tween_callback(eco.queue_free)

func _rolling_shot(dir: Vector2) -> bool:
	if not _ready_cd("tiro_de_rolamento"):
		return false
	Fx.preparar(self, &"rolamento", global_position + Vector2(0, -11), dir, 64, 0.12)
	_dash(_direcao_valida(dir), 420.0, 0.2)
	_rolling_fire(dir)
	return true

func _rolling_fire(dir: Vector2) -> void:
	await get_tree().create_timer(0.12, false).timeout
	if not alive:
		return
	Fx.tecnica(get_parent(), &"rolamento", global_position - dir * 22 + Vector2(0, -12), dir, 95)
	var dano := int(round(float(Personagem.param("tiro_de_rolamento", "dano", 26)) * st.mult_distancia))
	var alvos := Combat.nearest(get_tree(), global_position, Combat.TEAM_INIMIGO, 340.0, int(Personagem.param("tiro_de_rolamento", "alvos", 3)))
	for a in alvos:
		var c := _rolar_critico(dano)
		_spawn_bullet((a.global_position - global_position).normalized(), c[0], c[1], 0, true)
	if alvos.is_empty():
		var c := _rolar_critico(dano)
		_spawn_bullet(dir.normalized(), c[0], c[1], 0, true)
	animar_ataque(0.2)

func _buckshot(dir: Vector2) -> bool:
	if not _ready_cd("leque_de_chumbo"):
		return false
	face(dir)
	animar_ataque(0.29)
	_aim_hold = 0.4
	Fx.preparar(self, &"leque", global_position + dir * 17 + Vector2(0, -26), dir, 50, 0.07)
	_soltar_leque(dir)
	return true

func _soltar_leque(dir: Vector2) -> void:
	await get_tree().create_timer(0.07, false).timeout
	if not alive:
		return
	Fx.tecnica(get_parent(), &"leque", global_position + dir * 64 + Vector2(0, -26), dir, 118)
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

func _lume_cartridge(target: Vector2) -> bool:
	if not _ready_cd("cartucho_de_lume"):
		return false
	var to := target - global_position
	if to.length() > 330.0:
		to = to.normalized() * 330.0
	var pos := global_position + to
	face(to)
	animar_ataque(0.25)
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
		Fx.tecnica(get_parent(), &"cartucho", pos + Vector2(0, -33), Vector2.RIGHT, raio * 1.72)
	get_parent().add_child(t)
	Fx.preparar(t, &"cartucho", pos, Vector2.RIGHT, raio * 0.68, atraso)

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
		animar_ataque(0.25)
		var p := _spawn_bullet(dir, dano, crit, 99, true, 1500.0, 0.4)
		p.width = 4.0
		p.length = 26.0
		Events.screen_shake.emit(5.0)
	add_child(t)
	return true

func _coronhada(dir: Vector2) -> bool:
	if not _ready_cd("coronhada"):
		return false
	face(dir)
	animar_ataque(0.2)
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
	Fx.tecnica(get_parent(), &"estocada", global_position + dir * 40.0 + Vector2(0, -22), dir, 55.0)
	Events.screen_shake.emit(3.0)
	return true

func _direcao_valida(dir: Vector2) -> Vector2:
	return Vector2.RIGHT.rotated(facing * PI / 4.0) if dir.is_zero_approx() else dir.normalized()

func _recuperar_recurso(delta: float, movimento: Vector2) -> void:
	var taxa := 0.0
	match classe_id:
		"mago":
			taxa = 9.0
		"acolito":
			taxa = 11.0
		"arqueiro":
			if movimento.is_zero_approx():
				taxa = 17.0
	energia_classe = minf(energia_maxima(), energia_classe + delta * taxa)

func _poder_escola(dano: int) -> int:
	var chave := "mult_lume"
	if classe_id == "espadachim":
		chave = "mult_corpo"
	elif classe_id == "arqueiro":
		chave = "mult_distancia"
	return roundi(dano * float(st.get(chave, 1.0)))

func _ataque_da_escola(dir: Vector2) -> void:
	if _fire_cd > 0.0 or (classe_id == "mago" and energia_classe < 4.0):
		return
	_fire_cd = CLASSES[classe_id].cadencia / st.cadencia
	_aim_hold = 0.32
	face(dir)
	animar_ataque(minf(_fire_cd, 0.30))
	match classe_id:
		"espadachim":
			var alvos := Combat.hit_cone(get_tree(), global_position, dir, 83.0, 0.90,
					Combat.TEAM_INIMIGO, _poder_escola(28), self, 100.0)
			if alvos > 0:
				energia_classe = minf(energia_maxima(), energia_classe + 14.0)
			Fx.tecnica(get_parent(), &"corte", global_position + dir * 41 + Vector2(0, -23), dir, 82)
		"mago":
			energia_classe -= 4.0
			_spawn_bullet(dir, _poder_escola(27), false, 0, false, 585.0, 0.82, "lume")
		"arqueiro":
			_spawn_bullet(dir, _poder_escola(22), false, 0, false, 840.0, 0.62, "flecha")
		"acolito":
			_spawn_bullet(dir, _poder_escola(19), false, 0, false, 565.0, 0.72, "graca")

func _usar_habilidade(indice: int, dir: Vector2, alvo: Vector2) -> bool:
	dir = _direcao_valida(dir)
	if indice < 0 or indice >= 3:
		return false
	if classe_id == "atirador":
		return usar_habilidade(TECNICAS_ATIRADOR[indice], dir, dir, alvo)
	var escola: Dictionary = CLASSES[classe_id]
	var custo: float = escola.custos[indice]
	if energia_classe < custo:
		Events.toast.emit("%s insuficiente" % escola.recurso)
		return false
	if not _ready_cd(escola.acoes[indice]):
		return false
	energia_classe -= custo
	face(dir)
	_aim_hold = 0.42
	animar_ataque(0.38)
	var acao := StringName(escola.acoes[indice])
	# Guarda e cura respondem ao botão. Nos golpes, o contato coincide com a
	# saída do quadro de preparo do corpo e com o primeiro desenho de impacto.
	if acao == &"guarda":
		_tempo_escudo = 2.2
	elif acao == &"prece":
		_curar_grupo(global_position, 140.0, 45)
	var mao := global_position + dir * 17.0 + Vector2(0,-26)
	Fx.preparar(self, acao, mao, dir, 58, 0.09)
	_soltar_tecnica(acao, dir, alvo)
	return true

func _soltar_tecnica(acao: StringName, dir: Vector2, alvo: Vector2) -> void:
	await get_tree().create_timer(0.09, false).timeout
	if not alive:
		return
	match acao:
		&"estocada":
			Combat.hit_line(get_tree(), global_position, dir, 142.0, 16.0, Combat.TEAM_INIMIGO, _poder_escola(43), self, 95.0)
			Fx.tecnica(get_parent(), acao, global_position + dir * 76 + Vector2(0, -23), dir, 151)
		&"guarda":
			Fx.tecnica(self, acao, global_position + dir * 15 + Vector2(0,-28), dir, 91)
		&"corte":
			_pulso(acao, global_position, 112.0, 58, 150.0)
		&"feixe":
			Combat.hit_line(get_tree(), global_position, dir, 390.0, 23.0, Combat.TEAM_INIMIGO, _poder_escola(41), self)
			Fx.tecnica(get_parent(), acao, global_position + dir * 201 + Vector2(0, -24), dir, 416)
		&"onda":
			_pulso(acao, global_position, 148.0, 31, 350.0)
		&"ignicao":
			_marcar_area(acao, alvo, 94.0, 69, 0.52)
		&"perfurante":
			_spawn_bullet(dir, _poder_escola(43), false, 3, false, 970.0, 0.64, "flecha")
			Fx.tecnica(get_parent(), acao, global_position + dir * 64 + Vector2(0, -26), dir, 104)
		&"triplo":
			for angulo: float in [-0.22, 0.0, 0.22]:
				_spawn_bullet(dir.rotated(angulo), _poder_escola(24), false, 0, false, 830.0, 0.58, "flecha")
			Fx.tecnica(get_parent(), acao, global_position + dir * 58 + Vector2(0, -26), dir, 102)
		&"chuva":
			_marcar_area(acao, alvo, 98.0, 55, 0.36)
		&"prece":
			Fx.tecnica(self, acao, global_position + Vector2(0, -36), dir, 88)
		&"repulsao":
			_pulso(acao, global_position, 118.0, 33, 370.0)
		&"circulo":
			_marcar_area(acao, alvo, 110.0, 45, 0.32, 28)

func _pulso(acao: StringName, centro: Vector2, raio: float, dano: int, empurrao: float) -> void:
	Combat.hit_circle(get_tree(), centro, raio, Combat.TEAM_INIMIGO, _poder_escola(dano), self, empurrao)
	var altura := -12.0 if acao in [&"corte", &"onda", &"repulsao"] else -raio * 0.33
	if acao == &"repulsao":
		for i in 4:
			var direcao := Vector2.from_angle(i * PI / 2)
			var meio := centro + direcao * Vector2(0.50, 0.30) * raio + Vector2(0, altura)
			Fx.tecnica(get_parent(), acao, meio, direcao, raio)
	else:
		Fx.tecnica(get_parent(), acao, centro + Vector2(0, altura), Vector2.RIGHT, raio * 2.0)

func _curar_grupo(centro: Vector2, raio: float, pontos: int) -> void:
	for aliado: Actor in Combat.actors_of(get_tree(), team):
		if Combat.iso_dist(aliado.global_position, centro) <= raio + aliado.hit_radius:
			aliado.heal(_poder_escola(pontos))

func _marcar_area(acao: StringName, alvo: Vector2, raio: float, dano: int, atraso: float, cura := 0) -> void:
	var centro := global_position + (alvo - global_position).limit_length(360.0)
	var aviso := Telegraph.new()
	aviso.position = centro
	aviso.radius = raio
	aviso.color = CLASSES[classe_id].cor
	aviso.duration = atraso
	aviso.on_fire = func():
		_pulso(acao, centro, raio, dano, 90.0)
		if cura > 0:
			_curar_grupo(centro, raio, cura)
	get_parent().add_child(aviso)
	Fx.preparar(aviso, acao, centro, Vector2.RIGHT, raio, atraso)

func take_damage(amount: int, source: Node = null, crit: bool = false, push: Vector2 = Vector2.ZERO) -> void:
	if amount > 0:
		amount = maxi(1, roundi(amount * (1.0 - float(st.get("defesa", 0.0)))))
	if _tempo_escudo > 0.0:
		amount = ceili(amount * 0.35)
		push *= 0.25
	super.take_damage(amount, source, crit, push)

func _potion() -> void:
	if potions <= 0 or hp >= max_hp:
		return
	if not _ready_cd("pocao"):
		return
	potions -= 1
	heal(int(max_hp * 0.4 * st.cura_recebida))
	Events.toast.emit("Garrafada! (%d restantes)" % potions)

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
