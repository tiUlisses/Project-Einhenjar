extends Node2D
## Zona no chao do Atirador, com desenho provisorio ate o Codex entregar a arte (pedido em
## docs/arte/pedidos/skills-atirador.md). Sem class_name: o kit usa preload.
##   "cerco"    Cerco da Volante: estacas e corda em volta da area
##   "polvora"  polvora acesa no chao (Estouro de Bacamarte, grau 3)
##   "brasa"    chao em brasa da Salva de Sao Joao (grau 3)
## A cada `intervalo` segundos chama `ao_tique.call(alvos)` com os inimigos dentro do
## circulo isometrico; `ao_quadro.call(delta)` todo quadro (o Cerco prende quem sai).

var raio := 100.0
var duracao := 4.0
var estilo := "cerco"
var cor := Color(0.92, 0.78, 0.53)
var intervalo := 0.5
var ao_tique: Callable
var ao_quadro: Callable
var _t := 0.0
var _tique := 0.0
var _saindo := -1.0
var _pontos: Array = []

func _ready() -> void:
	z_index = -1
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat
	if estilo != "cerco":
		for i in int(clampf(raio * 0.3, 8, 40)):
			_pontos.append([_ponto_dentro(), randf() * TAU, randf_range(1.5, 3.2)])

func _ponto_dentro() -> Vector2:
	var ang := randf() * TAU
	var r := sqrt(randf()) * raio * 0.95
	return Vector2(cos(ang) * r, sin(ang) * r * 0.5)

## Inimigos dentro da zona agora.
func dentro() -> Array:
	return Combat.alvos_circulo(get_tree(), global_position, raio, Combat.TEAM_INIMIGO)

## Comeca a sumir (0,3 s).
func encerrar() -> void:
	if _saindo < 0.0:
		_saindo = 0.0

func _physics_process(delta: float) -> void:
	if _saindo >= 0.0:
		return
	if ao_quadro.is_valid():
		ao_quadro.call(delta)
	if ao_tique.is_valid():
		_tique += delta
		while _tique >= intervalo:
			_tique -= intervalo
			ao_tique.call(dentro())

func _process(delta: float) -> void:
	_t += delta
	if _saindo >= 0.0:
		_saindo += delta
		if _saindo >= 0.3:
			queue_free()
			return
	elif _t >= duracao:
		encerrar()
	queue_redraw()

func _alfa() -> float:
	var a := clampf(_t / 0.15, 0.0, 1.0)
	if _saindo >= 0.0:
		a *= 1.0 - _saindo / 0.3
	return a

func _draw() -> void:
	var a := _alfa()
	match estilo:
		"cerco":
			_desenhar_cerco(a)
		"polvora":
			_desenhar_brasas(a, Color(0.12, 0.09, 0.06, 0.3), Color(1.0, 0.72, 0.3))
		"brasa":
			_desenhar_brasas(a, Color(0.45, 0.12, 0.05, 0.22), Color(1.0, 0.45, 0.2))

## Estacas fincadas em volta e a corda entre elas (provisorio).
func _desenhar_cerco(a: float) -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, raio, Color(cor, 0.08 * a))
	draw_set_transform(Vector2.ZERO)
	var n := int(clampf(raio * 0.14, 10, 24))
	var topos := PackedVector2Array()
	for i in n + 1:
		var ang := TAU * float(i % n) / n
		topos.append(Vector2(cos(ang) * raio, sin(ang) * raio * 0.5) + Vector2(0, -10))
	var balanco := sin(_t * 3.0) * 1.5
	for i in n:
		var b := Vector2(cos(TAU * i / n) * raio, sin(TAU * i / n) * raio * 0.5)
		draw_line(b, b + Vector2(0, -13), Color(0.36, 0.24, 0.13, a), 3.0)
		draw_circle(b + Vector2(0, -13), 1.8, Color(cor, a))
	for i in n:
		var meio := (topos[i] + topos[i + 1]) * 0.5 + Vector2(0, 3.0 + balanco)
		draw_polyline(PackedVector2Array([topos[i], meio, topos[i + 1]]), Color(0.85, 0.72, 0.5, 0.9 * a), 1.6)

## Pontos de brasa piscando sobre uma mancha no chao (polvora acesa, chao em brasa).
func _desenhar_brasas(a: float, mancha: Color, faisca: Color) -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, raio, Color(mancha, mancha.a * a))
	draw_set_transform(Vector2.ZERO)
	for pt in _pontos:
		var brilho := 0.55 + 0.45 * sin(_t * 9.0 + float(pt[1]))
		var c := Color(faisca.r, faisca.g * (0.8 + 0.2 * brilho), faisca.b, a * brilho)
		draw_circle(pt[0], float(pt[2]), c)
		if brilho > 0.85:
			draw_line(pt[0], pt[0] + Vector2(0, -6.0 - 4.0 * brilho), Color(1.0, 0.9, 0.6, a * 0.6), 1.0)
