class_name CriacaoPersonagem
extends CanvasLayer
## Seleção e figurino usam os mesmos atlas exibidos no porto.
signal entrar(classe: String, cabelo: int, roupa: int, nome: String, ensaio: bool, ficha: Dictionary)

const IconesItens = preload("res://scripts/ui/icones_itens.gd")
const Figurino = preload("res://scripts/ui/figurino.gd")
const DIRECOES := ["Leste", "Sudeste", "Sul", "Sudoeste", "Oeste", "Noroeste", "Norte", "Nordeste"]
const MOVIMENTOS := {
	"repouso": "Repouso", "andar": "Caminhada", "guarda": "Guarda", "acao": "Ação",
	"dano": "Receber dano", "queda": "Queda", "sentar": "Sentar"
}
const MOVIMENTOS_RODA := {
	"ginga_avancar": "Ginga · avançar", "ginga_recuar": "Ginga · recuar",
	"ginga_esquerda": "Ginga · à esquerda", "ginga_direita": "Ginga · à direita"
}
const FUNDO := Color("#132f34")
const CAIXA := Color("#204046")
const LINHA := Color("#5e7972")
const MARFIM := Color("#faebd1")
const SUAVE := Color("#d2d9c9")
const OURO := Color("#ebc082")

const NOMES := ["Benedito", "Conceição", "Damião", "Socorro", "Expedito", "Luzia", "Cícero", "Das Dores", "Raimunda", "Severino"]

var ficha := {}
var look := {}
var _abas := TabContainer.new()
var _btn_origens := {}
var _info_origem: RichTextLabel
var _info_classe: RichTextLabel
var _casa_box: HBoxContainer
var _casa_opt: OptionButton
var _tratamento := OptionButton.new()
var _attr_val := {}
var _attr_restam: Label
var _derivados: RichTextLabel
var _editor: EditorAparencia
const PreviaFigurino := preload("res://scripts/ui/previa_figurino.gd")
var _previa_cosmeticos: PreviaFigurino
var _catalogo := {}
var _tem_campanha := false
var _percurso := OptionButton.new()
var _rotulo_percurso: Label
var _modo_inicio := "prologo"

var classe_id := "atirador"
var cabelo_inicial := 0
var roupa_inicial := 0
var _direcao := 1
var _tempo := 0.0
var _modelo := PreviaFigurino.new()
var _botoes := {}
var _escola_inicial := Label.new()
var _arma_inicial := Label.new()
var _pecas_de_classe := {}
var _titulo := Label.new()
var _descricao := Label.new()
var _direcao_label := Label.new()
var _status := Label.new()
var _nome := LineEdit.new()
var _cabelo := OptionButton.new()
var _roupa := OptionButton.new()
var _pose := OptionButton.new()
var _com_arma := CheckButton.new()
var _iniciar := Button.new()
var _ensaio := Button.new()
var _greve := Button.new()

func montar(cabelo_legado: int, roupa_legada: int) -> void:
	cabelo_inicial = cabelo_legado
	roupa_inicial = roupa_legada
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	_catalogo = EditorAparencia.carregar_catalogo()

	var sombra := ColorRect.new()
	sombra.color = Color("#071b20b8")
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(sombra)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	var painel := PanelContainer.new()
	painel.name = "Criacao"
	painel.add_theme_stylebox_override("panel", _estilo(FUNDO, Color("#bd9d6e"), 24))
	centro.add_child(painel)
	var pagina := VBoxContainer.new()
	pagina.add_theme_constant_override("separation", 13)
	painel.add_child(pagina)
	var cabecalho := HBoxContainer.new()
	pagina.add_child(cabecalho)
	var titulo := _texto("Einhenhar Saga  /  Fortaleza, 1850", 15, OURO)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cabecalho.add_child(titulo)
	_rotulo_percurso = _texto("Início da campanha", 15, OURO)
	cabecalho.add_child(_rotulo_percurso)
	_percurso.name = "Percurso"
	_percurso.add_item("Prólogo de Fortaleza")
	_percurso.add_item("Greve do Porto")
	_percurso.item_selected.connect(func(indice: int): definir_inicio("prologo" if indice == 0 else "greve"))
	cabecalho.add_child(_percurso)
	pagina.add_child(_texto("Criar personagem", 34, MARFIM))
	_abas.name = "Abas"
	_abas.custom_minimum_size = Vector2(870, 447)
	pagina.add_child(_abas)
	var colunas := _aba("Personagem")
	colunas.add_theme_constant_override("separation", 23)
	_montar_classes(colunas)
	_montar_previa(colunas)
	_montar_ficha(colunas)
	_aba_classe()
	_aba_origem()
	_aba_aparencia()
	_aba_atributos()
	pagina.add_child(HSeparator.new())

	var rodape := HBoxContainer.new()
	rodape.add_theme_constant_override("separation", 12)
	pagina.add_child(rodape)
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.custom_minimum_size.x = 280
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.add_theme_font_size_override("font_size", 14)
	_status.add_theme_color_override("font_color", SUAVE)
	rodape.add_child(_status)
	_ensaio.name = "Ensaio"
	_ensaio.text = "Testar do início"
	_ensaio.tooltip_text = "Começar uma sessão temporária pelo prólogo. Sua campanha salva continua disponível."
	_preparar_botao(_ensaio, false)
	_ensaio.pressed.connect(_pedir_entrada.bind(true))
	rodape.add_child(_ensaio)
	_greve.name = "TestarGreve"
	_greve.text = "Testar a greve"
	_greve.tooltip_text = "Abrir o cais no nível %d com arma, chapéu, camisa, capa e alpercatas para vestir na mochila (I)." % int(Catalogo.regras().get("ensaio_greve", {}).get("nivel", 3))
	_preparar_botao(_greve, false)
	_greve.pressed.connect(_testar_greve)
	rodape.add_child(_greve)
	_iniciar.name = "Entrar"
	_preparar_botao(_iniciar, true)
	_iniciar.pressed.connect(_pedir_entrada.bind(false))
	rodape.add_child(_iniciar)
	selecionar_classe(WorldState.classe_atual)
	_iniciar.grab_focus.call_deferred()

func _montar_classes(pai: Control) -> void:
	var coluna := _coluna(pai, 180)
	coluna.add_child(_texto("Classe", 17, OURO))
	var grupo := ButtonGroup.new()
	for id: String in Personagem.ORDEM_CLASSES:
		var botao := Button.new()
		botao.name = "Classe_" + id
		botao.icon = AnimeSprite.retrato(id + "_c0_r0")
		botao.add_theme_constant_override("icon_max_width", 28)
		botao.add_theme_constant_override("h_separation", 8)
		botao.text = str(Player.CLASSES[id].nome)
		botao.toggle_mode = true
		botao.button_group = grupo
		botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_preparar_botao(botao, false)
		botao.custom_minimum_size.y = 40
		botao.pressed.connect(selecionar_classe.bind(id))
		coluna.add_child(botao)
		_botoes[id] = botao
	coluna.add_child(HSeparator.new())
	for rotulo: Label in [_escola_inicial, _arma_inicial]:
		rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rotulo.add_theme_font_size_override("font_size", 14)
		coluna.add_child(rotulo)
	_escola_inicial.add_theme_color_override("font_color", OURO)
	_arma_inicial.add_theme_color_override("font_color", SUAVE)

func _montar_previa(pai: Control) -> void:
	var coluna := _coluna(pai, 256)
	var palco := PanelContainer.new()
	palco.add_theme_stylebox_override("panel", _estilo(Color("#304b4b"), LINHA, 0))
	coluna.add_child(palco)
	var centro := CenterContainer.new()
	centro.custom_minimum_size = Vector2(250, 200)
	palco.add_child(centro)
	var palco_figura := Control.new()
	palco_figura.name = "Previa"
	palco_figura.custom_minimum_size = Vector2(256, 256)
	centro.add_child(palco_figura)
	_modelo.position = Vector2(128, 214)
	_modelo.scale = Vector2(2, 2)
	palco_figura.add_child(_modelo)
	var giro := HBoxContainer.new()
	coluna.add_child(giro)
	var anterior := Button.new()
	anterior.name = "GiroAnterior"
	anterior.text = "‹"
	anterior.tooltip_text = "Girar para a vista anterior"
	_preparar_botao(anterior, false)
	anterior.pressed.connect(_girar.bind(-1))
	giro.add_child(anterior)
	_direcao_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_direcao_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	giro.add_child(_direcao_label)
	var seguinte := Button.new()
	seguinte.name = "GiroSeguinte"
	seguinte.text = "›"
	seguinte.tooltip_text = "Girar para a próxima vista"
	_preparar_botao(seguinte, false)
	seguinte.pressed.connect(_girar.bind(1))
	giro.add_child(seguinte)
	_pose.name = "Movimento"
	_pose.item_selected.connect(_mudar_pose)
	coluna.add_child(_pose)
	_com_arma.name = "ComArma"
	_com_arma.text = "Com arma"
	_com_arma.toggled.connect(func(_ligado: bool): _mudar_figurino(0))
	coluna.add_child(_com_arma)

func _montar_ficha(pai: Control) -> void:
	var coluna := _coluna(pai, 290)
	_titulo.add_theme_font_size_override("font_size", 25)
	_titulo.add_theme_color_override("font_color", MARFIM)
	coluna.add_child(_titulo)
	_descricao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_descricao.add_theme_font_size_override("font_size", 15)
	_descricao.add_theme_color_override("font_color", SUAVE)
	_descricao.custom_minimum_size = Vector2(290, 42)
	coluna.add_child(_descricao)
	_nome.name = "Nome"
	_nome.placeholder_text = "Nome do personagem"
	_nome.max_length = 20
	coluna.add_child(_texto("Nome", 15, OURO))
	var nomes := HBoxContainer.new()
	coluna.add_child(nomes)
	_nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nomes.add_child(_nome)
	nomes.add_child(_button("Sortear", sortear_nome))
	_tratamento.name = "Tratamento"
	_preencher(_tratamento, ["Ele · o Desperto", "Ela · a Desperta"], 0)
	_tratamento.item_selected.connect(func(indice: int): ficha.tratamento = "ela" if indice == 1 else "ele")
	coluna.add_child(_tratamento)
	_cabelo.name = "Cabelo"
	_roupa.name = "Roupa"
	coluna.add_child(_texto("Cabelo", 15, OURO))
	coluna.add_child(_cabelo)
	coluna.add_child(_texto("Traje", 15, OURO))
	coluna.add_child(_roupa)
	_cabelo.item_selected.connect(_mudar_figurino)
	_roupa.item_selected.connect(_mudar_figurino)
	_nome.text_submitted.connect(func(_value: String): _iniciar.grab_focus())

func selecionar_classe(id: String) -> void:
	if not Player.CLASSES.has(id):
		return
	classe_id = id
	_mostrar_movimentos(id)
	for linha: Control in _pecas_de_classe:
		linha.visible = _pecas_de_classe[linha] == id
	for chave: String in _botoes:
		_botoes[chave].set_pressed_no_signal(chave == id)
	var config: Dictionary = Player.CLASSES[id]
	_titulo.text = config.nome
	_descricao.text = config.descricao
	var classe := Personagem.classe(id)
	_escola_inicial.text = String(Contexto.escolas().get(id, {}).get("escola", ""))
	_arma_inicial.text = String(classe.get("arma", ""))
	_info_classe.text = TextoFicha.classe_bbcode(classe)
	var salvo := WorldState.dados_da_classe(id)
	var perfil: Dictionary = salvo.get("personagem", {})
	_tem_campanha = not salvo.is_empty()
	var salva: Dictionary = salvo.get("ficha", {})
	ficha = {
		"classe": id, "nome": str(perfil.get("nome", "")),
		"tratamento": str(salva.get("tratamento", classe.get("tratamento_inicial", "ele"))),
		"origem": str(salva.get("origem", "jangadeiro")),
		"casa_de_fora": str(salva.get("casa_de_fora", "studart")),
		"atributos": salva.get("atributos_criacao", _sugestao(id)).duplicate()
	}
	if Personagem.origem(ficha.origem).is_empty():
		ficha.origem = "jangadeiro"
	if Personagem.casa(ficha.casa_de_fora).is_empty():
		ficha.casa_de_fora = "studart"
	_tratamento.select(1 if ficha.tratamento == "ela" else 0)
	look = salvo.get("aparencia", WorldState.APARENCIA_PADRAO).duplicate(true)
	if not _tem_campanha:
		_aplicar_cosmetico_origem()
	else:
		_editor.set_look(look)
	_atualizar_tudo()
	var opcoes: Dictionary = Figurino.OPCOES[id]
	_preencher(_cabelo, opcoes.cabelos, int(perfil.get("cabelo", cabelo_inicial if id == "atirador" else 0)))
	_preencher(_roupa, opcoes.roupas, int(perfil.get("roupa", roupa_inicial if id == "atirador" else 0)))
	_nome.max_length = 28 if _tem_campanha else 20
	_nome.text = str(perfil.get("nome", salva.get("nome", "")))
	var quests: Dictionary = salvo.get("quests", {})
	_atualizar_percurso()
	if salvo.is_empty():
		_status.text = "Iniciar campanha salva seu progresso. Testar a greve abre o cais com uma bolsa para experimentar."
	elif quests.is_empty():
		_status.text = "Personagem salvo, prólogo por começar. Mudanças de origem e atributos valem só para o teste."
	else:
		var ficha_salva: Dictionary = salvo.get("ficha", {})
		_status.text = "Nível %d · %s. Mudanças de origem e atributos valem só para o teste." % [int(ficha_salva.get("nivel", 1)), _missao_atual(quests)]
	_mudar_figurino(0)

## Titulo da primeira missao da cadeia do prologo que ainda nao foi concluida.
static func _missao_atual(quests: Dictionary) -> String:
	var defs := Contexto.quests()
	for id in Contexto._ler("res://data/missoes/_cadeias.json").get("fortaleza_prologo", []):
		if not quests.get(id, {}).get("concluida", false):
			if id == QuestGreve.QID:
				return "Terra da Luz: A Greve do Porto"
			return str(defs.get(id, {}).get("titulo", id))
	return "Fortaleza livre para explorar"

## Ponto de partida da campanha nova: "prologo" (a escola) ou "greve" (o porto, com os
## padroes do prologo). Campanha salva continua de onde parou, sem escolha.
func definir_inicio(modo: String) -> void:
	_modo_inicio = "greve" if modo == "greve" else "prologo"
	_atualizar_percurso()

func _tem_prologo() -> bool:
	return bool(Contexto.escolas().get(classe_id, {}).get("jogavel", false))

func _atualizar_percurso() -> void:
	if _percurso.item_count == 0:
		return
	var tem_prologo := _tem_prologo()
	_percurso.set_item_disabled(0, not tem_prologo)
	_percurso.select(0 if tem_prologo and _modo_inicio == "prologo" else 1)
	_percurso.visible = not _tem_campanha
	_rotulo_percurso.visible = not _tem_campanha
	_iniciar.text = "Continuar campanha" if _tem_campanha else "Iniciar campanha"

func _mostrar_movimentos(classe: String) -> void:
	var anterior := String(_pose.get_selected_metadata()) if _pose.selected >= 0 else "repouso"
	var movimentos := MOVIMENTOS.duplicate()
	if classe == "capoeirista":
		movimentos.merge(MOVIMENTOS_RODA)
	_pose.clear()
	for movimento: String in movimentos:
		_pose.add_item(movimentos[movimento])
		_pose.set_item_metadata(_pose.item_count - 1, movimento)
		if movimento == anterior:
			_pose.select(_pose.item_count - 1)
	if not movimentos.has(anterior):
		_pose.select(0)
		_com_arma.set_pressed_no_signal(false)
		_tempo = 0.0

func _mudar_figurino(_indice: int) -> void:
	_previa_cosmeticos.figurino(classe_id, _cabelo.selected, _roupa.selected)
	var ginga := MOVIMENTOS_RODA.has(_pose.get_selected_metadata())
	_modelo.figurino(classe_id, _cabelo.selected, _roupa.selected, _com_arma.button_pressed, ginga)
	_botoes[classe_id].icon = AnimeSprite.retrato("%s_c%d_r%d" % [classe_id, _cabelo.selected, _roupa.selected])
	_atualizar_quadro()

func _girar(passo: int) -> void:
	_direcao = posmod(_direcao + passo, DIRECOES.size())
	_atualizar_quadro()

func _mudar_pose(indice: int) -> void:
	_tempo = 0.0
	var movimento := String(_pose.get_item_metadata(indice))
	if not MOVIMENTOS_RODA.has(movimento):
		_com_arma.set_pressed_no_signal(movimento in ["guarda", "acao"])
	_mudar_figurino(0)

func _process(delta: float) -> void:
	if visible:
		_previa_cosmeticos.tocar(_direcao, "andar", delta)
		_tempo += delta
		_atualizar_quadro()

func _atualizar_quadro() -> void:
	if _pose.selected < 0:
		return
	var movimento := String(_pose.get_selected_metadata())
	var dados: Vector3i = AnimeSprite.PASSOS_GINGA[movimento] if MOVIMENTOS_RODA.has(movimento) else Actor.POSES[movimento]
	var coluna := dados.x + int(_tempo * 1000.0 / dados.z) % dados.y
	if _modelo.corpo.texture:
		_modelo.corpo.facing = _direcao
		_modelo.corpo.pose = movimento
		_modelo.corpo._aplicar(coluna)
		_modelo.visual.atualizar()
	_direcao_label.text = DIRECOES[_direcao]

func _pedir_entrada(temporario: bool) -> void:
	var nome := _nome.text.strip_edges()
	if nome.is_empty():
		nome = str(Player.CLASSES[classe_id].nome)
	ficha.nome = nome
	if temporario or not _tem_campanha:
		var erro := Personagem.validar_criacao(ficha)
		if erro != "":
			apresentar_erro(erro)
			if erro.contains("atributo"):
				_ir_para_aba("Atributos")
			elif erro.contains("Casa") or erro.contains("origem"):
				_ir_para_aba("Origem")
			else:
				_abas.current_tab = 0
				_nome.grab_focus()
			return
	var escolhida := ficha.duplicate(true)
	escolhida.aparencia = look.duplicate(true)
	# o atalho "Testar a greve" ja traz o modo; senao, o teste comeca no prologo e a campanha
	# nova no ponto escolhido no Percurso
	if not escolhida.has("modo"):
		escolhida.modo = (_modo_inicio if not temporario else "prologo") if _tem_prologo() else "greve"
	entrar.emit(classe_id, _cabelo.selected, _roupa.selected, nome, temporario, escolhida)

## Ensaio que pula o prologo (os passos 1 a 4 entram com os padroes) e abre na greve.
func _testar_greve() -> void:
	ficha.modo = "greve"
	ficha.bolsa_de_ensaio = true
	_pedir_entrada(true)
	ficha.erase("bolsa_de_ensaio")
	ficha.erase("modo")

func apresentar_erro(mensagem: String) -> void:
	_status.text = mensagem
	_ensaio.show()

func _coluna(pai: Control, largura: int) -> VBoxContainer:
	var coluna := VBoxContainer.new()
	coluna.custom_minimum_size.x = largura
	coluna.add_theme_constant_override("separation", 7)
	pai.add_child(coluna)
	return coluna

func _texto(conteudo: String, tamanho: int, cor: Color) -> Label:
	var label := Label.new()
	label.text = conteudo
	label.add_theme_font_size_override("font_size", tamanho)
	label.add_theme_color_override("font_color", cor)
	return label

func _preencher(lista: OptionButton, opcoes: Array, indice: int) -> void:
	lista.clear()
	for opcao: String in opcoes:
		lista.add_item(opcao)
	lista.select(clampi(indice, 0, opcoes.size() - 1))

func _estilo(fundo: Color, borda: Color, margem: int) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = fundo
	estilo.border_color = borda
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(5)
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		estilo.set_content_margin(side, margem)
	return estilo

func _preparar_botao(botao: Button, principal: bool) -> void:
	botao.add_theme_stylebox_override("normal", _estilo(Color("#dcb277") if principal else CAIXA, LINHA, 9))
	botao.add_theme_stylebox_override("hover", _estilo(Color("#edc58b") if principal else Color("#32585a"), OURO, 9))
	botao.add_theme_stylebox_override("pressed", _estilo(OURO if principal else Color("#3e5f5d"), OURO, 9))
	if principal:
		botao.add_theme_color_override("font_color", FUNDO)
		botao.add_theme_color_override("font_focus_color", FUNDO)
		botao.add_theme_color_override("font_hover_color", FUNDO)
		botao.add_theme_color_override("font_pressed_color", FUNDO)
		botao.add_theme_color_override("font_hover_pressed_color", FUNDO)
	else:
		botao.add_theme_color_override("font_color", MARFIM)

func _sugestao(classe_id: String) -> Dictionary:
	var s: Dictionary = Personagem.classe(classe_id).get("sugestao", {})
	var out := {}
	for a in Personagem.ATRIBUTOS:
		out[a] = int(s.get(a, 1))
	return out

func _aba(titulo: String) -> HBoxContainer:
	var m := MarginContainer.new()
	for lado in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + lado, 10)
	_abas.add_child(m)
	_abas.set_tab_title(_abas.get_tab_count() - 1, titulo)  # nome de no nao aceita ponto
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	m.add_child(h)
	return h

func _ir_para_aba(titulo: String) -> void:
	for i in _abas.get_tab_count():
		if _abas.get_tab_title(i) == titulo:
			_abas.current_tab = i
			return

func _texto_rico() -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r.add_theme_font_size_override("normal_font_size", 14)
	r.add_theme_font_size_override("bold_font_size", 15)
	r.add_theme_color_override("default_color", MARFIM)
	r.focus_mode = Control.FOCUS_NONE
	return r

## A classe por inteiro: papel, escola, arma, recurso, habilidades da base e as linhas.
func _aba_classe() -> void:
	var h := _aba("Classe")
	_info_classe = _texto_rico()
	_info_classe.name = "InfoClasse"
	_info_classe.scroll_active = true
	h.add_child(_info_classe)
	h.add_child(VSeparator.new())
	var bolsa := _coluna(h, 180)
	bolsa.add_child(_texto("Bolsa inicial", 17, OURO))
	var kit: Dictionary = Catalogo.regras().get("inicial", {})
	var pilhas: Dictionary = kit.get("pilhas", {})
	for id: String in pilhas:
		_item_inicial(bolsa, id, int(pilhas[id]))
	for peca: Dictionary in kit.get("pecas", []):
		var linha := _item_inicial(bolsa, String(peca.id), 1)
		if peca.has("classe"):
			_pecas_de_classe[linha] = peca.classe

func _item_inicial(pai: Control, id: String, quantidade: int) -> Control:
	var linha := HBoxContainer.new()
	var item := Catalogo.info(id)
	linha.tooltip_text = String(item.get("desc", ""))
	pai.add_child(linha)
	var imagem := TextureRect.new()
	imagem.custom_minimum_size = Vector2(40, 40)
	imagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagem.texture = IconesItens.textura(id)
	imagem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(imagem)
	var nome := _texto("%d × %s" % [quantidade, item.get("nome", id)], 14, MARFIM)
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	linha.add_child(nome)
	return linha

func _aba_origem() -> void:
	var h := _aba("Origem")
	var lista := VBoxContainer.new()
	lista.custom_minimum_size = Vector2(230, 0)
	lista.add_theme_constant_override("separation", 4)
	h.add_child(lista)
	for o in Personagem.origens():
		var b := _button(o.nome, func(): _escolher_origem(o.id))
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(230, 34)
		_btn_origens[o.id] = b
		lista.add_child(b)
	var dir := VBoxContainer.new()
	dir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(dir)
	_casa_box = HBoxContainer.new()
	_casa_box.add_child(_texto("Casa do pai ou da mãe:", 14, MARFIM))
	_casa_opt = OptionButton.new()
	_casa_opt.focus_mode = Control.FOCUS_NONE
	for c in Personagem.origens_db.get("casas", []):
		_casa_opt.add_item("%s (%s)" % [c.nome, c.sede])
		_casa_opt.set_item_metadata(_casa_opt.item_count - 1, c.id)
	_casa_opt.item_selected.connect(func(i): ficha.casa_de_fora = _casa_opt.get_item_metadata(i); _atualizar_tudo())
	_casa_box.add_child(_casa_opt)
	dir.add_child(_casa_box)
	_info_origem = _texto_rico()
	dir.add_child(_info_origem)

func _aba_aparencia() -> void:
	var linha := _aba("Cosméticos")
	var coluna := _coluna(linha, 220)
	var palco := Control.new()
	palco.custom_minimum_size = Vector2(220, 290)
	coluna.add_child(palco)
	var nota := _texto("Chapéu, rosto e pescoço personalizam o figurino da classe. Use C para trocar seus adornos durante o jogo.", 14, SUAVE)
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(nota)
	_previa_cosmeticos = PreviaFigurino.new()
	_previa_cosmeticos.position = Vector2(110, 279)
	_previa_cosmeticos.scale = Vector2(1.85, 1.85)
	palco.add_child(_previa_cosmeticos)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	linha.add_child(rolagem)
	_editor = EditorAparencia.new()
	_editor.catalogo = _catalogo
	_editor.mostrar_mascote = false
	_editor.filtro = _peca_permitida
	_editor.rotulo = _rotulo_peca
	_editor.look = WorldState.APARENCIA_PADRAO.duplicate(true)
	_editor.mudou.connect(func(l: Dictionary):
		look = l
		_previa_cosmeticos.set_look(look)
		_modelo.set_look(look))
	rolagem.add_child(_editor)

func _aba_atributos() -> void:
	var h := _aba("Atributos")
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(470, 0)
	v.add_theme_constant_override("separation", 6)
	h.add_child(v)
	_attr_restam = _texto("", 16, OURO)
	v.add_child(_attr_restam)
	for a in Personagem.ATRIBUTOS:
		var info := Personagem.atributo_info(a)
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 8)
		linha.tooltip_text = "\n".join(info.get("efeitos", []))
		linha.mouse_filter = Control.MOUSE_FILTER_PASS
		v.add_child(linha)
		var sig := _texto(info.get("sigla", a.to_upper()), 16, OURO)
		sig.custom_minimum_size = Vector2(44, 0)
		linha.add_child(sig)
		var nome := _texto("%s · %s" % [info.get("nome", a), info.get("resumo", "")], 13, MARFIM)
		nome.custom_minimum_size = Vector2(290, 0)
		nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nome.tooltip_text = linha.tooltip_text
		nome.mouse_filter = Control.MOUSE_FILTER_PASS
		linha.add_child(nome)
		linha.add_child(_button("−", func(): _mudar_atributo(a, -1)))
		var val := _texto("", 16, Color.WHITE)
		val.custom_minimum_size = Vector2(28, 0)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_attr_val[a] = val
		linha.add_child(val)
		linha.add_child(_button("+", func(): _mudar_atributo(a, 1)))
	var botoes := HBoxContainer.new()
	v.add_child(botoes)
	botoes.add_child(_button("Sugestão da classe", func(): ficha.atributos = _sugestao(ficha.classe); _atualizar_tudo()))
	botoes.add_child(_button("Zerar", func():
		for a in Personagem.ATRIBUTOS:
			ficha.atributos[a] = int(Personagem.prog.criacao.minimo)
		_atualizar_tudo()))
	var nota := _texto("Cada atributo vai de 1 a 9 na criação, e cada ponto custa 1. Depois, cada nível dá mais pontos, e subir um atributo alto custa mais (ficha, tecla P). Passe o mouse num atributo para ver o que ele faz.", 12, SUAVE)
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(nota)
	_derivados = _texto_rico()
	h.add_child(_derivados)

# --- acoes ----------------------------------------------------------------------------
func _escolher_origem(id: String) -> void:
	if id != ficha.origem:
		_tirar_cosmetico_origem(ficha.origem)
	ficha.origem = id
	_aplicar_cosmetico_origem()
	_atualizar_tudo()

func _aplicar_cosmetico_origem() -> void:
	var cos: Dictionary = Personagem.origem(ficha.origem).get("cosmetico", {})
	for enc in cos.get("aparencia", {}):
		look[enc] = cos.aparencia[enc]
	if not look.has("tinta"):
		look.tinta = {}
	for enc in cos.get("tinta", {}):
		look.tinta[enc] = cos.tinta[enc]
	if _editor:
		_editor.set_look(look)
		_editor.sanear(WorldState.APARENCIA_PADRAO)
		look = _editor.look.duplicate(true)

## Volta ao padrao as pecas e tintas que a origem anterior tinha posto
## (so as que o jogador nao trocou depois).
func _tirar_cosmetico_origem(id: String) -> void:
	var cos: Dictionary = Personagem.origem(id).get("cosmetico", {})
	var padrao: Dictionary = WorldState.APARENCIA_PADRAO
	var tinta_padrao: Dictionary = padrao.get("tinta", {})
	var ap: Dictionary = cos.get("aparencia", {})
	for enc in ap:
		if look.get(enc, "") != ap[enc]:
			continue
		if padrao.has(enc):
			look[enc] = padrao[enc]
		else:
			look.erase(enc)
	var ti: Dictionary = cos.get("tinta", {})
	if look.has("tinta"):
		for enc in ti:
			if look.tinta.get(enc, "") != ti[enc]:
				continue
			if tinta_padrao.has(enc):
				look.tinta[enc] = tinta_padrao[enc]
			else:
				look.tinta.erase(enc)

func _peca_permitida(item: Dictionary) -> bool:
	return item.get("origem", "") == "inicial" or _e_da_origem(item)

func _rotulo_peca(item: Dictionary) -> Array:
	if _e_da_origem(item):
		return ["origem · %s" % Personagem.origem(ficha.get("origem", "")).get("cosmetico", {}).get("nome", ""), OURO]
	return []

## A peca e o cosmetico da origem escolhida (so conta o encaixe que a origem usa).
func _e_da_origem(item: Dictionary) -> bool:
	var ap: Dictionary = Personagem.origem(ficha.get("origem", "")).get("cosmetico", {}).get("aparencia", {})
	return ap.has(item.encaixe) and ap[item.encaixe] == item.id

func _gastos() -> int:
	var g := 0
	for a in Personagem.ATRIBUTOS:
		g += int(ficha.atributos[a]) - int(Personagem.prog.criacao.minimo)
	return g

func _mudar_atributo(a: String, passo: int) -> void:
	var v := int(ficha.atributos[a]) + passo
	var c: Dictionary = Personagem.prog.criacao
	if v < int(c.minimo) or v > int(c.maximo):
		return
	if passo > 0 and _gastos() >= Personagem.pontos_criacao():
		return
	ficha.atributos[a] = v
	_atualizar_tudo()

func sortear_nome() -> void:
	_nome.text = NOMES.pick_random()

func comecar_rapido() -> void:
	if Personagem.nome_valido(_nome.text) != "":
		sortear_nome()
	ficha.atributos = _sugestao(classe_id)
	confirmar()

func confirmar() -> void:
	_pedir_entrada(false)

func _atualizar_tudo() -> void:
	for id in _btn_origens:
		_btn_origens[id].set_pressed_no_signal(id == ficha.origem)
	var origem := Personagem.origem(ficha.origem)
	_casa_box.visible = origem.get("escolhe_casa", false)
	for i in _casa_opt.item_count:
		if _casa_opt.get_item_metadata(i) == ficha.casa_de_fora:
			_casa_opt.select(i)
	_info_origem.text = TextoFicha.origem_bbcode(origem, ficha.casa_de_fora)
	_previa_cosmeticos.set_look(look)
	_modelo.set_look(look)
	var restam := Personagem.pontos_criacao() - _gastos()
	_attr_restam.text = "Pontos para distribuir: %d de %d" % [restam, Personagem.pontos_criacao()]
	for a in _attr_val:
		_attr_val[a].text = str(ficha.atributos[a])
	_derivados.text = TextoFicha.derivados_bbcode(Personagem.derivados_criacao(classe_id, ficha.atributos), Personagem.classe(classe_id))

func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	return b
