extends Node2D
## Armadilhas do Arqueiro no chao (kit_arqueiro.gd):
##   "estrepes"  Estrepes de Aroeira e Pulo de Moita: a area fica `duracao` s e, a cada
##               0,25 s, chama aura.call(centro, raio) (o kit aplica lentidao e sangramento).
##   "arapuca"   arapuca de vara e corda: o primeiro inimigo que pisa (gatilho + raio do
##               alvo) chama ao_disparar.call(alvo); armada, espera ate `duracao` s.
## A Corda de Arrasto puxa o alvo para a armadilha mais perto (ativa()).
##
## Arte provisoria: estrepes, laco e vara desenhados aqui, na cor da classe. Pedido ao
## Codex em docs/arte/pedidos/skills-arqueiro.md.

const MADEIRA := Color("#6b4a2b")
const CORDA := Color("#c9a46a")
const ESPINHO := Color("#7a2e22")

var estilo := "estrepes"
var raio := 80.0
var gatilho := 24.0
var duracao := 5.0
var cor := Color("#bed69a")
var aura: Callable
var ao_disparar: Callable
var _t := 0.0
var _tique := 0.0
var _sumindo := false
var _fechou := false
var _pontas: Array = []

func _ready() -> void:
	add_to_group("armadilhas_arqueiro")
	z_index = -1
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat
	if estilo == "estrepes":
		var n := int(raio * 0.32) + 6
		for i in n:
			var a := randf() * TAU
			var r := sqrt(randf()) * raio * 0.92
			_pontas.append([Vector2(cos(a) * r, sin(a) * r * 0.5), randf() * TAU])

func ativa() -> bool:
	return not _sumindo

## O ponto esta dentro dos estrepes (bonus da Flechada no grau 3).
func contem(ponto: Vector2) -> bool:
	return not _sumindo and estilo == "estrepes" and Combat.iso_dist(ponto, global_position) <= raio

func _physics_process(delta: float) -> void:
	if _sumindo:
		return
	_t += delta
	if estilo == "estrepes":
		_tique -= delta
		if _tique <= 0.0:
			_tique = 0.25
			if aura.is_valid():
				aura.call(global_position, raio)
	else:
		for a in Combat.actors_of(get_tree(), Combat.TEAM_INIMIGO):
			if Combat.iso_dist(a.global_position, global_position) <= gatilho + a.hit_radius:
				disparar(a)
				break
	if _t >= duracao:
		recolher()

func _process(_delta: float) -> void:
	queue_redraw()

func disparar(alvo: Node) -> void:
	if _sumindo:
		return
	_fechou = true
	if ao_disparar.is_valid():
		ao_disparar.call(alvo)
	recolher(0.45)

## Tira a armadilha do chao (fim do tempo, disparou ou passou do limite de arapucas).
func recolher(espera := 0.0) -> void:
	if _sumindo:
		return
	_sumindo = true
	var tw := create_tween()
	if espera > 0.0:
		tw.tween_interval(espera)
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	tw.tween_callback(queue_free)

func _draw() -> void:
	if estilo == "estrepes":
		_desenhar_estrepes()
	else:
		_desenhar_arapuca()

func _desenhar_estrepes() -> void:
	var fim := clampf((duracao - _t) / 0.6, 0.0, 1.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, raio, Color(cor, 0.07 * fim))
	draw_arc(Vector2.ZERO, raio, 0, TAU, 48, Color(cor, 0.45 * fim), 1.5)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	for pt in _pontas:
		var c: Vector2 = pt[0]
		var giro: float = pt[1]
		for k in 3:
			var d := Vector2.from_angle(giro + k * TAU / 3.0) * 5.0 * Vector2(1, 0.6)
			draw_line(c, c + d, ESPINHO, 2.0)
		draw_line(c, c + Vector2(0, -5), Color("#a8743f"), 1.6)

func _desenhar_arapuca() -> void:
	# laco de corda no chao, vara envergada e o pino do gatilho
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	var r := gatilho * (0.55 if _fechou else 1.0)
	draw_circle(Vector2.ZERO, gatilho + 6.0, Color(cor, 0.08))
	draw_arc(Vector2.ZERO, r, 0, TAU, 32, CORDA, 2.2)
	draw_arc(Vector2.ZERO, r - 3.0, 0, TAU, 32, Color(CORDA, 0.35), 1.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	var base := Vector2(-gatilho - 8.0, 2.0)
	var ponta := Vector2(-4.0, -38.0) if not _fechou else Vector2(-gatilho - 4.0, -44.0)
	var meio := (base + ponta) * 0.5 + Vector2(-10.0, 0.0)
	draw_polyline(PackedVector2Array([base, meio, ponta]), MADEIRA, 3.0)
	draw_line(ponta, Vector2(0, -r * 0.5), Color(CORDA, 0.8), 1.4)
	draw_line(Vector2(gatilho * 0.6, 0), Vector2(gatilho * 0.6, -9), MADEIRA, 2.0)
	if not _fechou:
		var pisca := 0.5 + 0.5 * sin(_t * 4.0)
		draw_circle(Vector2(0, -2), 2.5, Color(cor, 0.4 + 0.4 * pisca))
