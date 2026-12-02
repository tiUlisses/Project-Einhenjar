extends Invocacao
## Chocalho de Isca do Arqueiro (kit_arqueiro.gd): um chocalho de boi fincado numa vara
## que provoca os inimigos em volta (estado "provocado", com o chocalho como fonte; as
## IAs vao bater nele). Chefes ouvem, mas nao vao. Aguenta `max_hp` golpes (cada golpe
## tira 1, qualquer que seja o dano) e, quando quebra ou cala, chama `ao_calar`.
##
## A peça de latão usa a mesma luz do cenário. As ondas de som mostram o alcance.

const LATAO := Color("#c9a046")

var raio := 130.0
var ao_calar: Callable
var _calou := false
var _tique := 0.0
var _t := 0.0

func _ready() -> void:
	atlas = "chocalho_de_isca"
	parado = true
	estilo = ""
	display_name = "Chocalho de Isca"
	super._ready()
	show_hp_bar = false
	aura = _chamar

func _chamar(delta: float) -> void:
	_t += delta
	_tique -= delta
	if _tique > 0.0:
		return
	_tique = 0.25
	for a in Combat.alvos_circulo(get_tree(), global_position, raio, Combat.TEAM_INIMIGO):
		if a.resiste_controle:
			continue  # chefe ouve, mas nao vai
		a.aplicar_estado("provocado", 0.5, 0.0, self)

## Cada golpe tira 1 (o chocalho aguenta N golpes); queimadura e sangria nao contam.
func take_damage(amount: int, source: Node = null, _crit: bool = false, _push: Vector2 = Vector2.ZERO, continuo := false) -> void:
	if not alive or amount <= 0 or continuo:
		return
	hp -= 1
	_flash = 0.1
	hurt_anim = 0.12
	if hp <= 0:
		die(source)

func _sumir() -> void:
	if not _calou:
		_calou = true
		if ao_calar.is_valid():
			ao_calar.call()
	super._sumir()

func _draw() -> void:
	# area da isca no chao
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, raio, Color(LATAO, 0.05))
	draw_arc(Vector2.ZERO, raio, 0, TAU, 56, Color(LATAO, 0.35), 1.5)
	if not no_porto_3d:
		draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	var topo := Vector2(7, -38)
	# ondas de som
	var fase := fmod(_t * 1.6, 1.0)
	for i in 2:
		var f := fmod(fase + i * 0.5, 1.0)
		var r := 10.0 + f * 22.0
		var a := (1.0 - f) * 0.8
		draw_arc(topo + Vector2(0, 8), r, -0.9, 0.9, 12, Color(LATAO, a), 1.6)
		draw_arc(topo + Vector2(0, 8), r, PI - 0.9, PI + 0.9, 12, Color(LATAO, a), 1.6)
	# golpes que ainda aguenta
	for i in max_hp:
		var c := LATAO if i < hp else Color(0.2, 0.2, 0.2, 0.6)
		draw_circle(Vector2(-6 + i * 6 - (max_hp - 3) * 3, -54), 2.2, c)
