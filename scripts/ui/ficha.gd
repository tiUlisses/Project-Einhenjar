class_name FichaPersonagem
extends CanvasLayer
## Ficha do personagem: atributos (P), arvore de habilidades (K), vertente e talentos,
## status completo e inventario (I).
##
## Atributos: distribui os pontos ganhos por nivel (custo sobe com o valor, como no
## Ragnarok), com previa dos numeros antes de aplicar.
## Habilidades: arvore da classe (base, duas linhas e as especializacoes), aprender e
## aprimorar com pontos de habilidade, e escolher o que vai em cada tecla.
## Vertente: o tipo de arvore dentro da classe (nivel 5), talentos em camadas, maestria e a
## suprema do nivel 20 (tecla Z). Sem vertentes cadastradas, mostra "em breve".
## Status: todos os numeros de Personagem.derivados(), com o que vem dos itens a parte e uma
## dica em cada linha. Inventario: scripts/ui/inventario.gd.
## Regras nos autoloads Personagem e Inventario; textos em TextoFicha.

signal fechou

const BOLSA := preload("res://scripts/ui/inventario.gd")
## Abas, na ordem do TabContainer (P e K ficam no 0 e no 1, como os testes esperam).
const ABA_ATRIBUTOS := 0
const ABA_HABILIDADES := 1
const ABA_VERTENTE := 2
const ABA_STATUS := 3
const ABA_INVENTARIO := 4
const GOLD := Color(0.93, 0.76, 0.38)
const PALE := Color(0.88, 0.86, 0.8)
const GREY := Color(0.6, 0.6, 0.62)
const RED := Color(1.0, 0.45, 0.4)
const GREEN := Color(0.55, 0.85, 0.55)
const NOME_TECLA := {"esquiva": "Espaço", "hab_1": "Q", "hab_2": "E", "hab_3": "F", "hab_4": "T", "suprema": "Z"}
const TECLA_CURTA := {"esquiva": "Esp", "hab_1": "Q", "hab_2": "E", "hab_3": "F", "hab_4": "T", "suprema": "Z"}
## Cor de fundo e de borda de cada estado na arvore.
const COR_ESTADO := {
	"maxima": [Color(0.13, 0.24, 0.14), Color(0.55, 0.85, 0.55)],
	"aprendida": [Color(0.12, 0.2, 0.13), Color(0.45, 0.7, 0.45)],
	"disponivel": [Color(0.24, 0.19, 0.08), Color(0.93, 0.76, 0.38)],
	"nivel": [Color(0.13, 0.12, 0.14), Color(0.42, 0.3, 0.3)],
	"requisito": [Color(0.13, 0.12, 0.14), Color(0.42, 0.3, 0.3)],
	"etapa": [Color(0.1, 0.1, 0.11), Color(0.24, 0.24, 0.26)],
	"em_breve": [Color(0.11, 0.11, 0.13), Color(0.3, 0.3, 0.34)],
}

var aba_inicial := 0
var _abas: TabContainer
var _cabecalho: RichTextLabel
# atributos
var _pendente := {}
var _attr_val := {}
var _attr_custo := {}
var _attr_pontos: Label
var _attr_derivados: RichTextLabel
var _attr_erro: Label
# habilidades
var _hab_pontos: Label
var _barra: HBoxContainer
var _arvore: HBoxContainer
var _detalhe: RichTextLabel
var _acoes: VBoxContainer
var _selecionada := ""
# vertente
var _vt_pontos: Label
var _vt_devolver: Button
var _vt_lista: VBoxContainer
var _vt_arvore: VBoxContainer
var _vt_detalhe: RichTextLabel
var _vt_acoes: VBoxContainer
var _vt_vista := ""          ## vertente mostrada no meio (a escolhida ou a que o jogador quer ver)
var _vt_sel := ""            ## talento ou suprema mostrado a direita
# status
var _st_topo: Label
var _st_colunas: Array = []
var _st_sujo := false
var _st_espera := 0.0
# inventario
var _bolsa: Node
var _atualizar_pendente := false

func _ready() -> void:
	layer = 22
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_abas.current_tab = clampi(aba_inicial, 0, _abas.get_tab_count() - 1)
	# adiado: os botoes que mudam a ficha sao recriados, e nao podem sumir no meio do proprio sinal
	Personagem.mudou.connect(_pedir_atualizacao)
	Inventario.mudou.connect(_pedir_atualizacao)
	# efeitos temporarios mudam o status a toda hora no coop: a aba Status se refaz com folga
	Inventario.bonus_mudou.connect(_sujar_status)
	_desfazer()
	_atualizar()

func _exit_tree() -> void:
	if Personagem.mudou.is_connected(_pedir_atualizacao):
		Personagem.mudou.disconnect(_pedir_atualizacao)
	if Inventario.mudou.is_connected(_pedir_atualizacao):
		Inventario.mudou.disconnect(_pedir_atualizacao)
	if Inventario.bonus_mudou.is_connected(_sujar_status):
		Inventario.bonus_mudou.disconnect(_sujar_status)

func _process(delta: float) -> void:
	_st_espera = maxf(0.0, _st_espera - delta)
	if _st_sujo and _st_espera <= 0.0:
		_st_sujo = false
		_st_espera = 0.5
		_atualizar_status()

func _sujar_status() -> void:
	_st_sujo = true

## Refaz a ficha no fim do quadro, uma vez so, por mais sinais que cheguem.
func _pedir_atualizacao() -> void:
	if _atualizar_pendente:
		return
	_atualizar_pendente = true
	_atualizar.call_deferred()

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.62)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#102328f9")
	sb.border_color = Color("#958364")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", sb)
	panel.custom_minimum_size = Vector2(1220, 680)
	bg.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)
	var topo := HBoxContainer.new()
	col.add_child(topo)
	_cabecalho = _texto_rico(15)
	_cabecalho.fit_content = true
	_cabecalho.scroll_active = false
	topo.add_child(_cabecalho)
	var sair := _button("Fechar (Esc)", close)
	sair.focus_mode = Control.FOCUS_ALL
	topo.add_child(sair)
	_abas = TabContainer.new()
	_abas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_abas.get_tab_bar().focus_mode = Control.FOCUS_ALL
	_abas.add_theme_stylebox_override("panel", BOLSA.estilo(Color("#132a2e"), Color("#416065"), 3))
	_abas.add_theme_stylebox_override("tab_selected", BOLSA.estilo(Color("#315056"), Color("#b89762"), 7))
	_abas.add_theme_stylebox_override("tab_unselected", BOLSA.estilo(Color("#1b3338"), Color("#385056"), 7))
	_abas.add_theme_color_override("font_selected_color", Color("#f5d99f"))
	col.add_child(_abas)
	_aba_atributos()
	_aba_habilidades()
	_aba_vertente()
	_aba_status()
	_bolsa = BOLSA.new()
	_aba("Inventário (I)").add_child(_bolsa)

func _aba(titulo: String) -> MarginContainer:
	var m := MarginContainer.new()
	m.name = titulo
	for lado in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + lado, 10)
	_abas.add_child(m)
	return m

# --- atributos ------------------------------------------------------------------------
func _aba_atributos() -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	_aba("Atributos (P)").add_child(h)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(620, 0)
	v.add_theme_constant_override("separation", 7)
	h.add_child(v)
	_attr_pontos = _label("", 18, GOLD)
	v.add_child(_attr_pontos)
	for a in Personagem.ATRIBUTOS:
		var info := Personagem.atributo_info(a)
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 8)
		linha.tooltip_text = "\n".join(info.get("efeitos", []))
		linha.mouse_filter = Control.MOUSE_FILTER_PASS
		v.add_child(linha)
		var sig := _label(info.get("sigla", a.to_upper()), 17, GOLD)
		sig.custom_minimum_size = Vector2(46, 0)
		linha.add_child(sig)
		var nome := _label("%s · %s" % [info.get("nome", a), info.get("resumo", "")], 13, PALE)
		nome.custom_minimum_size = Vector2(300, 0)
		nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nome.tooltip_text = linha.tooltip_text
		nome.mouse_filter = Control.MOUSE_FILTER_PASS
		linha.add_child(nome)
		linha.add_child(_button("−", func(): _mudar_atributo(a, -1)))
		var val := _label("", 17, Color.WHITE)
		val.custom_minimum_size = Vector2(70, 0)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_attr_val[a] = val
		linha.add_child(val)
		linha.add_child(_button("+", func(): _mudar_atributo(a, 1)))
		var custo := _label("", 12, GREY)
		custo.custom_minimum_size = Vector2(90, 0)
		_attr_custo[a] = custo
		linha.add_child(custo)
	var botoes := HBoxContainer.new()
	botoes.add_theme_constant_override("separation", 8)
	v.add_child(botoes)
	botoes.add_child(_button("Aplicar", aplicar_atributos))
	botoes.add_child(_button("Desfazer", func(): _desfazer(); _atualizar_atributos()))
	botoes.add_child(_button("Redistribuir tudo (grátis na demo)", func(): Personagem.redistribuir_atributos(); _desfazer()))
	_attr_erro = _label("", 13, RED)
	v.add_child(_attr_erro)
	var nota := _label("Cada nível dá 3 pontos (mais 1 a cada 5 níveis). Subir um atributo custa 2 pontos até o 10, 3 até o 20, e assim por diante: especializar fica caro, como no Ragnarok. Passe o mouse num atributo para ver o que ele faz. Todos os números, com o que vem dos itens, estão na aba Status.", 12, GREY)
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(nota)
	_attr_derivados = _texto_rico(14)
	h.add_child(_attr_derivados)

func _desfazer() -> void:
	_pendente.clear()
	for a in Personagem.ATRIBUTOS:
		_pendente[a] = Personagem.atributo(a)
	if _attr_erro:
		_attr_erro.text = ""

func _custo_pendente() -> int:
	var t := 0
	for a in Personagem.ATRIBUTOS:
		t += Personagem.custo_ate(Personagem.atributo(a), int(_pendente[a]))
	return t

func _mudar_atributo(a: String, passo: int) -> void:
	var v := int(_pendente[a]) + passo
	if v < Personagem.atributo(a) or v > Personagem.teto_atributo():
		return
	if passo > 0 and _custo_pendente() + Personagem.custo_subir(int(_pendente[a])) > int(Personagem.data.pontos_atributo):
		_attr_erro.text = "Pontos insuficientes para subir %s." % Personagem.atributo_info(a).get("sigla", a)
		return
	_pendente[a] = v
	_attr_erro.text = ""
	_atualizar_atributos()

func aplicar_atributos() -> void:
	var erro := Personagem.aplicar_atributos(_pendente)
	_attr_erro.text = erro
	if erro == "":
		_desfazer()
	_atualizar_atributos()

func _atualizar_atributos() -> void:
	var livres := int(Personagem.data.pontos_atributo)
	var gasto := _custo_pendente()
	_attr_pontos.text = "Pontos de atributo: %d%s" % [livres - gasto, ("  (%d reservados, clique em Aplicar)" % gasto) if gasto > 0 else ""]
	for a in Personagem.ATRIBUTOS:
		var atual := Personagem.atributo(a)
		var p := int(_pendente[a])
		_attr_val[a].text = str(atual) if p == atual else "%d → %d" % [atual, p]
		_attr_val[a].add_theme_color_override("font_color", Color.WHITE if p == atual else GREEN)
		_attr_custo[a].text = "próximo: %d" % Personagem.custo_subir(p) if p < Personagem.teto_atributo() else "no teto"
	_attr_derivados.text = TextoFicha.derivados_bbcode(Personagem.derivados(_pendente), Personagem.classe_atual())

# --- habilidades ----------------------------------------------------------------------
func _aba_habilidades() -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	_aba("Habilidades (K)").add_child(h)
	var esq := VBoxContainer.new()
	esq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	esq.add_theme_constant_override("separation", 6)
	h.add_child(esq)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 10)
	esq.add_child(topo)
	_hab_pontos = _label("", 18, GOLD)
	_hab_pontos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(_hab_pontos)
	topo.add_child(_button("Redistribuir (grátis na demo)", func(): Personagem.redistribuir_habilidades()))
	var dica := _label("Talentos e a suprema do nível 20 (tecla Z) ficam na aba Vertente.", 12, GREY)
	esq.add_child(dica)
	_barra = HBoxContainer.new()
	_barra.add_theme_constant_override("separation", 6)
	esq.add_child(_barra)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	esq.add_child(scroll)
	_arvore = HBoxContainer.new()
	_arvore.add_theme_constant_override("separation", 12)
	scroll.add_child(_arvore)
	var dir := VBoxContainer.new()
	dir.custom_minimum_size = Vector2(340, 0)
	dir.add_theme_constant_override("separation", 6)
	h.add_child(dir)
	_detalhe = _texto_rico(14)
	dir.add_child(_detalhe)
	_acoes = VBoxContainer.new()
	_acoes.add_theme_constant_override("separation", 4)
	dir.add_child(_acoes)

func _atualizar_habilidades() -> void:
	var d := Personagem.data
	_hab_pontos.text = "Pontos de habilidade: %d" % int(d.pontos_habilidade)
	_limpar(_barra)
	for s in Personagem.barra_slots():
		_barra.add_child(_slot_barra(s))
	_limpar(_arvore)
	var cl := Personagem.classe_atual()
	var base := _coluna("Base de %s" % cl.get("nome", ""), "Níveis 1 a 9 · Espaço é comum a todas as classes")
	for h in Personagem.comuns:
		base.add_child(_no(h.id))
	for h in cl.get("habilidades", []):
		base.add_child(_no(h.id))
	for ln in cl.get("linhas", []):
		_coluna_linha(ln)
	if _selecionada == "" or Personagem.habilidade(_selecionada).is_empty():
		_selecionada = "esquiva"
	_mostrar_detalhe()

func _coluna(titulo: String, sub: String) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(250, 0)
	v.add_theme_constant_override("separation", 4)
	_arvore.add_child(v)
	v.add_child(_label(titulo, 16, GOLD))
	var s := _label(sub, 11, GREY)
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s.custom_minimum_size = Vector2(250, 0)
	v.add_child(s)
	return v

func _coluna_linha(ln: Dictionary) -> void:
	var d := Personagem.data
	var nv_linha := Personagem.nivel_da_etapa("linha")
	var v := _coluna("%s · nível %d" % [ln.nome, int(ln.get("nivel", nv_linha))], "%s. Mestre: %s, %s." % [ln.get("papel", ""), ln.get("mestre", "?"), ln.get("regiao", "?")])
	if d.linha == ln.id:
		v.add_child(_label("Linha escolhida", 13, GREEN))
	elif d.linha != "":
		v.add_child(_label("Outra linha escolhida", 12, GREY))
	elif Personagem.pode_escolher_linha(ln.id):
		v.add_child(_button("Escolher esta linha", func(): Personagem.escolher_linha(ln.id)))
	else:
		var aviso := _label("Abre no nível %d (no jogo, pela jornada de classe)" % nv_linha, 12, GREY)
		aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		aviso.custom_minimum_size = Vector2(250, 0)
		v.add_child(aviso)
	for h in ln.get("habilidades", []):
		v.add_child(_no(h.id))
	for fi in ln.get("finais", []):
		var sep := HSeparator.new()
		v.add_child(sep)
		v.add_child(_label("%s · nível %d" % [fi.nome, int(fi.get("nivel", Personagem.nivel_da_etapa("final")))], 14, GOLD))
		var s := _label(fi.get("papel", ""), 11, GREY)
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s.custom_minimum_size = Vector2(250, 0)
		v.add_child(s)
		if d.final == fi.id:
			v.add_child(_label("Especialização escolhida", 12, GREEN))
		elif Personagem.pode_escolher_final(fi.id):
			v.add_child(_button("Escolher esta especialização", func(): Personagem.escolher_final(fi.id)))
		for h in fi.get("habilidades", []):
			v.add_child(_no(h.id))

## Um no da arvore: botao com nome, nivel, grau e a tecla em que esta. `ao_clicar` troca o
## que o clique faz (a aba Vertente mostra o talento no proprio detalhe).
func _no(id: String, largura := 250, ao_clicar := Callable(), selecionado := "") -> Button:
	var h := Personagem.habilidade(id)
	var est := Personagem.estado(id)
	var g := Personagem.grau(id)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(largura, 32)
	b.clip_text = true
	var tecla := Personagem.slot_de(id)
	var marca := (" [%s]" % TECLA_CURTA.get(tecla, tecla)) if tecla != "" else ""
	b.text = "Nv %d · %s  %d/%d%s" % [int(h.get("nivel", 1)), h.get("nome", id), g, Personagem.grau_max(id), marca]
	var cores: Array = COR_ESTADO.get(est, COR_ESTADO.etapa)
	var st := StyleBoxFlat.new()
	var marcado := id == (selecionado if ao_clicar.is_valid() else _selecionada)
	st.bg_color = cores[0]
	st.border_color = Color.WHITE if marcado else cores[1]
	st.set_border_width_all(2 if marcado or est == "disponivel" else 1)
	st.set_corner_radius_all(4)
	st.set_content_margin_all(6)
	b.add_theme_stylebox_override("normal", st)
	var hv := st.duplicate()
	hv.bg_color = cores[0].lightened(0.12)
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("pressed", hv)
	var txt := PALE
	if est in ["etapa", "em_breve", "nivel", "requisito"]:
		txt = GREY
	elif est == "disponivel":
		txt = GOLD
	b.add_theme_color_override("font_color", txt)
	b.add_theme_color_override("font_hover_color", txt.lightened(0.2))
	b.add_theme_font_size_override("font_size", 13)
	b.tooltip_text = "%s · %s" % [h.get("nome", id), TextoFicha.nome_estado(est, id)]
	var icone := Hud.textura_icone(id)
	if icone:
		b.icon = icone
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 24)
		if est in ["etapa", "em_breve", "nivel", "requisito"]:
			b.add_theme_color_override("icon_normal_color", Color(1, 1, 1, 0.45))
	if ao_clicar.is_valid():
		b.pressed.connect(ao_clicar)
	else:
		b.pressed.connect(func(): selecionar(id))
	return b

func selecionar(id: String) -> void:
	_selecionada = id
	_atualizar_habilidades.call_deferred()

func _mostrar_detalhe() -> void:
	var id := _selecionada
	_detalhe.text = TextoFicha.habilidade_bbcode(id)
	_limpar(_acoes)
	var g := Personagem.grau(id)
	if Personagem.grau_max(id) > g:
		var b := _button(("Aprender" if g == 0 else "Aprimorar para o grau %d" % (g + 1)) + " (1 ponto)", func(): Personagem.aprender(id))
		b.disabled = not Personagem.pode_aprender(id)
		_acoes.add_child(b)
	if g > 0:
		var tipo: String = Personagem.habilidade(id).get("tipo", "")
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 4)
		var alguma := false
		for s in Personagem.barra_slots():
			if s.get("aceita", "") != tipo:
				continue
			alguma = true
			var acao: String = s.acao
			var bt := _button(NOME_TECLA.get(acao, acao), func(): Personagem.equipar(acao, id))
			bt.disabled = not Personagem.pode_equipar(acao, id) or Personagem.data.barra.get(acao, "") == id
			if not Personagem.slot_aberto(acao):
				bt.tooltip_text = "Abre no nível %d" % int(s.nivel)
			linha.add_child(bt)
		if alguma:
			_acoes.add_child(_label("Pôr na tecla:", 13, PALE))
			_acoes.add_child(linha)
			var tecla := Personagem.slot_de(id)
			if tecla != "" and not (tecla == "esquiva" and id == "esquiva"):
				_acoes.add_child(_button("Tirar da tecla %s" % NOME_TECLA.get(tecla, tecla), func(): Personagem.desequipar(tecla)))
		elif tipo in ["passiva", "talento"]:
			_acoes.add_child(_label("%s: vale sempre, não ocupa tecla." % ("Passiva" if tipo == "passiva" else "Talento"), 12, GREY))

## Um espaco da barra: tecla, habilidade equipada e se ja abriu.
func _slot_barra(s: Dictionary) -> Control:
	var acao: String = s.acao
	var p := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.12, 0.11, 0.13)
	st.border_color = GOLD if Personagem.slot_aberto(acao) else Color(0.3, 0.3, 0.32)
	st.set_border_width_all(1)
	st.set_corner_radius_all(4)
	st.set_content_margin_all(5)
	p.add_theme_stylebox_override("panel", st)
	p.custom_minimum_size = Vector2(122, 0)
	var v := VBoxContainer.new()
	p.add_child(v)
	v.add_child(_label("%s · %s" % [NOME_TECLA.get(acao, acao), {"posicionamento": "movimento"}.get(s.get("aceita", ""), String(s.get("aceita", "ativa")))], 11, GREY))
	var nome := "vazio"
	var cor := GREY
	var equipada: String = Personagem.data.barra.get(acao, "")
	if not Personagem.slot_aberto(acao):
		nome = "abre no Nv %d" % int(s.nivel)
	elif equipada != "":
		nome = Personagem.habilidade(equipada).get("nome", equipada)
		cor = PALE
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 5)
	v.add_child(linha)
	var icone := Hud.textura_icone(equipada) if equipada != "" and Personagem.slot_aberto(acao) else null
	if icone:
		var tr := TextureRect.new()
		tr.texture = icone
		tr.custom_minimum_size = Vector2(24, 24)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		linha.add_child(tr)
	linha.add_child(_label(nome, 13, cor))
	return p

# --- vertente e talentos --------------------------------------------------------------
func _aba_vertente() -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	_aba("Vertente").add_child(h)
	var esq := VBoxContainer.new()
	esq.custom_minimum_size = Vector2(320, 0)
	esq.add_theme_constant_override("separation", 6)
	h.add_child(esq)
	_vt_pontos = _label("", 18, GOLD)
	esq.add_child(_vt_pontos)
	_vt_devolver = _button("Devolver talentos (grátis nesta fase)", func(): Personagem.redistribuir_talentos())
	esq.add_child(_vt_devolver)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	esq.add_child(sc)
	_vt_lista = VBoxContainer.new()
	_vt_lista.add_theme_constant_override("separation", 8)
	sc.add_child(_vt_lista)
	var sc2 := ScrollContainer.new()
	sc2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc2.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	h.add_child(sc2)
	_vt_arvore = VBoxContainer.new()
	_vt_arvore.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vt_arvore.add_theme_constant_override("separation", 6)
	sc2.add_child(_vt_arvore)
	var dir := VBoxContainer.new()
	dir.custom_minimum_size = Vector2(330, 0)
	dir.add_theme_constant_override("separation", 6)
	h.add_child(dir)
	_vt_detalhe = _texto_rico(14)
	dir.add_child(_vt_detalhe)
	_vt_acoes = VBoxContainer.new()
	_vt_acoes.add_theme_constant_override("separation", 4)
	dir.add_child(_vt_acoes)

func _atualizar_vertente() -> void:
	var d := Personagem.data
	var vts := Personagem.vertentes()
	var nv_vt := Personagem.nivel_da_vertente()
	var cl := Personagem.classe_atual()
	_vt_pontos.text = "Pontos de talento: %d" % int(d.get("pontos_talento", 0))
	var escolhida := String(d.get("vertente", ""))
	_vt_devolver.disabled = escolhida == "" or Personagem.pontos_gastos_na_vertente(escolhida) <= 0
	_limpar(_vt_lista)
	_limpar(_vt_arvore)
	_limpar(_vt_acoes)
	if vts.is_empty():
		_vt_lista.add_child(_paragrafo("As vertentes de %s chegam em breve." % cl.get("nome", "sua classe"), 15, GOLD, 300))
		_vt_lista.add_child(_paragrafo("Os pontos de talento ficam guardados até lá.", 12, GREY, 300))
		_vt_arvore.add_child(_paragrafo("Vertente", 18, GOLD))
		_vt_arvore.add_child(_paragrafo("A vertente é o tipo de árvore que você monta dentro da classe: um Acólito de mão pesada ou do Lume da fé, por exemplo. Ela abre no nível %d e prepara a linha do nível %d." % [nv_vt, Personagem.nivel_da_etapa("linha")], 13, PALE))
		_vt_arvore.add_child(_paragrafo("Cada nível a partir do %d dá 1 ponto de talento. Os talentos ficam em camadas: as de baixo pedem pontos já gastos na vertente. Cada vertente tem uma maestria, que cresce com a classificação Maestria dos itens, e uma suprema no nível 20, na tecla Z." % nv_vt, 13, PALE))
		_vt_detalhe.text = ""
		return
	if Personagem.vertente(_vt_vista).is_empty():
		_vt_vista = escolhida if escolhida != "" else String(vts[0].id)
	for v in vts:
		_vt_lista.add_child(_cartao_vertente(v))
	_montar_vertente(Personagem.vertente(_vt_vista))
	var ids := Personagem.ids_da_vertente(_vt_vista)
	if not _vt_sel in ids:
		_vt_sel = String(ids[0]) if not ids.is_empty() else ""
	_mostrar_talento()

## Cartao de uma vertente na coluna da esquerda: nome, foco, resumo, o que prepara e o botao.
func _cartao_vertente(v: Dictionary) -> Control:
	var d := Personagem.data
	var id := String(v.id)
	var escolhida := String(d.get("vertente", "")) == id
	var p := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.12, 0.11, 0.13) if not escolhida else Color(0.12, 0.17, 0.12)
	st.border_color = GREEN if escolhida else (Color.WHITE if id == _vt_vista else Color(0.35, 0.33, 0.33))
	st.set_border_width_all(2 if escolhida or id == _vt_vista else 1)
	st.set_corner_radius_all(4)
	st.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", st)
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 3)
	p.add_child(c)
	c.add_child(_paragrafo(String(v.get("nome", id)) + ("  · escolhida" if escolhida else ""), 16, GREEN if escolhida else GOLD, 280))
	if String(v.get("foco", "")) != "":
		c.add_child(_paragrafo(String(v.foco), 12, GREY, 280))
	if String(v.get("resumo", "")) != "":
		c.add_child(_paragrafo(String(v.resumo), 12, PALE, 280))
	var prepara: Array = []
	for alvo in v.get("prepara", []):
		prepara.append(_nome_linha_ou_final(String(alvo)))
	if not prepara.is_empty():
		c.add_child(_paragrafo("Prepara: " + ", ".join(prepara), 11, GREY, 280))
	var sug: Array = []
	for a in v.get("atributos_sugeridos", []):
		sug.append(String(Personagem.atributo_info(String(a)).get("sigla", String(a).to_upper())))
	if not sug.is_empty():
		c.add_child(_paragrafo("Atributos sugeridos: " + ", ".join(sug), 11, GREY, 280))
	var m: Dictionary = v.get("maestria", {})
	if not m.is_empty():
		c.add_child(_paragrafo("Maestria: %s (%s)" % [m.get("nome", ""), TextoFicha.NOME_MAESTRIA.get(String(m.get("efeito", "")), m.get("efeito", ""))], 11, PALE, 280))
	var botoes := HBoxContainer.new()
	botoes.add_theme_constant_override("separation", 6)
	c.add_child(botoes)
	if id != _vt_vista:
		botoes.add_child(_button("Ver talentos", func(): _vt_vista = id; _vt_sel = ""; _pedir_atualizacao()))
	if not escolhida:
		var texto := "Escolher" if String(d.get("vertente", "")) == "" else "Trocar para esta"
		var b := _button(texto, func(): _vt_vista = id; _vt_sel = ""; Personagem.escolher_vertente(id))
		if not Personagem.pode_escolher_vertente(id):
			b.disabled = true
			b.text = "Abre no nível %d" % Personagem.nivel_da_vertente()
		elif String(d.get("vertente", "")) != "":
			b.tooltip_text = "Trocar devolve todos os pontos de talento (grátis nesta fase)."
		botoes.add_child(b)
	return p

func _nome_linha_ou_final(id: String) -> String:
	for ln in Personagem.classe_atual().get("linhas", []):
		if ln.id == id:
			return String(ln.get("nome", id))
		for fi in ln.get("finais", []):
			if fi.id == id:
				return String(fi.get("nome", id))
	return id.capitalize()

## Meio da aba: maestria e os talentos da vertente em camadas (por requer_pontos) e a suprema.
func _montar_vertente(v: Dictionary) -> void:
	var id := String(v.get("id", ""))
	var escolhida := String(Personagem.data.get("vertente", "")) == id
	var gastos := Personagem.pontos_gastos_na_vertente(id)
	_vt_arvore.add_child(_paragrafo("%s%s" % [v.get("nome", id), "" if escolhida else "  (só olhando)"], 18, GOLD))
	var m: Dictionary = v.get("maestria", {})
	if not m.is_empty():
		var efeito := String(TextoFicha.NOME_MAESTRIA.get(String(m.get("efeito", "")), m.get("efeito", "")))
		var agora := ""
		if escolhida:
			agora = " Agora: %s de %s." % [TextoFicha.pct_sinal(float(Personagem.derivados().get("maestria_valor", 0.0))), efeito]
		var mt := _paragrafo("Maestria: %s. %s%s" % [m.get("nome", ""), String(m.get("desc", "")), agora], 12, PALE)
		mt.tooltip_text = "A maestria reforça %s e cresce com a classificação Maestria dos itens." % efeito
		mt.mouse_filter = Control.MOUSE_FILTER_PASS
		_vt_arvore.add_child(mt)
	_vt_arvore.add_child(_paragrafo("Pontos gastos nesta vertente: %d" % gastos, 12, GREY))
	var camadas := {}
	for t in v.get("talentos", []):
		var k := int(t.get("requer_pontos", 0))
		if not camadas.has(k):
			camadas[k] = []
		camadas[k].append(String(t.id))
	var chaves: Array = camadas.keys()
	chaves.sort()
	for i in chaves.size():
		var k: int = chaves[i]
		var aberta := gastos >= k
		var titulo := "Camada %d · %s" % [i + 1, "aberta" if k <= 0 else "pede %d pontos na vertente" % k]
		_vt_arvore.add_child(_label(titulo, 14, GREEN if aberta and escolhida else GREY))
		_vt_arvore.add_child(_grade_de_nos(camadas[k]))
	var sup: Array = []
	for s in v.get("supremas", []):
		sup.append(String(s.id))
	if not sup.is_empty():
		_vt_arvore.add_child(HSeparator.new())
		var nv_z := int(Personagem.slot_info("suprema").get("nivel", 20))
		_vt_arvore.add_child(_label("Suprema · nível %d · tecla Z" % nv_z, 14, GOLD))
		_vt_arvore.add_child(_grade_de_nos(sup, 434))

func _grade_de_nos(ids: Array, largura := 214) -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2 if largura < 300 else 1
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 4)
	for tid in ids:
		var id := String(tid)
		g.add_child(_no(id, largura, func(): _vt_sel = id; _pedir_atualizacao(), _vt_sel))
	return g

## Direita da aba: o talento ou a suprema, com aprender e por na tecla Z.
func _mostrar_talento() -> void:
	var id := _vt_sel
	_vt_detalhe.text = TextoFicha.habilidade_bbcode(id) if id != "" else ""
	if id == "":
		return
	var info := Personagem.info_habilidade(id)
	var escolhida := String(Personagem.data.get("vertente", "")) == String(info.get("linha", ""))
	var g := Personagem.grau(id)
	var tipo := String(Personagem.habilidade(id).get("tipo", ""))
	if not escolhida:
		_vt_acoes.add_child(_paragrafo("Escolha esta vertente para aprender os talentos dela.", 12, GREY, 320))
		return
	if Personagem.grau_max(id) > g:
		var b := _button(("Aprender" if g == 0 else "Aprimorar para o grau %d" % (g + 1)) + " (1 ponto de talento)", func(): Personagem.aprender(id))
		b.disabled = not Personagem.pode_aprender(id)
		if b.disabled:
			b.tooltip_text = "Sem pontos de talento livres." if int(Personagem.data.get("pontos_talento", 0)) < 1 else TextoFicha.nome_estado(Personagem.estado(id), id).capitalize() + "."
		_vt_acoes.add_child(b)
	if tipo == "suprema":
		if g > 0:
			var na_z := String(Personagem.data.barra.get("suprema", "")) == id
			var z := _button("Pôr na tecla Z", func(): Personagem.equipar("suprema", id))
			z.disabled = na_z or not Personagem.pode_equipar("suprema", id)
			if not Personagem.slot_aberto("suprema"):
				z.text = "A tecla Z abre no nível %d" % int(Personagem.slot_info("suprema").get("nivel", 20))
			elif na_z:
				z.text = "Na tecla Z"
			_vt_acoes.add_child(z)
			if na_z:
				_vt_acoes.add_child(_button("Tirar da tecla Z", func(): Personagem.desequipar("suprema")))
		else:
			_vt_acoes.add_child(_paragrafo("Aprenda para pôr na tecla Z (nível %d)." % int(Personagem.slot_info("suprema").get("nivel", 20)), 12, GREY, 320))
	elif tipo == "talento":
		_vt_acoes.add_child(_paragrafo("Talento: vale sempre, não ocupa tecla.", 12, GREY, 320))

# --- status ---------------------------------------------------------------------------
func _aba_status() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_aba("Status").add_child(v)
	_st_topo = _label("", 12, GREY)
	_st_topo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_st_topo)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	sc.add_child(h)
	_st_colunas.clear()
	for i in 4:
		var c := VBoxContainer.new()
		c.custom_minimum_size = Vector2(270, 0)
		c.add_theme_constant_override("separation", 2)
		h.add_child(c)
		_st_colunas.append(c)

func _atualizar_status() -> void:
	if _st_colunas.is_empty():
		return
	var d := Personagem.derivados()
	var sem_itens := Personagem.derivados_com_itens({})
	_st_topo.text = "Nível %d · contas contra um inimigo do seu nível. A terceira coluna mostra o que vem dos itens e dos efeitos temporários. Passe o mouse numa linha para ver de onde vem o número." % int(d.get("nivel", 1))
	for c in _st_colunas:
		_limpar(c)
	for g in TextoFicha.grupos_status(d, sem_itens, Personagem.bonus_total()):
		var col: VBoxContainer = _st_colunas[clampi(int(g.coluna), 0, _st_colunas.size() - 1)]
		var titulo := _label(String(g.titulo), 15, GOLD)
		if col.get_child_count() > 0:
			titulo.custom_minimum_size = Vector2(0, 26)
			titulo.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		col.add_child(titulo)
		var grade := GridContainer.new()
		grade.columns = 3
		grade.add_theme_constant_override("h_separation", 6)
		grade.add_theme_constant_override("v_separation", 1)
		col.add_child(grade)
		for linha in g.linhas:
			var dica := String(linha[3])
			var nome := _label(String(linha[0]), 12, PALE)
			nome.custom_minimum_size = Vector2(128, 0)
			var valor := _label(String(linha[1]), 12, Color.WHITE)
			valor.custom_minimum_size = Vector2(88, 0)
			valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			var extra := _label(String(linha[2]), 11, GREEN if String(g.get("extra", "itens")) == "itens" else GREY)
			extra.custom_minimum_size = Vector2(40, 0)
			for l in [nome, valor, extra]:
				l.tooltip_text = dica
				l.mouse_filter = Control.MOUSE_FILTER_PASS
				grade.add_child(l)

# --- comum ----------------------------------------------------------------------------
func _atualizar() -> void:
	_atualizar_pendente = false
	var d := Personagem.data
	var prox := Personagem.xp_para_proximo()
	var xp := ("XP %d / %d" % [int(d.xp), prox]) if prox > 0 else "nível máximo"
	var o := Personagem.origem(d.origem)
	_cabecalho.text = "[font_size=24][color=#eec261]%s[/color][/font_size]   %s · Nível %d · %s   [color=#9a9aa0]%s[/color]" % [d.nome if d.nome != "" else "Sem nome", Personagem.titulo_classe(), int(d.nivel), xp, o.get("nome", "")]
	# pontos pendentes que ficaram acima do que se pode pagar (ex.: depois de redistribuir)
	for a in Personagem.ATRIBUTOS:
		if int(_pendente.get(a, 0)) < Personagem.atributo(a):
			_pendente[a] = Personagem.atributo(a)
	if _custo_pendente() > int(d.pontos_atributo):
		_desfazer()
	_atualizar_atributos()
	_atualizar_habilidades()
	_atualizar_vertente()
	_atualizar_status()
	if _bolsa:
		_bolsa.atualizar()

func _limpar(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pausa"):
		close()
	elif event.is_action_pressed("ficha"):
		_trocar_ou_fechar(0)
	elif event.is_action_pressed("habilidades"):
		_trocar_ou_fechar(ABA_HABILIDADES)
	elif event.is_action_pressed("inventario"):
		_trocar_ou_fechar(ABA_INVENTARIO)
	else:
		return
	get_viewport().set_input_as_handled()

func _trocar_ou_fechar(aba: int) -> void:
	if _abas.current_tab == aba:
		close()
	else:
		_abas.current_tab = aba

func close() -> void:
	if is_queued_for_deletion():
		return
	fechou.emit()
	queue_free()

func _texto_rico(tamanho: int) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r.add_theme_font_size_override("normal_font_size", tamanho)
	r.add_theme_font_size_override("bold_font_size", tamanho + 1)
	r.add_theme_color_override("default_color", PALE)
	r.focus_mode = Control.FOCUS_NONE
	return r

func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

## Label que quebra linha (largura minima opcional, para colunas estreitas).
func _paragrafo(text: String, size: int, color: Color, largura := 0) -> Label:
	var l := _label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if largura > 0:
		l.custom_minimum_size = Vector2(largura, 0)
	return l

func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	return b
