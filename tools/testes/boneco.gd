extends "res://scripts/actors/actor.gd"
## Boneco de treino do teste dos kits (tools/testes/kits.gd): inimigo parado, de vida
## enorme, que so recua com o empurrao. Fica num arquivo proprio e o teste o carrega em
## tempo de execucao: o script do -s compila antes dos autoloads, e o Actor usa Session
## e Events.

func _ready() -> void:
	team = Combat.TEAM_INIMIGO
	sprite_sheet = "capanga"
	display_name = "Boneco"
	max_hp = 100000
	super._ready()
	add_to_group("inimigos")

func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
	apply_knockback(delta)
	move_and_slide()
