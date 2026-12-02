class_name Projectile
extends Area2D
## Projetil (tiro, chumbo, flecha, fagulha de Lume, luz votiva, moeda do Cobrador).
## O desenho de voo vem de assets/sprites/projeteis_anime.png (estilos em
## data/efeitos.json, "projeteis"); sem a folha, um risco de luz na cor do projetil.

var velocity := Vector2.ZERO
var damage := 10
var team := Combat.TEAM_JOGADOR
var pierce := 0
var crit := false
var lifetime := 0.9
var color := Color(1.0, 0.85, 0.45)
var width := 2.5
var length := 14.0
var knock := 40.0
var shooter: Node = null
var height := 20.0  # altura visual do projetil acima do chao (a colisao fica no chao)
var style := "tiro"  # tiro | flecha | lume | graca | moeda (data/efeitos.json)
var escala := 1.0    # tamanho do desenho (flecha retesada, brasa carregada)
## Chamado a cada acerto: func(alvo: Actor, dano: int). Para Foco, Folego, estados...
var ao_acertar: Callable
## Chamado quando some (fim do alcance, parede ou ultimo acerto): func(pos: Vector2).
var ao_terminar: Callable
var _hit := {}
var _tempo_voo := 0.0
var _terminou := false

static var _folha: Texture2D
static var _estilos: Dictionary = {}

static func _carregar() -> void:
	if not _estilos.is_empty():
		return
	var p: Dictionary = EfeitoAnime.dados().get("projeteis", {})
	_estilos = p.get("estilos", {"_": {}})
	var caminho: String = p.get("folha", "")
	if caminho != "" and ResourceLoader.exists(caminho):
		_folha = load(caminho)

func _ready() -> void:
	_carregar()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 8.0 if style == "moeda" else 5.0
	cs.shape = c
	add_child(cs)
	collision_layer = 0
	collision_mask = Combat.LAYER_MUNDO | (Combat.LAYER_INIMIGO if team == Combat.TEAM_JOGADOR else Combat.LAYER_JOGADOR)
	body_entered.connect(_on_body)
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat
	z_index = 2

func _physics_process(delta: float) -> void:
	_tempo_voo += delta
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		_terminar()
	queue_redraw()

func _terminar() -> void:
	if _terminou:
		return
	_terminou = true
	if ao_terminar.is_valid():
		ao_terminar.call(global_position)
	queue_free()

func _on_body(body: Node) -> void:
	if _terminou:
		return
	if body is Actor:
		if body.team == team or _hit.has(body) or not body.alive:
			return
		_hit[body] = true
		var fonte: Node = shooter if is_instance_valid(shooter) else null
		body.take_damage(damage, fonte, crit, velocity.normalized() * knock)
		if ao_acertar.is_valid():
			ao_acertar.call(body, damage)
		if pierce <= 0:
			_terminar()
		pierce -= 1
	else:
		_terminar()  # parede, caixote

func _draw() -> void:
	draw_circle(Vector2.ZERO, 3.0, Color(0, 0, 0, 0.3))
	var e: Dictionary = _estilos.get(style, {})
	if _folha and not e.is_empty():
		var q: Array = EfeitoAnime.dados().get("projeteis", {}).get("quadro", [64, 32])
		var nao_gira: bool = e.get("nao_gira", false)
		draw_set_transform(Vector2(0, -height), 0.0 if nao_gira else velocity.angle())
		var i := int(_tempo_voo * 18.0) % 4
		var origem := Rect2(i * q[0], int(e.linha) * q[1], q[0], q[1])
		var medida := Vector2(e.medida[0], e.medida[1]) * escala
		var ancora := 0.5 if nao_gira else 0.8
		draw_texture_rect_region(_folha, Rect2(-medida * Vector2(ancora, 0.5), medida), origem, color.lerp(Color.WHITE, 0.65))
		return
	draw_set_transform(Vector2(0, -height))
	if style == "moeda":
		draw_circle(Vector2.ZERO, 7.0, Color(0.1, 0.08, 0.02))
		draw_circle(Vector2.ZERO, 5.5, color)
		draw_circle(Vector2(-1.5, -1.5), 2.0, Color(1, 1, 0.8))
		return
	var d := velocity.normalized()
	draw_line(-d * length * escala, Vector2.ZERO, Color(color, 0.35), width * 2.2 * escala)
	draw_line(-d * length * 0.6 * escala, Vector2.ZERO, color, width * escala)
	draw_circle(Vector2.ZERO, width * 0.9 * escala, Color(1, 1, 0.9))
