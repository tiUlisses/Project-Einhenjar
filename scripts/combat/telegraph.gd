class_name Telegraph
extends Node2D
## Aviso no chao antes de um golpe (estilo Lost Ark): a area enche e entao dispara.

var shape := "circle"   # circle | cone | line
var radius := 60.0
var dir := Vector2.RIGHT
var half_angle := 0.6
var length := 200.0
var half_width := 24.0
var duration := 0.8
var color := Color(1.0, 0.2, 0.15)
var on_fire: Callable
var _t := 0.0

func _ready() -> void:
	z_index = -1
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _t >= duration:
		if on_fire.is_valid():
			on_fire.call()
		queue_free()

func cancel() -> void:
	on_fire = Callable()
	queue_free()

func _draw() -> void:
	var k := clampf(_t / duration, 0.0, 1.0)
	var edge := Color(color, 0.9)
	var fill := Color(color, 0.18)
	var grow := Color(color, 0.35)
	match shape:
		"circle":
			draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
			draw_circle(Vector2.ZERO, radius, fill)
			draw_circle(Vector2.ZERO, radius * k, grow)
			draw_arc(Vector2.ZERO, radius, 0, TAU, 48, edge, 2.0)
		"cone":
			var a := dir.angle()
			var pts := PackedVector2Array([Vector2.ZERO])
			var pts2 := PackedVector2Array([Vector2.ZERO])
			for i in 13:
				var ang := a - half_angle + half_angle * 2.0 * i / 12.0
				pts.append(Vector2.from_angle(ang) * radius)
				pts2.append(Vector2.from_angle(ang) * radius * k)
			draw_colored_polygon(pts, fill)
			draw_colored_polygon(pts2, grow)
			pts.append(Vector2.ZERO)
			draw_polyline(pts, edge, 2.0)
		"line":
			var o := dir.orthogonal() * half_width
			var full := PackedVector2Array([o, dir * length + o, dir * length - o, -o])
			var part := PackedVector2Array([o, dir * length * k + o, dir * length * k - o, -o])
			draw_colored_polygon(full, fill)
			draw_colored_polygon(part, grow)
			full.append(o)
			draw_polyline(full, edge, 2.0)
