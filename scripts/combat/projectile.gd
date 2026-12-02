class_name Projectile
extends Area2D
## Projéteis da demo. A colisão segue o chão e a ilustração acompanha a altura da mão.

var velocity := Vector2.ZERO
var damage := 10
var team := Combat.TEAM_JOGADOR
var pierce := 0
var crit := false
var lifetime := 0.9
var color := Color(1.0, 0.85, 0.45)
const VOOS := preload("res://assets/sprites/projeteis_anime.png")
# Linha, largura e altura de exibição. A colisão e a silhueta da cabeça da
# flecha usam a mesma posição no chão em todas as oito direções.
const ESTILOS := {
	"tiro": Vector3i(0, 35, 17), "pederneira": Vector3i(0, 51, 20),
	"flecha": Vector3i(1, 47, 23),
	"lume": Vector3i(2, 38, 22), "graca": Vector3i(3, 37, 22),
	"moeda": Vector3i(4, 37, 17),
}
var _tempo_voo := 0.0
var knock := 40.0
var shooter: Node = null
var height := 20.0  # altura visual do projetil acima do chao (a colisao fica no chao)
var style := "tiro"  # tiro, moeda, flecha, lume ou graca
var _hit := {}

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 8.0 if style == "moeda" else 5.0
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
	_tempo_voo += delta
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
		var fonte: Node = shooter if is_instance_valid(shooter) else null
		body.take_damage(damage, fonte, crit, velocity.normalized() * knock)
		if pierce <= 0:
			queue_free()
		pierce -= 1
	else:
		queue_free()  # parede, caixote

func _draw() -> void:
	var dados: Vector3i = ESTILOS.get(style, ESTILOS.tiro)
	var angulo := 0.0 if style == "moeda" else velocity.angle()
	draw_circle(Vector2.ZERO, 3.0, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2(0, -height), angulo)
	var indice := int(_tempo_voo * 18.0) % 4
	var origem := Rect2(indice * 64, dados.x * 32, 64, 32)
	var medida := Vector2(dados.y, dados.z)
	var ancora := 0.5 if style == "moeda" else 0.80
	var destino := Rect2(-medida * Vector2(ancora, 0.5), medida)
	draw_texture_rect_region(VOOS, destino, origem, color.lerp(Color.WHITE, 0.65))
