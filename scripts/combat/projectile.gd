class_name Projectile
extends Area2D
## Projetil simples (tiro, chumbo, moeda do Cobrador).

var velocity := Vector2.ZERO
var damage := 10
var team := Combat.TEAM_JOGADOR
var pierce := 0
var crit := false
var lifetime := 0.9
var color := Color(1.0, 0.85, 0.45)
var width := 2.5
var length := 14.0
var knock := 40.0
var shooter: Node = null
var height := 20.0  # altura visual do projetil acima do chao (a colisao fica no chao)
var style := "tiro"  # "tiro" | "moeda"
var _hit := {}

func _ready() -> void:
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 5.0 if style == "tiro" else 8.0
	cs.shape = c
	add_child(cs)
	collision_layer = 0
	collision_mask = Combat.LAYER_MUNDO | (Combat.LAYER_INIMIGO if team == Combat.TEAM_JOGADOR else Combat.LAYER_JOGADOR)
	body_entered.connect(_on_body)
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat
	z_index = 2

func _physics_process(delta: float) -> void:
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
	queue_redraw()

func _on_body(body: Node) -> void:
	if body is Actor:
		if body.team == team or _hit.has(body) or not body.alive:
			return
		_hit[body] = true
		body.take_damage(damage, shooter, crit, velocity.normalized() * knock)
		if pierce <= 0:
			queue_free()
		pierce -= 1
	else:
		queue_free()  # parede, caixote

func _draw() -> void:
	draw_circle(Vector2.ZERO, 3.0, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2(0, -height))
	if style == "moeda":
		draw_circle(Vector2.ZERO, 7.0, Color(0.1, 0.08, 0.02))
		draw_circle(Vector2.ZERO, 5.5, color)
		draw_circle(Vector2(-1.5, -1.5), 2.0, Color(1, 1, 0.8))
		return
	var d := velocity.normalized()
	draw_line(-d * length, Vector2.ZERO, Color(color, 0.35), width * 2.2)
	draw_line(-d * length * 0.6, Vector2.ZERO, color, width)
	draw_circle(Vector2.ZERO, width * 0.9, Color(1, 1, 0.9))
