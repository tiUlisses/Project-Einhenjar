class_name Pickup
extends Node2D
## Item no chao. Pertence a um jogador (owner_id) e so ele o ve e coleta.
## Desenha o mesmo ícone e a mesma edição de cordel que aparecem na mochila.

const ICONES := preload("res://scripts/ui/icones_itens.gd")
const AREA_ICONE := Rect2(-12, -12, 24, 24)

var owner_id := 1
var item_id := "reis"
var amount := 1
var _t := 0.0
var _spr: Node2D
## A bolsa estava cheia: o item fica no chao e so tenta de novo depois que o dono se afasta.
var _recusado := false

func _ready() -> void:
	visible = owner_id == Session.local_player_id
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_spr = Node2D.new()
	_spr.draw.connect(_desenhar_item)
	_spr.position = Vector2(0, -8)
	_spr.material = mat
	add_child(_spr)

func _desenhar_item() -> void:
	ICONES.desenhar(_spr, item_id, AREA_ICONE, false, false)

func _process(delta: float) -> void:
	_t += delta
	_spr.position.y = -8 - absf(sin(_t * 3.0)) * 5.0
	if _t < 0.4:
		return
	for p in get_tree().get_nodes_in_group("jogadores"):
		if p.player_id != owner_id or not p.alive:
			continue
		var d: float = p.global_position.distance_to(global_position)
		if _recusado:
			if d > 40.0:
				_recusado = false
			continue
		if d < 110.0:
			global_position = global_position.move_toward(p.global_position, delta * (260.0 + (110.0 - d) * 6.0))
		if d < 14.0:
			if not Inventario.adicionar(item_id, amount):
				_recusado = true   # bolsa cheia (o Inventario ja avisou): nao some do chao
				return
			Events.loot_picked.emit(owner_id, item_id, amount)
			queue_free()
			return
