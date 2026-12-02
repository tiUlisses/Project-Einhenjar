extends RefCounted
## Posicionamento do jogador nas provas da greve. Um alvo a poucos pixels do
## outro lado de um caixote continua exigindo que o jogador contorne o obstáculo.

static func aproximar(jogador, alvo, nivel, alcance: float, passo: float) -> void:
	var origem: Vector2 = jogador.global_position
	var destino: Vector2 = alvo.global_position
	var distancia := origem.distance_to(destino)
	if alvo._has_los(origem):
		if distancia > alcance:
			jogador.global_position = origem.move_toward(destino, minf(passo, distancia - alcance))
		return
	var rota: PackedVector2Array = nivel.find_path(origem, destino)
	if rota.size() > 1:
		jogador.global_position = origem.move_toward(rota[1], passo)
