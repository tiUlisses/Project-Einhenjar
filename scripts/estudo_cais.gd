extends Node3D
## Estudo de direção de arte. O movimento e as poses usam a tela como referência.

const STEP := PI / 4.0
const FOCUS := Vector3(0.0, 0.65, 0.5)
const SPEED := 3.6

@onready var actor: CharacterBody3D = $Atirador
@onready var sprite: Sprite3D = $Atirador/Figura
@onready var camera: Camera3D = $Camera

var azimuth := STEP
var facing_world := Vector3(1, 0, 1).normalized()
var stride := 0.0
var pose_time := 0.0
var guarda := 0.0
var repouso := 0.0
var livre: Texture2D
var equipado: Texture2D

func _ready() -> void:
	var figurino := ConfigFile.new()
	if FileAccess.file_exists(Player.ARQUIVO_FIGURINO):
		figurino.load(Player.ARQUIVO_FIGURINO)
	var cabelo := clampi(int(figurino.get_value("figurino", "cabelo", 0)), 0, 1)
	var roupa := clampi(int(figurino.get_value("figurino", "roupa", 0)), 0, 1)
	var prefixo := "res://assets/visuais/atirador_c%d_r%d" % [cabelo, roupa]
	livre = Actor.carregar_textura(prefixo + "_livre.png")
	equipado = Actor.carregar_textura(prefixo + "_equipado.png")
	_position_camera()
	_update_pose(false)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_Q:
				azimuth -= STEP
			KEY_E:
				azimuth += STEP
			_:
				return
		_position_camera()
		_update_pose(actor.velocity.length_squared() > 0.01)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("atirar"):
		pose_time = 0.28
		guarda = 1.8

func _physics_process(delta: float) -> void:
	var input := Input.get_vector("mover_esq", "mover_dir", "mover_cima", "mover_baixo")
	var right := camera.global_basis.x
	var down := Vector3(-right.z, 0.0, right.x)
	var motion := right * input.x + down * input.y
	actor.velocity = motion * SPEED
	actor.move_and_slide()
	if motion.length_squared() > 0.01:
		facing_world = motion.normalized()
	var speed := actor.get_real_velocity().length()
	stride = fmod(stride + delta * speed * 2.5, 6.0)
	pose_time = maxf(0.0, pose_time - delta)
	guarda = maxf(0.0, guarda - delta)
	repouso += delta
	_update_pose(speed > 0.05)

func _position_camera() -> void:
	var horizontal := 22.0
	camera.position = FOCUS + Vector3(sin(azimuth) * horizontal,
			tan(deg_to_rad(30.0)) * horizontal, cos(azimuth) * horizontal)
	camera.look_at(FOCUS)

func _update_pose(walking: bool) -> void:
	var right := camera.global_basis.x
	var down := Vector3(-right.z, 0.0, right.x)
	var direction := Vector2(facing_world.dot(right), facing_world.dot(down))
	var row := Combat.dir_index(direction)
	var column := int(repouso / 0.2) % 4
	sprite.texture = equipado if guarda > 0.0 else livre
	if pose_time > 0.0:
		column = 14 + clampi(int((1.0 - pose_time / 0.28) * 5), 0, 4)
	elif walking:
		column = 4 + int(stride)
	elif guarda > 0.0:
		column = 10 + int(repouso / 0.17) % 4
	sprite.frame_coords = Vector2i(column, row)
