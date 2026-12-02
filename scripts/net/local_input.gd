class_name LocalInput
extends RefCounted
## Le teclado e mouse e produz um PlayerInput.

const ACTIONS := ["esquiva", "hab_1", "hab_2", "hab_3", "hab_4", "suprema", "recarregar", "pocao", "item_2", "item_3", "item_4", "interagir", "sentar"]

var _click_target = null

func poll(world: Node2D) -> PlayerInput:
	var i := PlayerInput.new()
	i.move = Input.get_vector("mover_esq", "mover_dir", "mover_cima", "mover_baixo")
	i.aim = world.get_global_mouse_position()
	if Input.is_action_pressed("mover_clique"):
		_click_target = i.aim
	if i.move != Vector2.ZERO:
		_click_target = null
	i.move_target = _click_target
	i.fire = Input.is_action_pressed("atirar")
	for a in ACTIONS:
		if Input.is_action_just_pressed(a):
			i.pressed[a] = true
		if Input.is_action_pressed(a):
			i.held[a] = true
		if Input.is_action_just_released(a):
			i.released[a] = true
	return i

func clear_target() -> void:
	_click_target = null
