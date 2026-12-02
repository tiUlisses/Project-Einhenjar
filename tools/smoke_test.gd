extends SceneTree
## Teste de fumaca: joga o prologo inteiro sozinho (escola, Prova de Oficio, noite dos
## tocados, chamado, greve do porto e saida), confere a ficha e salva capturas.
## Uso: xvfb-run godot --path . -s tools/smoke_test.gd -- <pasta_saida> [abrigo|greve]
##        [--campanha-isolada] [--classe=<id>]
## abrigo: escola, brigada ou gabinete (escolha da noite dos tocados; padrao brigada).
## greve: comeca direto na greve (pula os passos 1 a 4 com os padroes, abrigo escola).
## --campanha-isolada: grava a campanha de verdade (rode com XDG_DATA_HOME vazio) e testa
##   continuar e retomadas; sem ele a sessao e um ensaio e o save do jogador nao muda.
## --classe: classe jogavel da criacao (padrao atirador).
## Linhas que a CI confere: "prologo ok", "elenco ok", "etapa final: 6", "ficha ok" e "retomada ok".

const GREVE := "terra_da_luz_greve_do_porto"
const LIMITE_ETAPA := 150.0  # segundos parado na mesma etapa = travou
const LIMITE_TOTAL_MS := 30 * 60 * 1000  # o prologo inteiro, no relogio de parede (o passo da CI corta aos 35)

## Opcao preferida em dialogos com escolha (o resto escolhe a primeira).
var preferidas := {"noite_abrigo": "brigada"}
## Capturas: no primeiro balao destes dialogos, na chegada a cada mapa e nas lutas.
const FOTO_DIALOGO := {
	"escola_abertura": "escola_abertura", "escola_hipolito_aula": "escola_mestre",
	"centro_higino_recado": "centro_recado", "prova_hipolito": "prova_mestre",
	"prova_chuva": "prova_chuva", "prova_fraque": "prova_fraque", "noite_o_preso": "noite_preso",
	"noite_abrigo": "noite_abrigo", "manha_brigada": "manha", "manha_escola": "manha",
	"manha_gabinete": "manha", "chamado_menino": "chamado_menino", "chamado_vitrine": "chamado_vitrine",
	"simoa_intro": "greve_simoa", "saida_cartas": "saida_cartas", "saida_hipolito": "saida_carta_oficio",
	"saida_mercado": "saida_mercado", "saida_nicolau": "saida_gazeta", "saida_henriqueta": "saida_gazeta",
}

var out := "user://smoke"
var modo := "prologo"
var main: Node
var P: Node
var W: Node
var E: Node
var p
var _n := 0
var _fotos := {}
var _dlg := ""
var _foto_dlg := ""
var _foto_mapa := ""
var baixas := {}
var _etapa_vigiada := ""
var _inicio_etapa := 0
var _proxima_leitura := 0
var campanha_isolada := false
var classe := "atirador"
## Todo o elenco hostil com folha anime tem de cair pelo menos uma vez (a greve tem todos).
const ELENCO_HOSTIL := ["capanga", "capanga_rifle", "fuliginoso", "automato_de_lume", "devedor", "cobrador"]

## Vigia de travamento pelo tempo de fisica (inclui as corrotinas de dialogo, combate e
## troca de mapa): LIMITE_ETAPA segundos na mesma etapa e mapa (o dobro na greve)
## reprovam o teste.
func _vigiar_prologo() -> void:
	var quadro := Engine.get_physics_frames()
	if quadro < _proxima_leitura:
		return
	_proxima_leitura = quadro + Engine.physics_ticks_per_second
	var m = main.missoes
	var etapa := str(main.quest.stage()) if m.quest_id == GREVE else str(m.etapa_id())
	var atual: String = "%s.%s em %s" % [m.quest_id, etapa, main.mapa_atual]
	if atual != _etapa_vigiada:
		_etapa_vigiada = atual
		_inicio_etapa = quadro
	# as ondas da greve ficam na mesma etapa ate 135 s por tentativa: o dobro do limite
	elif quadro - _inicio_etapa >= LIMITE_ETAPA * (2 if m.quest_id == GREVE else 1) * Engine.physics_ticks_per_second:
		push_error("Prólogo sem avanço em %s. Objetivo: %s. Diálogo: %s. Ocupado: %s." % [atual, main.hud.objective, main.dialogue.active, m._ocupado])
		for inimigo in get_nodes_in_group("inimigos"):
			if inimigo.alive:
				print("  inimigo vivo: ", inimigo.display_name, ", HP ", inimigo.hp, ", posição ", inimigo.global_position)
		quit(1)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	campanha_isolada = args.has("--campanha-isolada")
	for a in args.slice(1):
		if a.begins_with("--classe="):
			classe = a.trim_prefix("--classe=")
		elif a.begins_with("--"):
			continue
		elif a == "greve":
			modo = "greve"
			preferidas.noite_abrigo = "escola"  # padrao do atalho
		else:
			preferidas.noite_abrigo = a
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_run()

func shot(name: String) -> void:
	await process_frame
	await process_frame
	_n += 1
	var nome := "%02d_%s" % [_n, name]
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out + "/" + nome + ".png")
	print("captura ", nome)

func foto(name: String) -> void:
	if _fotos.has(name):
		return
	_fotos[name] = true
	await shot(name)

func wait(s: float) -> void:
	await create_timer(s).timeout

func key(k: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	ev = ev.duplicate()
	ev.pressed = false
	Input.parse_input_event(ev)

## Segura uma tecla por alguns quadros (os cartoes leem Input.is_key_pressed).
func segurar(k: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.pressed = true
	Input.parse_input_event(ev)
	for i in 4:
		await process_frame
	ev = ev.duplicate()
	ev.pressed = false
	Input.parse_input_event(ev)
	await process_frame

## Passa os baloes; nas escolhas, usa a preferida deste dialogo ou a primeira.
func advance_dialogue() -> void:
	var d = main.dialogue
	var guard := 0
	while d.active and guard < 200:
		guard += 1
		if _foto_dlg != "":
			var f := _foto_dlg
			_foto_dlg = ""
			await wait(1.2)
			await foto(f)
		if d._choices.get_child_count() > 0:
			var pref: String = preferidas.get(_dlg, "")
			if pref != "":
				print("  escolha em ", _dlg, ": ", pref)
				d._chosen.emit(pref)
			else:
				d._choices.get_child(0).pressed.emit()
		else:
			d._typing = false
			d._advanced.emit()
		await process_frame

## Gasta os pontos como um jogador faria: aprende/aprimora o que der e poe o resto em DES e AGI.
func gastar_pontos() -> void:
	var mudou := true
	while mudou and int(P.data.pontos_habilidade) > 0:
		mudou = false
		for so_novas in [true, false]:
			for id in P.arvore_ids():
				if (not so_novas or P.grau(id) == 0) and P.pode_aprender(id) and P.aprender(id):
					print("  aprendeu ", id, " grau ", P.grau(id))
					mudou = true
					break
			if mudou:
				break
	var guard := 0
	while guard < 40:
		guard += 1
		var chave: Array = P.classe_atual().get("atributos_chave", ["des", "agi"])
		var a: String = chave[0] if chave.size() < 2 or P.atributo(chave[0]) <= P.atributo(chave[1]) + 2 else chave[1]
		var novos: Dictionary = P.data.atributos.duplicate()
		novos[a] = int(novos[a]) + 1
		if P.aplicar_atributos(novos) != "":
			break

func perto(pos: Vector2, desvio := Vector2(40, 10)) -> void:
	p.global_position = pos + desvio
	p.velocity = Vector2.ZERO

func interagir(id: String) -> void:
	E.interacted.emit(1, id)

func _run() -> void:
	P = root.get_node("Personagem")
	W = root.get_node("WorldState")
	E = root.get_node("Events")
	P.nivel_subiu.connect(func(n, pa, ph): print("subiu para o nivel ", n, " (+", pa, " atributo, +", ph, " habilidade)"))
	E.dialogue_requested.connect(func(id):
		_dlg = id
		if FOTO_DIALOGO.has(id):
			_foto_dlg = FOTO_DIALOGO[id])
	main.mapa_carregado.connect(func(id): _foto_mapa = "mapa_" + id)
	E.actor_died.connect(registrar_baixa)
	await wait(0.5)
	# a criacao de personagem e a tela de titulo: uma captura por aba
	var cr = main._criacao
	if cr == null:
		print("ERRO: a criacao de personagem nao abriu")
		quit(1)
		return
	if campanha_isolada and not W.dados_da_classe(classe).is_empty():
		push_error("O teste com campanha isolada precisa de uma pasta de dados vazia (XDG_DATA_HOME).")
		quit(1)
		return
	cr.selecionar_classe(classe)
	cr._nome.text = "Cícero"
	cr._escolher_origem("vaqueiro")
	for i in cr._abas.get_tab_count():
		cr._abas.current_tab = i
		await wait(0.2)
		await shot("criacao_%d" % (i + 1))
	cr._abas.current_tab = 0
	if modo == "greve":
		cr.ficha.modo = "greve"  # pula os passos 1 a 4 com os padroes
	# campanha isolada grava de verdade (CI); sem ela, a sessao e um ensaio que nao toca o save
	cr._pedir_entrada(not campanha_isolada)
	await wait(0.6)
	print("criado: ", P.data.criado, " nome: ", P.data.nome, " origem: ", P.data.origem, " rep feitosa: ", W.data.reputacao.get("casa_feitosa", 0))
	if not main._started or not P.data.criado or W.ensaio == campanha_isolada:
		push_error("A criação não abriu a sessão pedida (campanha isolada: %s)." % campanha_isolada)
		quit(1)
		return
	p = main.player
	if modo == "greve":
		print("atalho para a greve: nivel ", P.data.nivel, " xp ", P.data.xp, " missao ", main.missoes.quest_id, " mapa ", main.mapa_atual)
	physics_frame.connect(_vigiar_prologo)
	var ok: bool = await prologo()
	physics_frame.disconnect(_vigiar_prologo)
	if not ok:
		print("prologo FALHOU")
		quit(1)
		return
	var elenco_ok := conferir_elenco()
	var ficha_ok: bool = await progressao()
	if campanha_isolada:
		await continuar()
		await retomadas()
	else:
		print("continuar e retomadas pulados: o ensaio nao grava (rode com --campanha-isolada)")
	quit(0 if elenco_ok and ficha_ok else 1)

## Conta as vitorias por folha anime (o elenco do Codex): todo o elenco hostil tem de cair.
func registrar_baixa(ator: Node, _autor: Node) -> void:
	if ator.is_in_group("inimigos") and ator.anime != null:
		var nome: String = ator.sprite_sheet
		baixas[nome] = int(baixas.get(nome, 0)) + 1

func conferir_elenco() -> bool:
	var faltam: Array = ELENCO_HOSTIL.filter(func(t): return not baixas.has(t))
	if faltam.is_empty():
		print("elenco ok: ", baixas)
		return true
	print("ERRO elenco: nenhuma vitoria com folha anime contra ", faltam, " (baixas ", baixas, ")")
	return false

## Continuar (botao da tela de criacao): recarrega ficha e mundo e volta para a cidade livre.
func continuar() -> void:
	var nivel := int(P.data.nivel)
	var ok: bool = await main.continuar()
	await wait(0.5)
	print("continuar: ", ok, " mapa ", main.mapa_atual, " nivel ", P.data.nivel, " (antes ", nivel, ") missao livre ", main.missoes.quest_id == "")

## Continuar no meio de cada etapa de conversa: quem o jogador precisa procurar esta no mapa?
## (o mapa volta do arquivo; o que etapas anteriores puseram ou tiraram tem de voltar junto)
func retomadas() -> void:
	var m = main.missoes
	var erros := 0
	var n := 0
	var antes: Array = []
	for qid in m.cadeia:
		if qid == GREVE:
			antes.append(qid)
			continue
		var etapas: Array = _quest(qid).etapas
		for i in etapas.size():
			var e: Dictionary = etapas[i]
			if not (e.get("objetivo", "") == "falar" or (e.get("objetivo", "") == "escolher" and e.has("alvo"))):
				continue
			var quests := {}
			for a in antes:
				quests[a] = {"etapa": 0, "concluida": true}
			quests[qid] = {"etapa": i, "concluida": false}
			W.data.quests = quests
			_desfazer_depois(m.cadeia, qid, i)
			W.save()
			await main.continuar()
			await wait(0.6)
			await advance_dialogue()
			await wait(0.3)
			var alvos: Array = e.alvo if e.alvo is Array else [e.alvo]
			var achados: Array = alvos.filter(func(a): return is_instance_valid(main.npcs_mapa.get(a)) and main.npcs_mapa[a].enabled)
			var precisa := int(e.get("quantidade", alvos.size()))
			n += 1
			if achados.size() < precisa or main.missoes.quest_id != qid:
				erros += 1
				print("ERRO retomada: ", qid, ".", e.id, " no mapa ", main.mapa_atual, " acha ", achados, " de ", alvos)
		antes.append(qid)
	print("retomadas: ", n, " etapas de conversa, ", erros, " erros")
	if erros == 0:
		print("retomada ok")

## Apaga flags e escolhas que esta etapa e as seguintes ainda vao gravar (o save de quem
## parou aqui ainda nao as tem).
func _desfazer_depois(cadeia: Array, qid: String, i: int) -> void:
	var desde := cadeia.find(qid)
	for k in range(desde, cadeia.size()):
		if cadeia[k] == GREVE:
			continue
		var etapas: Array = _quest(cadeia[k]).etapas
		for j in range(i if k == desde else 0, etapas.size()):
			var e: Dictionary = etapas[j]
			if e.get("escolha", "") != "":
				W.data.escolhas.erase(e.escolha)
			var listas: Array = [e.get("ao_iniciar", []), e.get("acoes", []), e.get("ao_concluir", [])]
			for v in e.get("efeitos", {}).values():
				listas.append(v)
			for acoes in listas:
				for a in acoes:
					if a.get("acao", "") == "flag":
						W.data.flags.erase(a.id)
					elif a.get("acao", "") == "estado":
						W.data.escolhas.erase(a.id)

func _quest(qid: String) -> Dictionary:
	return load("res://scripts/world/contexto.gd").quests()[qid]

# --- o prologo, etapa por etapa ------------------------------------------------------
func prologo() -> bool:
	var m = main.missoes
	var tag := ""
	var t := 0.0
	var diario_ok := false
	var quest_antes := ""
	var inicio_ms := Time.get_ticks_msec()
	var greve_etapa := -1
	var greve_tentativas := 0
	while true:
		await wait(0.1)
		t += 0.1
		p.hp = p.max_hp
		if main._end_card != null:
			await wait(0.8)
			await foto("cartao_" + ("greve" if m.quest_id == GREVE else "prologo"))
			await segurar(KEY_ENTER)
			continue
		if main.dialogue.active:
			await advance_dialogue()
			continue
		if _foto_mapa != "" and not main._fade.visible:
			var f := _foto_mapa
			_foto_mapa = ""
			await wait(0.4)
			await foto(f)
		if W.data.quests.get("fortaleza_prologo_saida", {}).get("concluida", false):
			print("prologo terminou em ", snappedf(t, 0.1), "s: nivel ", P.data.nivel, " mapa ", main.mapa_atual, " missao livre: ", m.quest_id == "")
			return true
		if m.quest_id != quest_antes:
			quest_antes = m.quest_id
			print("missao: ", m.quest_id, " nivel ", P.data.nivel, " xp ", P.data.xp)
			gastar_pontos()
			# o diario, uma vez, quando ja ha escolhas e gazeta para mostrar
			if m.quest_id == "fortaleza_prologo_chamado" and not diario_ok:
				diario_ok = true
				await wait(0.6)
				main.abrir_diario()
				await wait(0.4)
				await foto("diario")
				if main._diario:
					main._diario.close()
				await wait(0.3)
		if Time.get_ticks_msec() - inicio_ms > LIMITE_TOTAL_MS:
			print("ERRO: o prologo passou de ", LIMITE_TOTAL_MS / 60000, " minutos em ", m.quest_id, ".", m.etapa_id())
			return false
		if m.quest_id == GREVE:
			if main.quest.stage() < main.quest.Etapa.CONCLUIDA:
				var st: int = main.quest.stage()
				if st != greve_etapa:
					greve_etapa = st
					greve_tentativas = 0
				greve_tentativas += 1
				if greve_tentativas > 6:
					print("ERRO: a greve travou na etapa ", st, " depois de ", greve_tentativas - 1, " tentativas")
					return false
				await greve()
			continue
		var atual: String = "%s.%s" % [m.quest_id, m.etapa_id()]
		if atual != tag:
			tag = atual
			print("etapa: ", tag, " (", main.mapa_atual, ") objetivo: ", main.hud.objective)
		if m._ocupado or m._concluindo or m.etapa.is_empty() or main._fade.visible:
			continue
		var mapa: String = m.etapa.get("mapa", "")
		if mapa != "" and mapa != main.mapa_atual:
			await viajar()
			continue
		await agir(m)
	return false

## Usa a saida marcada (as saidas so abrem rumo ao mapa da etapa).
func viajar() -> void:
	for s in main.saidas:
		if is_instance_valid(s) and s.enabled and s.marked:
			perto(s.global_position, Vector2.ZERO)
			await wait(0.2)
			interagir(s.interact_id)
			await wait(1.0)
			return

func agir(m) -> void:
	var e: Dictionary = m.etapa
	match e.get("objetivo", ""):
		"falar":
			for id in m._alvos():
				if id in m._feitos:
					continue
				var n = main.npcs_mapa.get(id)
				if n and is_instance_valid(n):
					perto(n.global_position)
					await wait(0.3)
					interagir(id)
					await wait(0.2)
					return
		"escolher":
			if e.has("alvo"):
				var n = main.npcs_mapa.get(e.alvo)
				if n and is_instance_valid(n):
					perto(n.global_position)
				interagir(e.alvo)
				await wait(0.2)
		"matar":
			await lutar(m)
		"praticar":
			match e.alvo:
				"recarga_perfeita", "mecanica":
					p.kit.teste_mecanica()
					await wait(0.4)
				"esquiva":
					p.usar_habilidade(P.habilidade_no_slot("esquiva"), Vector2.RIGHT, Vector2.RIGHT, p.global_position + Vector2(200, 0))
					await wait(0.6)
				"habilidade":
					var hab: String = P.habilidade_no_slot("hab_1")
					var usou: bool = p.usar_habilidade(hab, Vector2.RIGHT, Vector2.RIGHT, p.global_position + Vector2(200, 0))
					print("  habilidade ", hab, " usada: ", usou)
					await wait(0.6)
		"inspecionar":
			for pid in m._alvos():
				if pid in m._feitos:
					continue
				var pista = main.world.get_node_or_null("Pista_" + pid)
				if pista == null:
					return
				perto(pista.global_position, Vector2(30, 10))
				if pista.so_vista:
					Input.action_press("vista")
					await wait(0.5)
					await foto("vista_" + pid)
					print("  vista ligada: ", main.vista_ativa, " pista visivel: ", pista.visible)
				await wait(0.2)
				interagir("pista:" + pid)
				await wait(0.2)
				Input.action_release("vista")
				return
		"chegar":
			var alvo: Vector2 = m._ponto_local()
			if alvo != Vector2.INF:
				perto(alvo, Vector2(10, 5))
				await wait(0.3)
		_:
			pass

## Ataque basico da classe na direcao `d` (o kit decide: tiro, talho, fagulha...).
func atirar(d: Vector2) -> void:
	p.kit.basico(d, PlayerInput.new())

## Ate onde chegar perto para o basico da classe acertar: `longe` para quem atira de
## longe, o alcance do kit para quem luta de perto (Kit.alcance_basico).
func chegar(longe: float) -> float:
	return minf(longe, p.kit.alcance_basico() * 0.8)

func corpo_a_corpo() -> bool:
	return p.kit.alcance_basico() < 200.0

## Usa as habilidades da barra (Q, E, F e T) que estiverem prontas.
func usar_barra(d: Vector2, alvo: Vector2) -> void:
	for acao in ["hab_1", "hab_2", "hab_3", "hab_4"]:
		var id: String = P.habilidade_no_slot(acao)
		if id != "":
			p.usar_habilidade(id, d, d, alvo)

## Atira nos inimigos da etapa ate todos cairem (o motor conta as mortes).
func lutar(m) -> void:
	var tag: String = m._tag
	var t := 0.0
	var foto_feita := false
	while t < 90.0 and m._tag == tag and m.etapa.get("objetivo", "") == "matar":
		p.hp = p.max_hp
		if main.dialogue.active:
			await advance_dialogue()
		var alvos: Array = get_nodes_in_group("inimigos").filter(func(a): return a.alive and a.get_meta("etapa", "") == tag)
		if alvos.is_empty():
			await wait(0.2)
			t += 0.2
			continue
		alvos.sort_custom(func(a, b): return a.global_position.distance_to(p.global_position) < b.global_position.distance_to(p.global_position))
		var a = alvos[0]
		var dist: float = p.global_position.distance_to(a.global_position)
		var chefe: bool = a.has_signal("desligado")  # o Automato de Lume
		if chefe and not corpo_a_corpo():
			if dist > 260:
				p.global_position = p.global_position.move_toward(a.global_position, 30.0)
			elif dist < 130:
				p.global_position += (p.global_position - a.global_position).normalized() * 8
		elif dist > chegar(220.0 if t < 20.0 else 80.0):
			p.global_position = p.global_position.move_toward(a.global_position, 14.0 if t < 20.0 else 40.0)
		var d: Vector2 = (a.global_position - p.global_position).normalized()
		atirar(d)
		if chefe:
			usar_barra(d, a.global_position)
		if not foto_feita and t > 2.5:
			foto_feita = true
			await foto(m.etapa_id() + "_luta")
		await wait(0.1)
		t += 0.1
	print("  luta ", tag, " em ", snappedf(t, 0.1), "s")

# --- a greve do porto (quest em codigo) ---------------------------------------------
func greve() -> void:
	var q = main.quest
	var etapa: int = q.stage()
	if etapa == q.Etapa.FALAR_SIMOA:
		perto(main.level.markers.T[0])
		await wait(0.3)
		interagir("simoa")
		await wait(0.4)
		await advance_dialogue()
		await wait(1.0)
	elif etapa == q.Etapa.DEFENDER:
		var t := 0.0
		var foto_feita := false
		while q.stage() == q.Etapa.DEFENDER and t < 135.0:
			var alvo = Combat.nearest(self, p.global_position, Combat.TEAM_INIMIGO, 2000.0, 1)
			p.hp = p.max_hp
			if alvo.size() > 0:
				var a = alvo[0]
				var lim := chegar(250.0 if t < 30.0 else 90.0)
				if p.global_position.distance_to(a.global_position) > lim:
					p.global_position = p.global_position.move_toward(a.global_position, 12.0 if t < 30.0 else 40.0)
				atirar((a.global_position - p.global_position).normalized())
				if not foto_feita and t > 2.0:
					var ad: Vector2 = (a.global_position - p.global_position).normalized()
					usar_barra(ad, a.global_position)
					await wait(0.05)
					await foto("greve_combate")
					foto_feita = true
			await wait(0.1)
			t += 0.1
		print("etapa apos ondas: ", q.stage(), " tempo ", snappedf(t, 0.1))
		await wait(0.5)
	elif etapa == q.Etapa.FALAR_DRAGAO or etapa == q.Etapa.VOLTAR:
		perto(main.level.markers.D[0])
		await wait(0.3)
		interagir("dragao")
		await wait(0.3)
		await advance_dialogue()
		await wait(0.5)
		print("etapa: ", q.stage(), " nivel ", P.data.nivel)
		gastar_pontos()
	elif etapa == q.Etapa.ARMAZEM:
		p.global_position = main.level.cell_pos(Vector2i(30, 6))
		var t := 0.0
		while t < 50.0 and get_nodes_in_group("inimigos").filter(func(e): return e.alive).size() > 0:
			var alvo = Combat.nearest(self, p.global_position, Combat.TEAM_INIMIGO, 2000.0, 1)
			p.hp = p.max_hp
			if alvo.size() > 0:
				var guarda = alvo[0]
				# a guarda fica entre as caixas: anda pela rota ate ter linha de tiro
				if p.global_position.distance_to(guarda.global_position) > chegar(170.0) or not guarda._has_los(p.global_position):
					var rota: PackedVector2Array = main.level.find_path(p.global_position, guarda.global_position)
					if rota.size() >= 2:
						p.global_position = p.global_position.move_toward(rota[1], 14.0)
				atirar((guarda.global_position - p.global_position).normalized())
			await wait(0.1)
			t += 0.1
		if not q.mesa.enabled:
			print("ERRO: a guarda do armazem continua de pe")
		await foto("greve_armazem")
		gastar_pontos()
		print("antes do chefe: nivel ", P.data.nivel, " habilidades ", P.data.habilidades, " barra ", P.data.barra)
		perto(main.level.markers.M[0], Vector2(-40, 20))
		interagir("mesa")
		await wait(0.4)
		await advance_dialogue()
		await wait(2.0)
	elif etapa == q.Etapa.CHEFE:
		await wait(1.0)
		await foto("greve_chefe")
		var t := 0.0
		var boss = q._boss
		var meio := false
		while is_instance_valid(boss) and boss.alive and t < 120.0:
			p.hp = p.max_hp
			var bd: Vector2 = (boss.global_position - p.global_position).normalized()
			atirar(bd)
			usar_barra(bd, boss.global_position)
			if not meio and boss.hp < boss.max_hp * 0.55:
				await foto("greve_chefe_meio")
				meio = true
			var bdist: float = p.global_position.distance_to(boss.global_position)
			if corpo_a_corpo() and bdist > chegar(120.0):
				p.global_position = p.global_position.move_toward(boss.global_position, 10.0)
			elif not corpo_a_corpo() and bdist < 120:
				p.global_position += (p.global_position - boss.global_position).normalized() * 6
			await wait(0.1)
			t += 0.1
		print("chefe morto? ", not is_instance_valid(boss) or not boss.alive, " em ", snappedf(t, 0.1))
		await wait(2.0)
		await advance_dialogue()
		await wait(0.5)
	if q.stage() == q.Etapa.CONCLUIDA:
		await wait(0.6)
		await foto("greve_final")
		print("etapa final: ", q.stage(), " escolha: ", W.choice("greve_livro_caixa"), " inv: ", W.data.inventario)

# --- ficha, arvore e progressao -------------------------------------------------------
## Confere o fim do prologo e a progressao ate o nivel 10 a 12 (linha e variante do Espaco).
func progressao() -> bool:
	await wait(1.0)
	var m = main.missoes
	var itens_ok := true
	for it in ["promissoria", "cartao_brigada", "intimacao", "contrato_tutela", "carta_pendente", "carta_oficio"]:
		if W.item_count(it) <= 0:
			itens_ok = false
			print("  falta item de historia: ", it)
	var estados_ok: bool = W.choice("prologo_abrigo") == preferidas.noite_abrigo and W.choice("cobrador_ato") == "sinal" \
		and W.choice("cobrador_culpado") != "" and W.flag("prologo_concluido") and W.flag("aluno_preso")
	var gazeta: Array = W.data.get("diario", {}).get("gazeta", [])
	print("fim do prologo: itens ", itens_ok, " estados ", estados_ok, " (abrigo ", W.choice("prologo_abrigo"), ", cobrador ", W.choice("cobrador_ato"), "/", W.choice("cobrador_culpado"), ") gazeta ", gazeta.size(), " continuar em ", m.mapa_para_continuar(), " concluidas ", m.concluidas().size())
	var nivel_demo := int(P.data.nivel)
	print("nivel ao fim do prologo: ", nivel_demo, " xp ", P.data.xp)
	gastar_pontos()
	main.abrir_ficha(0)
	await wait(0.3)
	await shot("ficha_atributos")
	main._ficha._abas.current_tab = 1
	main._ficha.selecionar(P.habilidade_no_slot("hab_1"))
	await wait(0.3)
	await shot("ficha_habilidades")
	main._ficha.close()
	await wait(0.3)
	# F9 ate o nivel 10: abre a linha e a tecla T
	for tentativa in 10:
		if int(P.data.nivel) >= 10:
			break
		await key(KEY_F9)
		await wait(0.05)
	# a linha cuja variante do Espaco abre mais cedo (Tiro de Rolamento no Pistoleiro, nivel 10;
	# nas outras classes a variante abre no 11 ou 12)
	var linhas: Array = P.classe_atual().get("linhas", [])
	var linha := ""
	var variante := ""
	var nivel_variante := 99
	for ln in linhas:
		for h in ln.get("habilidades", []):
			if h.get("tipo", "") == "posicionamento" and int(h.get("nivel", 10)) < nivel_variante:
				linha = String(ln.id)
				variante = String(h.id)
				nivel_variante = int(h.get("nivel", 10))
	var linha_ok: bool = P.escolher_linha(linha)
	for tentativa in 5:
		if int(P.data.nivel) >= nivel_variante:
			break
		await key(KEY_F9)
		await wait(0.05)
	if variante != "" and P.grau(variante) == 0:
		P.aprender(variante)
	gastar_pontos()
	var rolou: bool = variante != "" and P.grau(variante) > 0 and P.equipar("esquiva", variante)
	var usou: bool = p.usar_habilidade(P.habilidade_no_slot("esquiva"), Vector2.RIGHT, Vector2.RIGHT, p.global_position + Vector2(200, 0))
	print("nivel ", P.data.nivel, ": linha ", linha, " ", linha_ok, " variante do espaco ", variante, " ", rolou, " usou ", usou, " T aberto ", P.slot_aberto("hab_4"), " barra ", P.data.barra)
	await wait(0.4)
	await shot("hud_nivel_10")
	main.abrir_ficha(1)
	main._ficha.selecionar(variante)
	await wait(0.3)
	await shot("arvore_nivel_10")
	main._ficha.close()
	# regras: nome, vida ao redistribuir (nao pode curar) e tecla esvaziada pelo jogador
	var nome_ok: bool = P.nome_valido("A-") != "" and P.nome_valido("Zé") == "" and P.nome_valido("Ana Studart") != ""
	var hp0: int = p.max_hp - 10
	p.hp = hp0
	var antes: Dictionary = P.data.atributos.duplicate()
	for i in 3:  # tirar e devolver VIT varias vezes nao pode curar
		P.redistribuir_atributos()
		var com_vit: Dictionary = P.data.atributos.duplicate()
		com_vit.vit = int(com_vit.vit) + 6
		P.aplicar_atributos(com_vit)
		P.redistribuir_atributos()
		P.aplicar_atributos(antes)
	# cada troca de vida maxima arredonda a vida para baixo (perde menos de 1): 3 voltas de
	# 4 trocas. Mais que isso e erro; vida acima de hp0 e cura.
	var hp_fim: int = p.hp
	var vida_ok: bool = hp_fim <= hp0 and hp_fim >= hp0 - 12
	P.desequipar("hab_1")
	await key(KEY_F9)
	await wait(0.1)
	var tecla_ok: bool = P.data.barra.hab_1 == ""
	# save e load da ficha (o autosave grava a cada mudanca)
	await process_frame
	var antes_save: Dictionary = P.data.duplicate(true)
	var carregou := true
	if campanha_isolada:
		carregou = P.load_save()
	else:
		P.restaurar(JSON.parse_string(JSON.stringify(antes_save)))
	var save_ok: bool = carregou and JSON.stringify(P.data) == JSON.stringify(antes_save)
	if not save_ok:
		print("  save diferente:\n  ", JSON.stringify(antes_save), "\n  ", JSON.stringify(P.data))
	print("regras: nome ", nome_ok, " vida ", vida_ok, " (hp ", hp_fim, " de ", hp0, ") tecla vazia ", tecla_ok, " save ", save_ok)
	var erros: Array = P.erros_de_dados()
	for e in erros:
		print("  erro de dados: ", e)
	if P.data.criado and nivel_demo >= 5 and erros.is_empty() and linha_ok and rolou and usou and nome_ok and vida_ok and tecla_ok and save_ok and itens_ok and estados_ok:
		print("ficha ok: nivel do prologo ", nivel_demo)
		return true
	print("ficha FALHOU: criado ", P.data.criado, " nivel ", nivel_demo, " erros ", erros.size(), " itens ", itens_ok, " estados ", estados_ok)
	return false
