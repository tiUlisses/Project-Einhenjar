extends Invocacao
## Armadura a vapor do Automato de Guerra (Maquinista, kit_atirador.gd). Nao anda sozinha
## nem ataca: fica sobre o dono, que o kit esconde enquanto ele a veste, e copia o passo e
## a direcao dele. Nao e alvo de ninguem (sai do grupo "atores" e nao colide): quem apanha
## e o jogador, com o escudo e a protecao que o kit aplica.
##
## Arte provisoria: a folha anime do Automato de Lume ("automato_de_lume") tingida de
## latao. Pedido ao Codex em docs/arte/pedidos/skills-atirador.md.

func _ready() -> void:
	parado = true
	show_hp_bar = false
	super._ready()
	remove_from_group("atores")
	collision_layer = 0
	collision_mask = 0

func _physics_process(delta: float) -> void:
	if not alive:
		return
	duracao -= delta
	if duracao <= 0.0 or not is_instance_valid(dono) or not dono.alive:
		_sumir()
		return
	# um pixel abaixo do dono: no y-sort a armadura fica na frente dele
	global_position = dono.global_position + Vector2(0, 1)
	velocity = dono.velocity
	facing = dono.facing
