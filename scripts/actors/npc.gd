class_name Npc
extends Interactable
## Personagem nao jogavel: sprite de 8 direcoes que olha para o jogador por perto.

@export var sheet := "jangadeiro"
@export var display_name := ""
@export var base_facing := 2

var sprite: Sprite2D
var _label: Label
var _body: StaticBody2D

func _ready() -> void:
	super._ready()
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/sprites/%s.png" % sheet)
	sprite.hframes = 8
	sprite.vframes = 8
	sprite.centered = false
	sprite.offset = Vector2(-32, -86)
	sprite.frame = base_facing * 8
	add_child(sprite)
	move_child(sprite, 0)
	_label = Label.new()
	_label.text = display_name
	_label.add_theme_font_size_override("font_size", 11)
	_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 4)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.size = Vector2(160, 16)
	_label.position = Vector2(-80, -104)
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_label.material = mat
	_label.visible = display_name != ""
	add_child(_label)
	marker_height = 118.0
	_body = StaticBody2D.new()
	_body.collision_layer = Combat.LAYER_MUNDO
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 10.0
	cs.shape = c
	_body.add_child(cs)
	add_child(_body)

func _process(delta: float) -> void:
	super._process(delta)
	var players := get_tree().get_nodes_in_group("jogadores")
	var dir := base_facing
	if players.size() > 0:
		var to: Vector2 = players[0].global_position - global_position
		if to.length() < 180.0:
			dir = Combat.dir_index(to)
	sprite.frame = dir * 8
	# nome so aparece de perto (menos poluicao na tela)
	if players.size() > 0 and display_name != "":
		_label.visible = players[0].global_position.distance_to(global_position) < 200.0 or marked
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.45))
	draw_circle(Vector2.ZERO, 15.0, Color(0, 0, 0, 0.45))
