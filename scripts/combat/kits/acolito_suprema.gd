extends Node2D
## Desenho provisorio das supremas das vertentes do Acolito, ate o Codex entregar a arte
## (pedido em docs/arte/pedidos/skills-acolito.md, "Vertentes e supremas"). Sem class_name:
## o kit usa preload.
##   "trevas"    Oficio de Trevas (Penitencia): sombra no chao que escurece a cada vela
##               apagada e, acima da cabeca, o tenebrario de 7 velas em triangulo. No
##               estalo final (`escuro`), a vela do alto some e um anel escuro abre no chao.
##   "barra"     Quebra da Barra (Esconjuro): anel de madrugada que abre do centro, raios
##               rentes ao chao e a claridade que fica.
##   "corrente"  Corrente de Oracao (Misericordia): aura no chao, contas do terco girando
##               nos pes e um fio de contas ate cada aliado ligado (`ligados`).
## "trevas" e "corrente" seguem `seguir` (o Acolito). `ao_tique` e chamado a cada
## `intervalo` segundos enquanto dura; `ao_fim`, uma vez, quando apaga.

const MADEIRA := Color("#5a3a22")
const CERA := Color("#efe4c8")
const MADRUGADA := Color("#f6c9a0")

var estilo := "trevas"
var raio := 120.0
var duracao := 2.0
var cor := Color("#ffe3a1")
var intervalo := 0.5
var seguir: Node2D
var ao_tique: Callable
var ao_fim: Callable
## Oficio de Trevas: total de velas do tenebrario, quantas ja apagaram e o estalo final.
var velas := 7
var apagadas := 0
var escuro := false
## Corrente de Oracao: aliados ligados agora (o kit atualiza a cada quadro).
var ligados: Array = []

var _t := 0.0
var _tique := 0.0
var _saindo := -1.0
var _escuro_t := -1.0
var _alto: Node2D
var _luz: PointLight2D

func _ready() -> void:
	z_index = -1
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat
	# o que fica no alto (tenebrario, fio de contas) passa por cima dos atores
	_alto = Node2D.new()
	_alto.z_as_relative = false
	_alto.z_index = 4
	_alto.material = mat
	_alto.draw.connect(_desenhar_alto)
	add_child(_alto)
	match estilo:
		"barra":
			_acender_luz(raio / 40.0, 1.1, MADRUGADA)
		"corrente":
			_acender_luz(raio / 70.0, 0.55, cor)
	_seguir()

func _acender_luz(escala: float, energia: float, c: Color) -> void:
	_luz = PointLight2D.new()
	_luz.texture = Level._light_texture()
	_luz.color = c
	_luz.energy = energia
	_luz.texture_scale = escala
	_luz.position = Vector2(0, -20)
	add_child(_luz)

## Comeca a apagar (0,35 s). Chama `ao_fim` uma vez.
func encerrar() -> void:
	if _saindo >= 0.0:
		return
	_saindo = 0.0
	if ao_fim.is_valid():
		ao_fim.call()

func dissipar() -> void:
	encerrar()

func ativa() -> bool:
	return _saindo < 0.0

func _seguir() -> void:
	if seguir != null and is_instance_valid(seguir):
		global_position = seguir.global_position

func _process(delta: float) -> void:
	_t += delta
	_seguir()
	if escuro:
		_escuro_t = 0.0 if _escuro_t < 0.0 else _escuro_t + delta
	if _saindo >= 0.0:
		_saindo += delta
		if _luz:
			_luz.energy *= 0.85
		if _saindo >= 0.35:
			queue_free()
			return
	else:
		if ao_tique.is_valid():
			_tique += delta
			while _tique >= intervalo and _saindo < 0.0:
				_tique -= intervalo
				ao_tique.call()
		if _t >= duracao:
			encerrar()
	if _luz:
		_luz.energy = maxf(0.0, _luz.energy + sin(_t * 19.0) * 0.01)
	queue_redraw()
	_alto.queue_redraw()

func _alfa() -> float:
	var a := clampf(_t / 0.15, 0.0, 1.0)
	if _saindo >= 0.0:
		a *= 1.0 - _saindo / 0.35
	return a

# --- chao -----------------------------------------------------------------------------
func _draw() -> void:
	var a := _alfa()
	var pulso := 0.85 + 0.15 * sin(_t * 5.0)
	match estilo:
		"trevas":
			var k := clampf(float(apagadas) / float(maxi(1, velas - 1)), 0.0, 1.0)
			draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
			draw_circle(Vector2.ZERO, raio, Color(0.04, 0.02, 0.06, (0.10 + 0.28 * k) * a))
			draw_arc(Vector2.ZERO, raio, 0, TAU, 64, Color(cor, (0.65 - 0.45 * k) * a), 2.0)
			# o bordao gira: um rastro curto de luz de vela que acompanha os golpes
			var ang := _t * 14.0
			draw_arc(Vector2.ZERO, raio * 0.55, ang, ang + 1.4, 16, Color(cor, 0.55 * a * (1.0 - k * 0.5)), 5.0)
			if _escuro_t >= 0.0:
				var e := clampf(_escuro_t / 0.35, 0.0, 1.0)
				draw_circle(Vector2.ZERO, raio * (0.4 + 1.0 * e), Color(0.02, 0.0, 0.03, 0.35 * (1.0 - e) * a))
				draw_arc(Vector2.ZERO, raio * (0.4 + 1.0 * e), 0, TAU, 72, Color(cor, 0.9 * (1.0 - e) * a), 4.0)
		"barra":
			var e := ease(clampf(_t / 0.35, 0.0, 1.0), 0.4)
			draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
			draw_circle(Vector2.ZERO, raio * e, Color(MADRUGADA, 0.16 * a * pulso))
			draw_circle(Vector2.ZERO, raio * e * 0.5, Color(1.0, 0.97, 0.88, 0.10 * a * pulso))
			# raios da madrugada, rentes ao chao, girando devagar
			for i in 16:
				var ang := TAU * i / 16.0 + _t * 0.25
				var de := Vector2.from_angle(ang) * raio * 0.12
				var ate := Vector2.from_angle(ang) * raio * e * (0.9 + 0.1 * sin(_t * 6.0 + i))
				draw_line(de, ate, Color(1.0, 0.95, 0.8, 0.22 * a), 3.0 if i % 2 == 0 else 1.5)
			draw_arc(Vector2.ZERO, raio * e, 0, TAU, 72, Color(1.0, 0.96, 0.86, (0.9 - 0.5 * e) * a), 3.0)
			if _t < 0.35:
				draw_arc(Vector2.ZERO, raio * e, 0, TAU, 72, Color(MADRUGADA, 0.8 * a), 9.0 * (1.0 - e) + 2.0)
		"corrente":
			draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
			draw_circle(Vector2.ZERO, raio, Color(cor, 0.05 * a * pulso))
			draw_arc(Vector2.ZERO, raio, 0, TAU, 72, Color(cor, 0.35 * a), 1.5)
			# as contas do terco girando em volta dos pes
			var n := 20
			for i in n:
				var ang := TAU * i / float(n) + _t * 0.8
				var pt := Vector2.from_angle(ang) * 34.0
				draw_circle(pt, 3.2 if i % 10 == 0 else 2.2, Color(cor, 0.9 * a))

# --- alto ------------------------------------------------------------------------------
func _desenhar_alto() -> void:
	var a := _alfa()
	match estilo:
		"trevas":
			_tenebrario(a)
		"corrente":
			_fios(a)

## O tenebrario: triangulo de madeira com 3 velas em cada lado e 1 no alto. Apagam
## alternando os lados, de baixo para cima; a do alto some no escuro e volta no fim.
func _tenebrario(a: float) -> void:
	var topo := Vector2(0, -104)
	var esq := Vector2(-24, -74)
	var dir := Vector2(24, -74)
	var madeira := Color(MADEIRA, 0.95 * a)
	_alto.draw_line(esq, topo, madeira, 2.0)
	_alto.draw_line(dir, topo, madeira, 2.0)
	_alto.draw_line(esq, dir, madeira, 2.0)
	_alto.draw_line(Vector2(0, -74), Vector2(0, -66), madeira, 2.0)
	var lados := maxi(1, (velas - 1) / 2)
	var ordem: Array = []
	for i in lados:
		var f := (i + 0.6) / (lados + 0.6)
		ordem.append(esq.lerp(topo, f))
		ordem.append(dir.lerp(topo, f))
	for i in ordem.size():
		_vela(ordem[i], i >= apagadas, a)
	var alto_aceso := not escuro or _escuro_t > 0.45
	_vela(topo, alto_aceso, a, 1.2)

func _vela(onde: Vector2, acesa: bool, a: float, s := 1.0) -> void:
	var w := 3.0 * s
	var h := 8.0 * s
	_alto.draw_rect(Rect2(onde + Vector2(-w / 2.0, -h), Vector2(w, h)), Color(CERA, a))
	if acesa:
		var o := sin(_t * 17.0 + onde.x) * 0.8
		var pe := onde + Vector2(0, -h)
		var chama := PackedVector2Array([pe + Vector2(-2.0 * s, -1.0), pe + Vector2(o, -7.0 * s), pe + Vector2(2.0 * s, -1.0)])
		_alto.draw_colored_polygon(chama, Color(cor.r, cor.g * 0.85, cor.b * 0.5, 0.95 * a))
		_alto.draw_circle(pe + Vector2(o * 0.5, -3.0 * s), 5.0 * s, Color(cor, 0.2 * a))
	else:
		# fumacinha da vela que acabou de apagar
		var pe := onde + Vector2(0, -h)
		_alto.draw_line(pe, pe + Vector2(sin(_t * 4.0 + onde.x) * 2.0, -6.0), Color(0.75, 0.72, 0.68, 0.5 * a), 1.0)

## Corrente de Oracao: o fio de contas do Acolito ate cada aliado ligado, na altura do peito.
func _fios(a: float) -> void:
	var de := Vector2(0, -30)
	for l in ligados:
		if l == null or not is_instance_valid(l) or l == seguir:
			continue
		var ate: Vector2 = (l as Node2D).global_position - global_position + Vector2(0, -30)
		var dist := de.distance_to(ate)
		if dist < 8.0:
			continue
		_alto.draw_line(de, ate, Color(cor, 0.25 * a), 1.0)
		var n := int(dist / 12.0)
		for i in n:
			var k := (i + 0.5 + fmod(_t * 1.5, 1.0)) / float(n)
			if k > 1.0:
				k -= 1.0
			_alto.draw_circle(de.lerp(ate, k), 2.0, Color(cor, 0.85 * a))
