extends RefCounted
## Efeitos especiais dos itens, cordeis, conjuntos e talentos (procs): "golpe que acerta tem
## 10% de chance de sangrar", "derrubar um inimigo cura 3%", combos de conjunto...
## Os tipos e campos estao em data/catalogo/regras.json "efeitos". O Player chama os ganchos;
## os efeitos ativos vem de Inventario.efeitos_ativos() e Personagem.efeitos_talentos().
##
## Ganchos (chamados pelo Player local):
##   ao_acertar(jogador, alvo, dano, critico, continuo)
##   ao_matar(jogador, alvo)
##   ao_receber(jogador, dano, fonte, continuo)
##   ao_esquivar(jogador)
##   ao_usar_habilidade(jogador, id)     (a suprema tambem passa aqui e em ao_usar_suprema)
##   tick(jogador, delta, em_luta)

var _recargas := {}           ## chave do efeito -> segundos restantes
var _combo := {}              ## chave do combo -> segundos restantes da janela
var _em_luta_antes := false
var _vida_baixa := false

func _ativos() -> Array:
	var out: Array = Inventario.efeitos_ativos().duplicate()
	out.append_array(Personagem.efeitos_talentos())
	return out

func _chave(e: Dictionary) -> String:
	return "%s|%s|%s" % [e.get("tipo", ""), e.get("origem", ""), str(e.get("status", e.get("estado", "")))]

func _pronto(e: Dictionary) -> bool:
	return float(_recargas.get(_chave(e), 0.0)) <= 0.0

func _gastar(e: Dictionary) -> void:
	var r := float(e.get("recarga", 0.0))
	if r > 0.0:
		_recargas[_chave(e)] = r

func _sorte(e: Dictionary) -> bool:
	return Inventario.rng.randf() < float(e.get("chance", 1.0))

func _buff(e: Dictionary, sufixo := "") -> void:
	Inventario.aplicar_buff("efeito_" + _chave(e) + sufixo, String(e.get("origem", "")), e.get("status", {}), float(e.get("segundos", 6.0)), false, 1, String(e.get("origem", "")))

func tick(_jogador: Node, delta: float, em_luta: bool) -> void:
	for k in _recargas.keys():
		_recargas[k] = float(_recargas[k]) - delta
		if float(_recargas[k]) <= 0.0:
			_recargas.erase(k)
	for k in _combo.keys():
		_combo[k] = float(_combo[k]) - delta
		if float(_combo[k]) <= 0.0:
			_combo.erase(k)
	var ativos := _ativos()
	if em_luta and not _em_luta_antes:
		for e in ativos:
			if e.tipo == "inicio_luta_buff" and _pronto(e):
				_gastar(e)
				_buff(e)
	_em_luta_antes = em_luta
	# fora de luta: o bonus vale enquanto durar a calmaria
	for e in ativos:
		if e.tipo == "fora_de_luta_buff":
			var id := "efeito_" + _chave(e)
			if not em_luta:
				Inventario.aplicar_buff(id, String(e.get("origem", "")), e.get("status", {}), 1.0)
			elif Inventario.tem_buff(id):
				Inventario.remover_buff(id)
	var jogador := _jogador
	if jogador == null or not ("hp" in jogador):
		return
	var frac := float(jogador.hp) / maxf(1.0, float(jogador.max_hp))
	for e in ativos:
		if e.tipo == "vida_baixa_buff" and frac <= float(e.get("limiar", 0.35)) and _pronto(e):
			_gastar(e)
			_buff(e)

func ao_acertar(jogador: Node, alvo: Node, dano: int, critico: bool, continuo: bool) -> void:
	if continuo or dano <= 0:
		return
	for e in _ativos():
		match String(e.tipo):
			"ao_acertar_estado":
				if _pronto(e) and _sorte(e) and alvo != null and is_instance_valid(alvo) and alvo.alive:
					_gastar(e)
					alvo.aplicar_estado(String(e.get("estado", "sangrando")), float(e.get("segundos", 3.0)), float(e.get("valor", 0.0)), jogador)
			"ao_acertar_dano_extra":
				if _pronto(e) and _sorte(e) and alvo != null and is_instance_valid(alvo) and alvo.alive:
					_gastar(e)
					var extra := maxi(1, int(round(dano * float(e.get("dano_pct", 0.2)))))
					# o jogador e a fonte: a morte conta para ele (XP, ao_matar); continuo nao dispara os procs de novo
					alvo.take_damage(extra, jogador, false, Vector2.ZERO, true)
			"ao_critar_recurso":
				if critico and _pronto(e) and "kit" in jogador and jogador.kit:
					_gastar(e)
					jogador.kit.ganhar(float(e.get("recurso", 5.0)))
			"ao_critar_cura":
				if critico and _pronto(e):
					_gastar(e)
					jogador.heal(int(round(jogador.max_hp * float(e.get("vida_pct", 0.02)))))
			"acumulo_ao_acertar":
				Inventario.aplicar_buff("efeito_" + _chave(e), String(e.get("origem", "")), e.get("status", {}), float(e.get("segundos", 4.0)), true, int(e.get("max", 5)), String(e.get("origem", "")))

func ao_matar(jogador: Node, _alvo: Node) -> void:
	for e in _ativos():
		match String(e.tipo):
			"ao_matar_cura":
				if _pronto(e):
					_gastar(e)
					jogador.heal(int(round(jogador.max_hp * float(e.get("vida_pct", 0.03)))))
			"ao_matar_recarga":
				if _pronto(e) and jogador.has_method("_aliviar_recargas"):
					_gastar(e)
					jogador._aliviar_recargas(float(e.get("segundos", 1.0)))
			"ao_matar_buff":
				if _pronto(e):
					_gastar(e)
					_buff(e)

func ao_receber(jogador: Node, dano: int, fonte: Node, continuo: bool) -> void:
	if dano <= 0:
		return
	for e in _ativos():
		match String(e.tipo):
			"ao_receber_escudo":
				if not continuo and _pronto(e) and _sorte(e):
					_gastar(e)
					jogador.aplicar_estado("escudo", float(e.get("segundos", 4.0)), round(jogador.max_hp * float(e.get("escudo_pct", 0.08))), jogador)
			"ao_receber_refletir":
				if not continuo and _pronto(e) and fonte != null and is_instance_valid(fonte) and fonte.has_method("take_damage") and "team" in fonte and fonte.team != jogador.team:
					if fonte.global_position.distance_to(jogador.global_position) <= 140.0:
						_gastar(e)
						fonte.take_damage(maxi(1, int(round(dano * float(e.get("pct", 0.1))))), jogador, false, Vector2.ZERO, true)  # a morte conta para o jogador

func ao_esquivar(_jogador: Node) -> void:
	for e in _ativos():
		if e.tipo == "ao_esquivar_buff" and _pronto(e):
			_gastar(e)
			_buff(e)

func _casa(filtro: String, id: String) -> bool:
	if filtro == "":
		return true
	if filtro == id:
		return true
	var h := Personagem.habilidade(id)
	return h.get("escala", "") == filtro or h.get("tipo", "") == filtro

func ao_usar_habilidade(_jogador: Node, id: String) -> void:
	for e in _ativos():
		match String(e.tipo):
			"ao_usar_habilidade_buff":
				var filtro := String(e.get("habilidade", e.get("escala", "")))
				if _casa(filtro, id) and _pronto(e):
					_gastar(e)
					_buff(e)
			"combo":
				var k := _chave(e)
				var segunda := String(e.get("segunda", ""))
				# a segunda chega dentro da janela: o bonus vale para este golpe e some logo depois
				# ("duracao": habilidade que fica no chao, como a vela, guarda o bonus enquanto arde)
				if _combo.has(k) and _casa(segunda, id):
					_combo.erase(k)
					var bid := "combo_" + k
					Inventario.aplicar_buff(bid, String(e.get("origem", "")), e.get("status", {}), float(e.get("duracao", 0.8)), false, 1, String(e.get("origem", "")))
				elif _casa(String(e.get("primeira", "")), id) and _pronto(e):
					_gastar(e)
					_combo[k] = float(e.get("janela", 4.0))

func ao_usar_suprema(_jogador: Node, _id: String) -> void:
	for e in _ativos():
		if e.tipo == "ao_usar_suprema_buff":
			_buff(e)

## Combos prontos (a HUD pode acender a tecla da segunda): [{"segunda", "restante", "origem"}]
func combos_abertos() -> Array:
	var out: Array = []
	for e in _ativos():
		if e.tipo == "combo" and _combo.has(_chave(e)):
			out.append({"segunda": e.get("segunda", ""), "restante": _combo[_chave(e)], "origem": e.get("origem", "")})
	return out
