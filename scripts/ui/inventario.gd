extends HBoxContainer
## Aba Inventario (I) da ficha (scripts/ui/ficha.gd).
##
## Esquerda: o boneco com os 10 lugares do corpo (vazio mostra a sigla e o nome do lugar; o lugar
## tapado por arma de duas maos ou chapeu inteiro aparece tapado). Meio: a bolsa em grade,
## com filtros, os reis e as pecas que cabem. Direita: o cartao do item (status, opcoes
## sorteadas com a proficiencia, refino e Persistencia, encaixes, conjunto, efeitos,
## descricao e origem), a comparacao com o que esta vestido e as acoes: vestir e tirar,
## usar, por no atalho 1 a 4, refinar, engastar e retirar cordel, reeditar e imprimir
## cordel e descartar (com confirmacao). Duplo clique veste ou usa.
##
## As regras ficam no autoload Inventario; nomes e numeros, no Catalogo e no Status.
## Na demo o Ferreiro e o Cordelista ainda nao existem: refino e cordeis ficam aqui mesmo.
## Sem class_name (o autoload ja se chama Inventario): a ficha carrega com preload.

const ICONES := preload("res://scripts/ui/icones_itens.gd")
const GOLD := Color(0.93, 0.76, 0.38)
const PALE := Color(0.88, 0.86, 0.8)
const GREY := Color(0.6, 0.6, 0.62)
const RED := Color(1.0, 0.45, 0.4)
const GREEN := Color(0.55, 0.85, 0.55)
const CELULA := 56
## Boneco: largura da coluna, lado de cada casa e passo entre linhas (casa + nome em 2 linhas).
const LARGURA_BONECO := 296.0
const CASA_BONECO := 52
const PASSO_BONECO := 80.0
const FILTROS := [["", "Tudo"], ["equipamento", "Equipamentos"], ["consumivel", "Consumíveis"], ["material", "Materiais"], ["cordel", "Cordéis"], ["historia", "História"]]
const ORDEM_CATEGORIA := ["consumivel", "cordel", "material", "historia"]
## Lugar de cada slot no boneco: [coluna (0 esquerda, 1 direita), linha].
const BONECO := {
	"chapeu": [0, 0], "rosto": [0, 1], "pescoco": [0, 2], "arma": [0, 3], "acessorio_1": [0, 4],
	"capa": [1, 0], "traje": [1, 1], "calcado": [1, 2], "mao_secundaria": [1, 3], "acessorio_2": [1, 4],
}
const PROTOTIPO := "Protótipo: na versão final, com o Ferreiro e o Cordelista."
## Numeros comparados no cartao: [chave de Personagem.derivados(), nome, formato, menor e melhor].
## Formatos: "int" (+12), "pct" (pontos de porcentagem), "mult" (variacao relativa), "dec" (1 casa).
const COMPARAR := [
	["vida", "Vida", "int", false],
	["poder_corpo", "Poder corpo a corpo", "int", false],
	["poder_distancia", "Poder à distância", "int", false],
	["poder_lume", "Poder de Lume e fé", "int", false],
	["mult_corpo", "Dano corpo a corpo", "mult", false],
	["mult_distancia", "Dano à distância", "mult", false],
	["mult_lume", "Dano de Lume e fé", "mult", false],
	["defesa", "Defesa", "pct", false],
	["armadura", "Armadura", "int", false],
	["resistencia", "Resistência", "int", false],
	["mitigacao", "Mitigação", "pct", false],
	["critico", "Crítico", "pct", false],
	["dano_critico", "Dano crítico", "pct", false],
	["celeridade", "Celeridade", "pct", false],
	["cadencia", "Cadência do básico", "mult", false],
	["versatilidade", "Versatilidade", "pct", false],
	["maestria_valor", "Maestria", "pct", false],
	["vampirismo", "Vampirismo", "pct", false],
	["tenacidade", "Tenacidade", "pct", false],
	["movimento", "Movimento", "mult", false],
	["regeneracao", "Regeneração a cada 5 s", "dec", false],
	["cura_causada", "Cura causada", "mult", false],
	["cura_recebida", "Cura recebida", "mult", false],
	["recurso_mult", "Recurso máximo", "mult", false],
	["recarga_mult", "Recargas", "mult", true],
	["controle", "Duração dos controles", "pct", false],
]

var filtro := ""
## O que o cartao mostra: "peca" (uid), "pilha" (id), "slot" (lugar do corpo) ou "".
var sel_tipo := ""
var sel_uid := 0
var sel_id := ""
var sel_slot := ""

var _boneco: Control
var _retrato: TextureRect
var _quem: Label
var _resumo_corpo: RichTextLabel
var _filtros: Dictionary = {}
var _grade: GridContainer
var _reis: Label
var _capacidade: Label
var _cartao: RichTextLabel
var _comparacao: RichTextLabel
var _acoes: HFlowContainer
var _extra: VBoxContainer
var _espaco: Control
var _msg: Label
var _nota: Label
var _celulas_boneco: Dictionary = {}
var _rotulos_boneco: Dictionary = {}
var _msg_texto := ""
var _msg_cor := PALE
var _confirmar_descarte := 0
var _mostrar_engaste := false
var _pendente := false

func _ready() -> void:
	add_theme_constant_override("separation", 12)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_montar_coluna_boneco()
	_montar_coluna_bolsa()
	_montar_coluna_cartao()
	atualizar()

# --- montagem ---------------------------------------------------------------------------
func _montar_coluna_boneco() -> void:
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(LARGURA_BONECO, 0)
	v.add_theme_constant_override("separation", 4)
	add_child(v)
	v.add_child(_label("Vestido", 16, GOLD))
	_boneco = Control.new()
	_boneco.custom_minimum_size = Vector2(LARGURA_BONECO, 5 * PASSO_BONECO)
	v.add_child(_boneco)
	var lado := float(CASA_BONECO)
	for slot in BONECO:
		var pos: Array = BONECO[slot]
		# cada lado do boneco e uma coluna de 100 px; a casa fica no meio e o nome embaixo
		var x0 := 0.0 if int(pos[0]) == 0 else LARGURA_BONECO - 100.0
		var y := float(pos[1]) * PASSO_BONECO
		var c := Celula.new()
		c.custom_minimum_size = Vector2(lado, lado)
		c.position = Vector2(x0 + (100.0 - lado) * 0.5, y)
		c.size = Vector2(lado, lado)
		c.clicada.connect(func(): _clicar_slot(slot))
		c.acionada.connect(func(): _acionar_slot(slot))
		_boneco.add_child(c)
		_celulas_boneco[slot] = c
		var r := _label("", 10, GREY)
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.max_lines_visible = 2
		r.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		r.add_theme_constant_override("line_spacing", -2)
		r.position = Vector2(x0, y + lado + 1)
		r.size = Vector2(100, PASSO_BONECO - lado - 1)
		_boneco.add_child(r)
		_rotulos_boneco[slot] = r
	_retrato = TextureRect.new()
	_retrato.position = Vector2(100, 4)
	_retrato.size = Vector2(96, 96)
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_boneco.add_child(_retrato)
	_quem = _label("", 12, PALE)
	_quem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quem.position = Vector2(100, 104)
	_quem.size = Vector2(96, 64)
	_boneco.add_child(_quem)
	var dica := _label("Clique num lugar para ver a peça; duplo clique tira.", 10, GREY)
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dica.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dica.position = Vector2(102, 5 * PASSO_BONECO - 64)
	dica.size = Vector2(92, 60)
	_boneco.add_child(dica)
	_resumo_corpo = _texto_rico(12)
	_resumo_corpo.fit_content = true
	_resumo_corpo.scroll_active = false
	v.add_child(_resumo_corpo)

func _montar_coluna_bolsa() -> void:
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(7 * CELULA + 6 * 4 + 14, 0)
	v.add_theme_constant_override("separation", 6)
	add_child(v)
	v.add_child(_label("Bolsa", 16, GOLD))
	var fl := HFlowContainer.new()
	fl.add_theme_constant_override("h_separation", 4)
	fl.add_theme_constant_override("v_separation", 4)
	v.add_child(fl)
	for f in FILTROS:
		var cat: String = f[0]
		var b := _button(f[1], func(): _filtrar(cat))
		b.toggle_mode = true
		b.add_theme_font_size_override("font_size", 12)
		fl.add_child(b)
		_filtros[cat] = b
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_grade = GridContainer.new()
	_grade.columns = 7
	_grade.add_theme_constant_override("h_separation", 4)
	_grade.add_theme_constant_override("v_separation", 4)
	sc.add_child(_grade)
	var rodape := HBoxContainer.new()
	rodape.add_theme_constant_override("separation", 14)
	v.add_child(rodape)
	_reis = _label("", 15, GOLD)
	rodape.add_child(_reis)
	_capacidade = _label("", 12, GREY)
	_capacidade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_capacidade.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rodape.add_child(_capacidade)

func _montar_coluna_cartao() -> void:
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 6)
	add_child(v)
	_cartao = _texto_rico(13)
	v.add_child(_cartao)
	_comparacao = _texto_rico(12)
	_comparacao.fit_content = true
	_comparacao.scroll_active = false
	_comparacao.size_flags_vertical = Control.SIZE_SHRINK_END
	v.add_child(_comparacao)
	_acoes = HFlowContainer.new()
	_acoes.add_theme_constant_override("h_separation", 5)
	_acoes.add_theme_constant_override("v_separation", 5)
	v.add_child(_acoes)
	_extra = VBoxContainer.new()
	_extra.add_theme_constant_override("separation", 3)
	v.add_child(_extra)
	# no cartao de lugar vazio o texto e curto: o espaco empurra a mensagem para baixo e a
	# lista das pecas que cabem fica logo abaixo do texto
	_espaco = Control.new()
	_espaco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_espaco)
	_msg = _label("", 13, PALE)
	_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_msg)
	_nota = _label(PROTOTIPO, 11, Color(0.5, 0.5, 0.52))
	v.add_child(_nota)

# --- atualizacao --------------------------------------------------------------------------
## Redesenha tudo (a ficha chama quando a bolsa, o equipamento ou a ficha mudam).
func atualizar() -> void:
	_pendente = false
	if _grade == null:
		return
	_validar_selecao()
	_atualizar_boneco()
	_atualizar_bolsa()
	_atualizar_cartao()

## Redesenha no fim do quadro, uma vez so: os botoes e casas que pediram nao somem no meio
## do proprio sinal.
func _pedir() -> void:
	if _pendente:
		return
	_pendente = true
	atualizar.call_deferred()

func _validar_selecao() -> void:
	if sel_tipo == "peca" and Inventario.peca(sel_uid).is_empty():
		_limpar_selecao()
	elif sel_tipo == "pilha" and Inventario.quantidade(sel_id) <= 0:
		_limpar_selecao()

func _limpar_selecao() -> void:
	sel_tipo = ""
	sel_uid = 0
	sel_id = ""
	sel_slot = ""
	_confirmar_descarte = 0
	_mostrar_engaste = false

func _atualizar_boneco() -> void:
	var tapados := Inventario.slots_tapados()
	for slot in BONECO:
		var c: Celula = _celulas_boneco[slot]
		var r: Label = _rotulos_boneco[slot]
		var p := Inventario.no_slot(slot)
		var nome_slot := String(Catalogo.slot(slot).get("nome", slot))
		c.vazio = String(ICONES.SIGLA_SLOT.get(slot.trim_suffix("_1").trim_suffix("_2"), ""))
		c.escolhida = (sel_tipo == "slot" and sel_slot == slot) or (sel_tipo == "peca" and not p.is_empty() and int(p.uid) == sel_uid)
		c.tapado = tapados.has(slot)
		if p.is_empty():
			c.id = ""
			c.refino = 0
			r.text = nome_slot
			r.add_theme_color_override("font_color", GREY)
			c.tooltip_text = "%s: vazio" % nome_slot if not c.tapado else "%s: tapado por %s" % [nome_slot, Catalogo.nome(String(Inventario.no_slot(String(tapados[slot])).get("id", "")))]
		else:
			c.id = String(p.id)
			c.refino = int(p.get("refino", 0))
			r.text = Catalogo.nome(c.id)
			r.add_theme_color_override("font_color", ICONES.cor(c.id))
			c.tooltip_text = "%s · %s" % [nome_slot, _nome_peca(p)]
		_filtro_textura(c)
		c.queue_redraw()
	var j := Inventario.jogador_local()
	_retrato.texture = j.retrato if j != null and "retrato" in j else null
	var d := Personagem.data
	_quem.text = "%s\n%s · Nv %d" % [d.nome if String(d.nome) != "" else "Sem nome", Personagem.titulo_classe(), int(d.nivel)]
	# armadura, resistencia e conjuntos vestidos
	var b := Inventario.bonus()
	var nv := int(d.nivel)
	var t := "[color=#eec261]Armadura[/color] %s [color=#9a9aa0](%s no seu nível)[/color]   [color=#eec261]Resistência[/color] %s [color=#9a9aa0](%s)[/color]" % [
		TextoFicha.num(float(b.get("armadura", 0.0))), TextoFicha.pct_corte(Status.reducao(float(b.get("armadura", 0.0)), nv)),
		TextoFicha.num(float(b.get("resistencia", 0.0))), TextoFicha.pct_corte(Status.reducao(float(b.get("resistencia", 0.0)), nv))]
	for cj in Inventario.conjuntos_vestidos():
		t += "\n[color=#eec261]%s[/color] %d/%d" % [cj.nome, int(cj.vestidas), int(cj.total)]
		for bon in cj.bonus:
			t += "\n  " + ("[color=#8cd98c]" if bon.ativo else "[color=#77777c]") + "%d peças: %s[/color]" % [int(bon.pecas), _desc_bonus_conjunto(String(cj.id), int(bon.pecas))]
	_resumo_corpo.text = t

func _atualizar_bolsa() -> void:
	for cat in _filtros:
		_filtros[cat].set_pressed_no_signal(cat == filtro)
	_limpar(_grade)
	for entrada in _itens_da_bolsa():
		var c := Celula.new()
		c.custom_minimum_size = Vector2(CELULA, CELULA)
		if entrada.tipo == "peca":
			var p: Dictionary = entrada.peca
			c.id = String(p.id)
			c.refino = int(p.get("refino", 0))
			c.apagada = Inventario.pode_equipar(int(p.uid)) != ""
			c.escolhida = sel_tipo == "peca" and sel_uid == int(p.uid)
			c.tooltip_text = "%s\n%s" % [_nome_peca(p), "Duplo clique: vestir" if not c.apagada else Inventario.pode_equipar(int(p.uid))]
			var uid := int(p.uid)
			c.clicada.connect(func(): _selecionar_peca(uid))
			c.acionada.connect(func(): _selecionar_peca(uid); _vestir(uid))
		else:
			var id: String = entrada.id
			c.id = id
			c.qtd = int(entrada.qtd)
			c.escolhida = sel_tipo == "pilha" and sel_id == id
			c.marca = _tecla_do_atalho(id)
			var dica := "%s ×%d" % [Catalogo.nome(id), c.qtd]
			if Catalogo.categoria(id) == "consumivel":
				dica += "\nDuplo clique: usar"
			c.tooltip_text = dica
			c.clicada.connect(func(): _selecionar_pilha(id))
			c.acionada.connect(func(): _selecionar_pilha(id); _usar(id))
		_filtro_textura(c)
		_grade.add_child(c)
	_reis.text = "Réis: %s" % TextoFicha.num(Inventario.quantidade("reis"))
	_capacidade.text = "Peças: %d / %d" % [Inventario.pecas().size(), int(Catalogo.regras().get("bolsa", {}).get("pecas_max", 120))]

## O que aparece na grade com o filtro atual: pecas fora do corpo e pilhas (menos os reis).
func _itens_da_bolsa() -> Array:
	var out: Array = []
	if filtro in ["", "equipamento"]:
		var pecas := Inventario.pecas_na_bolsa().duplicate()
		pecas.sort_custom(_antes)
		for p in pecas:
			out.append({"tipo": "peca", "peca": p})
	if filtro != "equipamento":
		var pilhas := Inventario.pilhas()
		var ids: Array = pilhas.keys()
		ids = ids.filter(func(i): return Catalogo.categoria(String(i)) != "moeda" and Catalogo.categoria(String(i)) != "equipamento" and (filtro == "" or Catalogo.categoria(String(i)) == filtro))
		ids.sort_custom(func(a, b):
			var ca := ORDEM_CATEGORIA.find(Catalogo.categoria(String(a)))
			var cb := ORDEM_CATEGORIA.find(Catalogo.categoria(String(b)))
			if ca != cb:
				return ca < cb
			return Catalogo.nome(String(a)) < Catalogo.nome(String(b)))
		for id in ids:
			out.append({"tipo": "pilha", "id": String(id), "qtd": int(pilhas[id])})
	return out

## Ordem das pecas: lugar do corpo, raridade (a melhor primeiro), nivel, nome.
func _antes(a: Dictionary, b: Dictionary) -> bool:
	var ia := Catalogo.item(String(a.id))
	var ib := Catalogo.item(String(b.id))
	var sa := _ordem_slot(String(ia.get("slot", "")))
	var sb := _ordem_slot(String(ib.get("slot", "")))
	if sa != sb:
		return sa < sb
	var ra := _ordem_raridade(String(ia.get("raridade", "comum")))
	var rb := _ordem_raridade(String(ib.get("raridade", "comum")))
	if ra != rb:
		return ra > rb
	if int(ia.get("nivel", 1)) != int(ib.get("nivel", 1)):
		return int(ia.get("nivel", 1)) > int(ib.get("nivel", 1))
	return String(ia.get("nome", "")) < String(ib.get("nome", ""))

func _ordem_slot(aceita: String) -> int:
	var i := 0
	for s in Catalogo.slots():
		if String(s.get("aceita", s.id)) == aceita:
			return i
		i += 1
	return 99

func _ordem_raridade(id: String) -> int:
	var i := 0
	for r in Catalogo.raridades():
		if r.id == id:
			return i
		i += 1
	return 0

func _filtro_textura(c: Celula) -> void:
	var t := ICONES.textura(c.id) if c.id != "" else null
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if t != null and t.get_width() < 32 else CanvasItem.TEXTURE_FILTER_LINEAR

func _tecla_do_atalho(id: String) -> String:
	for s in Inventario.atalhos():
		if Inventario.item_no_atalho(String(s.acao)) == id:
			return String(s.tecla)
	return ""

# --- selecao ------------------------------------------------------------------------------
func _filtrar(cat: String) -> void:
	filtro = cat
	_pedir()

func _selecionar_peca(uid: int) -> void:
	if sel_tipo != "peca" or sel_uid != uid:
		_msg_texto = ""
	_limpar_selecao()
	sel_tipo = "peca"
	sel_uid = uid
	_pedir()

func _selecionar_pilha(id: String) -> void:
	if sel_tipo != "pilha" or sel_id != id:
		_msg_texto = ""
	_limpar_selecao()
	sel_tipo = "pilha"
	sel_id = id
	_pedir()

## Lugar do corpo: com peca, mostra a peca; vazio, mostra o que da para vestir ali.
func _clicar_slot(slot: String) -> void:
	var p := Inventario.no_slot(slot)
	if not p.is_empty():
		_selecionar_peca(int(p.uid))
		return
	_msg_texto = ""
	_limpar_selecao()
	sel_tipo = "slot"
	sel_slot = slot
	_pedir()

func _acionar_slot(slot: String) -> void:
	var p := Inventario.no_slot(slot)
	if not p.is_empty():
		_mensagem("Tirou %s." % _nome_peca(p), PALE)
		Inventario.desequipar(slot)

# --- cartao -------------------------------------------------------------------------------
func _atualizar_cartao() -> void:
	_limpar(_acoes)
	_limpar(_extra)
	_comparacao.text = ""
	_nota.visible = false
	var compacto := sel_tipo == "slot"
	_cartao.fit_content = compacto
	_cartao.scroll_active = not compacto
	_cartao.size_flags_vertical = Control.SIZE_FILL if compacto else Control.SIZE_EXPAND_FILL
	_espaco.visible = compacto
	match sel_tipo:
		"peca":
			_cartao.text = _cartao_peca(Inventario.peca(sel_uid))
			_comparacao.text = _texto_comparacao(sel_uid)
			_acoes_peca(sel_uid)
		"pilha":
			_cartao.text = _cartao_pilha(sel_id)
			_acoes_pilha(sel_id)
		"slot":
			_cartao.text = _cartao_slot(sel_slot)
			_acoes_slot(sel_slot)
		_:
			_cartao.text = "[color=#9a9aa0]Clique num item da bolsa ou num lugar do corpo para ver o cartão.\n\nDuplo clique veste a peça ou usa o consumível. Duplo clique num lugar do corpo tira a peça.[/color]"
	_msg.text = _msg_texto
	_msg.add_theme_color_override("font_color", _msg_cor)
	_msg.visible = _msg_texto != ""

func _cor_html(c: Color) -> String:
	return "#" + c.to_html(false)

func _nome_peca(p: Dictionary) -> String:
	var ref := int(p.get("refino", 0))
	return ("+%d " % ref if ref > 0 else "") + Catalogo.nome(String(p.get("id", "")))

func _cartao_peca(p: Dictionary) -> String:
	if p.is_empty():
		return ""
	var uid := int(p.uid)
	var it := Catalogo.item(String(p.id))
	var rar := Catalogo.raridade(String(it.get("raridade", "comum")))
	var cor := _cor_html(Catalogo.cor_raridade(String(rar.get("id", "comum"))))
	var t := "[font_size=20][color=%s]%s[/color][/font_size]\n" % [cor, _nome_peca(p)]
	var partes: Array = [String(rar.get("nome", "")), "nível %d" % int(it.get("nivel", 1))]
	var cabe := Catalogo.slots_do_item(it)
	if not cabe.is_empty():
		partes.append(String(Catalogo.slot(cabe[0]).get("nome", cabe[0])))
	if it.get("slot", "") == "arma":
		var ta := Catalogo.tipo_arma(String(it.get("tipo", "")))
		partes.append(String(ta.get("nome", it.get("tipo", ""))) + (" · duas mãos" if int(ta.get("maos", 1)) >= 2 else " · uma mão"))
	elif it.get("slot", "") == "mao_secundaria":
		partes.append(String(Catalogo.tipo_secundaria(String(it.get("tipo", ""))).get("nome", it.get("tipo", ""))))
	if it.has("peso"):
		partes.append("peso " + String(Catalogo.peso(String(it.peso)).get("nome", it.peso)).to_lower())
	t += "[color=#9a9aa0]%s[/color]\n" % " · ".join(partes)
	var nv := int(it.get("nivel", 1))
	if int(Personagem.data.nivel) < nv:
		t += "[color=#ff8a80]Precisa do nível %d.[/color]\n" % nv
	var classes := Catalogo.classes_do_item(it)
	if not classes.is_empty():
		var nomes: Array = []
		for c in classes:
			nomes.append(String(Personagem.classe(String(c)).get("nome", c)))
		var ok: bool = Personagem.data.classe in classes
		t += "[color=%s]Classes: %s[/color]\n" % ["#e0dbcc" if ok else "#ff8a80", ", ".join(nomes)]
	var onde := Inventario.slot_da_peca(uid)
	if onde != "":
		t += "[color=#8cd98c]Vestida (%s)[/color]\n" % Catalogo.slot(onde).get("nome", onde)
	var extra := Catalogo.ocupa_extra(it)
	if not extra.is_empty():
		var nomes_extra: Array = []
		for s in extra:
			nomes_extra.append(String(Catalogo.slot(String(s)).get("nome", s)).to_lower())
		t += "[color=#9a9aa0]Ocupa também: %s.[/color]\n" % ", ".join(nomes_extra)
	# status do cadastro e o que o refino soma
	var base: Dictionary = it.get("status", {})
	if not base.is_empty():
		t += "\n[color=#eec261]Status[/color]\n"
		for k in base:
			t += _linha_status(String(k), float(base[k])) + "\n"
	var ref := int(p.get("refino", 0))
	if ref > 0:
		var com := Inventario.status_da_peca({"id": p.id, "refino": ref})
		var sem := Inventario.status_da_peca({"id": p.id, "refino": 0})
		var ganho: Array = []
		for k in com:
			var dv := float(com[k]) - float(sem.get(k, 0.0))
			if absf(dv) > 0.0001:
				ganho.append(Catalogo.texto_status(String(k), dv))
		if not ganho.is_empty():
			t += "[color=#8cb3f2]Refino +%d: %s[/color]\n" % [ref, ", ".join(ganho)]
	var por: Dictionary = it.get("status_por_refino", {})
	if not por.is_empty():
		var cada: Array = []
		for k in por:
			cada.append(Catalogo.texto_status(String(k), float(por[k])))
		t += "[color=#9a9aa0]A cada +1 de refino: %s[/color]\n" % ", ".join(cada)
	# opcoes sorteadas, com a proficiencia (valor / teto)
	var opcoes: Array = p.get("opcoes", [])
	if not opcoes.is_empty():
		t += "\n[color=#eec261]Opções sorteadas[/color] [color=#9a9aa0](proficiência = valor / teto)[/color]\n"
		for o in opcoes:
			var k := String(o.chave)
			var teto := float(o.get("teto", 0.0))
			var prof := float(o.valor) / teto if teto > 0.0 else 1.0
			var pct: bool = Catalogo.chave(k).get("formato", "int") == "pct"
			var vt := TextoFicha.pct(teto, 1) if pct else TextoFicha.num(teto, 1)
			t += "%s  [color=#9a9aa0]%s de %s · %s[/color]\n" % [_linha_status(k, float(o.valor)), TextoFicha.pct(float(o.valor), 1) if pct else TextoFicha.num(float(o.valor), 1), vt, TextoFicha.pct(prof, 0)]
	# refino e Persistencia
	if Inventario.pode_refinar_item(it):
		var regra: Dictionary = Catalogo.regras().get("refino", {})
		t += "\n[color=#eec261]Refino[/color] +%d de +%d nesta fase (máximo +%d) · Persistência %d / %d\n" % [ref, Inventario.teto_refino(), int(regra.get("maximo", 15)), int(p.get("persistencia", 0)), int(regra.get("persistencia_max", 100))]
	else:
		t += "\n[color=#9a9aa0]Esta peça não se refina.[/color]\n"
	# encaixes
	var n := Inventario.encaixes_da_peca(uid)
	if n > 0:
		var enc: Array = p.get("encaixes", [])
		t += "\n[color=#eec261]Encaixes de cordel[/color] %d / %d\n" % [enc.size(), n]
		for i in n:
			if i < enc.size():
				var cid := String(enc[i])
				t += "◆ %s: %s\n" % [_nome_cordel(cid), _status_texto(Catalogo.status_cordel(cid))]
				for e in Catalogo.item(cid).get("efeitos", []):
					t += "    [color=#8cb3f2]%s[/color]\n" % TextoFicha.texto_efeito(e)
			else:
				t += "[color=#9a9aa0]◇ encaixe livre[/color]\n"
	# conjunto
	var cj := String(it.get("conjunto", ""))
	if cj != "":
		t += _texto_conjunto(cj)
	# efeitos especiais
	var efs: Array = it.get("efeitos", [])
	if not efs.is_empty():
		t += "\n[color=#eec261]Efeitos[/color]\n"
		for e in efs:
			t += "[color=#8cb3f2]%s[/color]\n" % TextoFicha.texto_efeito(e)
	t += _descricao_e_origem(it, rar)
	return t

func _linha_status(k: String, v: float) -> String:
	var s := Catalogo.texto_status(k, v)
	if Catalogo.chave(k).get("formato", "") == "pontos":
		s += " [color=#9a9aa0](≈%s no nível %d)[/color]" % [TextoFicha.pct(Status.pct_bruto(k, v, int(Personagem.data.nivel)), 1), int(Personagem.data.nivel)]
	return s

func _status_texto(st: Dictionary) -> String:
	var partes: Array = []
	for k in st:
		partes.append(Catalogo.texto_status(String(k), float(st[k])))
	return ", ".join(partes) if not partes.is_empty() else "—"

func _nome_cordel(id: String) -> String:
	var it := Catalogo.item(id)
	var nivel := String(Catalogo.nivel_cordel(int(it.get("nivel_cordel", 0))).get("nome", ""))
	var nome := Catalogo.nome(id)
	if nivel == "" or nome.to_lower().contains(nivel.to_lower()):
		return nome
	return "%s (%s)" % [nome, nivel]

func _texto_conjunto(cj: String) -> String:
	var c := Catalogo.conjunto(cj)
	if c.is_empty():
		return ""
	var vestidas := 0
	var nomes: Array = []
	for pid in c.get("pecas", []):
		var tem := false
		for s in Inventario.equipados():
			if String(Inventario.peca(int(Inventario.equipados()[s])).get("id", "")) == String(pid):
				tem = true
		if tem:
			vestidas += 1
		nomes.append(("[color=#8cd98c]%s[/color]" if tem else "[color=#9a9aa0]%s[/color]") % Catalogo.nome(String(pid)))
	var t := "\n[color=#eec261]Conjunto: %s[/color] %d / %d\n" % [c.get("nome", cj), vestidas, c.get("pecas", []).size()]
	t += ", ".join(nomes) + "\n"
	for b in c.get("bonus", []):
		var ativo := vestidas >= int(b.get("pecas", 99))
		var cor := "#8cd98c" if ativo else "#77777c"
		t += "[color=%s]%d peças: %s[/color]\n" % [cor, int(b.get("pecas", 0)), _desc_bonus(b)]
	return t

func _desc_bonus_conjunto(cj: String, pecas: int) -> String:
	for b in Catalogo.conjunto(cj).get("bonus", []):
		if int(b.get("pecas", 0)) == pecas:
			return _desc_bonus(b)
	return ""

## Um bonus de conjunto: o "desc" do cadastro ou os status e efeitos montados.
func _desc_bonus(b: Dictionary) -> String:
	if String(b.get("desc", "")) != "":
		return String(b.desc)
	var partes: Array = []
	var st: Dictionary = b.get("status", {})
	if not st.is_empty():
		partes.append(_status_texto(st))
	for e in b.get("efeitos", []):
		partes.append(TextoFicha.texto_efeito(e))
	return " ".join(partes)

func _descricao_e_origem(it: Dictionary, rar: Dictionary) -> String:
	var t := ""
	var desc := String(it.get("desc", it.get("descricao", "")))
	if desc != "":
		t += "\n[i]%s[/i]\n" % desc
	var origem := String(it.get("origem", it.get("de_onde", "")))
	if origem == "" and not rar.is_empty() and it.get("categoria", "") == "equipamento":
		origem = String(rar.get("de_onde", ""))
	if origem != "":
		t += "[color=#9a9aa0]Onde se acha: %s[/color]\n" % origem
	return t

func _cartao_pilha(id: String) -> String:
	var it := Catalogo.info(id)
	var cat := String(it.get("categoria", ""))
	var rar := Catalogo.raridade(String(it.get("raridade", "comum"))) if it.has("raridade") else {}
	var cor := _cor_html(ICONES.cor(id))
	var t := "[font_size=20][color=%s]%s[/color][/font_size]\n" % [cor, Catalogo.nome(id)]
	var partes: Array = [String(Catalogo.regras().get("categorias", {}).get(cat, {}).get("nome", cat))]
	if not rar.is_empty():
		partes.append(String(rar.get("nome", "")))
	if it.has("nivel"):
		partes.append("nível %d" % int(it.nivel))
	t += "[color=#9a9aa0]%s[/color]\n" % " · ".join(partes)
	var qtd := Inventario.quantidade(id)
	t += "Na bolsa: [b]%s[/b]%s\n" % [TextoFicha.num(qtd), (" [color=#9a9aa0](até %d por pilha)[/color]" % int(it.pilha_max)) if it.has("pilha_max") else ""]
	match cat:
		"consumivel":
			if int(Personagem.data.nivel) < int(it.get("nivel", 1)):
				t += "[color=#ff8a80]Precisa do nível %d.[/color]\n" % int(it.get("nivel", 1))
			t += "\n[color=#eec261]Ao usar[/color]\n"
			for linha in TextoFicha.texto_uso(it.get("uso", {}), id):
				t += linha + "\n"
			var tecla := _tecla_do_atalho(id)
			if tecla != "":
				t += "[color=#8cd98c]No atalho %s.[/color]\n" % tecla
		"cordel":
			var onde: Array = []
			for s in it.get("encaixa_em", []):
				var ss := Catalogo.slots_que_aceitam(String(s))
				onde.append(String(Catalogo.slot(ss[0] if not ss.is_empty() else String(s)).get("nome", s)).to_lower())
			var nivel_c := Catalogo.nivel_cordel(int(it.get("nivel_cordel", 0)))
			t += "[color=#9a9aa0]%s · encaixa em: %s[/color]\n" % [nivel_c.get("nome", ""), ", ".join(onde) if not onde.is_empty() else "qualquer peça"]
			t += "\n[color=#eec261]Engastado[/color]\n%s\n" % _status_texto(Catalogo.status_cordel(id))
			for e in it.get("efeitos", []):
				t += "[color=#8cb3f2]%s[/color]\n" % TextoFicha.texto_efeito(e)
			var regra: Dictionary = Catalogo.regras().get("cordeis", {})
			var acima := Catalogo.cordel_acima(id)
			if acima != "":
				var custos: Array = regra.get("reeditar_custo_reis", [100])
				var custo := int(custos[clampi(int(it.get("nivel_cordel", 0)), 0, custos.size() - 1)]) if not custos.is_empty() else 0
				t += "\n[color=#9a9aa0]Reeditar: %d iguais viram 1 %s (%s réis).[/color]\n" % [int(regra.get("reeditar_quantidade", 3)), _nome_cordel(acima), TextoFicha.num(custo)]
			var folheto := String(it.get("folheto", ""))
			if folheto != "":
				var imp: Dictionary = regra.get("imprimir", {})
				var pede: Array = ["%d %s (tem %d)" % [int(imp.get("folhetos", 5)), Catalogo.nome(folheto), Inventario.quantidade(folheto)]]
				var itens: Dictionary = imp.get("itens", {})
				for m in itens:
					pede.append("%d %s (tem %d)" % [int(itens[m]), Catalogo.nome(String(m)), Inventario.quantidade(String(m))])
				t += "[color=#9a9aa0]Imprimir: %s.[/color]\n" % ", ".join(pede)
			else:
				t += "[color=#9a9aa0]Não se imprime: só cai pronto.[/color]\n"
			t += "[color=#9a9aa0]Engastar é para sempre; retirar custa %s réis e devolve o cordel inteiro em %s das vezes.[/color]\n" % [TextoFicha.num(int(regra.get("retirar_custo_reis", 200))), TextoFicha.pct(float(regra.get("retirar_chance", 0.7)), 0)]
		"historia":
			t += "[color=#9a9aa0]Item de história: não se vende nem se descarta.[/color]\n"
	if it.has("preco"):
		t += "[color=#9a9aa0]Preço: %s réis.[/color]\n" % TextoFicha.num(int(it.preco))
	t += _descricao_e_origem(it, {})
	return t

func _cartao_slot(slot: String) -> String:
	var s := Catalogo.slot(slot)
	var t := "[font_size=20][color=#eec261]%s[/color][/font_size]\n" % s.get("nome", slot)
	t += "[color=#9a9aa0]Lugar vazio%s[/color]\n\n" % (" · aparece no boneco" if String(s.get("camada", "")) != "" else " · não aparece no boneco")
	t += String(s.get("resumo", "")) + "\n"
	var tapados := Inventario.slots_tapados()
	if tapados.has(slot):
		var quem := Inventario.no_slot(String(tapados[slot]))
		t += "\n[color=#ff8a80]Tapado por %s.[/color] Vestir algo aqui tira essa peça.\n" % _nome_peca(quem)
	var cabem := _pecas_que_cabem(slot)
	t += "\n[color=#eec261]Peças da bolsa que cabem aqui[/color]\n"
	if cabem.is_empty():
		t += "[color=#9a9aa0]Nenhuma.[/color]\n"
	return t

func _pecas_que_cabem(slot: String) -> Array:
	var out: Array = []
	for p in Inventario.pecas_na_bolsa():
		if slot in Catalogo.slots_do_item(Catalogo.item(String(p.id))):
			out.append(p)
	out.sort_custom(_antes)
	return out

# --- comparacao ---------------------------------------------------------------------------
## Bonus dos itens com outra roupa no corpo, sem os efeitos temporarios. Usa a mesma soma do
## Inventario (pecas, refino, opcoes, cordeis e conjuntos) trocando o equipamento so durante a conta.
func _bonus_com_equipado(equipado: Dictionary) -> Dictionary:
	var guardado: Dictionary = Personagem.data.equipado
	Personagem.data.equipado = equipado
	var b: Dictionary = Inventario._somar(false).bonus
	Personagem.data.equipado = guardado
	return b

## O equipamento depois de vestir a peca, como Inventario.equipar() faria: o lugar livre que
## serve (ou o primeiro), e sai o que estava nele, nos lugares que ela ocupa e quem a tapava.
func _equipado_vestindo(uid: int) -> Dictionary:
	var it := Inventario.item_da_peca(uid)
	var cabe := Catalogo.slots_do_item(it)
	var eq: Dictionary = Personagem.data.equipado.duplicate()
	if cabe.is_empty():
		return eq
	var slot: String = cabe[0]
	for s in cabe:
		if not eq.has(s):
			slot = s
			break
	var liberar: Array = [slot] + Catalogo.ocupa_extra(it)
	for s in eq.keys():
		var outro := Inventario.item_da_peca(int(eq[s]))
		if int(eq[s]) == uid or s in liberar or slot in Catalogo.ocupa_extra(outro):
			eq.erase(s)
	eq[slot] = uid
	return eq

func _texto_comparacao(uid: int) -> String:
	var it := Inventario.item_da_peca(uid)
	if it.is_empty():
		return ""
	var agora := Personagem.derivados_com_itens(_bonus_com_equipado(Personagem.data.equipado))
	var depois: Dictionary
	var titulo := ""
	var onde := Inventario.slot_da_peca(uid)
	if onde != "":
		var sem: Dictionary = Personagem.data.equipado.duplicate()
		sem.erase(onde)
		depois = Personagem.derivados_com_itens(_bonus_com_equipado(sem))
		titulo = "Se tirar"
	else:
		var eq := _equipado_vestindo(uid)
		depois = Personagem.derivados_com_itens(_bonus_com_equipado(eq))
		var saem: Array = []
		for s in Personagem.data.equipado:
			if not eq.has(s) or int(eq[s]) != int(Personagem.data.equipado[s]):
				saem.append(_nome_peca(Inventario.peca(int(Personagem.data.equipado[s]))))
		titulo = "Se vestir" + ((" (sai %s)" % ", ".join(saem)) if not saem.is_empty() else "")
	var partes: Array = []
	for a in Personagem.ATRIBUTOS:
		var dv := int(depois.atributos_total.get(a, 0)) - int(agora.atributos_total.get(a, 0))
		if dv != 0:
			partes.append(_cor_dif(dv > 0, "%s %s" % [Personagem.atributo_info(a).get("sigla", a), TextoFicha.num_sinal(dv)]))
	for c in COMPARAR:
		var k: String = c[0]
		var a := float(agora.get(k, 0.0))
		var b := float(depois.get(k, 0.0))
		if absf(b - a) < 0.0005:
			continue
		var melhor: bool = (b < a) if c[3] else (b > a)
		var txt := ""
		match String(c[2]):
			"int":
				txt = "%s %s [color=#9a9aa0](%s)[/color]" % [c[1], TextoFicha.num_sinal(b - a), TextoFicha.num(b)]
				if k in ["armadura", "resistencia"]:
					var nv := int(Personagem.data.nivel)
					txt = "%s %s [color=#9a9aa0](segura %s no seu nível)[/color]" % [c[1], TextoFicha.num_sinal(b - a), TextoFicha.pct(Status.reducao(b, nv))]
			"pct":
				txt = "%s %s [color=#9a9aa0](%s)[/color]" % [c[1], TextoFicha.pct_sinal(b - a), TextoFicha.pct(b)]
			"mult":
				txt = "%s %s" % [c[1], TextoFicha.pct_sinal(b / a - 1.0 if a != 0.0 else b, 1)]
			_:
				txt = "%s %s [color=#9a9aa0](%s)[/color]" % [c[1], TextoFicha.num_sinal(b - a, 1), TextoFicha.num(b, 1)]
		partes.append(_cor_dif(melhor, txt))
	if partes.is_empty():
		return "[color=#eec261]%s:[/color] [color=#9a9aa0]nada muda nos números.[/color]" % titulo
	return "[color=#eec261]%s:[/color] %s" % [titulo, "  ·  ".join(partes)]

func _cor_dif(melhor: bool, txt: String) -> String:
	return "[color=%s]%s[/color]" % ["#8cd98c" if melhor else "#ff8a80", txt]

# --- acoes --------------------------------------------------------------------------------
func _acoes_peca(uid: int) -> void:
	var p := Inventario.peca(uid)
	if p.is_empty():
		return
	var it := Catalogo.item(String(p.id))
	var onde := Inventario.slot_da_peca(uid)
	if onde != "":
		_acao("Tirar", func(): _mensagem("Tirou %s." % _nome_peca(p), PALE); Inventario.desequipar(onde))
	else:
		var erro := Inventario.pode_equipar(uid)
		_acao("Vestir", func(): _vestir(uid), erro)
	# refino
	if Inventario.pode_refinar_item(it):
		_nota.visible = true
		var c := Inventario.custo_refino(uid)
		var alvo := int(p.get("refino", 0)) + 1
		var erro := Inventario.pode_refinar(uid)
		var b := _acao("Refinar para +%d (%s)" % [alvo, TextoFicha.pct(float(c.chance), 0)], func(): _refinar(uid), erro)
		var custo: Array = ["%s réis (tem %s)" % [TextoFicha.num(int(c.reis)), TextoFicha.num(Inventario.quantidade("reis"))]]
		for m in c.itens:
			custo.append("%d %s (tem %d)" % [int(c.itens[m]), Catalogo.nome(String(m)), Inventario.quantidade(String(m))])
		var regra: Dictionary = Catalogo.regras().get("refino", {})
		var aviso := "Chance %s · Persistência %d/%d (cheia, o próximo dá certo) · custo: %s." % [TextoFicha.pct(float(c.chance), 0), int(c.persistencia), int(regra.get("persistencia_max", 100)), ", ".join(custo)]
		if alvo >= int(regra.get("volta_a_partir_de", 11)):
			aviso += " Se falhar, volta 1 nível."
		else:
			aviso += " A falha só gasta o material."
		b.tooltip_text = aviso + ("\n" + erro if erro != "" else "")
		_extra.add_child(_rotulo(aviso if erro == "" else "%s %s" % [aviso, erro], 11, GREY if erro == "" else RED))
	# cordeis
	var n := Inventario.encaixes_da_peca(uid)
	if n > 0:
		_nota.visible = true
		var enc: Array = p.get("encaixes", [])
		var livre := enc.size() < n
		_acao("Engastar cordel" if not _mostrar_engaste else "Fechar a lista de cordéis", func(): _mostrar_engaste = not _mostrar_engaste; _pedir(), "" if livre else "A peça não tem encaixe livre.")
		var retirar := int(Catalogo.regras().get("cordeis", {}).get("retirar_custo_reis", 200))
		for i in enc.size():
			var indice := i
			_acao("Retirar %s (%s réis)" % [Catalogo.nome(String(enc[i])), TextoFicha.num(retirar)], func(): _retirar(uid, indice))
		if _mostrar_engaste and livre:
			var algum := false
			for cid in Inventario.pilhas("cordel"):
				if Inventario.pode_engastar(uid, String(cid)) != "":
					continue
				algum = true
				var cordel := String(cid)
				var b := _button("Engastar %s: %s" % [_nome_cordel(cordel), _status_texto(Catalogo.status_cordel(cordel))], func(): _engastar(uid, cordel))
				b.alignment = HORIZONTAL_ALIGNMENT_LEFT
				b.clip_text = true
				b.add_theme_font_size_override("font_size", 12)
				_extra.add_child(b)
			if not algum:
				_extra.add_child(_rotulo("Nenhum cordel da bolsa cabe nesta peça.", 12, GREY))
			else:
				_extra.add_child(_rotulo("Engastar é para sempre (retirar custa réis e pode rasgar o cordel).", 11, GREY))
	# descartar
	_descartar_ou_confirmar(uid)

func _descartar_ou_confirmar(uid: int) -> void:
	if _confirmar_descarte == uid:
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 6)
		linha.add_child(_rotulo("Descartar %s para sempre?" % _nome_peca(Inventario.peca(uid)), 12, RED))
		linha.add_child(_button("Sim, descartar", func(): _descartar(uid)))
		linha.add_child(_button("Não", func(): _confirmar_descarte = 0; _pedir()))
		_extra.add_child(linha)
	else:
		_acao("Descartar", func(): _confirmar_descarte = uid; _pedir())

func _acoes_pilha(id: String) -> void:
	match Catalogo.categoria(id):
		"consumivel":
			_acao("Usar", func(): _usar(id), _motivo_usar(id))
			for s in Inventario.atalhos():
				var acao := String(s.acao)
				var aqui := Inventario.item_no_atalho(acao) == id
				var b := _acao("Atalho %s" % s.tecla, func(): Inventario.por_no_atalho(acao, id); _mensagem("%s no atalho %s." % [Catalogo.nome(id), s.tecla], GREEN))
				if aqui:
					b.disabled = true
					b.tooltip_text = "Já está no atalho %s." % s.tecla
				elif Inventario.item_no_atalho(acao) != "":
					b.tooltip_text = "Troca %s por %s." % [Catalogo.nome(Inventario.item_no_atalho(acao)), Catalogo.nome(id)]
			var tecla := _tecla_do_atalho(id)
			if tecla != "":
				for s in Inventario.atalhos():
					if String(s.tecla) == tecla:
						var acao := String(s.acao)
						_acao("Tirar do atalho %s" % tecla, func(): Inventario.por_no_atalho(acao, ""))
		"cordel":
			_nota.visible = true
			var acima := Catalogo.cordel_acima(id)
			if acima != "":
				_acao("Reeditar (%d → 1 %s)" % [int(Catalogo.regras().get("cordeis", {}).get("reeditar_quantidade", 3)), String(Catalogo.nivel_cordel(int(Catalogo.item(acima).get("nivel_cordel", 0))).get("nome", ""))], func(): _reeditar(id))
			if String(Catalogo.item(id).get("folheto", "")) != "":
				_acao("Imprimir mais um", func(): _imprimir(id), Inventario.pode_imprimir(id))
			# engastar a partir do cordel: as pecas (vestidas ou na bolsa) com encaixe livre que servem
			var alvos: Array = []
			for p in Inventario.pecas():
				if Inventario.pode_engastar(int(p.uid), id) == "":
					alvos.append(p)
			for p in alvos.slice(0, 6):
				var uid := int(p.uid)
				var b := _button("Engastar em %s%s" % [_nome_peca(p), " (vestida)" if Inventario.esta_equipada(uid) else ""], func(): _engastar(uid, id))
				b.alignment = HORIZONTAL_ALIGNMENT_LEFT
				b.add_theme_font_size_override("font_size", 12)
				_extra.add_child(b)
			if alvos.is_empty():
				_extra.add_child(_rotulo("Nenhuma peça sua tem encaixe livre para este cordel.", 12, GREY))

func _acoes_slot(slot: String) -> void:
	for p in _pecas_que_cabem(slot).slice(0, 8):
		var uid := int(p.uid)
		var b := _button("%s%s" % [_nome_peca(p), "" if Inventario.pode_equipar(uid, slot) == "" else " · " + Inventario.pode_equipar(uid, slot)], func(): _selecionar_peca(uid))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_color_override("font_color", ICONES.cor(String(p.id)))
		b.add_theme_font_size_override("font_size", 12)
		_extra.add_child(b)

## Botao de acao. Com `erro`, fica desligado e o motivo aparece ao passar o mouse.
func _acao(texto: String, cb: Callable, erro := "") -> Button:
	var b := _button(texto, cb)
	b.add_theme_font_size_override("font_size", 13)
	if erro != "":
		b.disabled = true
		b.tooltip_text = erro
	_acoes.add_child(b)
	return b

func _motivo_usar(id: String) -> String:
	var e := Inventario.pode_usar(id)
	return "" if e == "A vida já está cheia." else e

func _mensagem(texto: String, cor: Color) -> void:
	_msg_texto = texto
	_msg_cor = cor
	if _msg:
		_msg.text = texto
		_msg.add_theme_color_override("font_color", cor)
		_msg.visible = texto != ""

func _vestir(uid: int) -> void:
	var p := Inventario.peca(uid)
	var erro := Inventario.equipar(uid)
	if erro != "":
		_mensagem(erro, RED)
	else:
		_mensagem("Vestiu %s." % _nome_peca(p), GREEN)

func _usar(id: String) -> void:
	if Catalogo.categoria(id) != "consumivel":
		return
	var erro := Inventario.pode_usar(id)
	if erro != "":
		_mensagem(erro, RED)
		_pedir()
		return
	if Inventario.usar(id, null, false):
		_mensagem("Usou %s (%d restantes)." % [Catalogo.nome(id), Inventario.quantidade(id)], GREEN)

func _refinar(uid: int) -> void:
	var r := Inventario.refinar(uid)
	_mensagem(String(r.get("msg", "")), GREEN if r.get("ok", false) else RED)

func _engastar(uid: int, cordel: String) -> void:
	var erro := Inventario.engastar(uid, cordel)
	_mostrar_engaste = false
	if erro != "":
		_mensagem(erro, RED)
	else:
		_mensagem("%s engastado em %s." % [Catalogo.nome(cordel), _nome_peca(Inventario.peca(uid))], GREEN)
	if sel_tipo == "pilha" and Inventario.quantidade(cordel) <= 0:
		_selecionar_peca(uid)

func _retirar(uid: int, indice: int) -> void:
	var r := Inventario.retirar_cordel(uid, indice)
	_mensagem(String(r.get("msg", "")), GREEN if r.get("devolvido", false) else (RED if not r.get("ok", false) else GOLD))

func _reeditar(id: String) -> void:
	var acima := Catalogo.cordel_acima(id)
	var erro := Inventario.reeditar(id)
	if erro != "":
		_mensagem(erro, RED)
		_pedir()
	else:
		_mensagem("Reeditado: %s." % _nome_cordel(acima), GREEN)
		if Inventario.quantidade(id) <= 0:
			_selecionar_pilha(acima)

func _imprimir(id: String) -> void:
	var erro := Inventario.imprimir(id)
	_mensagem(erro if erro != "" else "Imprimiu %s." % _nome_cordel(id), RED if erro != "" else GREEN)

func _descartar(uid: int) -> void:
	var nome := _nome_peca(Inventario.peca(uid))
	_confirmar_descarte = 0
	Inventario.descartar_peca(uid)
	_mensagem("Descartou %s." % nome, GREY)

# --- comum ----------------------------------------------------------------------------------
func _limpar(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

func _texto_rico(tamanho: int) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r.add_theme_font_size_override("normal_font_size", tamanho)
	r.add_theme_font_size_override("bold_font_size", tamanho + 1)
	r.add_theme_font_size_override("italics_font_size", tamanho)
	r.add_theme_color_override("default_color", PALE)
	r.focus_mode = Control.FOCUS_NONE
	return r

func _label(text: String, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	return l

func _rotulo(text: String, tamanho: int, cor: Color) -> Label:
	var l := _label(text, tamanho, cor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	return b

## Uma casa da grade ou do boneco: icone do item (ou a sigla do lugar vazio), quantidade,
## refino, tecla do atalho, tapado e selecao. Clique escolhe; duplo clique veste ou usa.
class Celula extends Control:
	signal clicada
	signal acionada
	var id := ""
	var qtd := 0
	var refino := 0
	var vazio := ""
	var tapado := false
	var escolhida := false
	var apagada := false
	var marca := ""
	var _sobre := false

	func _init() -> void:
		custom_minimum_size = Vector2(56, 56)
		mouse_filter = Control.MOUSE_FILTER_STOP
		clip_contents = true
		mouse_entered.connect(func(): _sobre = true; queue_redraw())
		mouse_exited.connect(func(): _sobre = false; queue_redraw())

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			if ev.double_click:
				acionada.emit()
			else:
				clicada.emit()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var f := ThemeDB.fallback_font
		if id == "":
			draw_rect(r, Color(0.1, 0.095, 0.11))
			draw_rect(r.grow(-0.5), Color(0.32, 0.3, 0.3), false, 1.0)
			if vazio != "" and not tapado:
				draw_string(f, Vector2(0, r.size.y * 0.5 + 5), vazio, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14, Color(0.36, 0.35, 0.37))
		else:
			ICONES.desenhar(self, id, r, apagada)
		if tapado:
			draw_rect(r, Color(0, 0, 0, 0.45))
			var i := -int(r.size.y)
			while i < int(r.size.x):
				draw_line(Vector2(i, r.size.y), Vector2(i + r.size.y, 0), Color(0.6, 0.5, 0.4, 0.35), 1.0)
				i += 8
			draw_string_outline(f, Vector2(0, r.size.y * 0.5 + 4), "tapado", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 11, 3, Color(0.05, 0.05, 0.06))
			draw_string(f, Vector2(0, r.size.y * 0.5 + 4), "tapado", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 11, Color(0.85, 0.75, 0.6))
		if qtd > 1:
			_texto(Vector2(0, r.size.y - 4), str(qtd), 12, Color(0.96, 0.93, 0.85), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 4)
		if refino > 0:
			_texto(Vector2(4, 13), "+%d" % refino, 11, Color(0.55, 0.8, 1.0))
		if marca != "":
			_texto(Vector2(0, 13), marca, 11, Color(0.93, 0.76, 0.38), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 4)
		if escolhida:
			draw_rect(r.grow(-1.0), Color.WHITE, false, 2.0)
		elif _sobre:
			draw_rect(r.grow(-0.5), Color(1, 1, 1, 0.4), false, 1.0)

	func _texto(p: Vector2, s: String, tamanho: int, cor: Color, alin := HORIZONTAL_ALIGNMENT_LEFT, largura := -1.0) -> void:
		var f := ThemeDB.fallback_font
		draw_string_outline(f, p, s, alin, largura, tamanho, 3, Color(0.04, 0.04, 0.05))
		draw_string(f, p, s, alin, largura, tamanho, cor)
