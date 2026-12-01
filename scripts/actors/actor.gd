class_name Actor
extends CharacterBody2D
## Base de tudo que luta: vida, time, sprite de 8 direcoes, dano e morte.
##
## Folha de sprite: 8 linhas (direcoes) x 8 colunas (quadros), quadro 96x128,
## pes no pixel (48, 116). Sprites pre-renderizados no Blender (ver docs/arte-pipeline.md).
## Com `look` preenchido o boneco e montado em camadas (cosmeticos, ver LayeredSprite).

const FRAME_IDLE := 0
const FRAMES_WALK := [1, 2, 3, 4]
const FRAME_ATK_A := 5
const FRAME_ATK_B := 6
const FRAME_HURT := 7

@export var display_name := ""
@export var max_hp := 100
@export var speed := 160.0
@export var team := Combat.TEAM_INIMIGO
@export var sprite_sheet := "capanga"
@export var sprite_scale := 1.0
@export var show_hp_bar := true
## Aparencia em camadas (vazio = folha unica `sprite_sheet`).
var look: Dictionary = {}
var animset := "pistola"

var hp := 100
var alive := true
var facing := 2
var hit_radius := 12.0
var invulnerable := false
var knockback := Vector2.ZERO
var attack_anim := 0.0   # >0 enquanto toca o quadro de ataque
var hurt_anim := 0.0
var walk_time := 0.0
var net_id := ""         # identidade estavel para sincronizar no coop (ver docs/rede.md)

var sprite: LayeredSprite
var _flash := 0.0

func _ready() -> void:
	add_to_group("atores")
	hp = max_hp
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circ := CircleShape2D.new()
	circ.radius = 10.0 * sprite_scale
	hit_radius = circ.radius + 2.0
	shape.shape = circ
	add_child(shape)
	collision_layer = Combat.LAYER_JOGADOR if team == Combat.TEAM_JOGADOR else Combat.LAYER_INIMIGO
	collision_mask = Combat.LAYER_MUNDO | Combat.LAYER_INIMIGO | Combat.LAYER_JOGADOR
	sprite = LayeredSprite.new()
	sprite.animset = animset
	sprite.scale = Vector2.ONE * sprite_scale
	add_child(sprite)
	if look.is_empty():
		sprite.set_single(sprite_sheet)
	else:
		sprite.set_look(look)
	if net_id == "":
		net_id = "%s_%d" % [sprite_sheet, get_instance_id()]

func _process(delta: float) -> void:
	_update_anim(delta)
	queue_redraw()

func _update_anim(delta: float) -> void:
	attack_anim = maxf(0.0, attack_anim - delta)
	hurt_anim = maxf(0.0, hurt_anim - delta)
	_flash = maxf(0.0, _flash - delta)
	var col := FRAME_IDLE
	if not alive:
		col = FRAME_HURT
	elif hurt_anim > 0.0:
		col = FRAME_HURT
	elif attack_anim > 0.0:
		col = FRAME_ATK_B if attack_anim < 0.12 else FRAME_ATK_A
	elif velocity.length() > 10.0:
		walk_time += delta * clampf(velocity.length() / 120.0, 0.6, 2.0)
		col = FRAMES_WALK[int(walk_time * 8.0) % 4]
	sprite.frame = facing * 8 + col
	sprite.modulate = Color(3, 3, 3) if _flash > 0.0 else Color.WHITE
	if invulnerable and alive:
		sprite.modulate.a = 0.55

## Troca a aparencia em tempo real (guarda-roupa).
func apply_look(new_look: Dictionary) -> void:
	look = new_look.duplicate(true)
	if sprite:
		sprite.set_look(look)
		sprite.frame = sprite.frame

func face(v: Vector2) -> void:
	if v.length_squared() > 0.01:
		facing = Combat.dir_index(v)

func _draw() -> void:
	# sombra (desenhada por baixo do sprite)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.45))
	draw_circle(Vector2.ZERO, 15.0 * sprite_scale, Color(0, 0, 0, 0.45))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	if show_hp_bar and alive and hp < max_hp:
		var w := 36.0 * sprite_scale
		var y := -118.0 * sprite_scale
		draw_rect(Rect2(-w / 2 - 1, y - 1, w + 2, 6), Color(0, 0, 0, 0.8))
		var c := Color(0.85, 0.2, 0.2) if team == Combat.TEAM_INIMIGO else Color(0.3, 0.85, 0.4)
		draw_rect(Rect2(-w / 2, y, w * float(hp) / max_hp, 4), c)

func take_damage(amount: int, source: Node = null, crit: bool = false, push: Vector2 = Vector2.ZERO) -> void:
	if not alive or invulnerable:
		return
	if not Session.is_world_authority() and team == Combat.TEAM_INIMIGO:
		return  # no coop, o anfitriao decide o dano em inimigos
	hp = maxi(0, hp - amount)
	_flash = 0.08
	knockback += push
	if amount >= max_hp * 0.08:
		hurt_anim = 0.12
	Events.actor_damaged.emit(self, amount, crit)
	_on_damaged(amount, source)
	if hp <= 0:
		die(source)

func heal(amount: int) -> void:
	if alive:
		hp = mini(max_hp, hp + amount)

func die(killer: Node = null) -> void:
	alive = false
	velocity = Vector2.ZERO
	collision_layer = 0
	Events.actor_died.emit(self, killer)
	_on_died(killer)

func apply_knockback(delta: float) -> void:
	if knockback.length() > 1.0:
		velocity += knockback
		knockback = knockback.lerp(Vector2.ZERO, clampf(delta * 12.0, 0, 1))
	else:
		knockback = Vector2.ZERO

# ganchos para subclasses
func _on_damaged(_amount: int, _source: Node) -> void:
	pass

func _on_died(_killer: Node) -> void:
	var tw := create_tween()
	tw.tween_interval(0.5)
	tw.tween_property(self, "modulate:a", 0.0, 0.6)
	tw.tween_callback(queue_free)
