extends Node2D
## Mundeu, a suprema da Tocaia (kit_arqueiro.gd): desenho provisorio do tronco de aroeira
## que despenca durante o aviso (`queda` s, acelerando, com a sombra crescendo no chao e as
## cordas soltas) e da poeira e das lascas no impacto. So visual: o dano e a prisao saem
## do aviso no kit, no fim da queda.
##
## Pedido ao Codex (efeito "mundeu" com preparo, contato e dissipacao) em
## docs/arte/pedidos/skills-arqueiro.md, secao "Vertentes e supremas".

const MADEIRA := Color("#6b4a2b")
const CASCA := Color("#4a3220")
const CORDA := Color("#c9a46a")
const POEIRA := Color("#c8b08a")
const ALTURA := 320.0
const POEIRA_DUR := 0.7

var raio := 150.0
var queda := 0.8
var _t := 0.0
var _lascas: Array = []

func _ready() -> void:
	z_index = 1
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat
	for i in 14:
		_lascas.append([randf() * TAU, randf_range(0.35, 1.0), randf_range(-1.0, 1.0)])

func _process(delta: float) -> void:
	_t += delta
	if _t >= queda + POEIRA_DUR:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	if _t < queda:
		_desenhar_queda(clampf(_t / maxf(0.01, queda), 0.0, 1.0))
	else:
		_desenhar_impacto(clampf((_t - queda) / POEIRA_DUR, 0.0, 1.0))

## O tronco deitado, `altura` px acima do chao, com `alfa`.
func _tronco(altura: float, alfa: float) -> void:
	var w := raio * 1.5
	var h := 28.0
	var r := Rect2(Vector2(-w / 2.0, -altura - h), Vector2(w, h))
	draw_rect(r, Color(MADEIRA, alfa))
	draw_rect(r, Color(CASCA, alfa), false, 2.0)
	for i in 5:
		var x := -w / 2.0 + w * (0.12 + 0.19 * i)
		draw_line(Vector2(x, -altura - h + 5), Vector2(x + 10, -altura - 6), Color(CASCA, 0.7 * alfa), 2.0)
	# pontas cortadas a facao
	draw_circle(Vector2(-w / 2.0, -altura - h / 2.0), h / 2.0, Color(CASCA, alfa))
	draw_circle(Vector2(w / 2.0, -altura - h / 2.0), h / 2.0, Color(MADEIRA.lightened(0.2), alfa))

func _desenhar_queda(k: float) -> void:
	var cai := k * k
	var altura := lerpf(ALTURA, 0.0, cai)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, raio * (0.35 + 0.6 * cai), Color(0, 0, 0, 0.12 + 0.22 * cai))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# as cordas que seguravam o tronco, soltas, subindo para fora da tela
	var w := raio * 0.55
	for lado in [-1.0, 1.0]:
		var de := Vector2(lado * w, -altura - 26.0)
		draw_line(de, de + Vector2(lado * 18.0, -ALTURA), Color(CORDA, 0.8 * (1.0 - k)), 2.0)
	_tronco(altura, 1.0)

func _desenhar_impacto(k: float) -> void:
	_tronco(0.0, 1.0 - k)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	draw_arc(Vector2.ZERO, raio * (0.6 + 0.6 * k), 0, TAU, 48, Color(POEIRA, 0.6 * (1.0 - k)), 7.0)
	draw_arc(Vector2.ZERO, raio * (0.3 + 0.9 * k), 0, TAU, 48, Color(POEIRA, 0.3 * (1.0 - k)), 3.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	for l in _lascas:
		var d := Vector2(cos(float(l[0])), sin(float(l[0])) * 0.5) * raio * float(l[1]) * (0.3 + 0.8 * k)
		var y := -sin(k * PI) * 46.0 * float(l[1])
		var p := d + Vector2(0, y)
		draw_line(p, p + Vector2(7, -3).rotated(float(l[2]) * k * 6.0), Color(MADEIRA, 1.0 - k), 3.0)
