class_name Fuliginoso
extends Enemy
## Fuliginoso: fuligem viva que levanta onde o Lume queima e o ar nao corre (becos,
## chamines, tuneis de escoamento) e imita quem trabalhou ali. Corpo a corpo em bando.
## Arte provisoria: a folha do capanga escurecida, com um brilho azul de Lume no peito,
## ate a folha propria do lote "Fortaleza piloto" (docs/design/prologo.md).

func _ready() -> void:
	kind = "fuliginoso"
	loot_table = "fuliginoso"
	super._ready()
	max_hp = 40
	hp = max_hp
	speed = 135.0 * randf_range(0.9, 1.1)
	display_name = "Fuliginoso"
	aggro_range = 380.0
	# tinge a folha (o LayeredSprite do Actor reescreve o proprio modulate a cada quadro)
	for s in sprite.get_children():
		if s is Sprite2D:
			s.modulate = Color(0.2, 0.21, 0.27)
	var l := PointLight2D.new()
	l.texture = Level._light_texture()
	l.color = Color(0.45, 0.85, 1.0)
	l.energy = 0.45
	l.texture_scale = 0.35
	l.position = Vector2(0, -52)
	add_child(l)

## Ao morrer, desmancha em fuligem em vez de cair como gente.
func _on_died(killer: Node) -> void:
	var p := CPUParticles2D.new()
	p.amount = 26
	p.one_shot = true
	p.explosiveness = 0.9
	p.lifetime = 0.9
	p.direction = Vector2.UP
	p.spread = 70.0
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 90.0
	p.gravity = Vector2(0, 40)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.color = Color(0.12, 0.12, 0.15, 0.9)
	p.position = global_position + Vector2(0, -40)
	get_parent().add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)
	super._on_died(killer)
