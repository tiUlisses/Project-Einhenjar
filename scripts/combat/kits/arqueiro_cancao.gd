extends Node2D
## Cancoes do Cantador (kit_arqueiro.gd): fica preso ao jogador e desenha, enquanto as
## cancoes tocam, o anel da area no chao e notas que sobem em volta: verde na Toada,
## azul na Cantiga de Cais. `toada` e `cantiga` sao a fracao que falta de cada uma
## (0 = parada); o kit atualiza todo quadro.
##
## Desenho provisorio. Pedido ao Codex (efeitos "toada" e "cantiga" em laco) em
## docs/arte/pedidos/skills-arqueiro.md.

const COR_TOADA := Color("#bed69a")
const COR_CANTIGA := Color("#8fc4e8")

var toada := 0.0
var cantiga := 0.0
var raio_toada := 200.0
var raio_cantiga := 200.0
var _t := 0.0

func _ready() -> void:
	z_index = -1
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat

func _process(delta: float) -> void:
	_t += delta
	visible = toada > 0.0 or cantiga > 0.0
	if visible:
		queue_redraw()

func _draw() -> void:
	if toada > 0.0:
		_anel(raio_toada, COR_TOADA, 0.0, toada)
	if cantiga > 0.0:
		_anel(raio_cantiga - 6.0, COR_CANTIGA, 0.5, cantiga)

func _anel(raio: float, cor: Color, fase: float, resta: float) -> void:
	var some := clampf(resta * 8.0, 0.0, 1.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	draw_arc(Vector2.ZERO, raio, 0, TAU, 64, Color(cor, 0.4 * some), 1.6)
	var onda := fmod(_t * 0.9 + fase, 1.0)
	draw_arc(Vector2.ZERO, raio * onda, 0, TAU, 48, Color(cor, 0.35 * (1.0 - onda) * some), 2.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# notas subindo em volta do corpo
	for i in 3:
		var k := fmod(_t * 0.7 + i / 3.0 + fase, 1.0)
		var ang := (i * TAU / 3.0) + _t * 1.3 + fase * PI
		var p := Vector2(cos(ang) * 26.0, -18.0 - k * 50.0 + sin(ang) * 6.0)
		var a := sin(k * PI) * some
		draw_circle(p, 3.0, Color(cor, a))
		draw_line(p + Vector2(2.6, 0), p + Vector2(2.6, -10), Color(cor, a), 1.4)
		draw_line(p + Vector2(2.6, -10), p + Vector2(6.5, -7), Color(cor, a), 1.4)
