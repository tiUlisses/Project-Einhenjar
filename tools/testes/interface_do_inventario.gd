extends Node
## Prova de integração da escola, HUD, bolsa e catálogo no jogo real.
## Use uma pasta de dados vazia com prefixo Einhenhar-QA-. Uma pasta após -- recebe as capturas.
const EQUIPAMENTO := preload("res://scripts/actors/visual_equipamento.gd")
const CENA := preload("res://scenes/main.tscn")
const ICONES := preload("res://scripts/ui/icones_itens.gd")

var verificacoes := 0
var falhas := PackedStringArray()
var pasta := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()

func conferir(ok: bool, rotulo: String) -> void:
	verificacoes += 1
	if not ok:
		falhas.append(rotulo)
		push_error(rotulo)

func quadros(quantidade := 3) -> void:
	for i in quantidade:
		await get_tree().process_frame

func capturar(nome: String, tamanho_esperado := Vector2i.ZERO) -> void:
	if pasta.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	conferir(img != null and not img.is_empty() and img.save_png(pasta.path_join(nome + ".png")) == OK, "Captura " + nome)
	if tamanho_esperado != Vector2i.ZERO and img != null:
		conferir(img.get_size() == tamanho_esperado, "Resolução de " + nome)

func passar_abertura(jogo) -> void:
	for quadro in 640:
		var conversa = jogo.dialogue
		if jogo._started and not conversa.active and not jogo._fade.visible:
			return
		if conversa.active:
			if conversa._choices.get_child_count() > 0:
				conversa._choices.get_child(0).pressed.emit()
			else:
				conversa._typing = false
				conversa._advanced.emit()
		await get_tree().process_frame

func apertar_inventario() -> void:
	var evento := InputEventKey.new()
	evento.keycode = KEY_I
	evento.physical_keycode = KEY_I
	evento.pressed = true
	get_viewport().push_input(evento, true)
	evento = evento.duplicate() as InputEventKey
	evento.pressed = false
	get_viewport().push_input(evento, true)

func conferir_classe(classe: String, ids: Array) -> void:
	var jogo = CENA.instantiate()
	add_child(jogo)
	await quadros()
	var criacao = jogo._criacao
	criacao.selecionar_classe(classe)
	criacao.definir_inicio("prologo")
	conferir(not criacao._percurso.is_item_disabled(0), "Prólogo disponível para " + classe)
	if classe == "atirador":
		await capturar("criacao")
	criacao._nome.text = "Teste " + classe.capitalize()
	criacao._iniciar.pressed.emit()
	await quadros(8)
	await passar_abertura(jogo)
	var escola := Contexto.escola()
	conferir(jogo._started and jogo.mapa_atual == "escola" and jogo.player.classe_id == classe, "Começar como " + classe)
	conferir(jogo.npcs_mapa.has(escola.npc_mestre) and jogo.npcs_mapa[escola.npc_mestre].display_name == escola.mestre, "Mestre de " + classe)
	conferir(jogo.hud.visible and jogo.player.retrato != null, "HUD e retrato de " + classe)
	conferir(not Personagem.habilidade_no_slot("hab_1").is_empty(), "Técnica inicial de " + classe)
	conferir(Inventario.item_no_atalho("item_1") == "garrafada" and Inventario.quantidade("garrafada") > 0, "Consumível inicial de " + classe)
	await capturar(classe + "-hud")
	apertar_inventario()
	await quadros()
	var ficha = jogo._ficha
	conferir(is_instance_valid(ficha) and ficha._abas.current_tab == FichaPersonagem.ABA_INVENTARIO, "Abrir inventário com I para " + classe)
	if is_instance_valid(ficha):
		var bolsa = ficha._bolsa
		bolsa._selecionar_pilha("garrafada")
		await quadros()
		conferir("Garrafada" in bolsa._titulo_detalhe.text, "Cartão do consumível de " + classe)
		await capturar(classe + "-mochila")
		if classe == "atirador":
			var hp_anterior: int = jogo.player.hp
			var recargas_anteriores := Inventario.recargas.duplicate(true)
			jogo.player.hp = 1
			Inventario.recargas[Inventario._grupo_recarga("garrafada")] = [0.15, 0.15]
			bolsa.atualizar()
			var usar: Button = bolsa._botao_uso
			conferir(usar.disabled, "A Garrafada respeita a recarga na ficha")
			# No cooperativo o mundo segue rodando enquanto a ficha está aberta.
			get_tree().paused = false
			await get_tree().create_timer(0.65).timeout
			conferir(not usar.disabled and usar == bolsa._botao_uso, "Fim da recarga reativa Usar sem reconstruir a interface")
			get_tree().paused = true
			jogo.player.hp = hp_anterior
			Inventario.recargas = recargas_anteriores
		var posse_antes := Inventario.pecas().duplicate(true)
		var pilhas_antes := Inventario.pilhas().duplicate(true)
		var equipados_antes := Inventario.equipados().duplicate(true)
		bolsa.definir_catalogo(true)
		await quadros()
		if classe == "atirador":
			for termo: String in ["POLVORA", "Pólvora"]:
				bolsa._busca.text = termo
				bolsa._busca.text_changed.emit(termo)
				await quadros()
				conferir(bolsa._itens_visiveis.has("consulta:polvora_fina"), "Busca por " + termo)
			bolsa._busca.clear()
			bolsa._busca.text_changed.emit("")
			await quadros()
		conferir(Catalogo.ids_consulta().size() == ids.size(), "Contagem do catálogo para " + classe)
		for id: String in ids:
			var info := Catalogo.info_consulta(id)
			var nome := String(info.get("nome", "")).strip_edges()
			var descricao := String(info.get("desc", "")).strip_edges()
			conferir(not nome.is_empty() and not descricao.is_empty(), "Texto de " + id + " para " + classe)
			var icone := ICONES.textura(id)
			conferir(icone != null and icone.get_width() > 0 and icone.get_height() > 0, "Ícone de " + id + " para " + classe)
		var exemplo := "broquel_da_academia"
		bolsa._filtrar("equipamento")
		bolsa._selecionar_catalogo(exemplo)
		await quadros()
		var peca := Catalogo.info_consulta(exemplo)
		conferir(bolsa.sel_id == exemplo and peca.nome in bolsa._titulo_detalhe.text and peca.desc in bolsa._cartao.get_parsed_text(), "Cartão do catálogo de " + classe)
		conferir(bolsa._acoes.get_child_count() == 0, "O catálogo não oferece ações sobre a peça")
		await capturar(classe + "-catalogo")
		for id_discreto: String in ["camisa_de_algodao_cru", "capa_de_oleado", "alpercatas_de_romeiro", "chapeu_de_couro_de_vaqueiro"]:
			bolsa._selecionar_catalogo(id_discreto)
			await quadros()
			conferir(not bolsa.previa_do_catalogo.visible and Catalogo.item(id_discreto).nome in bolsa._titulo_detalhe.text, "Ficha sem prova visual para " + id_discreto)
		for id_prova: String in ["oculos_de_fundicao", "lenco_contra_fuligem", "chapeu_de_palha_de_carnauba"]:
			bolsa._selecionar_catalogo(id_prova)
			await quadros()
			var provador = bolsa.previa_do_catalogo
			var slot_prova := String(Catalogo.item(id_prova).slot)
			conferir(provador.visible and provador.visual.itens.get(slot_prova) == id_prova, "Amostra do catálogo %s em %s" % [id_prova, classe])
			var frente: int = provador.corpo.facing
			bolsa._girar_provador(1)
			conferir(provador.corpo.facing == (frente + 1) % 8, "Giro de " + id_prova)
		await capturar(classe + "-provador")
		bolsa._selecionar_catalogo("garapa")
		await quadros()
		conferir(not bolsa.previa_do_catalogo.visible, "Consumível encerra a prova de " + classe)
		conferir(Inventario.pilhas() == pilhas_antes and Inventario.pecas() == posse_antes and Inventario.equipados() == equipados_antes, "A consulta preserva a posse de " + classe)
		apertar_inventario()
		await quadros()
		conferir(not get_tree().paused and jogo._ficha == null, "Voltar à escola de " + classe)
		jogo.hud._bolsa.pressed.emit()
		await quadros()
		conferir(is_instance_valid(jogo._ficha) and jogo._ficha._abas.current_tab == FichaPersonagem.ABA_INVENTARIO, "Botão da HUD de " + classe)
		if is_instance_valid(jogo._ficha):
			jogo._ficha.close()
			await quadros()
	jogo.queue_free()
	await quadros()

func pixels_do_chapeu(jogador: Player) -> int:
	await RenderingServer.frame_post_draw
	var corpo := jogador.anime
	var figura := jogador.sprite_exibido().texture.get_image()
	var tamanho := Vector2i(corpo.texture.get_size()) / Vector2i(corpo.hframes, corpo.vframes)
	var basico := corpo.texture.get_image().get_region(Rect2i(corpo.frame_coords * tamanho, tamanho))
	var mudaram := 0
	for y in range(tamanho.y / 2):
		for x in tamanho.x:
			var p := Vector2i(x, y)
			var a := basico.get_pixelv(p)
			var b := figura.get_pixelv(p + Vector2i(EQUIPAMENTO.MARGEM))
			if absf(a.a - b.a) > 0.2 or (a.a > 0.5 and b.a > 0.5 and Vector3(a.r-b.r, a.g-b.g, a.b-b.b).length() > 0.2):
				mudaram += 1
	return mudaram

func capturar_hud_no_cais(jogo) -> void:
	if pasta.is_empty():
		return
	var janela := get_window()
	var tamanho_anterior := janela.size
	var posicao_anterior := janela.position
	var pausa_anterior := get_tree().paused
	var jogador: Player = jogo.player
	var cds_anteriores := jogador.cds.duplicate(true)
	var vida_anterior := jogador.hp
	var habilidade := Personagem.habilidade_no_slot("hab_1")
	jogador.hp = maxi(1, roundi(jogador.max_hp * 0.65))
	conferir(jogador._ready_cd(habilidade), "A técnica equipada entra em recarga na HUD do cais")
	get_tree().paused = true
	jogo.hud._canvas.queue_redraw()
	for tamanho: Vector2i in [Vector2i(1280, 720), Vector2i(960, 540)]:
		janela.size = tamanho
		await quadros(4)
		var canvas: Control = jogo.hud._canvas
		conferir(canvas.get_global_rect().encloses(jogo.hud._bolsa.get_global_rect()), "Bolsa dentro da HUD em %s" % tamanho)
		await capturar("cais-hud-%dx%d" % [tamanho.x, tamanho.y], tamanho)
	janela.size = tamanho_anterior
	janela.position = posicao_anterior
	jogador.hp = vida_anterior
	jogador.cds = cds_anteriores
	get_tree().paused = pausa_anterior
	jogo.hud._canvas.queue_redraw()
	await quadros()

func conferir_ensaio(classe: String) -> void:
	var salvo := WorldState.dados_da_classe(classe).duplicate(true)
	var jogo = CENA.instantiate()
	add_child(jogo)
	await quadros()
	jogo._criacao.selecionar_classe(classe)
	jogo._criacao._greve.pressed.emit()
	await quadros(8)
	await passar_abertura(jogo)
	var kit: Dictionary = Catalogo.regras().ensaio_greve
	var arma: String = kit.arma_por_classe[classe]
	conferir(Personagem.data.nivel == int(kit.nivel), "O ensaio começa no nível previsto para as roupas")
	conferir(WorldState.ensaio and jogo.mapa_atual == "porto" and Inventario.quantidade(arma) == 1, "Ensaio do cais e arma de " + classe)
	for id: String in kit.itens:
		conferir(Inventario.quantidade(id) >= int(kit.itens[id]), "Amostra de " + id + " para " + classe)
	jogo.hud._bolsa.pressed.emit()
	await quadros()
	conferir(is_instance_valid(jogo._ficha), "Abrir a mochila da greve pela HUD")
	if is_instance_valid(jogo._ficha):
		var bolsa = jogo._ficha._bolsa
		var cordel := "cordel_afogado_sem_sombra_feira"
		for peca in Inventario.pecas():
			if peca.id == arma:
				bolsa._vestir(peca.uid)
				conferir(Inventario.no_slot("arma").get("id", "") == arma, "Vestir a arma de demonstração")
			if peca.id in ["camisa_de_algodao_cru", "capa_de_oleado", "alpercatas_de_romeiro"]:
				bolsa._vestir(peca.uid)
				var slot := String(Catalogo.item(peca.id).slot)
				conferir(Inventario.no_slot(slot).get("uid", 0) == peca.uid, "Vestir %s no ensaio de %s" % [peca.id, classe])
			if peca.id == "chapeu_de_palha_de_carnauba":
				bolsa._selecionar_peca(peca.uid)
				bolsa._vestir(peca.uid)
				bolsa._refinar(peca.uid)
				conferir(int(peca.refino) == 1, "Refinar o chapéu de demonstração")
				bolsa._engastar(peca.uid, cordel)
				conferir(cordel in peca.encaixes and Inventario.quantidade(cordel) == 0, "Aplicar o cordel pelo inventário")
		await quadros()
		var visual = jogo.player.equipamento_visual
		var vestiu: bool = visual.partes().any(func(parte): return parte.slot == "chapeu" and parte.sprite.visible)
		conferir(vestiu and visual.ativo(), "O chapéu do teste é uma camada vestível")
		conferir(visual.partes().all(func(parte): return parte.slot in ["chapeu", "pescoco", "rosto"]), "Camisa, capa, calçados e arma preservam o figurino de " + classe)
		var previa = bolsa._figura.texture
		conferir(vestiu and previa is AtlasTexture and previa.atlas == jogo.player.sprite_exibido().texture, "Chapéu no boneco da ficha")
		await capturar(classe + "-equipamento")
		jogo._ficha.close()
		await quadros()
		conferir(vestiu and jogo.porto.elenco[jogo.player][1].texture == visual.tela().texture, "Chapéu projetado no cais 3D")
		for i in 2:
			var objeto := Pickup.new()
			objeto.item_id = "reis" if i == 0 else cordel
			objeto.position = jogo.player.position + Vector2(-58 + i * 110, 30)
			jogo.world.add_child(objeto)
			objeto.set_process(false)
			conferir(objeto.visible and ICONES.textura(objeto.item_id) != null, "Objeto visível no chão: " + objeto.item_id)
		await quadros()
		await capturar(classe + "-porto-com-chapeu")
		if classe == "capoeirista":
			await capturar_hud_no_cais(jogo)
		await jogo.carregar_mapa("escola", "", false)
		await quadros()
		conferir(vestiu and jogo.player.sprite_exibido() == visual.tela() and visual.tela().is_visible_in_tree(), "Chapéu no cenário 2D")
		await capturar(classe + "-escola-com-chapeu")
		if vestiu:
			var diferente := await pixels_do_chapeu(jogo.player)
			conferir(diferente > 20, "Pixels próprios do chapéu no corpo de " + classe)
		Inventario.desequipar("chapeu")
		await quadros()
		conferir(not visual.partes().any(func(parte): return parte.slot == "chapeu"), "Tirar o chapéu de " + classe)
	conferir(WorldState.dados_da_classe(classe) == salvo, "O ensaio conserva o progresso de " + classe)
	jogo.queue_free()
	await quadros()

func _rodar() -> void:
	if not OS.get_user_data_dir().get_file().begins_with("Einhenhar-QA-"):
		push_error("Use um perfil novo com prefixo Einhenhar-QA-.")
		get_tree().quit(2)
		return
	for arquivo in DirAccess.get_files_at("user://"):
		if arquivo.ends_with(".json"):
			push_error("O perfil de teste já tem campanhas. Use um perfil vazio.")
			get_tree().quit(2)
			return
	var argumentos := OS.get_cmdline_user_args()
	if not argumentos.is_empty():
		pasta = argumentos[0]
		if DirAccess.make_dir_recursive_absolute(pasta) != OK:
			push_error("Falha ao preparar as capturas.")
			get_tree().quit(2)
			return
	var esperados := {}
	for banco in [Catalogo.itens(), Items.DB, Contexto.itens()]:
		for chave: String in banco:
			if not chave.begins_with("_"):
				esperados[chave.get_slice("@", 0)] = true
	for id: String in Catalogo.ids_consulta():
		conferir(esperados.has(id), "ID de catálogo documentado " + id)
	for classe: String in Personagem.ORDEM_CLASSES:
		await conferir_classe(classe, esperados.keys())
		await conferir_ensaio(classe)
	print("Interface do inventário: %d classes, %d itens, %d verificações, %d falhas" % [Personagem.ORDEM_CLASSES.size(), esperados.size(), verificacoes, falhas.size()])
	get_tree().quit(0 if falhas.is_empty() else 1)
