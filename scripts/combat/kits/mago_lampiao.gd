extends Node2D
## Lampiao de Esquina do Mago: um poste de Lume fincado no chao que clareia a esquina e
## solta uma fagulha no inimigo mais perto a cada `intervalo`. Nao e alvo (nao tem vida):
## apaga quando o tempo acaba, quando o dono planta outro ou quando o dono some.
## Com `estouro` > 0, avisa no chao 0,5 s antes e estoura em area ao apagar.
## Desenho provisorio: o poste do cenario (assets/sprites/poste_lume.png) e uma luz na
## cor da classe; pedido de arte em docs/arte/pedidos/skills-mago.md e mobs.md.
## Sem class_name: o kit usa preload.

var dono: Node2D
var dano := 16
var intervalo := 1.0
var alcance := 300.0
var duracao := 8.0
var estouro := 0
var raio_estouro := 90.0
var cor := Color(0.47, 0.86, 0.9)
## func(alvo, dano) a cada fagulha que acerta (marcas do Ensaio, pragas, letras).
var ao_acertar: Callable
var _t := 0.0
var _tiro := 0.35
var _avisou := false
var _apagando := false
var _luz: PointLight2D
var _poste: Sprite2D

func _ready() -> void:
	_poste = Sprite2D.new()
	_poste.texture = load("res://assets/sprites/poste_lume.png")
	_poste.centered = false
	_poste.offset = Vector2(-10, -88)
	_poste.scale = Vector2(0.85, 0.85)
	add_child(_poste)
	_luz = PointLight2D.new()
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var tx := GradientTexture2D.new()
	tx.gradient = g
	tx.fill = GradientTexture2D.FILL_RADIAL
	tx.fill_from = Vector2(0.5, 0.5)
	tx.fill_to = Vector2(1.0, 0.5)
	tx.width = 128
	tx.height = 128
	_luz.texture = tx
	_luz.color = cor
	_luz.energy = 0.9
	_luz.texture_scale = 2.4
	_luz.position = Vector2(0, -62)
	add_child(_luz)
	scale = Vector2(1.0, 0.2)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK)

func _physics_process(delta: float) -> void:
	if _apagando:
		return
	_t += delta
	if not is_instance_valid(dono) or not dono.get("alive"):
		apagar(false)
		return
	_tiro -= delta
	if _tiro <= 0.0:
		_tiro = intervalo
		_disparar()
	if estouro > 0 and not _avisou and _t >= duracao - 0.5:
		_avisou = true
		var t := Telegraph.new()
		t.shape = "circle"
		t.radius = raio_estouro
		t.duration = 0.5
		t.color = cor
		get_parent().add_child(t)
		t.global_position = global_position
	if _t >= duracao:
		apagar(true)
	queue_redraw()

func _disparar() -> void:
	var alvos := Combat.nearest(get_tree(), global_position, Combat.TEAM_INIMIGO, alcance, 1)
	if alvos.is_empty():
		return
	var a: Node2D = alvos[0]
	var dir := (a.global_position - global_position).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT
	var pr := Projectile.new()
	pr.team = Combat.TEAM_JOGADOR
	pr.damage = dano
	pr.shooter = dono
	pr.style = "lume"
	pr.velocity = dir * 520.0
	pr.lifetime = alcance * 1.15 / 520.0
	pr.color = cor
	pr.height = 58.0
	pr.escala = 0.8
	if ao_acertar.is_valid():
		pr.ao_acertar = ao_acertar
	get_parent().add_child(pr)
	pr.global_position = global_position + dir * 8.0
	if _luz:
		_luz.energy = 1.5
		create_tween().tween_property(_luz, "energy", 0.9, 0.25)

## Apaga o lampiao; com `estourar` (fim do tempo ou troca), solta o estouro do grau 3.
func apagar(estourar := true) -> void:
	if _apagando:
		return
	_apagando = true
	if estourar and estouro > 0 and is_instance_valid(dono):
		for a in Combat.alvos_circulo(get_tree(), global_position, raio_estouro, Combat.TEAM_INIMIGO):
			a.take_damage(estouro, dono, false, Combat.empurrao(global_position, a, 200.0))
			if ao_acertar.is_valid():
				ao_acertar.call(a, estouro)
		Fx.tecnica(get_parent(), "cartucho", global_position + Vector2(0, -33), Vector2.RIGHT, raio_estouro * 1.72, cor)
		Events.screen_shake.emit(5.0)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.35)
	tw.tween_callback(queue_free)

func _draw() -> void:
	if _apagando:
		return
	# halo na cabeca do poste, pulsando
	var p := 0.8 + 0.2 * sin(_t * 6.0)
	draw_circle(Vector2(0, -66), 9.0 * p, Color(cor, 0.35))
	draw_circle(Vector2(0, -66), 4.0, Color(1, 1, 1, 0.85))
	# tempo restante: um arco fino no chao
	var resta := clampf(1.0 - _t / maxf(0.1, duracao), 0.0, 1.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
	draw_arc(Vector2.ZERO, 16.0, -PI / 2, -PI / 2 + TAU * resta, 32, Color(cor, 0.8), 2.0)
