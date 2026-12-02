extends Node2D
## Zona no chao do Acolito, com desenho provisorio ate o Codex entregar a arte (pedido em
## docs/arte/pedidos/skills-acolito.md). Sem class_name: o kit usa preload.
##   "vela"       Vela de Novena: a vela acesa fincada no chao e a luz em volta
##   "velas"      Exercito de Velas: anel de velas acesas em volta do circulo
##   "incenso"    nuvem de incenso que fica no chao (Turibulo Aceso, grau 3)
##   "sacristia"  Sacristia Aberta: circulo de abrigo riscado no chao
## A zona fica rente ao chao (z -1); as velas sao nos proprios, irmaos da zona no mundo
## (o mundo ordena por Y), para quem passa atras delas ficar atras.
## `ao_tique` e chamado a cada `intervalo` segundos enquanto a zona dura; `ao_fim` uma
## vez, quando ela apaga (fim do tempo ou encerrar()).

var raio := 90.0
var duracao := 5.0
var estilo := "vela"
var cor := Color("#ffe3a1")
var intervalo := 0.5
## Quantas velas no anel do Exercito de Velas.
var velas := 12
var ao_tique: Callable
var ao_fim: Callable
var _t := 0.0
var _tique := 0.0
var _saindo := -1.0
var _fumaca: Array = []
var _velas: Array = []
var _luz: PointLight2D

func _ready() -> void:
	z_index = 2 if estilo == "incenso" else -1
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat
	if estilo == "incenso":
		for i in int(clampf(raio * 0.12, 8, 18)):
			_fumaca.append([_ponto_dentro(0.8), randf_range(16, 30), randf() * TAU, randf_range(0.6, 1.3)])
	if estilo == "vela":
		_acender_luz(Vector2(0, -40), 1.6, 0.85)
	elif estilo == "velas":
		_acender_luz(Vector2(0, -30), raio / 48.0, 0.75)
	elif estilo == "sacristia":
		_acender_luz(Vector2(0, -20), raio / 60.0, 0.35)
	# as velas saem no fim do quadro, quando a zona ja tem a posicao final no mundo
	_fincar_velas.call_deferred()

func _fincar_velas() -> void:
	if _saindo >= 0.0 or not is_inside_tree():
		return
	if estilo == "vela":
		_por_vela(Vector2.ZERO, 1.35)
	elif estilo == "velas":
		for i in velas:
			var ang := TAU * i / float(velas)
			_por_vela(Vector2(cos(ang), sin(ang) * 0.5) * raio * 0.92, 1.1)

func _ponto_dentro(f := 0.95) -> Vector2:
	var ang := randf() * TAU
	var r := sqrt(randf()) * raio * f
	return Vector2(cos(ang) * r, sin(ang) * r * 0.5)

func _por_vela(onde: Vector2, tamanho: float) -> void:
	var v := _Vela.new()
	v.tamanho = tamanho
	v.cor = cor
	v.position = position + onde
	_velas.append(v)
	get_parent().add_child(v)

func _acender_luz(onde: Vector2, escala: float, energia: float) -> void:
	_luz = PointLight2D.new()
	_luz.texture = Level._light_texture()
	_luz.color = cor
	_luz.energy = energia
	_luz.texture_scale = escala
	_luz.position = onde
	add_child(_luz)

## Comeca a apagar (0,3 s). Chama `ao_fim` uma vez.
func encerrar() -> void:
	if _saindo >= 0.0:
		return
	_saindo = 0.0
	for v in _velas:
		if is_instance_valid(v):
			v.apagar()
	if ao_fim.is_valid():
		ao_fim.call()

func ativa() -> bool:
	return _saindo < 0.0

func _process(delta: float) -> void:
	_t += delta
	if _saindo >= 0.0:
		_saindo += delta
		if _luz:
			_luz.energy *= 0.85
		if _saindo >= 0.3:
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
		_luz.energy = maxf(0.0, _luz.energy + sin(_t * 23.0) * 0.01)
	if estilo == "incenso":
		for f in _fumaca:
			f[0] += Vector2(sin(_t * f[3] + f[2]) * 6.0, -4.0) * delta
			if f[0].y < -raio * 0.5:
				f[0] = _ponto_dentro(0.8)
	queue_redraw()

func _alfa() -> float:
	var a := clampf(_t / 0.18, 0.0, 1.0)
	if _saindo >= 0.0:
		a *= 1.0 - _saindo / 0.3
	return a

func _draw() -> void:
	var a := _alfa()
	var pulso := 0.85 + 0.15 * sin(_t * 5.0)
	match estilo:
		"vela":
			draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
			draw_circle(Vector2.ZERO, raio, Color(cor, 0.10 * a * pulso))
			draw_circle(Vector2.ZERO, raio * 0.45, Color(1.0, 0.92, 0.7, 0.10 * a * pulso))
			draw_arc(Vector2.ZERO, raio, 0, TAU, 64, Color(cor, 0.7 * a), 2.0)
		"velas":
			draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
			draw_circle(Vector2.ZERO, raio, Color(cor, 0.12 * a * pulso))
			draw_arc(Vector2.ZERO, raio, 0, TAU, 72, Color(cor, 0.85 * a), 3.0)
			draw_arc(Vector2.ZERO, raio * 0.82, 0, TAU, 72, Color(1.0, 0.95, 0.8, 0.35 * a), 1.5)
		"incenso":
			draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
			draw_circle(Vector2.ZERO, raio, Color(0.82, 0.8, 0.74, 0.16 * a))
			draw_arc(Vector2.ZERO, raio, 0, TAU, 56, Color(0.9, 0.86, 0.76, 0.35 * a), 1.5)
			draw_set_transform(Vector2.ZERO)
			for f in _fumaca:
				var pt: Vector2 = f[0]
				var r: float = f[1]
				draw_circle(pt + Vector2(0, -10), r, Color(0.9, 0.88, 0.82, 0.13 * a))
				draw_circle(pt + Vector2(r * 0.3, -14), r * 0.6, Color(1.0, 0.97, 0.9, 0.10 * a))
		"sacristia":
			draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
			draw_circle(Vector2.ZERO, raio, Color(cor, 0.08 * a))
			# giz riscado: tracos curtos em volta, como porta de sacristia desenhada no chao
			for i in 36:
				var ang := TAU * i / 36.0 + _t * 0.15
				draw_arc(Vector2.ZERO, raio, ang, ang + TAU / 36.0 * 0.62, 4, Color(0.96, 0.93, 0.84, 0.85 * a), 2.0)
			draw_arc(Vector2.ZERO, raio * 0.9, 0, TAU, 64, Color(cor, 0.4 * a * pulso), 1.0)
			draw_set_transform(Vector2.ZERO)
			# a porta: um arco riscado no lado de baixo do circulo
			var base := Vector2(0, raio * 0.5)
			draw_rect(Rect2(base + Vector2(-11, -26), Vector2(22, 26)), Color(0.96, 0.93, 0.84, 0.75 * a), false, 1.5)
			draw_arc(base + Vector2(0, -26), 11.0, PI, TAU, 12, Color(0.96, 0.93, 0.84, 0.75 * a), 1.5)

## Uma vela acesa no chao (desenho provisorio): toco de cera, pavio e chama que tremula.
class _Vela extends Node2D:
	var tamanho := 1.0
	var cor := Color("#ffe3a1")
	var _t := 0.0
	var _apagando := -1.0

	func _ready() -> void:
		var mat := CanvasItemMaterial.new()
		mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		material = mat
		_t = randf() * 3.0
		scale = Vector2(1.0, 0.2)
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK)

	func apagar() -> void:
		if _apagando < 0.0:
			_apagando = 0.0

	func _process(delta: float) -> void:
		_t += delta
		if _apagando >= 0.0:
			_apagando += delta
			modulate.a = 1.0 - _apagando / 0.3
			if _apagando >= 0.3:
				queue_free()
				return
		queue_redraw()

	func _draw() -> void:
		var s := tamanho
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.45))
		draw_circle(Vector2.ZERO, 7.0 * s, Color(0, 0, 0, 0.35))
		draw_set_transform(Vector2.ZERO)
		# cera
		var w := 6.0 * s
		var h := 22.0 * s
		draw_rect(Rect2(-w / 2.0, -h, w, h), Color("#efe4c8"))
		draw_rect(Rect2(-w / 2.0, -h, w * 0.35, h), Color("#fff8e6"))
		draw_rect(Rect2(-w / 2.0, -h, w, h), Color("#8a7a5a"), false, 1.0)
		# pavio e chama
		draw_line(Vector2(0, -h), Vector2(0, -h - 3.0 * s), Color("#2a1c10"), 1.0)
		if _apagando < 0.0:
			var o := sin(_t * 17.0) * 1.2 * s
			var topo := Vector2(o, -h - 13.0 * s)
			var chama := PackedVector2Array([Vector2(-3.2 * s, -h - 3.0 * s), topo, Vector2(3.2 * s, -h - 3.0 * s), Vector2(0, -h + 0.5)])
			draw_colored_polygon(chama, Color(cor.r, cor.g * 0.85, cor.b * 0.5, 0.95))
			draw_circle(Vector2(o * 0.4, -h - 5.5 * s), 1.8 * s, Color(1, 1, 0.9))
			draw_circle(Vector2(o * 0.5, -h - 6.0 * s), 6.0 * s, Color(cor, 0.18))
