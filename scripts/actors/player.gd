class_name Player
extends Actor
## O jogador. O comum a todas as classes fica aqui: andar, Esquiva, Garrafada, vida,
## defesa, recargas por habilidade, morte e volta. O combate da classe (ataque basico,
## recurso, mecanica no R e as habilidades da arvore) fica no kit da classe
## (scripts/combat/kits/kit_<classe>.gd).
##
## Os numeros vem da ficha (autoload Personagem): atributos, nivel e habilidades
## aprendidas. As teclas seguem a barra da ficha: Espaco = posicionamento (Esquiva
## ou a variante da linha), Q/E/F = habilidades ativas, T = 4a tecla (nivel 10).
## Botao esquerdo = ataque basico, R = mecanica da classe, 1 Garrafada, G interage.
##
## Sprite: a folha anime do Codex da classe, assets/visuais/<classe>_c<cabelo>_r<roupa>_
## {livre,equipado}.png; "equipado" (arma a vista) em guarda, golpeando ou quando o
## kit pede (recarregando, carregando um golpe). Cabelo e traje ficam no mundo da
## campanha (WorldState.data.personagem); o resto da aparencia (conjunto em camadas,
## mascote) e do guarda-roupa (WorldState.aparencia()).

## Cabelo, traje ou classe mudaram (HUD, figurino e o save ouvem).
signal aparencia_alterada
signal ammo_changed
signal skill_used(id: String)
## A mecanica da classe foi bem feita (recarga perfeita, faixa azul do Diapasao...).
signal mecanica_praticada(tipo: String)

const BASE_SPEED := 175.0
const BARRA := ["esquiva", "hab_1", "hab_2", "hab_3", "hab_4"]
## Nome, recurso, ataque e descricao de cada escola (criacao, ajuda, ficha).
const CLASSES := preload("res://scripts/combat/escolas.gd").CLASSES
## A cena de estudo do cais guarda o figurino da Atiradora aqui (preferencia local).
const ARQUIVO_FIGURINO := "user://figurino.cfg"

var classe_id := "atirador"
var cabelo := 0
var roupa := 0
var retrato: Texture2D

var player_id := 1
var controls_enabled := true
var input_source := LocalInput.new()
var current_input := PlayerInput.new()

## Atributos derivados da ficha (Personagem.derivados()).
var st: Dictionary = {}
var kit: Kit
var _aim_hold := 0.0

## Recargas por habilidade: id -> [restante, total, cargas, cargas_max].
var cds := {}
var potions := 3
var _dash_t := 0.0
var _dash_dir := Vector2.ZERO
var _dash_speed := 0.0
var respawn_point := Vector2.ZERO
var light: PointLight2D
## Prefixo da folha anime: <classe>_c<cabelo>_r<roupa>
var prefixo_atlas := ""

func _ready() -> void:
	team = Combat.TEAM_JOGADOR
	classe_id = Personagem.data.get("classe", "atirador") if Personagem.data.get("criado", false) else "atirador"
	sprite_sheet = classe_id
	var preferencias := ConfigFile.new()
	if FileAccess.file_exists(ARQUIVO_FIGURINO) and preferencias.load(ARQUIVO_FIGURINO) == OK:
		cabelo = int(preferencias.get_value("figurino", "cabelo", 0)) & 1
		roupa = int(preferencias.get_value("figurino", "roupa", 0)) & 1
	prefixo_atlas = prefixo_da_figura(classe_id, cabelo, roupa)
	atlas = prefixo_atlas + "_livre"
	show_hp_bar = false
	atualizar_ficha()
	super._ready()
	_carregar_figurino()
	net_id = "player_%d" % player_id
	add_to_group("jogadores")
	respawn_point = global_position
	Personagem.mudou.connect(atualizar_ficha)
	Personagem.nivel_subiu.connect(_on_nivel_subiu)
	Events.actor_died.connect(_on_ator_morreu)

func _on_ator_morreu(ator: Node, killer: Node) -> void:
	if kit and killer == self and ator != self:
		kit.ao_matar(ator)

static func prefixo_da_figura(classe: String, c: int, r: int) -> String:
	return "%s_c%d_r%d" % [classe, clampi(c, 0, 1), clampi(r, 0, 1)]

## Entra no mundo com a classe e o figurino da campanha (zera recargas e estados).
func configurar_classe(id: String, novo_cabelo: int, nova_roupa: int) -> void:
	_dash_t = 0.0
	_aim_hold = 0.0
	_guarda_restante = 0.0
	attack_anim = 0.0
	sentado = false
	invulnerable = false
	estados.clear()
	cds.clear()
	cabelo = clampi(novo_cabelo, 0, 1)
	roupa = clampi(nova_roupa, 0, 1)
	atualizar_ficha()
	if kit:
		kit.recurso = kit.recurso_inicial()
		kit.configurar()
	hp = max_hp
	_carregar_figurino()

## Cabelo e traje (guarda-roupa da pausa e criacao).
func escolher_figurino(novo_cabelo: int, nova_roupa: int) -> void:
	cabelo = clampi(novo_cabelo, 0, 1)
	roupa = clampi(nova_roupa, 0, 1)
	_carregar_figurino()
	# A cena de estudo antiga compartilha o figurino da Atiradora; as campanhas
	# guardam o figurino no proprio save (main.gd ouve aparencia_alterada).
	if classe_id != "atirador" or WorldState.ensaio:
		return
	var preferencias := ConfigFile.new()
	preferencias.set_value("figurino", "cabelo", cabelo)
	preferencias.set_value("figurino", "roupa", roupa)
	if preferencias.save(ARQUIVO_FIGURINO) != OK:
		push_warning("Não foi possível salvar o figurino nesta sessão.")

func _carregar_figurino() -> void:
	prefixo_atlas = prefixo_da_figura(classe_id, cabelo, roupa)
	retrato = AnimeSprite.retrato(prefixo_atlas)
	if anime:
		usar_atlas(prefixo_atlas + ("_equipado" if _com_arma() else "_livre"))
	aparencia_alterada.emit()

## Le a ficha e ajusta vida, velocidade e o kit da classe (troca o kit se a classe mudou).
func atualizar_ficha() -> void:
	st = Personagem.derivados()
	var antes := max_hp
	max_hp = st.vida
	# passo de cada classe ("velocidade" em data/classe_<id>.json; o Codex calibrou 167 a 185)
	speed = float(Personagem.classe_atual().get("velocidade", BASE_SPEED)) * st.movimento
	if alive and is_inside_tree() and antes > 0 and max_hp != antes:
		# mantem a fracao de vida, arredondando para baixo: mudar atributos nunca cura
		# (nem tirando e devolvendo VIT); so subir de nivel enche a vida
		hp = clampi(int(floor(float(hp) * max_hp / antes)), 1, max_hp)
	hp = mini(hp, max_hp)
	display_name = Personagem.data.nome if Personagem.data.nome != "" else Personagem.titulo_classe()
	for id in cds:
		cds[id][3] = maxi(1, int(Personagem.param(id, "cargas", 1)))
	var classe: String = Personagem.data.get("classe", "atirador")
	if kit == null or kit.classe != classe:
		kit = Kit.para(classe)
		kit.montar(self)
		if kit.has_signal("municao_mudou"):
			kit.municao_mudou.connect(func(): ammo_changed.emit())
	elif kit.has_method("atualizar"):
		kit.atualizar()
	if classe != classe_id:
		classe_id = classe
		sprite_sheet = classe
		if is_inside_tree():
			_carregar_figurino()

func _com_arma() -> bool:
	return em_guarda() or attack_anim > 0.0

## Arma em punho no kit (recarregando, broquel erguido, retesando) tambem e pose de guarda.
func em_guarda() -> bool:
	return super.em_guarda() or (kit != null and kit.arma_em_punho())

func _update_anim(delta: float) -> void:
	if anime and prefixo_atlas != "":
		var folha := prefixo_atlas + ("_equipado" if _com_arma() else "_livre")
		if folha != atlas:
			usar_atlas(folha)
	super._update_anim(delta)

func _on_nivel_subiu(_nivel: int, _pa: int, _ph: int) -> void:
	atualizar_ficha()
	if alive:
		hp = max_hp
	Fx.tecnica(get_parent(), "prece", global_position + Vector2(0, -32), Vector2.UP, 78.0, Color(1.0, 0.85, 0.35))

func _physics_process(delta: float) -> void:
	_tick_cds(delta)
	_aim_hold = maxf(0.0, _aim_hold - delta)
	if not alive:
		return
	if controls_enabled and pode_agir():
		current_input = input_source.poll(get_parent())
	else:
		current_input = PlayerInput.new()
		input_source.clear_target()
	var inp := current_input
	# X senta e levanta; qualquer acao levanta
	if controls_enabled and inp.just("sentar"):
		sentado = not sentado
	if inp.fire or inp.move != Vector2.ZERO or inp.move_target != null or inp.just("esquiva") or inp.just("recarregar"):
		sentado = false
	if kit:
		kit.tick(delta, inp)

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
	if not pode_andar():
		move = Vector2.ZERO
	var v := speed * mult_velocidade() * (kit.mult_velocidade() if kit else 1.0)
	# isometrico: andar na diagonal da tela deve parecer andar "reto" no chao
	velocity = move * v * Vector2(1.0, 0.75 if absf(move.x) > 0.1 else 1.0)
	apply_knockback(delta)
	move_and_slide()

	var aim_dir := (inp.aim - global_position).normalized()
	if aim_dir == Vector2.ZERO:
		aim_dir = Vector2.from_angle(facing * PI / 4.0)
	if _aim_hold > 0.0:
		face(aim_dir)
	elif move != Vector2.ZERO:
		face(move)

	# acoes: Espaco e as teclas de habilidade seguem a barra da ficha
	if inp.fire and kit:
		kit.basico(aim_dir, inp)
	var dir_mov := move if move != Vector2.ZERO else aim_dir
	for acao in BARRA:
		if inp.just(acao):
			usar_habilidade(Personagem.habilidade_no_slot(acao), dir_mov, aim_dir, inp.aim, acao)
	if inp.just("pocao"):
		_potion()

## Dispara a habilidade pelo id. Devolve false se nao foi usada.
func usar_habilidade(id: String, dir_mov: Vector2, aim_dir: Vector2, alvo: Vector2, acao := "") -> bool:
	if id == "":
		return false
	if not pode_agir():
		return false
	sentado = false
	dir_mov = _direcao_valida(dir_mov)
	aim_dir = _direcao_valida(aim_dir)
	if id == "esquiva":
		return _dodge(dir_mov)
	if acao == "":
		acao = Personagem.slot_de(id)
	if kit and kit.usar(id, acao, dir_mov, aim_dir, alvo, current_input):
		return true
	if kit and Personagem.habilidade(id).get("implementada", false):
		return false  # tem codigo: so nao estava pronta (recarga, recurso)
	Events.toast.emit("%s ainda não funciona no protótipo." % Personagem.habilidade(id).get("nome", id))
	return false

func _direcao_valida(dir: Vector2) -> Vector2:
	return Vector2.RIGHT.rotated(facing * PI / 4.0) if dir.is_zero_approx() else dir.normalized()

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
	if id == "esquiva" or Personagem.habilidade(id).get("tipo", "") == "posicionamento":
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

## Rola o critico da ficha (chance e dano critico). Devolve [dano, critico].
func _rolar_critico(dano: int) -> Array:
	if randf() < st.critico:
		return [int(dano * st.dano_critico), true]
	return [dano, false]

# --- Esquiva (comum a todas as classes) ------------------------------------------------
## Espaco - Esquiva: passo rapido e invulneravel.
func _dodge(dir: Vector2) -> bool:
	if not pode_andar() or not _ready_cd("esquiva"):
		return false
	_dash(dir, float(Personagem.param("esquiva", "velocidade", 520.0)), float(Personagem.param("esquiva", "duracao", 0.22)))
	if kit:
		kit.ao_esquivar()
	return true

func _dash(dir: Vector2, spd: float, t: float, invulneravel := true) -> void:
	_dash_dir = dir.normalized() if dir != Vector2.ZERO else Vector2.from_angle(facing * PI / 4.0)
	_dash_speed = spd
	_dash_t = t
	invulnerable = invulneravel
	sentado = false
	face(_dash_dir)
	_afterimage()

func dashing() -> bool:
	return _dash_t > 0.0

func _afterimage() -> void:
	for i in 3:
		var g := copia_do_sprite()
		g.global_position = global_position
		g.modulate = Color(0.7, 0.84, 0.91, 0.38)
		get_parent().add_child(g)
		var tw := g.create_tween()
		tw.tween_interval(0.05 * i)
		tw.tween_property(g, "modulate:a", 0.0, 0.22)
		tw.tween_callback(g.queue_free)

func _potion() -> void:
	if potions <= 0 or hp >= max_hp:
		return
	if not _ready_cd("pocao"):
		return
	potions -= 1
	heal(int(max_hp * 0.4 * st.cura_recebida))
	Events.toast.emit("Garrafada! (%d restantes)" % potions)

# --- dano, morte e volta ---------------------------------------------------------
## O kit pode bloquear (broquel, guarda); depois a Vitalidade reduz o dano (defesa).
func take_damage(amount: int, source: Node = null, crit: bool = false, push: Vector2 = Vector2.ZERO, continuo := false) -> void:
	if not alive or invulnerable:
		return
	if amount > 0 and kit:
		amount = kit.ao_receber_dano(amount, source, continuo)
	if amount > 0:
		amount = maxi(1, int(round(amount * (1.0 - st.get("defesa", 0.0)))))
	super.take_damage(amount, source, crit, push, continuo)

func _on_damaged(amount: int, _source: Node) -> void:
	Events.screen_shake.emit(minf(8.0, 2.0 + amount * 0.15))

func _on_died(_killer: Node) -> void:
	if kit:
		kit.ao_cair()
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
	if kit:
		kit.recurso = kit.recurso_inicial()
		kit.ao_reviver()
	await get_tree().create_timer(1.5, false).timeout
	invulnerable = false
