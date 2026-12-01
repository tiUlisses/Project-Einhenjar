class_name PlayerInput
extends RefCounted
## Intencoes do jogador num quadro. O Player so le daqui, nunca do Input direto.
## Na demo quem preenche e o LocalInput; no coop o anfitriao preenche a partir
## dos pacotes do parceiro (ver docs/rede.md), sem mudar o codigo do Player.

var move := Vector2.ZERO        # direcao de tela normalizada (WASD)
var move_target = null          # Vector2 ou null (clique para andar)
var aim := Vector2.ZERO         # posicao do mouse no mundo
var fire := false               # segurando atirar
var pressed := {}               # acoes apertadas neste quadro: esquiva, hab_1, hab_2, hab_3, recarregar, pocao, interagir

func just(action: String) -> bool:
	return pressed.get(action, false)

func to_dict() -> Dictionary:
	return {"m": move, "t": move_target, "a": aim, "f": fire, "p": pressed.keys()}

static func from_dict(d: Dictionary) -> PlayerInput:
	var i := PlayerInput.new()
	i.move = d.get("m", Vector2.ZERO)
	i.move_target = d.get("t", null)
	i.aim = d.get("a", Vector2.ZERO)
	i.fire = d.get("f", false)
	for k in d.get("p", []):
		i.pressed[k] = true
	return i
