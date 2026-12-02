extends Projectile
## Flecha do Arqueiro (kit_arqueiro.gd). Voa e acerta como o Projectile, mas o dano e o
## critico saem na hora do acerto: o kit soma a distancia voada (Pontaria de Lajedo), a
## vigia, os estrepes e as cancoes, e decide o critico (Caca Encurralada, flecha certeira).
##
## `cravar`: a flecha nao fere; crava no primeiro inimigo e chama `ao_cravar(alvo)` (Ponta
## de Lume). Sem acerto, `ao_terminar(pos)` avisa onde ela caiu.
## Desenho: estilo "flecha" (ou "lume") da folha de projeteis do Codex.

## func(alvo: Actor, flecha) -> [dano: int, critico: bool]
var calcular: Callable
## func(alvo: Actor): a flecha cravou (Ponta de Lume).
var ao_cravar: Callable
var cravar := false
## flechada, retesada, triplo, corda, ponta (o kit le para os bonus de cada tipo)
var tipo := "flechada"
var dano_base := 0
## Flecha certeira (Caca de Espera): todo acerto dela e critico.
var garantido := false
## De onde saiu (a Pontaria de Lajedo mede a distancia ate o alvo).
var origem := Vector2.ZERO

func _on_body(body: Node) -> void:
	if _terminou:
		return
	if body is Actor:
		if body.team == team or _hit.has(body) or not body.alive:
			return
		if cravar:
			_hit[body] = true
			ao_terminar = Callable()
			if ao_cravar.is_valid():
				ao_cravar.call(body)
			_terminar()
			return
		if calcular.is_valid():
			var r: Array = calcular.call(body, self)
			damage = int(r[0])
			crit = bool(r[1])
	super._on_body(body)
