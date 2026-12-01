class_name CriacaoPersonagem
extends CanvasLayer
## Criacao de personagem: nome e tratamento, classe, origem, aparencia (as pecas em
## camadas do guarda-roupa) e os atributos iniciais (24 pontos, de 1 a 9 cada).
##
## So cria a ficha (autoload Personagem); quem aplica no mundo e o main.gd.
## Regras: docs/design/personagem-e-progressao.md e docs/lore/protagonista-e-origens.md.

signal confirmada(ficha: Dictionary, look: Dictionary)

const GOLD := Color(0.93, 0.76, 0.38)
const PALE := Color(0.88, 0.86, 0.8)
const GREY := Color(0.6, 0.6, 0.62)
const RED := Color(1.0, 0.45, 0.4)
const GREEN := Color(0.55, 0.85, 0.55)
const NOMES := ["Benedito", "Conceição", "Damião", "Socorro", "Expedito", "Luzia", "Cícero", "Das Dores", "Raimunda", "Severino"]

var ficha := {}
var look := {}
var _catalogo: Dictionary
var _preview: LayeredSprite
var _dir := 2
var _t := 0.0
var _nome: LineEdit
var _erro: Label
var _resumo: Label
var _abas: TabContainer
var _btn_tratamento := {}
var _btn_classes := {}
var _btn_origens := {}
var _info_classe: RichTextLabel
var _info_origem: RichTextLabel
var _casa_box: HBoxContainer
var _casa_opt: OptionButton
var _editor: EditorAparencia
var _attr_val := {}
var _attr_restam: Label
var _derivados: RichTextLabel
var _btn_comecar: Button

func _ready() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	_catalogo = EditorAparencia.carregar_catalogo()
	ficha = {
		"nome": "",
		"tratamento": "ele",
		"classe": "atirador",
		"origem": "jangadeiro",
		"casa_de_fora": "studart",
		"atributos": _sugestao("atirador"),
	}
	look = WorldState.APARENCIA_PADRAO.duplicate(true)
	_build()
	_aplicar_cosmetico_origem()
	_atualizar_tudo()

func _sugestao(classe_id: String) -> Dictionary:
	var s: Dictionary = Personagem.classe(classe_id).get("sugestao", {})
	var out := {}
	for a in Personagem.ATRIBUTOS:
		out[a] = int(s.get(a, 1))
	return out

# --- montagem ------------------------------------------------------------------------
func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.02, 0.04, 0.94)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.08, 0.1, 0.98)
	sb.border_color = GOLD
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", sb)
	panel.custom_minimum_size = Vector2(1200, 680)
	bg.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	var topo := HBoxContainer.new()
	col.add_child(topo)
	topo.add_child(_label("Criar personagem", 26, GOLD))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(sp)
	topo.add_child(_label("Um Desperto entre muitos. Fortaleza, 1850.", 14, GREY))

	var corpo := HBoxContainer.new()
	corpo.add_theme_constant_override("separation", 16)
	corpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(corpo)
	corpo.add_child(_coluna_esquerda())

	_abas = TabContainer.new()
	_abas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_abas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_abas.focus_mode = Control.FOCUS_NONE
	corpo.add_child(_abas)
	_aba_classe()
	_aba_origem()
	_aba_aparencia()
	_aba_atributos()

	var pe := HBoxContainer.new()
	pe.add_theme_constant_override("separation", 10)
	col.add_child(pe)
	_erro = _label("", 14, RED)
	_erro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pe.add_child(_erro)
	pe.add_child(_button("Começar rápido (sugestões)", comecar_rapido))
	_btn_comecar = _button("Começar ▶", confirmar)
	_btn_comecar.custom_minimum_size = Vector2(160, 36)
	pe.add_child(_btn_comecar)

func _coluna_esquerda() -> Control:
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(290, 0)
	left.add_theme_constant_override("separation", 6)
	var stage := Control.new()
	stage.custom_minimum_size = Vector2(290, 320)
	left.add_child(stage)
	var bgp := ColorRect.new()
	bgp.color = Color(0.17, 0.16, 0.19)
	bgp.size = Vector2(290, 320)
	stage.add_child(bgp)
	_preview = LayeredSprite.new()
	var conjunto = Personagem.classe(ficha.classe).get("animset")
	_preview.animset = conjunto if conjunto is String and conjunto != "" else "pistola"
	_preview.position = Vector2(145, 300)
	_preview.scale = Vector2(2.2, 2.2)
	stage.add_child(_preview)
	var girar := HBoxContainer.new()
	girar.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_child(girar)
	girar.add_child(_button("◀ Girar", func(): _dir = (_dir + 1) % 8))
	girar.add_child(_button("Girar ▶", func(): _dir = (_dir + 7) % 8))

	left.add_child(_label("Nome", 14, PALE))
	var linha_nome := HBoxContainer.new()
	left.add_child(linha_nome)
	_nome = LineEdit.new()
	_nome.placeholder_text = "Como os outros vão te chamar"
	_nome.max_length = 20
	_nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_nome.text_changed.connect(func(t): ficha.nome = t; _atualizar_tudo())
	linha_nome.add_child(_nome)
	linha_nome.add_child(_button("Sortear", sortear_nome))

	left.add_child(_label("Tratamento", 14, PALE))
	var trat := HBoxContainer.new()
	left.add_child(trat)
	for t in [["ele", "Ele · o Desperto"], ["ela", "Ela · a Desperta"]]:
		var b := _button(t[1], func(): ficha.tratamento = t[0]; _atualizar_tudo())
		b.toggle_mode = true
		_btn_tratamento[t[0]] = b
		trat.add_child(b)
	_resumo = _label("", 13, GREY)
	_resumo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_resumo.custom_minimum_size = Vector2(290, 0)
	left.add_child(_resumo)
	return left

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

func _texto_rico() -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r.add_theme_font_size_override("normal_font_size", 14)
	r.add_theme_font_size_override("bold_font_size", 15)
	r.add_theme_color_override("default_color", PALE)
	r.focus_mode = Control.FOCUS_NONE
	return r

func _aba_classe() -> void:
	var h := _aba("1. Classe")
	var lista := VBoxContainer.new()
	lista.custom_minimum_size = Vector2(230, 0)
	lista.add_theme_constant_override("separation", 6)
	h.add_child(lista)
	for cl in Personagem.lista_classes():
		var jog: bool = cl.get("jogavel", false)
		var b := _button("%s%s" % [cl.nome, "" if jog else "  (em breve)"], func(): _ver_classe(cl.id))
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(230, 40)
		_btn_classes[cl.id] = b
		lista.add_child(b)
	lista.add_child(_label("Só o Atirador já tem sprites e combate no protótipo. As outras classes mostram a árvore para revisão.", 12, GREY))
	lista.get_child(-1).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_classe = _texto_rico()
	h.add_child(_info_classe)

func _aba_origem() -> void:
	var h := _aba("2. Origem")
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
	_casa_box.add_child(_label("Casa do pai ou da mãe:", 14, PALE))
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
	var h := _aba("3. Aparência")
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	_editor = EditorAparencia.new()
	_editor.catalogo = _catalogo
	_editor.mostrar_mascote = false
	_editor.filtro = _peca_permitida
	_editor.rotulo = _rotulo_peca
	_editor.look = look
	_editor.mudou.connect(func(l: Dictionary): look = l; _atualizar_previa())
	v.add_child(_editor)
	var nota := _label("Na criação aparecem as peças iniciais e o cosmético da sua origem. O resto se ganha jogando, por reputação e eventos, ou na loja de cosméticos. Tudo pode mudar depois no guarda-roupa (C).", 12, GREY)
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(nota)

func _aba_atributos() -> void:
	var h := _aba("4. Atributos")
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(470, 0)
	v.add_theme_constant_override("separation", 6)
	h.add_child(v)
	_attr_restam = _label("", 16, GOLD)
	v.add_child(_attr_restam)
	for a in Personagem.ATRIBUTOS:
		var info := Personagem.atributo_info(a)
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 8)
		linha.tooltip_text = "\n".join(info.get("efeitos", []))
		linha.mouse_filter = Control.MOUSE_FILTER_PASS
		v.add_child(linha)
		var sig := _label(info.get("sigla", a.to_upper()), 16, GOLD)
		sig.custom_minimum_size = Vector2(44, 0)
		linha.add_child(sig)
		var nome := _label("%s · %s" % [info.get("nome", a), info.get("resumo", "")], 13, PALE)
		nome.custom_minimum_size = Vector2(290, 0)
		nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nome.tooltip_text = linha.tooltip_text
		nome.mouse_filter = Control.MOUSE_FILTER_PASS
		linha.add_child(nome)
		linha.add_child(_button("−", func(): _mudar_atributo(a, -1)))
		var val := _label("", 16, Color.WHITE)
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
	var nota := _label("Cada atributo vai de 1 a 9 na criação, e cada ponto custa 1. Depois, cada nível dá mais pontos, e subir um atributo alto custa mais (ficha, tecla P). Passe o mouse num atributo para ver o que ele faz.", 12, GREY)
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(nota)
	_derivados = _texto_rico()
	h.add_child(_derivados)

# --- acoes ----------------------------------------------------------------------------
func _ver_classe(id: String) -> void:
	var cl := Personagem.classe(id)
	if cl.get("jogavel", false) and id != ficha.classe:
		ficha.classe = id
		ficha.atributos = _sugestao(id)
		Personagem.data = Personagem.nova_ficha(id)
	_info_classe.text = TextoFicha.classe_bbcode(cl)
	for k in _btn_classes:
		_btn_classes[k].button_pressed = k == id
	_atualizar_tudo(false)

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
		return ["origem · %s" % Personagem.origem(ficha.get("origem", "")).get("cosmetico", {}).get("nome", ""), GOLD]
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
	_nome.text = NOMES[randi() % NOMES.size()]
	ficha.nome = _nome.text
	_atualizar_tudo()

## Preenche o que faltar com as sugestoes e comeca.
func comecar_rapido() -> void:
	if Personagem.nome_valido(ficha.nome) != "":
		sortear_nome()
	ficha.atributos = _sugestao(ficha.classe)
	confirmar()

func confirmar() -> void:
	var erro := Personagem.criar(ficha)
	if erro != "":
		_erro.text = erro
		_ir_para_aba_do_erro(erro)
		return
	confirmada.emit(ficha.duplicate(true), look.duplicate(true))
	queue_free()

func _ir_para_aba_do_erro(erro: String) -> void:
	if erro.contains("atributo"):
		_abas.current_tab = 3
	elif erro.contains("Casa") or erro.contains("origem"):
		_abas.current_tab = 1
	elif erro.contains("classe") or erro.contains("jogável"):
		_abas.current_tab = 0
	else:
		_nome.grab_focus()

# --- atualizacao da tela ------------------------------------------------------------
func _atualizar_tudo(rever_classe := true) -> void:
	if rever_classe and _info_classe:
		_info_classe.text = TextoFicha.classe_bbcode(Personagem.classe(ficha.classe))
		for k in _btn_classes:
			_btn_classes[k].button_pressed = k == ficha.classe
	for k in _btn_tratamento:
		_btn_tratamento[k].button_pressed = k == ficha.tratamento
	for k in _btn_origens:
		_btn_origens[k].button_pressed = k == ficha.origem
	var o := Personagem.origem(ficha.origem)
	_casa_box.visible = o.get("escolhe_casa", false)
	_info_origem.text = TextoFicha.origem_bbcode(o, ficha.get("casa_de_fora", ""))
	var restam := Personagem.pontos_criacao() - _gastos()
	_attr_restam.text = "Pontos para distribuir: %d de %d" % [restam, Personagem.pontos_criacao()]
	_attr_restam.add_theme_color_override("font_color", GOLD if restam > 0 else GREEN)
	for a in _attr_val:
		_attr_val[a].text = str(ficha.atributos[a])
	_derivados.text = TextoFicha.derivados_bbcode(Personagem.derivados(ficha.atributos), Personagem.classe(ficha.classe))
	var erro := Personagem.validar_criacao(ficha)
	_erro.text = "" if erro == "" else erro
	_erro.add_theme_color_override("font_color", RED if erro != "" else GREEN)
	_btn_comecar.disabled = erro != ""
	var cl := Personagem.classe(ficha.classe)
	_resumo.text = "%s · %s%s" % [cl.get("nome", ""), o.get("nome", ""), ("\nNome: " + ficha.nome) if ficha.nome != "" else ""]
	_atualizar_previa()

func _atualizar_previa() -> void:
	if _preview:
		_preview.set_look(look)

func _process(delta: float) -> void:
	_t += delta
	if _preview:
		_preview.frame = _dir * 8 + (1 + int(_t * 6.0) % 4)

func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	return b
