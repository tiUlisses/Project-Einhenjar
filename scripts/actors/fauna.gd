class_name Fauna
extends Node2D
## Animais do mundo e mascotes (pets cosmeticos).
## modo "mascote": segue o dono; "vagar": anda a esmo perto de casa; "voar": circula no ar.
## Folhas em res://assets/sprites/fauna/<especie>.png, mesmo formato 8x8 dos personagens.

@export var especie := "cachorro"
@export var modo := "vagar"
@export var raio := 90.0

var dono: Actor = null
var facing := 2
var no_porto_3d := false
var vel := Vector2.ZERO
var sprite: LayeredSprite
var _casa := Vector2.ZERO
var _alvo := Vector2.ZERO
var _espera := 0.0
var _t := 0.0
const QUADROS_REPOUSO := [0, 5, 6, 7]
var _anim := 0.0
var _altura := 0.0

func _ready() -> void:
	_casa = position
	_alvo = position
	sprite = LayeredSprite.new()
	add_child(sprite)
	sprite.set_single("fauna/" + especie)
	_altura = 18.0 if especie == "carcara" else 0.0
	_t = randf() * 10.0
	_anim = randf() * 4.0

func _process(delta: float) -> void:
	_t += delta
	var speed := 80.0
	match modo:
		"mascote":
			if dono and is_instance_valid(dono):
				var lado := Vector2(-34, 16) if dono.facing in [0, 1, 7] else Vector2(34, 16)
				var meta := dono.global_position + lado
				var d := meta - global_position
				speed = clampf(d.length() * 2.5, 0.0, 260.0)
				vel = d.normalized() * speed if d.length() > 10.0 else Vector2.ZERO
				if d.length() > 600.0:
					global_position = meta
					vel = Vector2.ZERO
		"voar":
			var a := _t * 0.6
			_alvo = _casa + Vector2(cos(a), sin(a) * 0.5) * raio
			vel = (_alvo - position) * 2.0
		_:
			_espera -= delta
			if position.distance_to(_alvo) < 6.0 or _espera < -6.0:
				vel = Vector2.ZERO
				if _espera <= 0.0:
					_alvo = _casa + Vector2(randf_range(-raio, raio), randf_range(-raio, raio) * 0.5)
					_espera = randf_range(1.5, 4.0)
			elif _espera <= 0.0:
				vel = (_alvo - position).normalized() * 55.0
	position += vel * delta
	if vel.length() > 5.0:
		facing = Combat.dir_index(vel)
	var col: int
	if especie == "carcara":
		_anim = fmod(_anim + delta * 8.0, 4.0)
		col = 1 + int(_anim)
		sprite.position.y = -_altura - sin(_t * 2.0) * 4.0
	elif vel.length() > 5.0:
		_anim = fmod(_anim + delta * clampf(vel.length() / 10.0, 4.0, 14.0), 4.0)
		col = 1 + int(_anim)
	else:
		col = QUADROS_REPOUSO[int(_t / 0.26) % QUADROS_REPOUSO.size()]
	sprite.frame = facing * 8 + col
	queue_redraw()

func _draw() -> void:
	if no_porto_3d:
		return
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.45))
	draw_circle(Vector2.ZERO, 13.0 if especie != "carcara" else 9.0, Color(0, 0, 0, 0.35))
