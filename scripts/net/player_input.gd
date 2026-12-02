class_name PlayerInput
extends RefCounted
## Intencoes do jogador num quadro. O Player so le daqui, nunca do Input direto.
## Na demo quem preenche e o LocalInput; no coop o anfitriao preenche a partir
## dos pacotes do parceiro (ver docs/rede.md), sem mudar o codigo do Player.

var move := Vector2.ZERO        # direcao de tela normalizada (WASD)
var move_target = null          # Vector2 ou null (clique para andar)
var tem_mira := false
var aim := Vector2.ZERO:        # Posição no mundo, inclusive na origem (0, 0).
	set(valor):
		aim = valor
		tem_mira = true
var fire := false               # segurando atirar
var pressed := {}               # acoes apertadas neste quadro: esquiva, hab_1 a hab_4, recarregar, pocao, interagir
var held := {}                  # acoes seguradas agora (habilidades de carregar, reza no R)
var released := {}              # acoes soltas neste quadro (soltar a flecha retesada)

func just(action: String) -> bool:
	return pressed.get(action, false)

func segurando(action: String) -> bool:
	return held.get(action, false)

func soltou(action: String) -> bool:
	return released.get(action, false)

func to_dict() -> Dictionary:
	return {"m": move, "t": move_target, "a": aim, "mira": tem_mira, "f": fire, "p": pressed.keys(), "h": held.keys(), "r": released.keys()}

static func from_dict(d: Dictionary) -> PlayerInput:
	var i := PlayerInput.new()
	i.move = d.get("m", Vector2.ZERO)
	i.move_target = d.get("t", null)
	if d.has("a") and d.get("mira", true):
		i.aim = d.a
	i.fire = d.get("f", false)
	for k in d.get("p", []):
		i.pressed[k] = true
	for k in d.get("h", []):
		i.held[k] = true
	for k in d.get("r", []):
		i.released[k] = true
	return i
