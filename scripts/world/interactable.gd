class_name Interactable
extends Node2D
## Algo com que o jogador interage com G (NPC, mesa, porta).
## Mostra um marcador "!" quando faz parte do objetivo atual.

@export var interact_id := ""
@export var prompt := "Interagir"
@export var radius := 70.0
@export var enabled := true

var marked := false:
	set(v):
		marked = v
		if _marker:
			_marker.visible = v
var marker_height := 100.0
var _marker: Sprite2D
var _t := 0.0

func _ready() -> void:
	add_to_group("interagiveis")
	_marker = Sprite2D.new()
	_marker.texture = load("res://assets/sprites/marcador.png")
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_marker.material = mat
	_marker.visible = marked
	_marker.z_index = 5
	add_child(_marker)

func _process(delta: float) -> void:
	_t += delta
	_marker.position = Vector2(0, -marker_height - absf(sin(_t * 2.5)) * 6.0)

func in_range(pos: Vector2) -> bool:
	return enabled and Combat.iso_dist(pos, global_position) <= radius
