extends Node2D
## Pe de Parede, a suprema da Voz de Feira (kit_arqueiro.gd): desenho provisorio da roda de
## cantoria no chao. Dois aneis (ouro e verde de caatinga), a boca da viola girando entre
## eles, notas subindo na borda e um pulso a cada verso (pulsar()). O kit conta os versos e
## chama encerrar() na deixa; a roda some em 0,6 s. So visual.
##
## Pedido ao Codex (efeito "pe_de_parede" em laco e "verso_de_roda" no contato) em
## docs/arte/pedidos/skills-arqueiro.md, secao "Vertentes e supremas".

const OURO := Color("#ebc888")
const VERDE := Color("#bed69a")
const SAIDA := 0.6

var raio := 240.0
var _t := 0.0
var _pulso := 1.0
var _fim := -1.0

func _ready() -> void:
	z_index = -1
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat

## Um verso: um anel sai do centro ate a borda.
func pulsar() -> void:
	_pulso = 0.0

func encerrar() -> void:
	if _fim < 0.0:
		_fim = 0.0

func _process(delta: float) -> void:
	_t += delta
	_pulso = minf(1.0, _pulso + delta * 1.6)
	if _fim >= 0.0:
		_fim += delta
		if _fim >= SAIDA:
			queue_free()
			return
	queue_redraw()

func _draw() -> void:
	var a := 1.0 if _fim < 0.0 else clampf(1.0 - _fim / SAIDA, 0.0, 1.0)
	var r := raio * clampf(_t / 0.3, 0.0, 1.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, r, Color(OURO, 0.06 * a))
	draw_arc(Vector2.ZERO, r, 0, TAU, 72, Color(OURO, 0.55 * a), 2.0)
	draw_arc(Vector2.ZERO, r * 0.9, 0, TAU, 72, Color(VERDE, 0.35 * a), 1.2)
	# a boca da viola: tracos curtos girando entre os dois aneis
	for i in 24:
		var ang := i * TAU / 24.0 + _t * 0.4
		var u := Vector2(cos(ang), sin(ang))
		draw_line(u * r * 0.91, u * r * 0.99, Color(OURO, 0.5 * a), 2.0)
	if _pulso < 1.0:
		draw_arc(Vector2.ZERO, raio * _pulso, 0, TAU, 64, Color(OURO, 0.6 * (1.0 - _pulso) * a), 4.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# notas subindo na borda
	for i in 8:
		var k := fmod(_t * 0.5 + i / 8.0, 1.0)
		var ang := i * TAU / 8.0 + _t * 0.2
		var p := Vector2(cos(ang) * r * 0.8, sin(ang) * r * 0.4 - k * 60.0)
		var c := Color(VERDE if i % 2 == 0 else OURO, sin(k * PI) * a)
		draw_circle(p, 3.5, c)
		draw_line(p + Vector2(3, 0), p + Vector2(3, -11), c, 1.5)
