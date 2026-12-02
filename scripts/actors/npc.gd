class_name Npc
extends Interactable
## Personagem nao jogavel: sprite de 8 direcoes que olha para o jogador por perto.

@export var sheet := "jangadeiro"
@export var display_name := ""
@export var base_facing := 2

## Figurino, escala e brilho vêm do elenco de data/npcs.json.
var look: Dictionary = {}
var escala := 1.0
var brilho := false

var sprite: Sprite2D
var _camadas: LayeredSprite
var _composicao: SubViewport
var _label: Label
var _body: StaticBody2D
var _compacto := false
var _andando := false
var _tempo_pose := 0.0
var _ultima_posicao := Vector2.ZERO

func _ready() -> void:
	super._ready()
	sprite = Sprite2D.new()
	if look.is_empty():
		_montar_folha()
	else:
		_montar_figurino()
		_camadas.frame = base_facing * 8
	if brilho:
		add_child(Efeitos.brilho_de_chuva())
	if not _camadas:
		sprite.frame = base_facing * sprite.hframes
	_ultima_posicao = global_position
	# Os moradores do mesmo cais respiram em fases diferentes.
	var repouso: Vector3i = Actor.POSES.repouso
	_tempo_pose = fposmod(global_position.x + 3.0 * global_position.y, repouso.y * repouso.z) / 1000.0
	add_child(sprite)
	move_child(sprite, 0)
	_label = Label.new()
	_label.text = display_name
	_label.add_theme_font_size_override("font_size", 11)
	_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 4)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.size = Vector2(160, 16)
	_label.position = Vector2(-80, (-128.0 if _camadas else -104.0) * escala)
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_label.material = mat
	_label.visible = display_name != ""
	add_child(_label)
	marker_height = (140.0 if _camadas else 118.0) * escala
	_body = StaticBody2D.new()
	_body.collision_layer = Combat.LAYER_MUNDO
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 10.0
	cs.shape = c
	_body.add_child(cs)
	add_child(_body)

func _montar_folha() -> void:
	var caminho := "res://assets/visuais/%s.png" % sheet
	if ResourceLoader.exists(caminho) or FileAccess.file_exists(caminho):
		var atlas := Actor.carregar_textura(caminho)
		var colunas: int = Actor.POSES.andar.x + Actor.POSES.andar.y
		if atlas != null and atlas.get_size() == Vector2(colunas, Actor.DIRECOES) * Actor.CELULA_COMPACTA:
			Actor.configurar_atlas_compacto(sprite, atlas, Actor.ESCALA_COMPACTA * escala)
			_compacto = true
		else:
			push_warning("Atlas de morador com dimensões inesperadas: " + caminho)
	if not _compacto:
		sprite.texture = Actor.carregar_textura("res://assets/sprites/%s.png" % sheet)
		sprite.hframes = 8
		sprite.vframes = 8
		sprite.centered = false
		sprite.offset = -LayeredSprite.FOOT if sprite.texture != null and sprite.texture.get_size() == Vector2(LayeredSprite.FRAME_SIZE) * 8.0 else Vector2(-32, -86)
		sprite.scale = Vector2.ONE * escala

## O cais projeta um Sprite2D com uma textura por NPC. A mesma composição
## mantém tintas, acessórios e pivô quando o personagem aparece no cenário 2D.
func _montar_figurino() -> void:
	_composicao = SubViewport.new()
	_composicao.size = LayeredSprite.FRAME_SIZE
	_composicao.transparent_bg = true
	_composicao.disable_3d = true
	_composicao.gui_disable_input = true
	_composicao.world_2d = World2D.new()
	_composicao.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_composicao)
	_camadas = LayeredSprite.new()
	_camadas.position = LayeredSprite.FOOT
	_composicao.add_child(_camadas)
	_camadas.set_look(look)
	_composicao.render_target_update_mode = SubViewport.UPDATE_ONCE
	sprite.texture = _composicao.get_texture()
	sprite.centered = false
	sprite.offset = -LayeredSprite.FOOT
	sprite.scale = Vector2.ONE * escala

func _process(delta: float) -> void:
	super._process(delta)
	var players := get_tree().get_nodes_in_group("jogadores")
	var dir := base_facing
	var deslocamento := global_position - _ultima_posicao
	_ultima_posicao = global_position
	if players.size() > 0:
		var to: Vector2 = players[0].global_position - global_position
		if to.length_squared() > 0.01 and to.length() < 180.0:
			dir = Combat.dir_index(to)
	var andando := deslocamento.length_squared() > 0.0001
	if andando:
		dir = Combat.dir_index(deslocamento)
	var quadro := 0
	if _compacto:
		if andando != _andando:
			_tempo_pose = 0.0
			_andando = andando
		var pose: Vector3i = Actor.POSES.andar if andando else Actor.POSES.repouso
		_tempo_pose = fmod(_tempo_pose + delta, pose.y * pose.z / 1000.0)
		quadro = pose.x + int(_tempo_pose * 1000.0 / pose.z) % pose.y
	else:
		_tempo_pose = fmod(_tempo_pose + delta, 0.5) if andando else 0.0
		quadro = Actor.FRAMES_WALK[int(_tempo_pose * 8.0) % Actor.FRAMES_WALK.size()] if andando else Actor.FRAME_IDLE
	if _camadas:
		var novo := dir * 8 + quadro
		if _camadas.frame != novo:
			_camadas.frame = novo
			_composicao.render_target_update_mode = SubViewport.UPDATE_ONCE
	else:
		sprite.frame = dir * sprite.hframes + quadro
	# nome so aparece de perto (menos poluicao na tela)
	if players.size() > 0 and display_name != "":
		var distancia := 200.0 if _camadas else (58.0 if sheet == "jangadeiro" else 104.0)
		_label.visible = players[0].global_position.distance_to(global_position) < distancia or marked
	queue_redraw()

func _draw() -> void:
	# O cais já projeta a sombra no chão 3D.
	if sprite and sprite.visible:
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.45) * escala)
		draw_circle(Vector2.ZERO, 15.0, Color(0, 0, 0, 0.45))
