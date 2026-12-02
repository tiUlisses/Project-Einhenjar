class_name Missoes
extends Node
## Motor das quests em dados (data/missoes/*.json). Segue o molde proposto em
## docs/design/arquitetura-de-quests (tipo, regiao, etapas com objetivo, escolhas,
## efeitos, coop_padrao) e encena a cadeia do prologo de Fortaleza.
##
## Estado: WorldState.quests[id] = {"etapa": indice, "concluida": bool}, como a greve.
## So o dono do mundo avanca (WorldState ja confere Session.can_change_world()).
##
## Objetivos de etapa: falar, matar, praticar, inspecionar, chegar, escolher, cena.
## Acoes (ao_iniciar, ao_concluir, acoes, efeitos): ver _acao(). Toda acao aceita "se".
## Formato completo em docs/design/prologo.md.

const CADEIA := "fortaleza_prologo"
const GREVE := "terra_da_luz_greve_do_porto"
const RAIO_CHEGAR := 70.0

var main: Node
var cadeia: Array = []
var quest_id := ""
var etapa: Dictionary = {}
var _idx := -1
var _contagem := 0
var _feitos: Array = []
var _ocupado := false
var _concluindo := false
var _tag := ""
var _no_mapa := false
var _marco: Interactable
var _esperando_greve := false
var _mapas := {}   # id -> dados do mapa (para nomes e rotas)
var _retomando := false  # continuar um save: refaz o palco antes de entrar na etapa

func setup(m: Node) -> void:
	main = m
	cadeia = Contexto._ler("res://data/missoes/_cadeias.json").get(CADEIA, [])
	for f in DirAccess.get_files_at("res://data/mapas"):
		if f.ends_with(".json"):
			_mapas[f.get_basename()] = Contexto._ler("res://data/mapas/" + f)
	_mapas["porto"] = {"nome": "o porto", "saidas": [{"para": "centro", "chegada": "chegada_porto", "nome": "a rua do Comércio"}]}
	Events.interacted.connect(_on_interacted)
	Events.actor_died.connect(_on_actor_died)
	main.player.skill_used.connect(_on_skill)
	main.player.mecanica_praticada.connect(_on_mecanica)
	main.dialogue.gazeta.connect(registrar_gazeta)
	main.mapa_carregado.connect(_on_mapa)

# --- consultas (HUD, diario, testes) ------------------------------------------------
func titulo_atual() -> String:
	if quest_id == GREVE:
		return "Terra da Luz: A Greve do Porto"
	return Contexto.quests().get(quest_id, {}).get("titulo", "")

func objetivo_atual() -> String:
	return main.hud.objective if main and main.hud else ""

func etapa_id() -> String:
	return etapa.get("id", "")

func concluidas() -> Array:
	var out: Array = []
	for id in cadeia:
		if WorldState.data.quests.get(id, {}).get("concluida", false):
			out.append("Terra da Luz: A Greve do Porto" if id == GREVE else Contexto.quests().get(id, {}).get("titulo", id))
	return out

func nome_mapa(id: String) -> String:
	return Contexto.texto(_mapas.get(id, {}).get("nome", id))

## Mapa onde o jogo deve abrir ao continuar um save.
func mapa_para_continuar() -> String:
	for id in cadeia:
		var q: Dictionary = WorldState.data.quests.get(id, {})
		if q.get("concluida", false):
			continue
		if id == GREVE:
			return "porto"
		if q.is_empty():
			return _mapa_inicial_da_quest(id)
		var etapas: Array = Contexto.quests().get(id, {}).get("etapas", [])
		var i := int(q.get("etapa", 0))
		# etapa sem mapa (cena que troca de mapa) volta para a anterior com mapa
		while i >= 0 and i < etapas.size():
			var mp: String = etapas[i].get("mapa", "")
			if mp != "":
				return mp
			i -= 1
		return "escola"
	return "centro"

func _mapa_inicial_da_quest(id: String) -> String:
	if id == GREVE:
		return "porto"
	var anterior := cadeia.find(id) - 1
	if anterior >= 0:
		var prev: String = cadeia[anterior]
		if prev == GREVE:
			return "porto"
		var etapas: Array = Contexto.quests().get(prev, {}).get("etapas", [])
		for i in range(etapas.size() - 1, -1, -1):
			if etapas[i].get("mapa", "") != "":
				return etapas[i].mapa
	return "escola"

# --- inicio ---------------------------------------------------------------------------
## modo "prologo" comeca do zero; "greve" pula os passos 1 a 4 com os padroes provisorios
## (proposta do doc de origens: personagens seguintes podem pular, mas nao a greve).
func iniciar(modo := "prologo", nivel_inicio := 3) -> void:
	if modo == "greve":
		_pular_ate_a_greve(false, nivel_inicio)
	_proxima_quest()

func continuar() -> void:
	_retomando = true
	_proxima_quest()

## Save da demo antiga, que comecava no cais: tem a greve e nenhuma quest do prologo antes
## dela. Fecha os passos 1 a 4 com os padroes do atalho "greve", para o save seguir na greve
## (ou na saida, se a greve ja acabou) em vez de mandar o personagem de volta a escola.
func adaptar_save_antigo() -> bool:
	if not WorldState.data.quests.has(GREVE):
		return false
	for id in cadeia:
		if id == GREVE:
			break
		if WorldState.data.quests.has(id):
			return false
	_pular_ate_a_greve(true)
	return true

## save_antigo: os pontos que o jogador ja tinha ficam com ele (o atalho da criacao os gasta).
func _pular_ate_a_greve(save_antigo := false, nivel_inicio := 3) -> void:
	for id in cadeia:
		if id == GREVE:
			break
		WorldState.set_quest_stage(id, 0)
		WorldState.complete_quest(id)
	WorldState.choose("prologo_abrigo", "escola")
	WorldState.choose("cobrador_ato", "presenca")
	WorldState.set_flag("damiana_assinou")
	WorldState.set_flag("aluno_preso")
	for it in ["promissoria", "cartao_brigada"]:
		if WorldState.item_count(it) == 0:
			WorldState.add_item(it)
	WorldState.add_rep("santo_oficio", -int(Personagem.prog.get("reputacao_por_degrau", 250)))
	# O XP da ficha conta dentro do nível atual.
	var falta := -int(Personagem.data.xp)
	for n in range(int(Personagem.data.nivel), nivel_inicio):
		falta += Personagem.xp_para_proximo(n)
	if falta > 0:
		Personagem.ganhar_xp(falta, "Prólogo pulado")
	if save_antigo:
		WorldState.save()
		Events.toast.emit("Save da demo antiga: o prólogo entrou com os padrões (abrigo na escola, Damiana assinou a tutela).")
		return
	_aprender_o_que_abriu()
	WorldState.save()
	Events.toast.emit("Nível %d. Técnicas da escola aprendidas. Damiana assinou a tutela." % nivel_inicio)

## O atalho entrega o personagem como ele chegaria a greve: os pontos de habilidade vao
## nas tecnicas que ja abriram (as novas primeiro, que entram sozinhas na barra) e o que
## sobra aprimora as que ja tem. Os pontos de atributo ficam para o jogador (P).
func _aprender_o_que_abriu() -> void:
	for so_novas in [true, false]:
		var mudou := true
		while mudou and int(Personagem.data.pontos_habilidade) > 0:
			mudou = false
			for id in Personagem.arvore_ids():
				if (not so_novas or Personagem.grau(id) == 0) and Personagem.pode_aprender(id) and Personagem.aprender(id):
					mudou = true
					break

func _proxima_quest() -> void:
	for id in cadeia:
		if WorldState.data.quests.get(id, {}).get("concluida", false):
			continue
		await _comecar_quest(id)
		return
	_retomando = false
	quest_id = ""
	etapa = {}
	main.hud.quest_title = "Fortaleza, 1850"
	Events.objective_changed.emit("Explore a cidade. O resto do Ceará abre nas próximas versões.")
	_atualizar_saidas()

func _comecar_quest(id: String) -> void:
	var retomar := _retomando
	_retomando = false
	if id == GREVE:
		quest_id = GREVE
		etapa = {}
		_atualizar_saidas()
		_esperando_greve = true
		await main.iniciar_greve()
		return
	var def: Dictionary = Contexto.quests().get(id, {})
	if def.is_empty():
		push_error("missoes: quest inexistente " + id)
		return
	quest_id = id
	if not WorldState.data.quests.has(id):
		WorldState.set_quest_stage(id, 0)
		Events.toast.emit("Nova missão: " + def.titulo)
	main.hud.quest_title = def.titulo
	if retomar:
		_restaurar_palco(id, WorldState.quest_stage(id))
	await _entrar_etapa(WorldState.quest_stage(id))

## Ao continuar um save no meio de uma quest, o mapa volta como o arquivo de mapa o define.
## Refaz o palco que as etapas anteriores deixaram no mesmo mapa: quem entrou (npc), quem
## saiu (npc_sai) e a luz. Pistas, inimigos e dialogos dessas etapas nao voltam.
func _restaurar_palco(id: String, i: int) -> void:
	for a in palco(id, i, main.mapa_atual):
		match a.acao:
			"npc":
				main.spawn_npc(a.id, _pos(a))
			"npc_sai":
				main.remover_npc(a.id)
			"efeito":
				main.set_luz(a.get("valor", "dia"), false)

## As acoes de palco (npc, npc_sai, luz) das etapas antes de `i` que valem no `mapa`, em
## ordem. Para numa etapa de outro mapa; uma troca de mapa no meio de uma cena zera o palco.
func palco(id: String, i: int, mapa: String) -> Array:
	var etapas: Array = Contexto.quests().get(id, {}).get("etapas", [])
	var ini := mini(i, etapas.size())
	while ini > 0:
		var mp: String = etapas[ini - 1].get("mapa", "")
		if mp != "" and mp != mapa:
			break
		ini -= 1
	var out: Array = []
	for k in range(ini, mini(i, etapas.size())):
		var e: Dictionary = etapas[k]
		var listas: Array = [e.get("ao_iniciar", []), e.get("acoes", [])]
		var esc: String = e.get("escolha", "")
		if esc != "":
			listas.append(e.get("efeitos", {}).get(WorldState.choice(esc), []))
		listas.append(e.get("ao_concluir", []))
		for acoes in listas:
			for a in acoes:
				if not Contexto.cond(a.get("se")):
					continue
				match a.get("acao", ""):
					"mapa":
						out.clear()
					"npc", "npc_sai":
						out.append(a)
					"efeito":
						if a.get("id", "") == "luz":
							out.append(a)
	return out

# --- etapas -----------------------------------------------------------------------------
func _entrar_etapa(i: int) -> void:
	var etapas: Array = Contexto.quests()[quest_id].etapas
	if i >= etapas.size():
		await _concluir_quest()
		return
	_idx = i
	etapa = etapas[i]
	WorldState.set_quest_stage(quest_id, i)
	WorldState.save()
	_contagem = 0
	_feitos = []
	_no_mapa = false
	_tag = "%s.%s" % [quest_id, etapa.id]
	_limpar_marcas()
	var mapa: String = etapa.get("mapa", "")
	if mapa == "" or mapa == main.mapa_atual:
		await _comecar_no_mapa()
	else:
		_mostrar_objetivo()
		_atualizar_saidas()

func _comecar_no_mapa() -> void:
	_no_mapa = true
	var token := _tag
	_atualizar_saidas()
	_mostrar_objetivo()
	_ocupado = true
	await _executar(etapa.get("ao_iniciar", []))
	_ocupado = false
	if token != _tag:
		return
	match etapa.get("objetivo", ""):
		"cena":
			_ocupado = true
			await _executar(etapa.get("acoes", []))
			_ocupado = false
			if token == _tag:
				await _concluir_etapa()
			return
		"escolher":
			if not etapa.has("alvo"):
				await _fazer_escolha()
				return
		"praticar":
			var k = main.player.kit
			if etapa.alvo in ["mecanica", "recarga_perfeita"] and k and k.get("ammo") != null and k.ammo >= k.max_ammo:
				k.ammo = k.max_ammo - 1  # o Atirador precisa de carga faltando para recarregar
				k.municao_mudou.emit()
	_marcar()

func _alvos() -> Array:
	var a = etapa.get("alvo", [])
	return a if a is Array else [a]

func _quantidade() -> int:
	if etapa.has("quantidade"):
		return int(etapa.quantidade)
	return _alvos().size() if etapa.get("objetivo", "") in ["falar", "inspecionar"] else 1

func _mostrar_objetivo() -> void:
	var t := Contexto.texto(etapa.get("texto", ""))
	var q := _quantidade()
	if q > 1 and etapa.get("objetivo", "") in ["falar", "matar", "inspecionar", "praticar"]:
		t += " (%d/%d)" % [_contagem, q]
	var mapa: String = etapa.get("mapa", "")
	if not _no_mapa and mapa != "" and mapa != main.mapa_atual:
		t += " · siga para %s" % nome_mapa(mapa)
	Events.objective_changed.emit(t)

func _marcar() -> void:
	match etapa.get("objetivo", ""):
		"falar", "escolher":
			for a in _alvos():
				var n = main.npcs_mapa.get(a)
				if n and is_instance_valid(n) and not a in _feitos:
					n.marked = true
		"inspecionar":
			for p in get_tree().get_nodes_in_group("pistas"):
				var pid: String = String(p.interact_id).trim_prefix("pista:")
				p.marked = pid in _alvos() and not pid in _feitos
		"chegar":
			var alvo := _ponto_local()
			if alvo != Vector2.INF:
				_marco = Interactable.new()
				_marco.enabled = false
				_marco.marker_height = 60.0
				_marco.position = alvo
				main.world.add_child(_marco)
				_marco.marked = true

func _limpar_marcas() -> void:
	for n in main.npcs_mapa.values():
		if is_instance_valid(n):
			n.marked = false
	for p in get_tree().get_nodes_in_group("pistas"):
		p.marked = false
	if _marco and is_instance_valid(_marco):
		_marco.queue_free()
	_marco = null

## Posicao do "local" (mapa.ponto) de uma etapa chegar, se o jogador esta naquele mapa.
func _ponto_local() -> Vector2:
	var partes := String(etapa.get("local", "")).split(".")
	if partes.size() != 2 or partes[0] != main.mapa_atual:
		return Vector2.INF
	return main.posicao_do_ponto(partes[1])

func _contar() -> void:
	_contagem += 1
	_mostrar_objetivo()
	if _contagem >= _quantidade():
		await _concluir_etapa()

func _concluir_etapa() -> void:
	if _concluindo or etapa.is_empty():
		return
	_concluindo = true
	var token := _tag
	_ocupado = true
	_limpar_marcas()
	await _executar(etapa.get("ao_concluir", []))
	_ocupado = false
	_concluindo = false
	if token != _tag:
		return
	var prox := _idx + 1
	if etapa.has("proxima"):
		var etapas: Array = Contexto.quests()[quest_id].etapas
		for k in etapas.size():
			if etapas[k].id == etapa.proxima:
				prox = k
	await _entrar_etapa(prox)

func _concluir_quest() -> void:
	var def: Dictionary = Contexto.quests()[quest_id]
	var rec: Dictionary = def.get("recompensas", {})
	if int(rec.get("xp", 0)) > 0:
		Personagem.ganhar_xp(int(rec.xp), def.titulo)
	for it in rec.get("itens", {}):
		await _acao({"acao": "item", "id": it, "qtd": int(rec.itens[it])})
	_ocupado = true
	await _executar(def.get("efeitos_ao_concluir", []))
	_ocupado = false
	WorldState.complete_quest(quest_id)
	WorldState.save()
	Events.toast.emit("Missão concluída: " + def.titulo)
	etapa = {}
	await _proxima_quest()

func _fazer_escolha() -> void:
	_ocupado = true
	var c: String = await _dialogo(etapa.get("dialogo", ""))
	var esc: String = etapa.get("escolha", "")
	if esc != "" and c != "":
		WorldState.choose(esc, c)
		await _executar(etapa.get("efeitos", {}).get(c, []))
	_ocupado = false
	await _concluir_etapa()

func _dialogo(id: String) -> String:
	if id == "":
		return ""
	main.set_controls(false)
	var c: String = await main.dialogue.play(id)
	main.set_controls(true)
	return c

# --- eventos do mundo --------------------------------------------------------------
func _on_interacted(_pid: int, id: String) -> void:
	if _ocupado or main.dialogue.active:
		return
	if id.begins_with("saida:"):
		await _usar_saida(id.substr(6))
		return
	var obj: String = etapa.get("objetivo", "")
	if id.begins_with("pista:"):
		var pid := id.substr(6)
		if _no_mapa and obj == "inspecionar" and pid in _alvos() and not pid in _feitos:
			await _cumprir_alvo(pid)
			var p = main.world.get_node_or_null("Pista_" + pid)
			if p and pid != "fraque":
				p.marked = false
				p.enabled = false
		return
	if _no_mapa and obj == "falar" and id in _alvos() and not id in _feitos:
		await _cumprir_alvo(id)
		return
	if _no_mapa and obj == "escolher" and etapa.get("alvo", "") == id:
		await _fazer_escolha()
		return
	var fala: String = main.falas.get(id, "")
	if fala != "":
		_ocupado = true
		await _dialogo(fala)
		_ocupado = false

func _cumprir_alvo(id: String) -> void:
	_ocupado = true
	var d: String = etapa.get("dialogos", {}).get(id, etapa.get("dialogo", ""))
	await _dialogo(d)
	_feitos.append(id)
	var n = main.npcs_mapa.get(id)
	if n and is_instance_valid(n):
		n.marked = false
	_ocupado = false
	await _contar()

func _on_actor_died(actor: Node, _killer: Node) -> void:
	if etapa.get("objetivo", "") != "matar" or actor == null or not actor.has_meta("etapa"):
		return
	if actor.get_meta("etapa") == _tag:
		await _contar()

func _on_skill(id: String) -> void:
	if not _no_mapa or etapa.get("objetivo", "") != "praticar":
		return
	var esquiva := id == "esquiva" or Personagem.slot_de(id) == "esquiva"
	match etapa.alvo:
		"esquiva":
			if esquiva:
				await _contar()
		"habilidade":
			if not esquiva and id != "pocao":
				await _contar()

## A mecanica da classe bem feita (recarga perfeita, faixa azul do Diapasao, Folego cheio...).
func _on_mecanica(_tipo: String) -> void:
	if not _no_mapa or etapa.get("objetivo", "") != "praticar":
		return
	if etapa.alvo in ["mecanica", "recarga_perfeita"]:
		await _contar()

func _process(_delta: float) -> void:
	if main == null or not main._started:
		return
	if _esperando_greve and WorldState.data.quests.get(GREVE, {}).get("concluida", false) \
			and main._end_card == null and not main.dialogue.active:
		_esperando_greve = false
		_proxima_quest()
		return
	if not _no_mapa or _ocupado or _concluindo:
		return
	match etapa.get("objetivo", ""):
		"chegar":
			var alvo := _ponto_local()
			if alvo != Vector2.INF and main.player.global_position.distance_to(alvo) <= RAIO_CHEGAR:
				_concluir_etapa()

func _on_mapa(id: String) -> void:
	_atualizar_saidas()
	if etapa.is_empty():
		return
	if not _no_mapa and etapa.get("mapa", "") == id:
		await _comecar_no_mapa()
	elif _no_mapa:
		_marcar()
	else:
		_mostrar_objetivo()

# --- viagem entre mapas -----------------------------------------------------------
## Saidas so abrem rumo ao mapa da etapa; depois do prologo, todas abrem.
func _atualizar_saidas() -> void:
	var destino := ""
	if quest_id != "" and quest_id != GREVE and not etapa.is_empty():
		var mp: String = etapa.get("mapa", "")
		if mp != "" and mp != main.mapa_atual:
			destino = _rota(main.mapa_atual, mp)
	for s in main.saidas:
		if not is_instance_valid(s):
			continue
		var para: String = s.get_meta("para", "")
		var livre := quest_id == ""
		s.enabled = livre or para == destino
		s.marked = para == destino and destino != ""

## Primeiro passo do caminho de um mapa a outro (busca em largura pelas saidas).
func _rota(de: String, para: String) -> String:
	var fila := [[de, ""]]
	var visto := {de: true}
	while fila.size() > 0:
		var atual: Array = fila.pop_front()
		for s in _mapas.get(atual[0], {}).get("saidas", []):
			var prox: String = s.para
			if visto.has(prox):
				continue
			var primeiro: String = atual[1] if atual[1] != "" else prox
			if prox == para:
				return primeiro
			visto[prox] = true
			fila.append([prox, primeiro])
	return ""

func _usar_saida(para: String) -> void:
	for s in main.saidas:
		if is_instance_valid(s) and s.get_meta("para", "") == para and s.enabled:
			_ocupado = true
			await main.carregar_mapa(para, s.get_meta("chegada", ""))
			_ocupado = false
			return

# --- acoes ----------------------------------------------------------------------------
func _executar(acoes: Array) -> void:
	for a in acoes:
		if Contexto.cond(a.get("se")):
			await _acao(a)

func _pos(a: Dictionary) -> Vector2:
	var pts: Array = main.level.pontos(a.get("ponto", ""))
	var p: Vector2 = pts[int(a.get("indice", 0)) % pts.size()] if pts.size() > 0 else main.player.global_position
	var d: Array = a.get("desvio", [0, 0])
	return p + Vector2(d[0], d[1])

func _acao(a: Dictionary) -> void:
	match a.get("acao", ""):
		"dialogo":
			await _dialogo(a.id)
		"mapa":
			await main.carregar_mapa(a.id, a.get("ponto", ""))
		"npc":
			main.spawn_npc(a.id, _pos(a))
		"npc_sai":
			main.remover_npc(a.id)
		"mover_jogador":
			var p := _pos(a)
			main.player.global_position = p
			main.player.respawn_point = p
		"inimigos":
			var pts: Array = main.level.pontos(a.get("ponto", ""))
			for i in int(a.get("qtd", 1)):
				var base: Vector2 = pts[i % pts.size()] if pts.size() > 0 else main.player.global_position + Vector2(300, 0)
				var e := _criar_inimigo(a.tipo, main.level.ponto_livre(base + Vector2(randf_range(-20, 20), randf_range(-10, 10)), base))
				e.set_meta("etapa", _tag)
		"chefe":
			await _chefe(a)
		"pista":
			_pista(a)
		"item":
			var qtd := int(a.get("qtd", 1))
			WorldState.add_item(a.id, qtd)
			var it := Contexto.item(a.id)
			if qtd > 0 and not it.is_empty():
				Events.toast.emit("Item de história: %s (J)" % it.nome)
		"rep":
			var passo := int(Personagem.prog.get("reputacao_por_degrau", 250))
			var deg := int(a.get("degraus", 1))
			WorldState.add_rep(a.faccao, deg * passo)
			Events.toast.emit("%s: %s um degrau" % [Personagem.nome_faccao(a.faccao), "sobe" if deg > 0 else "desce"])
		"estado":
			WorldState.choose(a.id, String(a.valor))
		"flag":
			WorldState.set_flag(a.id, bool(a.get("valor", true)))
		"efeito":
			await _efeito(a)
		"gazeta":
			registrar_gazeta(Contexto.texto(a.texto))
		"toast":
			Events.toast.emit(Contexto.texto(a.texto))
		"esperar":
			await get_tree().create_timer(float(a.get("s", 1.0)), false).timeout
		"xp":
			Personagem.ganhar_xp(int(a.qtd), a.get("motivo", ""))
		"fim_prologo":
			await main.fim_do_prologo()
		_:
			push_warning("missoes: acao desconhecida " + str(a))

func _criar_inimigo(tipo: String, pos: Vector2) -> Actor:
	var e: Actor
	match tipo:
		"fuliginoso":
			e = Fuliginoso.new()
		"alvo_treino":
			e = AlvoTreino.new()
		"automato_lume":
			e = AutomatoLume.new()
		_:
			return main.spawn_enemy(tipo, pos)
	e.position = pos
	main.world.add_child(e)
	return e

func _chefe(a: Dictionary) -> void:
	main.hud.boss_subtitulo = "Prova de Ofício"
	var b := _criar_inimigo(a.tipo, _pos(a))
	b.set_meta("etapa", _tag)
	b.modulate.a = 0.0
	var tw := b.create_tween()
	tw.tween_property(b, "modulate:a", 1.0, 1.0)
	await tw.finished
	if is_instance_valid(b) and "active" in b:
		b.active = true
	if b.has_signal("desligado"):
		b.desligado.connect(func():
			main.hud.boss_subtitulo = "Faminto da Avareza"
			Events.toast.emit("O Gabinete puxa a alavanca. A caldeira apaga."))

func _pista(a: Dictionary) -> void:
	var p := Pista.new()
	p.name = "Pista_" + a.id
	p.interact_id = "pista:" + a.id
	p.prompt = a.get("prompt", "Olhar")
	p.so_vista = bool(a.get("vista", false))
	p.folha = a.get("folha", "")
	p.radius = float(a.get("raio", 80))
	p.position = _pos(a)
	var velha = main.world.get_node_or_null(NodePath(p.name))
	if velha:
		velha.queue_free()
	main.world.add_child(p)
	p.set_vista(main.vista_ativa)

func _efeito(a: Dictionary) -> void:
	match a.get("id", ""):
		"luz":
			main.set_luz(a.get("valor", "dia"))
		"chuva":
			for alvo in a.get("alvos", ["jogador"]):
				var n: Node = main.player if alvo == "jogador" else main.npcs_mapa.get(alvo)
				if n and is_instance_valid(n) and n.get_node_or_null("Chuva") == null:
					n.add_child(Efeitos.chuva_sobre())
		"parar_chuva":
			for n in [main.player] + main.npcs_mapa.values():
				if is_instance_valid(n) and n.get_node_or_null("Chuva"):
					var c: CPUParticles2D = n.get_node("Chuva")
					c.emitting = false
					get_tree().create_timer(1.0).timeout.connect(c.queue_free)
		"lampioes_tremem":
			Efeitos.tremer_lampioes(main.level)
		"carcaras":
			for p in main.level.pontos(a.get("ponto", "")):
				var f := Fauna.new()
				f.especie = "carcara"
				f.modo = "voar"
				f.raio = 26.0
				f.position = p + Vector2(0, -30)
				main.world.add_child(f)
		"fraque_some":
			var p = main.world.get_node_or_null("Pista_fraque")
			if p:
				var tw: Tween = p.create_tween()
				tw.tween_property(p, "modulate:a", 0.0, 1.2)
				tw.tween_callback(p.queue_free)
		"tremer":
			Events.screen_shake.emit(float(a.get("valor", 6.0)))

## Manchete da Gazeta do Lume guardada no diario do mundo.
func registrar_gazeta(t: String) -> void:
	if t == "" or not Session.can_change_world():
		return
	var d: Dictionary = WorldState.data.get("diario", {})
	var g: Array = d.get("gazeta", [])
	if t in g:
		return
	g.append(t)
	d["gazeta"] = g
	WorldState.data["diario"] = d
	Events.toast.emit("Gazeta do Lume: \"%s\"" % t)
