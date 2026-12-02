extends Node2D
## Estandarte Fincado do General (kit do Espadachim). Fica no chao `duracao` segundos e,
## a cada 0,25 s, chama `aura.call(centro, raio)`: o kit fortalece quem esta perto e
## desacelera os inimigos (grau 3).
##
## Arte provisoria: mastro, pano na cor da classe e a area no chao desenhados aqui.
## Pedido ao Codex (folha do estandarte fincado, com o pano tremulando) em
## docs/arte/pedidos/skills-espadachim.md. Quando a folha existir, troque o _draw por ela.

var duracao := 8.0
var raio := 150.0
var cor := Color("#e4b27b")
var aura: Callable
var _t := 0.0
var _tique := 0.0
var _sumindo := false

func _ready() -> void:
	add_to_group("estandartes")
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _sumindo:
		return
	_tique -= delta
	if _tique <= 0.0:
		_tique = 0.25
		if aura.is_valid():
			aura.call(global_position, raio)
	if _t >= duracao:
		recolher()

## Tira o estandarte do chao (fim do tempo ou um novo fincado).
func recolher() -> void:
	if _sumindo:
		return
	_sumindo = true
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.35)
	tw.tween_callback(queue_free)

func ativo() -> bool:
	return not _sumindo

func _draw() -> void:
	# area da aura no chao (elipse isometrica 2:1), pulsando devagar
	var pulso := 0.5 + 0.5 * sin(_t * 3.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, raio, Color(cor, 0.06 + 0.04 * pulso))
	draw_arc(Vector2.ZERO, raio, 0, TAU, 56, Color(cor, 0.55), 2.0)
	draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# mastro
	draw_line(Vector2(0, 2), Vector2(0, -84), Color("#3a2716"), 4.0)
	draw_line(Vector2(0, 2), Vector2(0, -84), Color("#7a5532"), 2.0)
	draw_circle(Vector2(0, -87), 3.2, Color("#ebc888"))
	# pano tremulando
	var o := sin(_t * 6.0) * 3.0
	var pano := PackedVector2Array([
		Vector2(1, -82), Vector2(36, -79 + o), Vector2(30, -66 + o * 0.6),
		Vector2(37, -52 + o), Vector2(1, -55),
	])
	draw_colored_polygon(pano, cor.darkened(0.2))
	var faixa := PackedVector2Array([Vector2(1, -72), Vector2(33, -70 + o * 0.8), Vector2(33, -64 + o * 0.8), Vector2(1, -66)])
	draw_colored_polygon(faixa, Color("#f4e5c3"))
	pano.append(pano[0])
	draw_polyline(pano, Color("#2a1c10"), 1.5)
