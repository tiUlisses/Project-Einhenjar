class_name Fx
extends RefCounted
## Posição no chão do combate e reprodução das células da animação de cada técnica.

const EfeitoAnime := preload("res://scripts/combat/efeito_anime.gd")

static func preparar(parent: Node, id: StringName, pos: Vector2, dir: Vector2, tamanho: float, duracao: float) -> void:
	_efeito(parent, id, pos, dir, tamanho, true, duracao)

static func tecnica(parent: Node, id: StringName, pos: Vector2, dir: Vector2, tamanho: float) -> void:
	_efeito(parent, id, pos, dir, tamanho, false, 0.36)

static func _efeito(parent: Node, id: StringName, pos: Vector2, dir: Vector2, tamanho: float, aviso: bool, segundos: float) -> void:
	var efeito := EfeitoAnime.new()
	efeito.montar(id, dir, tamanho, aviso, segundos)
	parent.add_child(efeito)
	efeito.global_position = pos
