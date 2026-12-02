extends Node2D
## Zona no chao do Mago, com desenho provisorio ate o Codex entregar a arte (pedido em
## docs/arte/pedidos/skills-mago.md). Sem class_name: o kit usa preload.
##   "brasa"     chao em brasa da Brasa de Caldeira (grau 3, carga cheia)
##   "espinhos"  Chao de Xique-Xique: espinhos e areia solta
##   "chuva"     a chuva da Trovoada de Oran (nuvem escura e riscos de agua)
##   "cera"      previa da Cera de Lacre enquanto o jogador segura a tecla
## `duracao` <= 0 deixa a zona ate o kit chamar encerrar() (previa). `ao_tique` e
## chamado a cada `intervalo` segundos enquanto a zona dura.

var raio := 90.0
var duracao := 3.0
var estilo := "brasa"
var cor := Color(0.47, 0.86, 0.9)
var intervalo := 0.5
var ao_tique: Callable
## Previa: fracao da carga (0 a 1), desenhada como o preenchimento do circulo.
var carga := 0.0
var _t := 0.0
var _tique := 0.0
var _saindo := -1.0
var _riscos: Array = []
var _espinhos: Array = []

func _ready() -> void:
	z_index = 2 if estilo == "chuva" else -1
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat
	if estilo == "chuva":
		for i in 46:
			_riscos.append(_ponto_dentro() + Vector2(0, randf_range(-150, 0)))
	if estilo == "espinhos":
		for i in int(clampf(raio * 0.32, 10, 48)):
			_espinhos.append([_ponto_dentro(), randf_range(7, 15), randf_range(-0.35, 0.35)])

func _ponto_dentro() -> Vector2:
	var ang := randf() * TAU
	var r := sqrt(randf()) * raio * 0.95
	return Vector2(cos(ang) * r, sin(ang) * r * 0.5)

## Comeca a sumir (0,3 s).
func encerrar() -> void:
	if _saindo < 0.0:
		_saindo = 0.0

func _process(delta: float) -> void:
	_t += delta
	if _saindo >= 0.0:
		_saindo += delta
		if _saindo >= 0.3:
			queue_free()
			return
	elif duracao > 0.0:
		if ao_tique.is_valid():
			_tique += delta
			while _tique >= intervalo:
				_tique -= intervalo
				ao_tique.call()
		if _t >= duracao:
			encerrar()
	if estilo == "chuva":
		for i in _riscos.size():
			var r: Vector2 = _riscos[i]
			r.y += delta * 520.0
			if r.y > 0.0:
				r = _ponto_dentro() + Vector2(0, -150)
			_riscos[i] = r
	queue_redraw()

func _alfa() -> float:
	var a := clampf(_t / 0.15, 0.0, 1.0)
	if _saindo >= 0.0:
		a *= 1.0 - _saindo / 0.3
	return a

func _draw() -> void:
	var a := _alfa()
	match estilo:
		"chuva":
			draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
			draw_circle(Vector2.ZERO, raio, Color(0.1, 0.16, 0.24, 0.28 * a))
			draw_arc(Vector2.ZERO, raio, 0, TAU, 64, Color(0.6, 0.8, 1.0, 0.5 * a), 2.0)
			draw_set_transform(Vector2.ZERO)
			for r in _riscos:
				var p: Vector2 = r
				if p.y > -150.0:
					draw_line(p, p + Vector2(-3, 14), Color(0.7, 0.88, 1.0, 0.55 * a), 1.5)
		"espinhos":
			draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
			draw_circle(Vector2.ZERO, raio, Color(0.55, 0.42, 0.25, 0.32 * a))
			draw_arc(Vector2.ZERO, raio, 0, TAU, 64, Color(0.85, 0.7, 0.4, 0.75 * a), 2.0)
			draw_set_transform(Vector2.ZERO)
			for e in _espinhos:
				var base: Vector2 = e[0]
				var h: float = e[1]
				var inc: float = e[2]
				var ponta := base + Vector2(sin(inc) * h, -cos(inc) * h)
				draw_colored_polygon(PackedVector2Array([base + Vector2(-3, 0), ponta, base + Vector2(3, 0)]), Color(0.42, 0.62, 0.32, 0.95 * a))
				draw_line(base, ponta, Color(0.85, 0.95, 0.6, 0.8 * a), 1.0)
		"cera":
			draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
			draw_circle(Vector2.ZERO, raio, Color(cor, 0.16 * a))
			draw_circle(Vector2.ZERO, raio * clampf(carga, 0.0, 1.0), Color(0.95, 0.75, 0.35, 0.3 * a))
			draw_arc(Vector2.ZERO, raio, 0, TAU, 64, Color(0.98, 0.82, 0.45, 0.95 * a), 3.0 if carga >= 1.0 else 2.0)
		_:
			var brilho := 0.75 + 0.25 * sin(_t * 9.0)
			draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
			draw_circle(Vector2.ZERO, raio, Color(1.0, 0.42, 0.15, 0.24 * a * brilho))
			draw_circle(Vector2.ZERO, raio * 0.55, Color(1.0, 0.7, 0.3, 0.22 * a * brilho))
			draw_arc(Vector2.ZERO, raio, 0, TAU, 64, Color(1.0, 0.6, 0.25, 0.8 * a), 2.0)
