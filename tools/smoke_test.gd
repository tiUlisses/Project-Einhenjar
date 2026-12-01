extends SceneTree
## Teste de fumaca: roda a demo inteira de forma automatica e salva capturas.
## Uso: xvfb-run godot --path . -s tools/smoke_test.gd -- <pasta_saida>

var out := "user://smoke"
var main: Node
var frame := 0

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_run()

func shot(name: String) -> void:
	await process_frame
	await process_frame
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out + "/" + name + ".png")
	print("captura ", name)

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

func advance_dialogue() -> void:
	var d = main.dialogue
	var guard := 0
	while d.active and guard < 80:
		guard += 1
		if d._choices.get_child_count() > 0:
			d._choices.get_child(0).pressed.emit()
		else:
			d._typing = false
			d._advanced.emit()
		await process_frame

## Gasta os pontos como um jogador faria: aprende/aprimora o que der e poe o resto em DES e AGI.
func gastar_pontos() -> void:
	var P = root.get_node("Personagem")
	var mudou := true
	while mudou and int(P.data.pontos_habilidade) > 0:
		mudou = false
		# primeiro as novas, depois aprimora as que ja tem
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
		var a: String = "des" if P.atributo("des") <= P.atributo("agi") + 2 else "agi"
		var novos: Dictionary = P.data.atributos.duplicate()
		novos[a] = int(novos[a]) + 1
		if P.aplicar_atributos(novos) != "":
			break

func _run() -> void:
	var P = root.get_node("Personagem")
	P.nivel_subiu.connect(func(n, pa, ph): print("subiu para o nivel ", n, " (+", pa, " atributo, +", ph, " habilidade)"))
	await wait(0.5)
	await shot("01_titulo")
	await key(KEY_ENTER)
	await wait(0.4)
	# criacao de personagem: uma captura por aba
	var cr = main._criacao
	if cr == null:
		print("ERRO: a criacao de personagem nao abriu")
	else:
		cr._nome.text = "Cícero"
		cr._nome.text_changed.emit("Cícero")
		cr._escolher_origem("vaqueiro")
		for i in 4:
			cr._abas.current_tab = i
			await wait(0.2)
			await shot("01%s_criacao_%d" % [["a", "b", "c", "d"][i], i + 1])
		cr.confirmar()
	await wait(0.6)
	print("criado: ", P.data.criado, " nome: ", P.data.nome, " origem: ", P.data.origem, " rep feitosa: ", root.get_node("WorldState").data.reputacao.get("casa_feitosa", 0))
	await shot("02_cais")
	var p = main.player
	p.global_position = main.level.markers.T[0] + Vector2(40, 10)
	await wait(0.3)
	root.get_node("Events").interacted.emit(1, "simoa")
	await wait(0.6)
	await shot("03_dialogo")
	await advance_dialogue()
	await wait(1.0)
	# combate: atira no inimigo mais proximo ate a onda acabar
	var t := 0.0
	var shots_taken := 0
	while main.quest.stage() == QuestGreve.Etapa.DEFENDER and t < 90.0:
		var alvo = Combat.nearest(self, p.global_position, Combat.TEAM_INIMIGO, 2000.0, 1)
		p.hp = p.max_hp
		if alvo.size() > 0:
			var a = alvo[0]
			# chega perto (e, se a luta arrastar, cola no alvo: um muro pode estar no caminho do tiro)
			var perto := 250.0 if t < 30.0 else 90.0
			if p.global_position.distance_to(a.global_position) > perto:
				p.global_position = p.global_position.move_toward(a.global_position, 12.0 if t < 30.0 else 40.0)
			p._try_fire((a.global_position - p.global_position).normalized())
			if shots_taken == 0 and t > 2.0:
				p._buckshot((a.global_position - p.global_position).normalized())
				await wait(0.05)
				await shot("04_combate")
				shots_taken += 1
		await wait(0.1)
		t += 0.1
	print("etapa apos ondas: ", main.quest.stage(), " tempo ", t)
	for e in get_nodes_in_group("inimigos"):
		if e.alive: print("  vivo: ", e.kind, " ", e.global_position, " estado ", e.state)
	await wait(0.5)
	p.global_position = main.level.markers.D[0] + Vector2(40, 0)
	root.get_node("Events").interacted.emit(1, "dragao")
	await wait(0.3)
	await advance_dialogue()
	await wait(0.5)
	print("etapa: ", main.quest.stage(), " nivel ", P.data.nivel)
	gastar_pontos()
	# armazem
	p.global_position = main.level.cell_pos(Vector2i(30, 6))
	t = 0.0
	while t < 30.0 and get_nodes_in_group("inimigos").filter(func(e): return e.alive).size() > 0:
		var alvo = Combat.nearest(self, p.global_position, Combat.TEAM_INIMIGO, 2000.0, 1)
		p.hp = p.max_hp
		if alvo.size() > 0:
			p._try_fire((alvo[0].global_position - p.global_position).normalized())
		await wait(0.1)
		t += 0.1
	await shot("05_armazem")
	gastar_pontos()
	print("antes do chefe: nivel ", P.data.nivel, " habilidades ", P.data.habilidades, " barra ", P.data.barra)
	p.global_position = main.level.markers.M[0] + Vector2(-40, 20)
	root.get_node("Events").interacted.emit(1, "mesa")
	await wait(0.4)
	await advance_dialogue()
	await wait(2.0)
	await shot("06_chefe")
	t = 0.0
	var boss = main.quest._boss
	var took := false
	while is_instance_valid(boss) and boss.alive and t < 120.0:
		p.hp = p.max_hp
		var bd: Vector2 = (boss.global_position - p.global_position).normalized()
		p._try_fire(bd)
		p._buckshot(bd)
		p._lume_cartridge(boss.global_position)
		if not took and boss.hp < boss.max_hp * 0.55:
			await shot("07_chefe_meio")
			took = true
		if p.global_position.distance_to(boss.global_position) < 120:
			p.global_position += (p.global_position - boss.global_position).normalized() * 6
		await wait(0.1)
		t += 0.1
	print("chefe morto? ", not is_instance_valid(boss) or not boss.alive, " em ", t)
	await wait(2.0)
	await advance_dialogue()
	await wait(0.5)
	p.global_position = main.level.markers.D[0] + Vector2(40, 0)
	root.get_node("Events").interacted.emit(1, "dragao")
	await wait(0.3)
	await advance_dialogue()
	await wait(1.0)
	await shot("08_final")
	print("etapa final: ", main.quest.stage(), " escolha: ", root.get_node("WorldState").choice("greve_livro_caixa"), " inv: ", root.get_node("WorldState").data.inventario)
	await progressao(P, p)
	quit()

## Ficha, arvore e a progressao ate o nivel 10 (linha e variante do Espaco).
func progressao(P, p) -> void:
	await wait(1.0)
	# fecha o cartao de fim da demo (segura Enter por alguns quadros)
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_ENTER
	ev.keycode = KEY_ENTER
	ev.pressed = true
	Input.parse_input_event(ev)
	for i in 4:
		await process_frame
	ev = ev.duplicate()
	ev.pressed = false
	Input.parse_input_event(ev)
	await wait(0.3)
	var nivel_demo := int(P.data.nivel)
	print("nivel ao fim da demo: ", nivel_demo, " xp ", P.data.xp)
	gastar_pontos()
	main.abrir_ficha(0)
	await wait(0.3)
	await shot("09_ficha_atributos")
	main._ficha._abas.current_tab = 1
	main._ficha.selecionar("tiro_de_pederneira")
	await wait(0.3)
	await shot("10_ficha_habilidades")
	main._ficha.close()
	await wait(0.3)
	# F9 ate o nivel 10: abre a linha e a tecla T
	while int(P.data.nivel) < 10:
		await key(KEY_F9)
		await wait(0.05)
	var linha_ok: bool = P.escolher_linha("pistoleiro")
	gastar_pontos()
	var rolou: bool = P.grau("tiro_de_rolamento") > 0 and P.equipar("esquiva", "tiro_de_rolamento")
	var usou: bool = p.usar_habilidade(P.habilidade_no_slot("esquiva"), Vector2.RIGHT, Vector2.RIGHT, p.global_position + Vector2(200, 0))
	print("nivel 10: linha ", linha_ok, " rolamento no espaco ", rolou, " usou ", usou, " T aberto ", P.slot_aberto("hab_4"), " barra ", P.data.barra)
	await wait(0.4)
	await shot("11_hud_nivel_10")
	main.abrir_ficha(1)
	main._ficha.selecionar("tiro_de_rolamento")
	await wait(0.3)
	await shot("12_arvore_nivel_10")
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
	var vida_ok: bool = p.hp <= hp0 and p.hp >= hp0 - 6
	P.desequipar("hab_1")
	await key(KEY_F9)
	await wait(0.1)
	var tecla_ok: bool = P.data.barra.hab_1 == ""
	# save e load da ficha (o autosave grava a cada mudanca)
	await process_frame
	var antes_save: Dictionary = P.data.duplicate(true)
	var carregou: bool = P.load_save()
	var save_ok: bool = carregou and JSON.stringify(P.data) == JSON.stringify(antes_save)
	if not save_ok:
		print("  save diferente:\n  ", JSON.stringify(antes_save), "\n  ", JSON.stringify(P.data))
	print("regras: nome ", nome_ok, " vida ", vida_ok, " (hp ", p.hp, ") tecla vazia ", tecla_ok, " save ", save_ok)
	var erros: Array = P.erros_de_dados()
	for e in erros:
		print("  erro de dados: ", e)
	if P.data.criado and nivel_demo >= 5 and erros.is_empty() and linha_ok and rolou and usou and nome_ok and vida_ok and tecla_ok and save_ok:
		print("ficha ok: nivel da demo ", nivel_demo)
	else:
		print("ficha FALHOU: criado ", P.data.criado, " nivel ", nivel_demo, " erros ", erros.size())
