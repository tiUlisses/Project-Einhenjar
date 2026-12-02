class_name Npc
extends Interactable
## Personagem nao jogavel: sprite de 8 direcoes que olha para o jogador por perto.
##
## Folha anime do Codex (assets/visuais/<sheet>.png: moradores com 10 colunas,
## repouso e caminhada) quando existe. Quem ainda nao tem folha anime usa o boneco
## em camadas de data/npcs.json ("look") ou a folha antiga, ate a arte chegar
## (fila em docs/arte/pedidos/npcs.md).

@export var sheet := "jangadeiro"
@export var display_name := ""
@export var base_facing := 2
## Boneco em camadas (data/npcs.json); vazio usa a folha unica `sheet`.
var look: Dictionary = {}
var atlas_morador := ""
var escala := 1.0
## Brilho de chuva nos ombros: so Despertos veem uns nos outros (o jogador e um Desperto).
var brilho := false

var sprite: Node2D
var anime: AnimeSprite
var _label: Label
var _body: StaticBody2D
var _ultimo := Vector2.ZERO
var _fase := 0.0
## No porto em 3D a figura e a sombra sao desenhadas pelo cenario (porto_visual.gd).
var no_porto_3d := false

func _ready() -> void:
	super._ready()
	var folha := atlas_morador if AnimeSprite.existe(atlas_morador) else sheet if look.is_empty() else ""
	if AnimeSprite.existe(folha):
		anime = AnimeSprite.new()
		anime.usar(folha)
		anime.scale = Vector2.ONE * escala * AnimeSprite.ESCALA
		anime.facing = base_facing
		sprite = anime
	else:
		var ls := LayeredSprite.new()
		ls.scale = Vector2.ONE * escala
		if look.is_empty():
			ls.set_single(sheet)
		else:
			ls.set_look(look)
		ls.frame = base_facing * 8
		sprite = ls
	add_child(sprite)
	if brilho:
		add_child(Efeitos.brilho_de_chuva())
	move_child(sprite, 0)
	# respiracao fora de fase: moradores lado a lado nao respiram juntos
	_fase = fposmod(position.x * 0.013 + position.y * 0.007, 1.0)
	_ultimo = position
	var topo := 94.0 * AnimeSprite.ESCALA * escala if anime else 128.0 * escala
	_label = Label.new()
	_label.text = display_name
	_label.add_theme_font_size_override("font_size", 11)
	_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 4)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.size = Vector2(160, 16)
	_label.position = Vector2(-80, -topo - 14)
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_label.material = mat
	_label.visible = display_name != ""
	add_child(_label)
	marker_height = topo + 20.0
	_body = StaticBody2D.new()
	_body.collision_layer = Combat.LAYER_MUNDO
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 10.0
	cs.shape = c
	_body.add_child(cs)
	add_child(_body)

func _process(delta: float) -> void:
	super._process(delta)
	var players := get_tree().get_nodes_in_group("jogadores")
	var dir := base_facing
	var andou := position - _ultimo
	_ultimo = position
	if andou.length() > 0.3:
		dir = Combat.dir_index(andou)
	elif players.size() > 0:
		var to: Vector2 = players[0].global_position - global_position
		if to.length_squared() > 0.01 and to.length() < 180.0:
			dir = Combat.dir_index(to)
	if anime:
		anime.facing = dir
		if andou.length() > 0.3:
			anime.tocar("andar", delta, clampf(andou.length() / delta / 140.0, 0.6, 1.8))
		else:
			if anime.pose != "repouso":
				anime.tocar("repouso", 0.0)
				anime._t = _fase
			anime.tocar("repouso", delta)
	else:
		sprite.frame = dir * 8
	# nome so aparece de perto (menos poluicao na tela)
	if players.size() > 0 and display_name != "":
		var distancia := 200.0 if not look.is_empty() else (58.0 if interact_id == "jangadeiro" else 104.0)
		_label.visible = players[0].global_position.distance_to(global_position) < distancia or marked
	queue_redraw()

## O Sprite2D da figura (o porto em 3D copia textura e quadro dele).
func sprite_exibido() -> Sprite2D:
	if sprite is Sprite2D:
		return sprite
	if sprite is LayeredSprite and look.is_empty():
		return sprite.sprite_unico()
	return null

func _draw() -> void:
	if no_porto_3d:
		return
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.45))
	draw_circle(Vector2.ZERO, 15.0 * escala, Color(0, 0, 0, 0.42))
