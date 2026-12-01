extends Node
## SESSAO: quem esta conectado e quem manda em que.
##
## Na demo so existe o modo OFFLINE. Os modos de coop e hub estao declarados para
## que o resto do codigo ja pergunte "posso mudar isso?" em vez de assumir que
## esta sozinho. Proposta completa em docs/rede.md.

enum Mode {
	OFFLINE,       ## single player (a demo)
	COOP_HOST,     ## meu mundo, recebendo parceiros (autoridade do mundo)
	COOP_GUEST,    ## visitando o mundo de outra pessoa
	HUB,           ## area social compartilhada (servidor dedicado)
}

signal player_joined(player_id: int)
signal player_left(player_id: int)

var mode: Mode = Mode.OFFLINE
var local_player_id: int = 1
## player_id -> {"nome": String, "classe": String}
var players: Dictionary = {1: {"nome": "Voce", "classe": "atirador"}}

## Quem simula inimigos, loot e quests do mundo atual.
func is_world_authority() -> bool:
	return mode == Mode.OFFLINE or mode == Mode.COOP_HOST

## Quem pode mudar historia/escolhas do mundo atual (so o dono, nunca o visitante).
func can_change_world() -> bool:
	return is_world_authority()

## Jogadores que recebem rolagem propria de loot quando um inimigo morre.
## No coop cada parceiro presente ganha seu drop (modelo "drop compartilhado").
func loot_recipients() -> Array:
	return players.keys()

func register_player(player_id: int, info: Dictionary) -> void:
	players[player_id] = info
	player_joined.emit(player_id)

func unregister_player(player_id: int) -> void:
	players.erase(player_id)
	player_left.emit(player_id)
