class_name Fx
extends RefCounted
## Efeitos visuais simples (explosoes, faiscas). Puramente cosmeticos:
## no coop cada cliente desenha os seus, nada disso precisa ir pela rede.

static func burst(parent: Node, pos: Vector2, color: Color, radius: float) -> void:
	var n := _Burst.new()
	n.position = pos
	n.color = color
	n.radius = radius
	parent.add_child(n)

class _Burst extends Node2D:
	var color := Color.WHITE
	var radius := 60.0
	var t := 0.0
	func _ready() -> void:
		z_index = 3
		var mat := CanvasItemMaterial.new()
		mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat
	func _process(delta: float) -> void:
		t += delta * 2.8
		if t >= 1.0:
			queue_free()
		queue_redraw()
	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
		draw_circle(Vector2.ZERO, radius * (0.4 + t * 0.7), Color(color, 0.6 * (1.0 - t)))
		draw_arc(Vector2.ZERO, radius * (0.5 + t * 0.6), 0, TAU, 40, Color(1, 1, 1, 1.0 - t), 3.0)
