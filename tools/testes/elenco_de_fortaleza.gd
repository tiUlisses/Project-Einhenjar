extends Node
## Verifica no jogo as aparências do prólogo, as projeções da fauna e os interlocutores.
## Execute em perfil Einhenhar-QA- vazio. Um argumento após -- define a pasta das capturas.

const JOGO := preload("res://scenes/main.tscn")
var verificacoes := 0
var falhas: Array[String] = []
var saida: String
var jogo: Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_rodar")

func _checar(condicao: bool, descricao: String) -> void:
	verificacoes += 1
	if not condicao:
		falhas.append(descricao)
		push_error(descricao)

func _quadros(qtd: int) -> void:
	for i in qtd:
		await get_tree().process_frame

func _capturar(nome: String) -> void:
	await _quadros(5)
	await RenderingServer.frame_post_draw
	var foto := get_viewport().get_texture().get_image()
	_checar(not foto.is_empty() and foto.save_png(saida.path_join(nome + ".png")) == OK, "Captura " + nome)

func _focar(ponto: Vector2) -> void:
	jogo.player.global_position = ponto
	jogo.camera.position_smoothing_enabled = false
	jogo.camera.reset_smoothing()
	jogo.camera.force_update_scroll()

func _fases_da_ave(ave: Fauna) -> int:
	var fases := {}
	var tempo := 0.0
	while tempo < 1.0:
		await get_tree().process_frame
		tempo += get_process_delta_time()
		fases[ave.sprite.frame % 8] = true
	return fases.size()

func _verificar_invocacoes() -> void:
	var lata := preload("res://scripts/combat/kits/atirador_carcara.gd").new()
	var ave := preload("res://scripts/combat/kits/arqueiro_bicho.gd").new()
	ave.voa = true
	ave.altura_voo = 30
	var cao := preload("res://scripts/combat/kits/arqueiro_bicho.gd").new()
	var isca := preload("res://scripts/combat/kits/arqueiro_chocalho.gd").new()
	for par: Array in [[lata, "carcara_de_lata"], [ave, "carcara_mateiro"], [cao, "cao_de_caca"], [isca, "chocalho_de_isca"], [AlvoTreino.new(), "alvo_treino"]]:
		var ator: Actor = par[0]
		if ator is Invocacao:
			ator.dono = jogo.player
		jogo.world.add_child(ator)
		ator.set_physics_process(false)
		ator.position = jogo.player.position + Vector2(100, 20)
		await _quadros(2)
		_checar(ator.anime != null and ator.anime.folha == par[1] and ator.anime.tem_pose("acao") and ator.anime.tem_pose("queda"), "Atlas e poses de " + par[1])
		if jogo.porto != null:
			_checar(jogo.porto.elenco.has(ator), "Projeção 3D de " + par[1])
			if jogo.porto.elenco.has(ator) and ator is Invocacao and ator.voa:
				var planos: Array = jogo.porto.elenco[ator]
				_checar(planos[3].position.x != 0 or planos[3].position.z != 0, "Sombra sob a ave, separada da figura: " + par[1])
		ator.queue_free()
	var manada := preload("res://scripts/combat/kits/arqueiro_boiada.gd").new()
	jogo.world.add_child(manada)
	manada.set_physics_process(false)
	_checar(manada.figuras_da_manada().size() == 7, "Sete bois separados na manada")
	for boi in manada.figuras_da_manada():
		_checar(boi.sprite_exibido().folha == "boi_manada", "Pintura própria do boi")
		if jogo.porto:
			_checar(jogo.porto.elenco.has(boi), "Sombra de cada boi no cais")
	manada.queue_free()

func _verificar_variantes() -> void:
	var original: String = Personagem.data.classe
	var numero := 20
	for chave: String in jogo._npcs_db:
		if not "@" in chave:
			continue
		var id := chave.get_slice("@", 0)
		Personagem.data.classe = chave.get_slice("@", 1)
		var pessoa: Npc = jogo.spawn_npc(id, jogo.player.position + Vector2(100, 30), numero)
		numero += 1
		_checar(pessoa.anime != null and pessoa.anime.tem_pose("andar"), "Variante da escola em anime: " + chave)
		if pessoa.anime and jogo._npcs_db[chave].has("retrato"):
			var variante: Dictionary = jogo._npcs_db[chave]
			var esperada := String(variante.get("folha", chave.replace("@", "_")))
			_checar(pessoa.anime.folha == esperada, "Atlas da variante: " + chave)
			_rosto(pessoa.display_name, String(variante.retrato).get_file().get_basename())
		pessoa.queue_free()
	Personagem.data.classe = original
	var visao := Pista.new()
	visao.folha = "cobrador"
	visao.so_vista = true
	jogo.world.add_child(visao)
	_checar(not visao.visible, "O fraque do Passeio aparece ao aguçar a Vista")
	visao.set_vista(true)
	_checar(visao.visible and visao._sprite.folha == "cobrador" and visao._sprite.tem_pose("guarda"), "A visão usa o Cobrador dos combates")
	visao.queue_free()

func _rosto(quem: String, esperado: String, fala := "") -> void:
	jogo.dialogue._show_line({"quem": quem, "texto": fala})
	var imagem: Texture2D = jogo.dialogue._retrato.texture
	if esperado.is_empty():
		_checar(imagem == null and not jogo.dialogue._retrato.visible, "Sem retrato para " + quem)
	else:
		_checar(imagem != null and imagem.resource_path.get_file() == esperado + ".png" and jogo.dialogue._retrato.visible, "Retrato de " + quem)

func _rodar() -> void:
	if not OS.get_user_data_dir().get_file().begins_with("Einhenhar-QA-"):
		push_error("Requer perfil de teste isolado.")
		get_tree().quit(2)
		return
	for arquivo: String in DirAccess.get_files_at("user://"):
		if arquivo.ends_with(".json"):
			push_error("Este perfil de QA já contém uma campanha. Selecione uma pasta de teste vazia.")
			get_tree().quit(2)
			return
	var argumentos := OS.get_cmdline_user_args()
	saida = argumentos[0] if not argumentos.is_empty() else OS.get_cache_dir().path_join("Einhenhar-elenco-de-Fortaleza")
	if DirAccess.make_dir_recursive_absolute(saida) != OK:
		push_error("Não foi possível preparar a pasta das capturas: " + saida)
		get_tree().quit(2)
		return
	jogo = JOGO.instantiate()
	add_child(jogo)
	await _quadros(4)
	_checar(is_instance_valid(jogo._criacao), "Criador visível no início")
	await _capturar("01-criacao")
	var cr = jogo._criacao
	cr.selecionar_classe("espadachim")
	cr._testar_greve()
	await _quadros(6)
	_checar(jogo.mapa_atual == "porto" and WorldState.ensaio, "Greve temporária pela criação")
	var especies: Array[String] = []
	for objeto in jogo.world.get_children():
		if is_instance_valid(objeto) and objeto is Fauna:
			var folha: Sprite2D = objeto.sprite.sprite_unico()
			especies.append(objeto.especie)
			_checar(folha != null and folha.texture != null and folha.hframes == 8 and folha.vframes == 8, "Folha da fauna " + objeto.especie)
			_checar(jogo.porto.elenco.has(objeto) and jogo.porto.elenco[objeto][1].texture == folha.texture, "Projeção no cais de " + objeto.especie)
			_checar(folha.texture.resource_path.get_file() == objeto.especie + ".png", "Espécie correta " + objeto.especie)
			_focar(objeto.position + Vector2(28, 30))
			await _capturar("02-porto-" + objeto.especie)
			if objeto.especie == "carcara":
				var fases: int = await _fases_da_ave(objeto)
				_checar(fases == 4, "Quatro posições de asa no voo")
	especies.sort()
	_checar(especies == ["bode", "cachorro", "carcara"], "Três espécies no cais")
	for especie in especies:
		var look := WorldState.aparencia()
		look.mascote = especie
		WorldState.set_aparencia(look)
		await _quadros(3)
		var pet: Fauna = jogo._pet
		_checar(is_instance_valid(pet) and pet.especie == especie and pet.modo == "mascote" and jogo.porto.elenco.has(pet), "Mascote projetado " + especie)
		if especie == "carcara" and is_instance_valid(pet):
			var fases: int = await _fases_da_ave(pet)
			_checar(fases == 4 and pet.sprite.position.y < 0, "Mascote carcará voa na altura da ave")
	await _verificar_invocacoes()
	for npc in jogo._npcs.values():
		_checar(npc.anime != null and jogo.porto.elenco.has(npc), "Morador compacto projetado " + npc.interact_id)
	jogo.queue_free()
	await _quadros(4)
	jogo = JOGO.instantiate()
	add_child(jogo)
	await _quadros(3)
	cr = jogo._criacao
	cr.selecionar_classe("atirador")
	cr.definir_inicio("prologo")
	cr._nome.text = "Damião"
	cr.confirmar()
	await _quadros(6)
	_checar(jogo.mapa_atual == "escola" and not WorldState.ensaio, "Escola pela criação da campanha")
	jogo.missoes.set_process(false)
	for passo in 12:
		if not jogo.dialogue.active:
			break
		jogo.dialogue._advanced.emit()
		await _quadros(2)
	_focar(jogo.npcs_mapa.hipolito.position + Vector2(35, 38))
	await _capturar("03-escola")
	var fala: Dictionary = jogo.dialogue.db.escola_hipolito_aula.linhas[0]
	jogo.dialogue._panel.show()
	_rosto(fala.quem, "hipolito", fala.texto)
	await _quadros(65)
	await _capturar("04-dialogo-escola")
	var com_retrato := ["hipolito", "damiana", "querino", "venancio", "olimpia", "inspetor", "nicolau", "henriqueta", "menino", "moradora", "higino", "jornaleiro", "feirante", "aluno_pouso", "aluno_seminario", "diogenes"]
	for id: String in jogo._npcs_db:
		if not id.begins_with("_") and not "@" in id:
			_rosto(jogo._npcs_db[id].nome, id if id in com_retrato else "")
	_rosto("", "")
	Personagem.data.nome = "Damiana Rabelo"
	jogo.dialogue._show_line({"quem": "{nome}", "texto": "Eu."})
	_checar(jogo.dialogue._retrato.texture == jogo.player.retrato and jogo.player.retrato != null, "O jogador homônimo usa seu próprio retrato")
	jogo.dialogue._panel.hide()
	jogo.carregar_mapa("centro", "mercado", false)
	await _quadros(4)
	_focar(jogo.posicao_do_ponto("higino") + Vector2(38, 28))
	await _capturar("05-mercado")
	WorldState.set_quest_stage("fortaleza_prologo_prova", 0)
	jogo.carregar_mapa("passeio", "roda", false)
	await _quadros(4)
	var publico := 0
	var lugares_do_publico := {}
	for pessoa in jogo.world.get_children():
		if pessoa is Npc and pessoa.interact_id == "povo":
			publico += 1
			lugares_do_publico[pessoa.position] = true
	for ponto: Vector2 in jogo.level.pontos("povo"):
		_checar(lugares_do_publico.has(ponto), "Espectador no marcador " + str(ponto))
	_checar(publico == jogo.level.pontos("povo").size() and publico > 1, "Multidão nos %d pontos do Passeio" % publico)
	_focar(jogo.posicao_do_ponto("procurador") + Vector2(48, 35))
	await _capturar("06-passeio")
	var quantidade := 0
	for id: String in jogo._npcs_db:
		if id.begins_with("_") or "@" in id:
			continue
		var pessoa = jogo.spawn_npc(id, jogo.player.global_position + Vector2(80, -30))
		var folha: Sprite2D = pessoa.sprite_exibido()
		_checar(pessoa.anime != null and folha.texture.resource_path == "res://assets/visuais/%s.png" % id, "Atlas próprio de " + id)
		_checar(folha.hframes == 10 and folha.vframes == 8 and folha.offset == Vector2(-64, -107), "Pivô e animação de " + id)
		quantidade += 1
	await _verificar_invocacoes()
	_verificar_variantes()
	print("Elenco nos cenários: %d civis do prólogo, %d espécies, %d espectadores no Passeio; %d verificações, %d falhas" % [quantidade, especies.size(), publico, verificacoes, falhas.size()])
	get_tree().quit(0 if falhas.is_empty() else 1)
