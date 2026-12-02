class_name Pickup
extends Node2D
## Item no chao. Pertence a um jogador (owner_id) e so ele o ve e coleta.
## Itens antigos da demo (reis, lume, polvora_fina...) usam o sprite de assets/sprites; itens
## do catalogo usam o icone da bolsa (scripts/ui/icones_itens.gd), ou a moldura da raridade
## enquanto o PNG nao existe.

const ICONES := preload("res://scripts/ui/icones_itens.gd")
## Lado do icone de catalogo no chao (o icone e 64 x 64).
const LADO_CATALOGO := 24.0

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
	if Items.DB.has(item_id) or not Catalogo.existe(item_id):
		var icon: String = Items.DB.get(item_id, {}).get("icone", "reis")
		var s := Sprite2D.new()
		s.texture = load("res://assets/sprites/%s.png" % icon)
		if item_id != "reis":
			s.scale = Vector2(1.4, 1.4)
		_spr = s
	else:
		var t := ICONES.textura(item_id)
		if t:
			var s := Sprite2D.new()
			s.texture = t
			s.scale = Vector2.ONE * (LADO_CATALOGO / maxf(1.0, float(t.get_width())))
			_spr = s
		else:
			# sem arte ainda: a moldura da raridade com a sigla, desenhada na hora
			var n := Node2D.new()
			var id := item_id
			n.draw.connect(func(): ICONES.desenhar(n, id, Rect2(Vector2.ONE * -LADO_CATALOGO * 0.5, Vector2.ONE * LADO_CATALOGO)))
			_spr = n
	_spr.position = Vector2(0, -8)
	_spr.material = mat
	add_child(_spr)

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
