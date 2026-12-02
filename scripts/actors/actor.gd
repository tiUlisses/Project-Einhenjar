class_name Actor
extends CharacterBody2D
## Base de tudo que luta: vida, time, sprite de 8 direcoes, dano e morte.
##
## As oito linhas são direções. O atlas compacto usa células de 128×128 com o chão
## em (64, 107). As folhas antigas usam células de 64×96 com chão em (32, 86).

const FRAME_IDLE := 0
const FRAMES_WALK := [1, 2, 3, 4]
const FRAME_ATK_A := 5
const FRAME_ATK_B := 6
const FRAME_HURT := 7
const CELULA_COMPACTA := 128
const DIRECOES := 8
const ESCALA_COMPACTA := 0.78

@export var display_name := ""
@export var max_hp := 100
@export var speed := 160.0
@export var team := Combat.TEAM_INIMIGO
@export var sprite_sheet := "capanga"
@export var sprite_scale := 1.0
@export var show_hp_bar := true

var hp := 100
var alive := true
var facing := 2
var hit_radius := 12.0
var invulnerable := false
var knockback := Vector2.ZERO
var attack_anim := 0.0   # >0 enquanto toca o quadro de ataque
var hurt_anim := 0.0
var walk_time := 0.0
var net_id := ""         # identidade estavel para sincronizar no coop (ver docs/rede.md)

var sprite: Sprite2D
var look: Dictionary = {}
var no_porto_3d := false
var _provador: SubViewport
var _camadas: LayeredSprite
var _traje: Sprite2D
var _flash := 0.0
var anime_compacto := false
var sentado := false
var _pose := ""
var _tempo_pose := 0.0
var _duracao_golpe := 0.0
var _guarda_restante := 0.0

# Colunas contíguas por direção: repouso, andar, guarda, ação, dano, queda e sentar.
const POSES := {
	"repouso": Vector3i(0, 4, 200), "andar": Vector3i(4, 6, 120),
	"guarda": Vector3i(10, 4, 170), "acao": Vector3i(14, 5, 115),
	"dano": Vector3i(19, 3, 130), "queda": Vector3i(22, 4, 155),
	"sentar": Vector3i(26, 4, 195),
}

static func carregar_textura(caminho: String) -> Texture2D:
	if ResourceLoader.exists(caminho):
		var importada := ResourceLoader.load(caminho, "Texture2D") as Texture2D
		if importada != null:
			return importada
	if FileAccess.file_exists(caminho):
		var imagem := Image.new()
		if imagem.load_png_from_buffer(FileAccess.get_file_as_bytes(caminho)) == OK:
			return ImageTexture.create_from_image(imagem)
	push_error("Textura de personagem indisponível: " + caminho)
	return null

func _ready() -> void:
	add_to_group("atores")
	hp = max_hp
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circ := CircleShape2D.new()
	circ.radius = 10.0 * sprite_scale
	hit_radius = circ.radius + 2.0
	shape.shape = circ
	add_child(shape)
	collision_layer = Combat.LAYER_JOGADOR if team == Combat.TEAM_JOGADOR else Combat.LAYER_INIMIGO
	collision_mask = Combat.LAYER_MUNDO | Combat.LAYER_INIMIGO | Combat.LAYER_JOGADOR
	sprite = Sprite2D.new()
	add_child(sprite)
	var atlas := "res://assets/visuais/%s.png" % sprite_sheet
	if ResourceLoader.exists(atlas) or FileAccess.file_exists(atlas):
		usar_atlas(carregar_textura(atlas))
	if not anime_compacto:
		sprite.texture = carregar_textura("res://assets/sprites/%s.png" % sprite_sheet)
		sprite.hframes = 8
		sprite.vframes = 8
		sprite.centered = false
		sprite.offset = Vector2(-32, -86)
		sprite.scale = Vector2.ONE * sprite_scale
	if net_id == "":
		net_id = "%s_%d" % [sprite_sheet, get_instance_id()]

func _process(delta: float) -> void:
	_update_anim(delta)
	queue_redraw()

func usar_atlas(textura: Texture2D) -> void:
	if textura == null or sprite.texture == textura:
		return
	var quadro_anterior := sprite.frame if anime_compacto else 0
	configurar_atlas_compacto(sprite, textura, sprite_scale * escala_arte())
	sprite.frame = mini(quadro_anterior, sprite.hframes * sprite.vframes - 1)
	anime_compacto = true

static func configurar_atlas_compacto(alvo: Sprite2D, textura: Texture2D, escala: float) -> void:
	alvo.frame = 0
	alvo.texture = textura
	alvo.hframes = textura.get_width() / CELULA_COMPACTA
	alvo.vframes = DIRECOES
	alvo.centered = false
	alvo.offset = Vector2(-64, -107)
	alvo.scale = Vector2.ONE * escala

## A composição do catálogo usa quadros 96 × 128 e seu próprio pivô.
## O mesmo quadro transparente projeta a figura e sua sombra no cais.
func apply_look(novo: Dictionary) -> void:
	look = novo.duplicate(true)
	var vestir: bool = look.get("visual", "") == "camadas"
	if vestir:
		if not _provador:
			_provador = SubViewport.new()
			_provador.size = LayeredSprite.FRAME_SIZE
			_provador.transparent_bg = true
			_provador.disable_3d = true
			_provador.gui_disable_input = true
			_provador.world_2d = World2D.new()
			_provador.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
			add_child(_provador)
			_camadas = LayeredSprite.new()
			_camadas.position = LayeredSprite.FOOT
			_provador.add_child(_camadas)
			_traje = Sprite2D.new()
			_traje.centered = false
			_traje.offset = -LayeredSprite.FOOT
			_traje.scale = Vector2.ONE * sprite_scale
			_traje.texture = _provador.get_texture()
			add_child(_traje)
		_camadas.set_look(look)
		_camadas.frame = facing * 8
	if _provador:
		_provador.render_target_update_mode = SubViewport.UPDATE_ALWAYS if vestir else SubViewport.UPDATE_DISABLED
		_traje.visible = vestir and not no_porto_3d
	sprite.visible = not vestir and not no_porto_3d

func sprite_exibido() -> Sprite2D:
	return _traje if _traje and look.get("visual", "") == "camadas" else sprite

func escala_arte() -> float:
	return ESCALA_COMPACTA

func animar_ataque(duracao: float) -> void:
	attack_anim = duracao
	_duracao_golpe = duracao
	_guarda_restante = 1.8
	sentado = false

func em_guarda() -> bool:
	return _guarda_restante > 0.0

func _quadro_compacto(delta: float) -> int:
	var proxima := "repouso"
	if not alive:
		proxima = "queda"
	elif hurt_anim > 0.0:
		proxima = "dano"
	elif attack_anim > 0.0:
		proxima = "acao"
	elif velocity.length() > 10.0:
		sentado = false
		proxima = "andar"
	elif sentado:
		proxima = "sentar"
	elif em_guarda():
		proxima = "guarda"
	if proxima != _pose:
		_pose = proxima
		_tempo_pose = 0.0
	var dados: Vector3i = POSES[_pose]
	var indice := int(_tempo_pose * 1000.0 / dados.z)
	match _pose:
		"acao":
			indice = clampi(int((1.0 - attack_anim / maxf(0.001, _duracao_golpe)) * dados.y), 0, dados.y - 1)
		"dano":
			indice = clampi(int((1.0 - hurt_anim / 0.12) * dados.y), 0, dados.y - 1)
		"queda", "sentar":
			indice = mini(indice, dados.y - 1)
		_:
			indice %= dados.y
	var ritmo := clampf(velocity.length() / 140.0, 0.6, 1.8) if _pose == "andar" else 1.0
	_tempo_pose += delta * ritmo
	return facing * sprite.hframes + dados.x + indice

func _update_anim(delta: float) -> void:
	attack_anim = maxf(0.0, attack_anim - delta)
	hurt_anim = maxf(0.0, hurt_anim - delta)
	_flash = maxf(0.0, _flash - delta)
	_guarda_restante = maxf(0.0, _guarda_restante - delta)
	if anime_compacto:
		sprite.frame = _quadro_compacto(delta)
	else:
		sprite.frame = facing * 8 + _quadro_antigo(delta)
	sprite.modulate = Color(3, 3, 3) if _flash > 0.0 else Color.WHITE
	if invulnerable and alive:
		sprite.modulate.a = 0.55

	if _traje and _provador.render_target_update_mode != SubViewport.UPDATE_DISABLED:
		_camadas.frame = facing * 8 + _quadro_antigo(delta)
		_traje.modulate = sprite.modulate

func _quadro_antigo(delta: float) -> int:
	var col := FRAME_IDLE
	if not alive:
		col = FRAME_HURT
	elif hurt_anim > 0.0:
		col = FRAME_HURT
	elif attack_anim > 0.0:
		col = FRAME_ATK_B if attack_anim < 0.12 else FRAME_ATK_A
	elif velocity.length() > 10.0:
		walk_time += delta * clampf(velocity.length() / 120.0, 0.6, 2.0)
		col = FRAMES_WALK[int(walk_time * 8.0) % 4]
	return col

func face(v: Vector2) -> void:
	if v.length_squared() > 0.01:
		facing = Combat.dir_index(v)

func _draw() -> void:
	if show_hp_bar and alive and hp < max_hp:
		var w := 36.0 * sprite_scale
		var y := -96.0 * sprite_scale
		draw_rect(Rect2(-w / 2 - 1, y - 1, w + 2, 6), Color(0, 0, 0, 0.8))
		var c := Color(0.85, 0.2, 0.2) if team == Combat.TEAM_INIMIGO else Color(0.3, 0.85, 0.4)
		draw_rect(Rect2(-w / 2, y, w * float(hp) / max_hp, 4), c)

func take_damage(amount: int, source: Node = null, crit: bool = false, push: Vector2 = Vector2.ZERO) -> void:
	if not alive or invulnerable:
		return
	if not Session.is_world_authority() and team == Combat.TEAM_INIMIGO:
		return  # no coop, o anfitriao decide o dano em inimigos
	sentado = false
	hp = maxi(0, hp - amount)
	_flash = 0.08
	knockback += push
	if amount >= max_hp * 0.08:
		hurt_anim = 0.12
	Events.actor_damaged.emit(self, amount, crit)
	_on_damaged(amount, source)
	if hp <= 0:
		die(source)

func heal(amount: int) -> void:
	if alive:
		hp = mini(max_hp, hp + amount)

func die(killer: Node = null) -> void:
	if not alive:
		return
	alive = false
	velocity = Vector2.ZERO
	collision_layer = 0
	Events.actor_died.emit(self, killer)
	_on_died(killer)

func apply_knockback(delta: float) -> void:
	if knockback.length() > 1.0:
		velocity += knockback
		knockback = knockback.lerp(Vector2.ZERO, clampf(delta * 12.0, 0, 1))
	else:
		knockback = Vector2.ZERO

# ganchos para subclasses
func _on_damaged(_amount: int, _source: Node) -> void:
	pass

func _on_died(_killer: Node) -> void:
	var tw := create_tween()
	tw.tween_interval(0.5)
	tw.tween_property(self, "modulate:a", 0.0, 0.6)
	tw.tween_callback(queue_free)
