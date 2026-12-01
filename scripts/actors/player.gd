class_name Player
extends Actor
## Atirador (Pistoleiro). Recurso: Polvora (cargas na garrucha) com recarga ativa.
##
## Controles: WASD ou botao direito para andar, mouse mira, botao esquerdo atira,
## Espaco esquiva, Q Tiro de Rolamento, E Leque de Chumbo, F Cartucho de Lume,
## R recarrega (aperte de novo na faixa dourada para a recarga perfeita),
## 1 Garrafada (cura), G interage.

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

## cooldowns: [restante, total]
var cds := {
	"esquiva": [0.0, 2.2],
	"hab_1": [0.0, 6.0],
	"hab_2": [0.0, 5.0],
	"hab_3": [0.0, 10.0],
	"pocao": [0.0, 1.0],
}
var potions := 3
var _dash_t := 0.0
var _dash_dir := Vector2.ZERO
var _dash_speed := 0.0
var respawn_point := Vector2.ZERO
var light: PointLight2D

func _ready() -> void:
	team = Combat.TEAM_JOGADOR
	sprite_sheet = "atirador"
	max_hp = 220
	speed = 175.0
	show_hp_bar = false
	display_name = "Atirador"
	super._ready()
	net_id = "player_%d" % player_id
	add_to_group("jogadores")
	respawn_point = global_position

func _physics_process(delta: float) -> void:
	for k in cds:
		cds[k][0] = maxf(0.0, cds[k][0] - delta)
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

	# acoes
	if inp.fire:
		_try_fire(aim_dir)
	if inp.just("esquiva"):
		_dodge(move if move != Vector2.ZERO else aim_dir)
	if inp.just("hab_1"):
		_rolling_shot(move if move != Vector2.ZERO else aim_dir)
	if inp.just("hab_2"):
		_buckshot(aim_dir)
	if inp.just("hab_3"):
		_lume_cartridge(inp.aim)
	if inp.just("pocao"):
		_potion()

# --- tiro e recarga -----------------------------------------------------------
func _try_fire(dir: Vector2) -> void:
	if reloading or _fire_cd > 0.0:
		return
	if ammo <= 0:
		_start_reload()
		return
	_fire_cd = FIRE_DELAY
	ammo -= 1
	_aim_hold = 0.5
	attack_anim = 0.2
	face(dir)
	var dmg := randi_range(14, 18)
	var crit := randf() < 0.15
	var pierce := 0
	if empowered > 0:
		empowered -= 1
		dmg = int(dmg * 1.7)
		pierce = 2
	if crit:
		dmg = int(dmg * 1.6)
	_spawn_bullet(dir.rotated(randf_range(-0.04, 0.04)), dmg, crit, pierce, empowered > 0 or pierce > 0)
	ammo_changed.emit()
	if ammo <= 0:
		_start_reload()

func _spawn_bullet(dir: Vector2, dmg: int, crit: bool, pierce: int, gold: bool, spd := 900.0, life := 0.55) -> void:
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

func _start_reload() -> void:
	if reloading or ammo == MAX_AMMO:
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
	reload_t += delta / RELOAD_TIME
	if inp.just("recarregar") and reload_t > 0.05 and not reload_tried:
		reload_tried = true
		if reload_t >= PERFECT_FROM and reload_t <= PERFECT_TO:
			_finish_reload(true)
			return
		else:
			reload_t -= 0.35  # engasgou
			Events.toast.emit("Engasgou!")
	if reload_t >= 1.0:
		_finish_reload(false)

func _finish_reload(perfect: bool) -> void:
	reloading = false
	ammo = MAX_AMMO
	if perfect:
		empowered = MAX_AMMO
		Events.toast.emit("Recarga perfeita! Tiros reforçados.")
	ammo_changed.emit()

func reload_progress() -> float:
	return clampf(reload_t, 0.0, 1.0)

# --- habilidades --------------------------------------------------------------
func _ready_cd(slot: String) -> bool:
	if cds[slot][0] > 0.0:
		return false
	cds[slot][0] = cds[slot][1]
	skill_used.emit(slot)
	return true

func _dodge(dir: Vector2) -> void:
	if not _ready_cd("esquiva"):
		return
	_dash(dir, 520.0, 0.22)

func _dash(dir: Vector2, spd: float, t: float) -> void:
	_dash_dir = dir.normalized()
	_dash_speed = spd
	_dash_t = t
	invulnerable = true
	face(dir)
	_afterimage()

func _afterimage() -> void:
	for i in 3:
		var g := Sprite2D.new()
		g.texture = sprite.texture
		g.hframes = 8
		g.vframes = 8
		g.frame = sprite.frame
		g.centered = false
		g.offset = sprite.offset
		g.global_position = global_position
		g.modulate = Color(0.6, 0.8, 1.0, 0.5)
		get_parent().add_child(g)
		var tw := g.create_tween()
		tw.tween_interval(0.05 * i)
		tw.tween_property(g, "modulate:a", 0.0, 0.3)
		tw.tween_callback(g.queue_free)

## Q - Tiro de Rolamento: rola e dispara nos 3 alvos mais proximos.
func _rolling_shot(dir: Vector2) -> void:
	if not _ready_cd("hab_1"):
		return
	_dash(dir, 420.0, 0.2)
	await get_tree().create_timer(0.12).timeout
	var alvos := Combat.nearest(get_tree(), global_position, Combat.TEAM_INIMIGO, 340.0, 3)
	for a in alvos:
		_spawn_bullet((a.global_position - global_position).normalized(), 26, false, 0, true)
	if alvos.is_empty():
		_spawn_bullet(dir.normalized(), 26, false, 0, true)
	attack_anim = 0.2

## E - Leque de Chumbo: cone de 7 chumbos com empurrao.
func _buckshot(dir: Vector2) -> void:
	if not _ready_cd("hab_2"):
		return
	face(dir)
	attack_anim = 0.25
	_aim_hold = 0.4
	for i in 7:
		var a := -0.42 + 0.84 * i / 6.0
		var p_dir := dir.rotated(a + randf_range(-0.04, 0.04))
		_spawn_bullet(p_dir, 13, false, 1, false, 760.0, 0.28)
	Combat.hit_cone(get_tree(), global_position, dir, 70.0, 0.6, Combat.TEAM_INIMIGO, 0, self, 380.0)
	Events.screen_shake.emit(4.0)

## F - Cartucho de Lume: arremessa uma carga que explode em area.
func _lume_cartridge(target: Vector2) -> void:
	if not _ready_cd("hab_3"):
		return
	var to := target - global_position
	if to.length() > 330.0:
		to = to.normalized() * 330.0
	var pos := global_position + to
	face(to)
	attack_anim = 0.25
	var t := Telegraph.new()
	t.shape = "circle"
	t.radius = 85.0
	t.duration = 0.55
	t.color = Color(0.4, 0.9, 1.0)
	t.position = pos
	t.on_fire = func():
		Combat.hit_circle(get_tree(), pos, 85.0, Combat.TEAM_INIMIGO, 55, self, 260.0)
		Events.screen_shake.emit(7.0)
		Fx.burst(get_parent(), pos, Color(0.5, 0.95, 1.0), 85.0)
	get_parent().add_child(t)

func _potion() -> void:
	if potions <= 0 or hp >= max_hp:
		return
	if not _ready_cd("pocao"):
		return
	potions -= 1
	heal(int(max_hp * 0.4))
	Events.toast.emit("Garrafada! (%d restantes)" % potions)

# --- morte e volta ----------------------------------------------------------------
func _on_damaged(amount: int, _source: Node) -> void:
	Events.screen_shake.emit(minf(8.0, 2.0 + amount * 0.15))

func _on_died(_killer: Node) -> void:
	Events.toast.emit("Você caiu... levantando no último ponto seguro.")
	await get_tree().create_timer(2.2).timeout
	revive()

func revive() -> void:
	global_position = respawn_point
	hp = max_hp
	alive = true
	potions = maxi(potions, 2)
	collision_layer = Combat.LAYER_JOGADOR
	modulate.a = 1.0
	invulnerable = true
	await get_tree().create_timer(1.5).timeout
	invulnerable = false
