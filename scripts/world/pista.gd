class_name Pista
extends Interactable
## Pista de investigacao de uma etapa "inspecionar" (data/missoes).
## Com so_vista, so aparece e so responde enquanto o jogador segura a Vista (V):
## "a Vista ajuda e nunca tranca" (arquitetura de quests); a etapa sempre tem outra pista
## ou o texto do objetivo diz o que fazer.

var so_vista := false
var folha := ""          # folha de sprite opcional (ex.: o fraque sem rosto, "cobrador")
var _vista := false
var _sprite: AnimeSprite
var _brilho: CPUParticles2D

func _ready() -> void:
	super._ready()
	add_to_group("pistas")
	if folha != "":
		_sprite = AnimeSprite.new()
		_sprite.usar(folha)
		_sprite.scale = Vector2.ONE * AnimeSprite.ESCALA
		_sprite.facing = 2
		_sprite.tocar("repouso", 0.0)
		_sprite.modulate = Color(0.75, 0.8, 1.0, 0.85)
		add_child(_sprite)
		move_child(_sprite, 0)
		marker_height = 100.0
	_brilho = CPUParticles2D.new()
	_brilho.amount = 8
	_brilho.lifetime = 1.2
	_brilho.preprocess = 1.0
	_brilho.position = Vector2(0, -30)
	_brilho.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_brilho.emission_sphere_radius = 14.0
	_brilho.direction = Vector2.UP
	_brilho.gravity = Vector2(0, -20)
	_brilho.initial_velocity_min = 4.0
	_brilho.initial_velocity_max = 10.0
	_brilho.scale_amount_min = 1.5
	_brilho.scale_amount_max = 2.5
	_brilho.color = Color(0.6, 0.9, 1.0, 0.9)
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_brilho.material = mat
	add_child(_brilho)
	set_vista(false)

func _process(delta: float) -> void:
	super._process(delta)
	if _sprite and visible:
		_sprite.tocar("repouso", delta)

func set_vista(v: bool) -> void:
	_vista = v
	if so_vista:
		enabled = v
		visible = v
	elif _brilho:
		_brilho.emitting = true
	if _brilho:
		_brilho.color = Color(0.6, 0.9, 1.0, 0.9) if (v or not so_vista) else Color(0, 0, 0, 0)

func in_range(pos: Vector2) -> bool:
	return enabled and (not so_vista or _vista) and Combat.iso_dist(pos, global_position) <= radius
