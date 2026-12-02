extends Node2D
## Desenho provisorio das supremas do Mago, ate o Codex entregar a arte (pedido em
## docs/arte/pedidos/skills-mago.md, secao "Vertentes e supremas"). Sem class_name: o kit
## usa preload.
##   "fornalha"    Boca de Fornalha: a grelha de ferro que se abre no chao, esquenta
##                 enquanto puxa o ar e, em subir(), solta a labareda de Lume para o alto.
##   "redemoinho"  Redemoinho de Lume: poeira de estrada e riscos de Lume girando em volta
##                 de `alvo` (o mago), ate o kit chamar dissipar().
## Uso: var s := Suprema.new(); s.estilo = "fornalha"; s.raio = 170; mundo.add_child(s)

var estilo := "fornalha"
var raio := 170.0
## fornalha: segundos ate a labareda (a grelha esquenta nesse tempo); redemoinho: quanto gira.
var duracao := 1.2
var cor := Color(0.47, 0.86, 0.9)
## redemoinho: quem ele acompanha.
var alvo: Node2D
var _t := 0.0
var _subiu := -1.0
var _saindo := -1.0
var _riscos: Array = []

const BRASA := Color(1.0, 0.6, 0.29)
const AREIA := Color(0.79, 0.64, 0.42)
const FERRO := Color(0.13, 0.11, 0.1)

func _ready() -> void:
	z_index = -1 if estilo == "fornalha" else 3
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat
	if estilo == "redemoinho":
		# [angulo inicial, altura (px acima do chao), comprimento do risco (rad), e Lume?]
		for i in 30:
			_riscos.append([randf() * TAU, randf_range(0.0, 70.0), randf_range(0.5, 1.2), i % 3 == 0])

## Fornalha: a labareda sobe (0,7 s) e o desenho some.
func subir() -> void:
	if _subiu < 0.0:
		_subiu = 0.0
		z_index = 3

## Comeca a sumir (0,3 s). O kit chama pelo _dissipar() comum.
func dissipar() -> void:
	if _saindo < 0.0:
		_saindo = 0.0

func _process(delta: float) -> void:
	_t += delta
	if estilo == "redemoinho" and alvo != null and is_instance_valid(alvo):
		global_position = alvo.global_position
	if _subiu >= 0.0:
		_subiu += delta
		if _subiu >= 0.7:
			queue_free()
			return
	if _saindo >= 0.0:
		_saindo += delta
		if _saindo >= 0.3:
			queue_free()
			return
	# rede de seguranca: o aviso foi cancelado (troca de mapa, teste) e ninguem chamou subir()
	if _t > duracao + 3.0:
		queue_free()
		return
	queue_redraw()

func _alfa() -> float:
	var a := clampf(_t / 0.15, 0.0, 1.0)
	if _saindo >= 0.0:
		a *= 1.0 - _saindo / 0.3
	return a

func _draw() -> void:
	if estilo == "fornalha":
		_desenhar_fornalha()
	else:
		_desenhar_redemoinho()

func _desenhar_fornalha() -> void:
	var a := _alfa()
	var k := clampf(_t / maxf(0.01, duracao), 0.0, 1.0)
	var pulso := 0.8 + 0.2 * sin(_t * (8.0 + 10.0 * k))
	var quente := BRASA.lerp(Color(0.85, 0.97, 1.0), k * 0.6)
	if _subiu >= 0.0:
		a *= 1.0 - clampf(_subiu / 0.7, 0.0, 1.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	# boca de ferro e o fogo por baixo da grelha
	draw_circle(Vector2.ZERO, raio, Color(FERRO, 0.55 * a))
	draw_circle(Vector2.ZERO, raio * 0.92, Color(quente, (0.15 + 0.45 * k) * a * pulso))
	draw_circle(Vector2.ZERO, raio * 0.45 * (0.4 + 0.6 * k), Color(cor, (0.2 + 0.5 * k) * a))
	# barras da grelha
	for i in range(-3, 4):
		var y := i * raio * 0.24
		var meia := sqrt(maxf(0.0, raio * raio * 0.85 - y * y))
		draw_line(Vector2(-meia, y), Vector2(meia, y), Color(FERRO, 0.9 * a), 5.0)
	draw_arc(Vector2.ZERO, raio, 0, TAU, 64, Color(0.35, 0.3, 0.27, 0.95 * a), 6.0)
	draw_arc(Vector2.ZERO, raio, 0, TAU, 64, Color(quente, 0.8 * a), 2.0)
	if _subiu >= 0.0:
		# anel que corre pelo chao quando a labareda sobe
		var s := clampf(_subiu / 0.7, 0.0, 1.0)
		draw_arc(Vector2.ZERO, raio * (1.0 + 0.6 * s), 0, TAU, 64, Color(quente, 0.7 * (1.0 - s)), 4.0)
	draw_set_transform(Vector2.ZERO)
	if _subiu >= 0.0:
		# a labareda: coluna que sobe e afina
		var s := clampf(_subiu / 0.7, 0.0, 1.0)
		var alto := 380.0 * minf(1.0, s * 5.0)
		var largo := raio * 1.1 * (1.0 - 0.7 * s)
		var base := Color(BRASA, 0.85 * (1.0 - s))
		var topo := Color(cor, 0.0)
		draw_polygon(PackedVector2Array([Vector2(-largo, 0), Vector2(largo, 0), Vector2(largo * 0.35, -alto), Vector2(-largo * 0.35, -alto)]),
			PackedColorArray([base, base, topo, topo]))
		var miolo := Color(0.9, 1.0, 1.0, 0.9 * (1.0 - s))
		draw_polygon(PackedVector2Array([Vector2(-largo * 0.35, 0), Vector2(largo * 0.35, 0), Vector2(largo * 0.1, -alto * 0.9), Vector2(-largo * 0.1, -alto * 0.9)]),
			PackedColorArray([miolo, miolo, Color(miolo, 0.0), Color(miolo, 0.0)]))

func _desenhar_redemoinho() -> void:
	var a := _alfa()
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, raio, Color(AREIA, 0.16 * a))
	draw_arc(Vector2.ZERO, raio, 0, TAU, 64, Color(AREIA, 0.45 * a), 2.0)
	draw_set_transform(Vector2.ZERO)
	# riscos girando: o funil abre para cima, como o redemoinho da estrada
	for r in _riscos:
		var h: float = r[1]
		var rr := raio * (0.45 + h / 140.0)
		var ang: float = r[0] + _t * (11.0 - h * 0.05)
		var comp: float = r[2]
		var pts := PackedVector2Array()
		for j in 5:
			var t := ang + comp * j / 4.0
			pts.append(Vector2(cos(t) * rr, sin(t) * rr * 0.5 - h - 6.0))
		var c := Color(cor, 0.85 * a) if r[3] else Color(AREIA, 0.6 * a)
		draw_polyline(pts, c, 2.5 if r[3] else 2.0)
