class_name AlvoTreino
extends Actor
## Boneco de pano do treino da escola (tutorial da quest fortaleza_prologo_escola), o
## mesmo para as escolas de Fortaleza. Nao anda nem ataca; cai com alguns golpes ou tiros.

var xp_valor := 0

func _ready() -> void:
	team = Combat.TEAM_INIMIGO
	sprite_sheet = "alvo_treino"
	max_hp = 24
	display_name = "Alvo"
	super._ready()
	add_to_group("inimigos")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

func _on_died(killer: Node) -> void:
	var tw := create_tween()
	tw.tween_property(self, "rotation", 0.6, 0.25)
	tw.tween_property(self, "modulate:a", 0.0, 0.4)
	tw.tween_callback(queue_free)
