extends Node
## Executar em uma cópia de QA, com application/config/custom_user_dir_name
## começando por "Einhenhar-QA-". Os arquivos pessoais ficam fora desta execução.
const JOGO := preload("res://scenes/main.tscn")
var falhas := PackedStringArray()
var verificacoes := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_conferir")

func _testar(condicao: bool, nome: String) -> void:
	verificacoes += 1
	if not condicao:
		falhas.append(nome)
		push_error(nome)

## Passa os baloes (escolhendo a primeira opcao) ate a conversa e o fade acabarem.
func _passar_conversas(jogo) -> void:
	for i in 600:
		var d = jogo.dialogue
		if not d.active and not jogo._fade.visible:
			return
		if d.active:
			if d._choices.get_child_count() > 0:
				d._choices.get_child(0).pressed.emit()
			else:
				d._typing = false
				d._advanced.emit()
		await get_tree().process_frame

func _conferir() -> void:
	# Aceita apenas uma pasta separada de teste que ainda não contém campanhas.
	# A própria seleção de classe lê o disco. Faça a conferência antes de instanciá-la.
	if not OS.get_user_data_dir().get_file().begins_with("Einhenhar-QA-"):
		push_error("Use um diretório de dados exclusivo cujo nome comece por Einhenhar-QA-.")
		get_tree().quit(2)
		return
	for arquivo in DirAccess.get_files_at("user://"):
		if arquivo.ends_with(".json"):
			push_error("Esta pasta de QA já possui dados. Use outra pasta vazia.")
			get_tree().quit(2)
			return
	var jogo = JOGO.instantiate()
	add_child(jogo)
	await get_tree().process_frame
	var criacao = jogo._criacao
	_testar(criacao != null, "Abrir criação")
	if criacao == null:
		get_tree().quit(1)
		return
	_testar(criacao._abas.get_tab_count() == 5, "Cinco abas da criação (personagem, classe, origem, aparência e atributos)")
	for classe: String in Personagem.ORDEM_CLASSES:
		criacao.selecionar_classe(classe)
		_testar(not criacao._percurso.is_item_disabled(0), "Prólogo da escola de " + classe)
		_testar(criacao.ficha.tratamento == Personagem.classe(classe).get("tratamento_inicial", "ele"), "Tratamento inicial de " + classe)
		_testar(criacao._modelo.corpo.folha.begins_with(classe + "_c") and criacao._previa_cosmeticos.corpo.folha == criacao._modelo.corpo.folha, "Prévia de " + classe)
		_testar(criacao._cabelo.item_count == 2 and criacao._roupa.item_count == 2, "Figurino de " + classe)
		_testar(criacao._pose.item_count == (11 if classe == "capoeirista" else 7), "Movimentos próprios de " + classe)
	var topos: Array = criacao._editor.itens("topo").map(func(item): return item.id)
	_testar(topos == ["", "chapeu_palha", "flor"] and not criacao._editor._rows.has("costas"), "Criação oferece as duas opções de chapelaria e mantém o traje da classe")
	criacao._editor.set_look({})
	criacao._editor.ciclar("topo", -1)
	_testar(criacao._modelo.visual.partes().any(func(parte): return parte.item == "flor") and criacao._previa_cosmeticos.visual.partes().any(func(parte): return parte.item == "flor"), "A flor escolhida aparece nas duas prévias da criação")
	_provar_previa_da_ginga(criacao)
	criacao.selecionar_classe("mago")
	_testar(criacao._pose.get_selected_metadata() == "repouso" and not criacao._com_arma.button_pressed and criacao._modelo.corpo.folha.begins_with("mago_c"), "Sair de uma ginga devolve o novo personagem ao repouso")
	criacao._escolher_origem("de_fora")
	_testar(criacao._casa_box.visible, "Origem de fora oferece Casa")
	criacao._escolher_origem("vaqueiro")
	var sugeridos: Dictionary = criacao.ficha.atributos.duplicate()
	var atributo := ""
	for id: String in Personagem.ATRIBUTOS:
		if int(sugeridos[id]) > int(Personagem.prog.criacao.minimo):
			atributo = id
			break
	_testar(not atributo.is_empty(), "Há pontos distribuídos")
	if not atributo.is_empty():
		criacao._mudar_atributo(atributo, -1)
		_testar(criacao._gastos() + 1 == Personagem.pontos_criacao(), "Distribuir atributos")
		criacao._mudar_atributo(atributo, 1)
	criacao._nome.text = "Luzia"
	criacao.confirmar()
	await get_tree().process_frame
	# a campanha nova abre o prologo com a fala de abertura: passa a conversa
	await _passar_conversas(jogo)
	_testar(Personagem.data.nome == "Luzia" and Personagem.data.origem == "vaqueiro", "Persistir identidade e origem")
	_testar(jogo.player.classe_id == "mago" and jogo.mapa_atual == "escola" and jogo.hud.visible, "Começar o prólogo da escola com Mago")
	_testar(not WorldState.ensaio, "Abrir campanha persistente")
	jogo.open_wardrobe()
	await get_tree().process_frame
	var armario = jogo._wardrobe
	_testar(is_instance_valid(armario), "Abrir guarda-roupa C")
	if is_instance_valid(armario):
		_testar(armario._editor.itens("topo").map(func(item): return item.id) == ["", "chapeu_palha", "flor"] and not armario._editor._rows.has("costas"), "Guarda-roupa oferece os mesmos adornos da criação")
		WorldState.set_aparencia({"topo": "cartola", "costas": "capa_mago", "mascote": "cachorro"})
		_testar(jogo.player.sprite_exibido() == jogo.player.anime and WorldState.aparencia().get("mascote") == "cachorro", "Aparência legada preserva o corpo e o mascote")
		var antigo := {"visual": "camadas", "topo": "chapeu_palha", "mascote": "cachorro"}
		WorldState.set_aparencia(antigo)
		_testar(not WorldState.aparencia().has("visual"), "A aparência persistida conserva o corpo anime")
		_testar(jogo.player.anime != null and jogo.player.equipamento_visual.ativo(), "Cosmético vestido no ator anime")
		armario._cabelo.select(1)
		armario._cabelo.item_selected.emit(1)
		_testar(jogo.player.cabelo == 1 and armario._preview.corpo.folha.begins_with("mago_c1"), "Guarda-roupa e mapa usam o cabelo do Mago")
		armario.close()
		await get_tree().process_frame
	for aba in [0, 1]:
		jogo.abrir_ficha(aba)
		await get_tree().process_frame
		var janela = jogo._ficha
		_testar(is_instance_valid(janela), "Abrir a ficha, aba %d" % aba)
		if is_instance_valid(janela):
			_testar(janela._abas.current_tab == aba, "Exibir a aba pedida")
			janela.close()
			await get_tree().process_frame
	Personagem.ganhar_xp(120, "Teste da ficha")
	await get_tree().process_frame
	WorldState.save()
	var salvo := WorldState.dados_da_classe("mago").duplicate(true)
	_testar(int(salvo.get("ficha", {}).get("nivel", 0)) >= 2, "Nível e XP no slot do Mago")
	jogo.queue_free()
	await get_tree().process_frame
	jogo = JOGO.instantiate()
	add_child(jogo)
	await get_tree().process_frame
	criacao = jogo._criacao
	criacao.selecionar_classe("mago")
	_testar(criacao._iniciar.text == "Continuar campanha" and not criacao._percurso.visible, "Retomar a campanha pelo criador")
	criacao._escolher_origem("jangadeiro")
	criacao._pedir_entrada(true)
	await get_tree().process_frame
	_testar(WorldState.ensaio and Personagem.data.origem == "jangadeiro", "Ensaiar com outra origem")
	# Na arvore, o nivel 1 traz o basico, a mecanica e uma ativa (Q); as outras abrem com o nivel.
	var tecnica := Personagem.habilidade_no_slot("hab_1")
	_testar(not tecnica.is_empty() and Personagem.habilidade(tecnica).get("implementada", false), "Técnica do ensaio hab_1")
	Personagem.ganhar_xp(200, "Teste temporário")
	await get_tree().process_frame
	_testar(WorldState.dados_da_classe("mago") == salvo, "Ensaio preserva a campanha anterior")
	# Save da demo antiga, so com a greve: continua no cais, com o prologo fechado pelos padroes
	jogo.queue_free()
	await get_tree().process_frame
	_testar(WorldState.abrir_personagem("arqueiro", {"nome": "Ana", "origem": "jangadeiro"}, false) == OK, "Campanha antiga do Arqueiro")
	WorldState.set_quest_stage("terra_da_luz_greve_do_porto", 1)
	WorldState.data.aparencia = {"visual": "camadas", "corpo": "mago", "cabeca": "cavaleiro", "mascote": "bode", "topo": "chapeu_palha"}
	WorldState.save()
	var migrado := WorldState.dados_da_classe("arqueiro")
	_testar(not migrado.aparencia.has("visual") and migrado.aparencia.mascote == "bode" and int(migrado.personagem.cabelo) == 1 and int(migrado.personagem.roupa) == 1, "Migrar o conjunto antigo preserva acessórios, variante e mascote")
	jogo = JOGO.instantiate()
	add_child(jogo)
	await get_tree().process_frame
	criacao = jogo._criacao
	criacao.selecionar_classe("arqueiro")
	criacao._pedir_entrada(false)
	for i in 30:
		await get_tree().process_frame
	var primeira: String = jogo.missoes.cadeia[0]
	_testar(jogo.mapa_atual == "porto" and jogo.missoes.quest_id == jogo.missoes.GREVE \
		and WorldState.data.quests.get(primeira, {}).get("concluida", false), "Save só com a greve segue no cais")
	print("Criação e ficha: %d verificações, %d falhas" % [verificacoes, falhas.size()])
	get_tree().quit(0 if falhas.is_empty() else 1)

func _provar_previa_da_ginga(criacao: CriacaoPersonagem) -> void:
	criacao.selecionar_classe("capoeirista")
	for armado: bool in [false, true]:
		criacao._com_arma.button_pressed = armado
		for i in range(7, criacao._pose.item_count):
			criacao._pose.select(i)
			criacao._pose.item_selected.emit(i)
			var pose := String(criacao._pose.get_item_metadata(i))
			var inicio: int = AnimeSprite.PASSOS_GINGA[pose].x
			var corpo := criacao._modelo.corpo
			_testar(corpo.pose == pose and corpo.folha.ends_with("_ginga_equipado" if armado else "_ginga_livre"), "Prévia do cais para " + pose)
			_testar(criacao._com_arma.button_pressed == armado, "Trocar de passo preserva o estado da navalha")
			_testar(not criacao._previa_cosmeticos.corpo.folha.contains("_ginga"), "A aba Aparência mantém a caminhada comum")
			criacao._girar(1)
			criacao._process(0.23)
			_testar(corpo.frame_coords == Vector2i(inicio + 2, criacao._direcao), "Dois quadros de " + pose + " na vista escolhida")
