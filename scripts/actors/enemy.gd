class_name Enemy
extends Actor
## Inimigos comuns: capanga (peixeira), capanga_rifle (distancia) e devedor (sombra do Cobrador).
## Todo golpe tem aviso no chao antes de acertar.

enum State { IDLE, CHASE, WINDUP, RECOVER }

@export var kind := "capanga"
@export var aggro_range := 420.0
@export var loot_table := "capanga"

var state := State.IDLE
var target: Actor = null
var _t := 0.0
var _cooldown := 0.0
var _tele: Telegraph = null
var _strafe := 1.0
var leash_point := Vector2.ZERO   # para onde volta se perder o alvo
var always_aggro := false         # ondas atacam direto
var _path := PackedVector2Array()
var _repath := 0.0
var xp_valor := 0                 # XP que cada jogador presente ganha (data/progressao.json)

const STATS := {
	"capanga": {"hp": 70, "speed": 125.0, "sheet": "capanga", "name": "Capanga dos Studart"},
	"capanga_rifle": {"hp": 55, "speed": 105.0, "sheet": "capanga_rifle", "name": "Atirador de aluguel"},
	"devedor": {"hp": 60, "speed": 150.0, "sheet": "devedor", "name": "Devedor"},
}

func _ready() -> void:
	var st: Dictionary = STATS.get(kind, STATS.capanga)
	max_hp = st.hp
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
	if kind == "devedor":
		sprite.modulate = Color(0.8, 0.6, 1.0)

func _physics_process(delta: float) -> void:
	if not alive:
		return
	if not Session.is_world_authority():
		return  # no coop o visitante so recebe posicoes
	_cooldown = maxf(0.0, _cooldown - delta)
	_t += delta
	if target == null or not is_instance_valid(target) or not target.alive:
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
			if _t > 0.45:
				state = State.CHASE
	apply_knockback(delta)
	move_and_slide()
	if velocity.length() > 5.0 and state == State.CHASE:
		face(velocity)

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
		# mantem distancia e circula
		if dist < 200.0:
			velocity = -dir * speed
		elif dist > 320.0:
			velocity = walk * speed
		else:
			velocity = dir.orthogonal() * _strafe * speed * 0.6
		if _cooldown <= 0.0 and dist < 420.0 and _has_los(target.global_position):
			_rifle_windup(dir)
	else:
		velocity = walk * speed
		if _cooldown <= 0.0 and Combat.iso_dist(target.global_position, global_position) < 64.0:
			_melee_windup(dir)

func _has_los(to: Vector2) -> bool:
	var q := PhysicsRayQueryParameters2D.create(global_position, to, Combat.LAYER_MUNDO)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()

func _melee_windup(dir: Vector2) -> void:
	state = State.WINDUP
	face(dir)
	var t := Telegraph.new()
	t.shape = "cone"
	t.dir = dir
	t.radius = 78.0
	t.half_angle = 0.75
	t.duration = 0.55 if kind == "capanga" else 0.45
	t.on_fire = func():
		if not alive:
			return
		attack_anim = 0.2
		velocity = dir * 260.0
		Combat.hit_cone(get_tree(), global_position, dir, 78.0, 0.75, Combat.TEAM_JOGADOR,
			14 if kind == "capanga" else 12, self, 180.0)
		_recover(1.2)
	_attach_tele(t)

func _rifle_windup(dir: Vector2) -> void:
	state = State.WINDUP
	face(dir)
	var t := Telegraph.new()
	t.shape = "line"
	t.dir = dir
	t.length = 460.0
	t.half_width = 6.0
	t.duration = 0.8
	t.on_fire = func():
		if not alive:
			return
		attack_anim = 0.2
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
	_attach_tele(t)

func _attach_tele(t: Telegraph) -> void:
	_tele = t
	t.position = Vector2.ZERO
	add_child(t)

## Coronhada e outros golpes de interrupcao: cancela o golpe que estava sendo preparado.
func interromper() -> void:
	if not alive or state != State.WINDUP:
		return
	if _tele and is_instance_valid(_tele):
		_tele.cancel()
	_tele = null
	_recover(1.0)

func _recover(cd: float) -> void:
	state = State.RECOVER
	_t = 0.0
	_cooldown = cd * randf_range(0.85, 1.2)

func _on_died(killer: Node) -> void:
	if _tele and is_instance_valid(_tele):
		_tele.cancel()
	Loot.drop(get_parent(), global_position, loot_table)
	super._on_died(killer)
