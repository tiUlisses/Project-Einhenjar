class_name Enemy
extends Actor
## Guarda dos Studart, fuligem viva, autômato de caldeira e sombras do Cobrador.
## Todo golpe tem aviso no chao antes de acertar.

enum State { IDLE, CHASE, WINDUP, RECOVER }

@export var kind := "capanga"
@export var aggro_range := 420.0
@export var loot_table := "capanga"

var state := State.IDLE
var target: Actor = null
var _t := 0.0
var _cooldown := 0.0
var _recovery_time := 0.45
var _tele: Telegraph = null
var _strafe := 1.0
var leash_point := Vector2.ZERO   # para onde volta se perder o alvo
var always_aggro := false         # ondas atacam direto
var _path := PackedVector2Array()
var _repath := 0.0
var _virar := 0.0   # espera para o atirador de aluguel trocar o lado da volta
var xp_valor := 0
## Nivel para o qual os numeros de STATS foram feitos. `nivel` (do Actor) 0 = nasce nele.
var nivel_base := 1

## "nivel" = nivel base (os numeros foram feitos para ele). Quem nasce em outro nivel (spawn
## com `nivel` definido antes do _ready) escala vida e dano por Status.escala_inimigo.
## "tipo_dano" diz a defesa do jogador que vale; "familias", os cordeis que pegam.
const STATS := {
	"capanga": {"hp": 70, "speed": 125.0, "sheet": "capanga", "name": "Capanga dos Studart", "nivel": 2, "familias": ["gente"]},
	"capanga_rifle": {"hp": 55, "speed": 105.0, "sheet": "capanga_rifle", "name": "Atirador de aluguel", "nivel": 3, "familias": ["gente"]},
	"fuliginoso": {"hp": 45, "speed": 147.0, "sheet": "fuliginoso", "name": "Fuliginoso", "nivel": 2, "tipo_dano": "lume", "familias": ["fuligem"]},
	"automato_de_lume": {"hp": 190, "speed": 82.0, "sheet": "automato_de_lume", "name": "Autômato de Lume", "nivel": 4, "tipo_dano": "lume", "familias": ["maquina"], "armadura": 0},
	"devedor": {"hp": 60, "speed": 150.0, "sheet": "devedor", "name": "Devedor", "nivel": 3, "familias": ["assombracao"]},
}

# As duas faixas usam o mesmo teste de acerto e mantêm ritmos de leitura próprios.
const GOLPES_EM_LINHA := {
	"automato_de_lume": {
		"efeito": "automato_lume", "cor": Color("#dfa956"), "entrada": 210.0, "alcance": 244.0,
		"meia_largura": 24.0, "preparo": 1.15, "impacto": 0.54, "pausa": 0.92,
		"recarga": 3.2, "dano": 24, "empurrao": 190.0, "tamanho_aviso": 105.0,
	},
	"devedor": {
		"efeito": "devedor", "cor": Color("#b28bcf"), "entrada": 112.0, "alcance": 124.0,
		"meia_largura": 13.0, "preparo": 0.66, "impacto": 0.32, "pausa": 0.5,
		"recarga": 1.65, "dano": 12, "empurrao": 95.0, "tamanho_aviso": 72.0,
	},
}

func _ready() -> void:
	var st: Dictionary = STATS.get(kind, STATS.capanga)
	nivel_base = int(st.get("nivel", 1))
	if nivel <= 1:
		nivel = nivel_base
	var escala := Status.escala_inimigo(nivel, nivel_base)
	mult_dano = float(escala.dano)
	tipo_dano = String(st.get("tipo_dano", "fisico"))
	familias = st.get("familias", []).duplicate()
	armadura = float(st.get("armadura", 0.0))
	max_hp = int(round(float(st.hp) * float(escala.vida)))
	speed = st.speed * randf_range(0.92, 1.08)
	sprite_sheet = st.sheet
	display_name = st.name
	team = Combat.TEAM_INIMIGO
	xp_valor = Personagem.xp_do_inimigo(kind)
	super._ready()
	add_to_group("inimigos")
	leash_point = global_position
	_strafe = 1.0 if randf() < 0.5 else -1.0
	_cooldown = randf_range(0.3, 1.0)

func em_guarda() -> bool:
	return state == State.WINDUP or super.em_guarda()

func _physics_process(delta: float) -> void:
	if not alive:
		return
	if not Session.is_world_authority():
		return  # no coop o visitante so recebe posicoes
	_cooldown = maxf(0.0, _cooldown - delta)
	_t += delta
	if not pode_agir():
		# atordoado ou derrubado: fica onde esta (so o empurrao move)
		velocity = Vector2.ZERO
		apply_knockback(delta)
		move_and_slide()
		return
	var provocador := Estados.alvo_provocado(self)
	if provocador:
		target = provocador
	elif target == null or not is_instance_valid(target) or not target.alive:
		target = _find_target()
	match state:
		State.IDLE:
			velocity = (leash_point - global_position).limit_length(1.0) * speed * 0.5 \
				if global_position.distance_to(leash_point) > 20.0 else Vector2.ZERO
			if target:
				state = State.CHASE
		State.CHASE:
			if target == null:
				state = State.IDLE
			else:
				_chase(delta)
		State.WINDUP:
			velocity = Vector2.ZERO
		State.RECOVER:
			velocity = velocity.lerp(Vector2.ZERO, delta * 8.0)
			if _t >= _recovery_time:
				state = State.CHASE
	if not pode_andar():
		velocity = Vector2.ZERO
	velocity *= mult_velocidade()
	apply_knockback(delta)
	move_and_slide()
	if state == State.IDLE or state == State.CHASE:
		face(get_position_delta())

func _find_target() -> Actor:
	var range_ := INF if always_aggro else aggro_range
	var list := Combat.nearest(get_tree(), global_position, Combat.TEAM_JOGADOR, range_, 1)
	return list[0] if list.size() > 0 else null

## Direcao de movimento ate um ponto, contornando obstaculos pelo A* do mapa.
func _steer(goal: Vector2, delta: float) -> Vector2:
	_repath -= delta
	if _repath <= 0.0 and Level.current:
		_repath = 0.4 + randf() * 0.2
		_path = Level.current.find_path(global_position, goal)
	while _path.size() > 1 and global_position.distance_to(_path[0]) < 20.0:
		_path.remove_at(0)
	if _path.size() > 1:
		return (_path[0] - global_position).normalized()
	return (goal - global_position).normalized()

func _chase(delta: float) -> void:
	var to := target.global_position - global_position
	var dist := to.length()
	var dir := to.normalized()
	var walk := _steer(target.global_position, delta)
	if kind == "capanga_rifle":
		# mantem distancia e circula; sem linha de tiro (caixote, parede) vai pelo caminho
		# ate ter, e quando a volta encosta em algo troca de lado (antes ficava parado
		# atras do caixote, sem atirar e sem levar tiro)
		_virar = maxf(0.0, _virar - delta)
		var visada := _has_los(target.global_position)
		if dist < 200.0 and visada:
			velocity = -dir * speed
		elif dist > 320.0 or not visada:
			velocity = walk * speed
		else:
			if get_slide_collision_count() > 0 and _virar <= 0.0:
				_strafe = -_strafe
				_virar = 0.8
			velocity = dir.orthogonal() * _strafe * speed * 0.6
		if _cooldown <= 0.0 and dist < 420.0 and visada:
			_rifle_windup(dir)
	else:
		velocity = walk * speed
		if _cooldown > 0.0:
			return
		if GOLPES_EM_LINHA.has(kind):
			var golpe: Dictionary = GOLPES_EM_LINHA[kind]
			if dist < golpe.entrada and _has_los(target.global_position):
				_line_windup(dir, golpe)
		elif Combat.iso_dist(target.global_position, global_position) < 64.0:
			_melee_windup(dir)

func _has_los(to: Vector2) -> bool:
	var q := PhysicsRayQueryParameters2D.create(global_position, to, Combat.LAYER_MUNDO)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()

func _melee_windup(dir: Vector2) -> void:
	var fuligem := kind == "fuliginoso"
	var t := Telegraph.new()
	t.shape = "cone"
	t.dir = dir
	t.radius = 65.0 if fuligem else 78.0
	t.half_angle = 1.15 if fuligem else 0.75
	t.duration = 0.58 if fuligem else 0.55
	if fuligem:
		t.color = Color("#57b9d0")
	t.on_fire = func():
		if not alive or _errou():
			_recover(1.2)
			return
		animar_ataque(0.28)
		velocity = dir * (115.0 if fuligem else 205.0)
		Fx.tecnica(get_parent(), _efeito_golpe(), global_position + dir * 30.0 + Vector2(0, -16), dir, 94.0)
		Combat.hit_cone(get_tree(), global_position, dir, t.radius, t.half_angle,
			Combat.TEAM_JOGADOR, 10 if fuligem else 14, self, 130.0)
		_recover(1.5 if fuligem else 1.2)
	_attach_tele(t, _efeito_golpe(), 80.0)

func _line_windup(dir: Vector2, golpe: Dictionary) -> void:
	var t := Telegraph.new()
	t.shape = "line"
	t.dir = dir
	t.length = golpe.alcance
	t.half_width = golpe.meia_largura
	t.duration = golpe.preparo
	t.color = golpe.cor
	var ray := PhysicsRayQueryParameters2D.create(global_position, global_position + dir * t.length, Combat.LAYER_MUNDO)
	var parede := get_world_2d().direct_space_state.intersect_ray(ray)
	if not parede.is_empty():
		t.length = global_position.distance_to(parede.position)
	t.on_fire = func():
		if not alive or _errou():
			_recover(golpe.recarga, golpe.pausa)
			return
		animar_ataque(golpe.impacto)
		var meio := global_position + dir * t.length * 0.5
		Fx.tecnica(get_parent(), golpe.efeito, meio + Vector2(0, -14), dir, t.length)
		Combat.hit_line(get_tree(), global_position, dir, t.length, t.half_width,
			Combat.TEAM_JOGADOR, golpe.dano, self, golpe.empurrao)
		_recover(golpe.recarga, golpe.pausa)
	_attach_tele(t, golpe.efeito, golpe.tamanho_aviso)

func _rifle_windup(dir: Vector2) -> void:
	var t := Telegraph.new()
	t.shape = "line"
	t.dir = dir
	t.length = 460.0
	t.half_width = 6.0
	t.duration = 0.8
	t.on_fire = func():
		if not alive or _errou():
			_recover(1.9)
			return
		animar_ataque(0.28)
		Fx.tecnica(get_parent(), "capanga_rifle", global_position + dir * 22.0 + Vector2(0, -26), dir, 92.0)
		var p := Projectile.new()
		p.team = team
		p.damage = 16
		p.shooter = self
		p.velocity = dir * 700.0
		p.lifetime = 0.7
		p.color = Color(1.0, 0.45, 0.3)
		p.position = global_position + dir * 16.0
		p.height = 26.0
		get_parent().add_child(p)
		_recover(1.9)
	_attach_tele(t, "capanga_rifle", 72.0)

## Cego: o proximo golpe sai torto (e gasta o estado).
func _errou() -> bool:
	if tem_estado("cego"):
		remover_estado("cego")
		Fx.texto(get_parent(), global_position + Vector2(0, -altura() - 8), "Errou", Color(0.8, 0.8, 0.85), 12)
		return true
	return false

## Efeito do golpe corpo a corpo: o do proprio tipo, se o Codex ja desenhou.
func _efeito_golpe() -> String:
	return kind if EfeitoAnime.tem(kind) else "capanga"

func _attach_tele(t: Telegraph, efeito := "", tamanho := 80.0) -> void:
	state = State.WINDUP
	velocity = Vector2.ZERO
	face(t.dir)
	_tele = t
	t.position = Vector2.ZERO
	add_child(t)
	if efeito != "":
		Fx.preparar(t, efeito, global_position + Vector2(0, -24), t.dir, tamanho, t.duration)

## Coronhada e outros golpes de interrupcao: cancela o golpe que estava sendo preparado.
func interromper() -> void:
	if not alive or state != State.WINDUP:
		return
	if _tele and is_instance_valid(_tele):
		_tele.cancel()
	_tele = null
	_recover(1.0)

func _recover(cd: float, pausa := 0.45) -> void:
	_recovery_time = pausa
	state = State.RECOVER
	_t = 0.0
	_cooldown = cd * randf_range(0.85, 1.2)

func _on_died(killer: Node) -> void:
	if _tele and is_instance_valid(_tele):
		_tele.cancel()
	Loot.drop(get_parent(), global_position, loot_table)
	super._on_died(killer)
