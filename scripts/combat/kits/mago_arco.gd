extends Node2D
## Arco de Lume provisorio do Mago: um risco quebrado e piscante entre dois pontos
## (salto do Estalo Galvanico, raio da Trovoada de Oran, rastro do Rasga-Ceu, descarga
## da Guarda Acesa). Desenho procedural ate o Codex entregar a arte (pedido em
## docs/arte/pedidos/skills-mago.md). Sem class_name: o kit usa preload.
##
## Uso: var a := Arco.new(); a.de = p1; a.ate = p2; a.vida = 0.22; mundo.add_child(a)

## Pontas em coordenadas globais.
var de := Vector2.ZERO
var ate := Vector2.ZERO
var cor := Color(0.62, 0.95, 1.0)
var vida := 0.22
var largura := 3.0
## Desvio maximo dos dentes do raio (px).
var tremor := 9.0
var _t := 0.0
var _troca := 0.0
var _pontos := PackedVector2Array()

func _ready() -> void:
	z_index = 4
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	global_position = de
	_gerar()

func _gerar() -> void:
	_pontos = PackedVector2Array()
	var total := ate - de
	var n := clampi(int(total.length() / 22.0), 3, 18)
	var lado := total.normalized().orthogonal()
	for i in n + 1:
		var k := float(i) / n
		var desvio := 0.0 if i == 0 or i == n else randf_range(-tremor, tremor)
		_pontos.append(total * k + lado * desvio)

func _process(delta: float) -> void:
	_t += delta
	if _t >= vida:
		queue_free()
		return
	_troca -= delta
	if _troca <= 0.0:
		_troca = 0.05
		_gerar()
	queue_redraw()

func _draw() -> void:
	if _pontos.size() < 2:
		return
	var a := clampf(1.0 - _t / vida, 0.0, 1.0)
	draw_polyline(_pontos, Color(cor, 0.35 * a), largura * 3.2)
	draw_polyline(_pontos, Color(cor, 0.85 * a), largura * 1.6)
	draw_polyline(_pontos, Color(1, 1, 1, a), largura * 0.7)
