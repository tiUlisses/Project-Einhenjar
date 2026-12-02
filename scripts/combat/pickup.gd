class_name Pickup
extends Node2D
## Item no chao. Pertence a um jogador (owner_id) e so ele o ve e coleta.

var owner_id := 1
var item_id := "reis"
var amount := 1
var _t := 0.0
var _spr: Sprite2D

func _ready() -> void:
	visible = owner_id == Session.local_player_id
	var icon: String = Items.DB.get(item_id, {}).get("icone", "reis")
	_spr = Sprite2D.new()
	_spr.texture = load("res://assets/sprites/%s.png" % icon)
	_spr.position = Vector2(0, -8)
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_spr.material = mat
	add_child(_spr)
	if item_id != "reis":
		_spr.scale = Vector2(1.4, 1.4)

func _process(delta: float) -> void:
	_t += delta
	_spr.position.y = -8 - absf(sin(_t * 3.0)) * 5.0
	if _t < 0.4:
		return
	for p in get_tree().get_nodes_in_group("jogadores"):
		if p.player_id != owner_id or not p.alive:
			continue
		var d: float = p.global_position.distance_to(global_position)
		if d < 110.0:
			global_position = global_position.move_toward(p.global_position, delta * (260.0 + (110.0 - d) * 6.0))
		if d < 14.0:
			Inventario.adicionar(item_id, amount)
			Events.loot_picked.emit(owner_id, item_id, amount)
			queue_free()
			return
