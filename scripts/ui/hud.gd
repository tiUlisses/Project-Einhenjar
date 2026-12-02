class_name Hud
extends CanvasLayer
## HUD de Fortaleza. O retrato acompanha o figurino, o kit desenha o recurso e a
## faixa de mecânica da classe, e a mochila fornece consumíveis, cargas e recargas.
## As técnicas equipadas compartilham os ícones com a árvore de habilidades.

signal inventario_solicitado

var player: Player
var quest_title := "Terra da Luz: A Greve do Porto"
var objective := ""
var prompt := ""
var boss_name := ""
var boss_ratio := 0.0
var boss_visible := false
var boss_subtitulo := "Faminto da Avareza"
var vista := false
var _toasts: Array = []  # [texto, tempo, ID opcional do item]
var _bolsa: Button
var _canvas: Control
var _font: Font
var _nome_inteiro := ""
var _nome_curto := ""
var _subiu_t := 0.0     # tempo restante do aviso grande de nivel
var _subiu_nivel := 0

## Teclas da barra, na ordem da moldura: as tres ativas, a quarta (nivel 10), Espaco e a
## suprema (Z, nivel 20). Os atalhos de item (1 a 4) vem de Inventario.atalhos().
const SLOTS := [["hab_1", "Q"], ["hab_2", "E"], ["hab_3", "F"], ["hab_4", "T"], ["esquiva", "Espaço"], ["suprema", "Z"]]
const ICONE_GARRAFADA := 15
const ICONES_ITENS := preload("res://scripts/ui/icones_itens.gd")
const PASSO_ATALHO := 56.0
const TAMANHO_ATALHO := Vector2(50, 56)
const LARGURA_ESTADO := 306.0
const ALTURA_ESTADO := 118.0
const LARGURA_MISSAO := 348.0
const VERTENTES := preload("res://assets/interface/vertentes.png")
const ESCOLAS := preload("res://assets/interface/escolas_e_bolsa.png")
# A célula 11 da mesma pintura é o botão de acesso à bolsa.
const CELULAS_ESCOLA := {
	"badalada_da_matriz": 0, "turibulo_aceso": 1, "chocalho_de_isca": 2,
	"lampiao_de_esquina": 3, "tiro_de_pederneira": 4, "disparo": 4, "coronhada": 5,
	"terco_de_caminho": 6, "diapasao_de_lume": 7, "folego_de_cadete": 8,
	"caca_de_espera": 9, "recarga_ativa": 10, "bordoada_de_acolito": 12,
	"flechada_de_arco": 13, "talho_de_espada": 14, "fagulha_de_lume": 15,
}
const CELULAS_VERTENTE := {
	"pedra_e_cal": 0, "fio_da_navalha": 1, "boca_de_fornalha": 2, "redemoinho_de_lume": 3,
	"mundeu": 4, "pe_de_parede": 5, "rua_varrida": 6, "fogo_na_pedreira": 7,
	"oficio_de_trevas": 8, "quebra_da_barra": 9, "corrente_de_oracao": 10,
	"broquel_firme": 11, "pulmao_de_fole": 12, "corda_de_caroa": 13, "mao_ligeira": 14,
	"joelho_calejado": 15,
}
const ESTIVA := preload("res://assets/interface/tecnicas_da_estiva.png")
const CELULAS_ESTIVA := {
	"jogo_de_dentro": 0, "ginga_da_roda": 1, "meia_lua_da_estiva": 2, "ouvido_da_roda": 3,
	"rasteira_do_cais": 4, "chamada_de_benvinda": 5, "role_da_estiva": 6, "negativa_da_mare": 7,
	"au_da_barra": 8, "bencao_do_cais": 9, "roda_de_amparo": 10, "repique_da_estiva": 11,
	"sola_firme": 12, "escuta_da_bateria": 13, "ombro_de_estiva": 14, "passo_miudo": 15,
	"olho_no_jogo": 16, "ginga_solteira": 17, "giro_do_terreiro": 18, "volta_do_mundo": 19,
	"jogador_de_chao": 20, "jogador_de_fora": 21, "guardiao_da_roda": 22,
	"contramestre_do_cais": 23, "pe_no_chao": 24, "jogo_de_volta": 25,
	"eco_da_chamada": 29, "cruz_da_mare": 31,
}
static var _icones: Dictionary = {}
const TECNICAS := preload("res://assets/interface/tecnicas_anime.png")
const ESQUIVA := preload("res://assets/interface/esquiva_anime.png")
## Retratos de chefe (a barra mostra o rosto ao lado do nome).
const RETRATOS_CHEFE := {"O Cobrador": preload("res://assets/interface/cobrador.png")}
const MARFIM := Color("#f4e5c3")
const METAL := Color("#ebc888")
const AGUA := Color("#a8c6b9")
const FUNDO := Color("#132b30")
const VIDRO := Color("#132b30f5")
const BORDA := Color("#668078")
const LATAO := Color("#be965d")
const CLARO := Color("#deeddd")

func _ready() -> void:
	layer = 10
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_hud)
	add_child(_canvas)
	_criar_botao_bolsa()
	if player.has_signal("aparencia_alterada"):
		player.aparencia_alterada.connect(_canvas.queue_redraw)
	_font = ThemeDB.fallback_font
	Events.objective_changed.connect(func(t): objective = t)
	Events.toast.connect(func(t): _toasts.append([t, 3.5, ""]))
	Events.boss_bar.connect(func(n, r, v):
		boss_name = n
		boss_ratio = r
		boss_visible = v)
	Events.loot_picked.connect(func(pid, item, amt):
		if pid == Session.local_player_id:
			_toasts.append(["+%d %s" % [amt, Catalogo.nome(String(item))], 2.5, String(item)]))
	Personagem.nivel_subiu.connect(_on_nivel_subiu)
	Personagem.habilidade_liberada.connect(func(id):
		_toasts.append(["Nova habilidade liberada: %s. Aprenda na árvore (K)." % Personagem.habilidade(id).get("nome", id), 6.0]))
	Personagem.xp_ganho.connect(func(qtd, motivo):
		if motivo != "" and qtd >= 100:
			_toasts.append(["+%d XP · %s" % [qtd, motivo], 3.0]))

func _on_nivel_subiu(nivel: int, pa: int, ph: int) -> void:
	_subiu_t = 3.0
	_subiu_nivel = nivel
	_toasts.append(["Nível %d! +%d pontos de atributo e +%d de habilidade (P e K)." % [nivel, pa, ph], 6.0])
	if nivel == Personagem.nivel_da_etapa("linha"):
		_toasts.append(["Nível %d: a 4ª tecla (T) abriu e a escolha de linha está na árvore (K)." % nivel, 8.0])

func _process(delta: float) -> void:
	_subiu_t = maxf(0.0, _subiu_t - delta)
	for t in _toasts:
		t[1] -= delta
	_toasts = _toasts.filter(func(t): return t[1] > 0.0)
	if _toasts.size() > 6:
		_toasts = _toasts.slice(_toasts.size() - 6)
	_canvas.queue_redraw()

func _criar_botao_bolsa() -> void:
	_bolsa = Button.new()
	_bolsa.name = "AbrirInventario"
	_bolsa.text = "Inventário  [I]"
	_bolsa.icon = _celula(ESCOLAS, 11)
	_bolsa.expand_icon = true
	_bolsa.add_theme_constant_override("icon_max_width", 29)
	_bolsa.add_theme_constant_override("h_separation", 7)
	_bolsa.add_theme_color_override("font_color", MARFIM)
	_bolsa.add_theme_font_size_override("font_size", 13)
	for estado in ["normal", "hover", "pressed", "focus"]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = VIDRO if estado == "normal" else Color("#304a48")
		estilo.border_color = BORDA if estado == "normal" else METAL
		estilo.set_border_width_all(1)
		estilo.content_margin_left = 9
		estilo.content_margin_right = 9
		estilo.set_corner_radius_all(4)
		_bolsa.add_theme_stylebox_override(estado, estilo)
	_bolsa.tooltip_text = "Abrir equipamentos, bolsa e atalhos de consumíveis"
	_bolsa.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_bolsa.focus_mode = Control.FOCUS_NONE
	_bolsa.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_bolsa.offset_left = -158
	_bolsa.offset_right = -18
	_bolsa.offset_top = -70
	_bolsa.offset_bottom = -32
	_bolsa.pressed.connect(func(): inventario_solicitado.emit())
	_canvas.add_child(_bolsa)

## Indice do icone da habilidade na prancha de tecnicas (-1 = sem icone ainda).
static func icone_de(id: String) -> int:
	if id == "pocao":
		return ICONE_GARRAFADA
	return int(Personagem.habilidade(id).get("icone", -1))

static func _celula(folha: Texture2D, indice: int) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = folha
	t.region = Rect2((indice % 4) * 128, floori(indice / 4.0) * 128, 128, 128)
	t.filter_clip = true
	return t

## A ficha e a HUD usam a mesma ilustração para a técnica.
static func textura_icone(id: String) -> Texture2D:
	if id == "esquiva":
		return ESQUIVA
	if _icones.has(id):
		return _icones[id]
	var i := icone_de(id)
	if i >= 0:
		_icones[id] = _celula(TECNICAS, i)
	elif CELULAS_ESTIVA.has(id):
		_icones[id] = _celula(ESTIVA, CELULAS_ESTIVA[id])
	elif CELULAS_ESCOLA.has(id):
		_icones[id] = _celula(ESCOLAS, CELULAS_ESCOLA[id])
	elif CELULAS_VERTENTE.has(id):
		_icones[id] = _celula(VERTENTES, CELULAS_VERTENTE[id])
	else:
		return null
	return _icones[id]

static func desenhar_icone(c: CanvasItem, id: String, area: Rect2) -> bool:
	var textura := textura_icone(id)
	if textura == null:
		return false
	c.draw_texture_rect(textura, area, false)
	return true

# --- desenho -----------------------------------------------------------------------
func _texto(p: Vector2, s: String, tamanho: int, cor: Color, largura := -1.0, alin := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	_canvas.draw_string(_font, p, s, alin, largura, tamanho, cor)

func _contorno(p: Vector2, s: String, tamanho: int, cor: Color, largura := -1.0, alin := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	_canvas.draw_string_outline(_font, p, s, alin, largura, tamanho, 4, FUNDO)
	_canvas.draw_string(_font, p, s, alin, largura, tamanho, cor)

func _faixa(r: Rect2, fracao: float, cor: Color) -> void:
	_canvas.draw_rect(r.grow(1.0), Color("#927c58"))
	_canvas.draw_rect(r, Color("#0e2227"))
	_canvas.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(fracao, 0.0, 1.0), r.size.y)), cor)

func _moldura(area: Rect2, destaque := BORDA) -> void:
	_canvas.draw_rect(Rect2(area.position + Vector2(0, 2), area.size), Color("#08151877"))
	_canvas.draw_rect(area, VIDRO)
	_canvas.draw_rect(area, destaque, false, 1.0)
	_canvas.draw_line(area.position, area.position + Vector2(25, 0), METAL, 2.0)

func _legenda(centro: Vector2, s: String, tamanho: int, cor := MARFIM) -> void:
	var w := minf(_canvas.size.x - 36.0, _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x + 20.0)
	var x := clampf(centro.x - w / 2, 8, _canvas.size.x - w - 8)
	var r := Rect2(x, centro.y - tamanho - 4, w, tamanho + 12)
	_canvas.draw_rect(r, VIDRO)
	_canvas.draw_rect(r, BORDA, false, 1)
	_texto(Vector2(x + 6, centro.y + 1), s, tamanho, cor, w - 12, HORIZONTAL_ALIGNMENT_CENTER)

func _nome_no_painel(nome: String) -> String:
	if nome == _nome_inteiro:
		return _nome_curto
	_nome_inteiro = nome
	_nome_curto = nome
	if _font.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x <= 194:
		return nome
	while not _nome_curto.is_empty() and _font.get_string_size(_nome_curto + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x > 194:
		_nome_curto = _nome_curto.left(-1)
	_nome_curto += "…"
	return _nome_curto

func _draw_hud() -> void:
	if not is_instance_valid(player):
		return
	var vs := _canvas.size
	var cx := vs.x * 0.5
	_painel_estado(Vector2(18, 17))
	var canto_missao := Vector2(vs.x - LARGURA_MISSAO - 18, 17)
	var altura_missao := _painel_missao(canto_missao)
	_efeitos_temporarios(Vector2(vs.x - 18, canto_missao.y + altura_missao + 7))
	var itens: Array = Inventario.atalhos()
	var largura_skills := _largura_moldura(SLOTS.size())
	var largura_itens := _largura_moldura(itens.size()) if not itens.is_empty() else 0.0
	var espaco := 8.0 if largura_itens > 0 else 0.0
	var base := Vector2(floorf(cx - (largura_skills + largura_itens + espaco) * 0.5), vs.y - 106)
	var cor_classe := player.kit.cor() if player.kit else METAL
	var dica := Vector2(cx, base.y - 43)
	_fundo_barra(base, largura_skills, "Técnicas", cor_classe)
	var combos: Array = Inventario.efeitos.combos_abertos() if Inventario.efeitos != null else []
	for i in SLOTS.size():
		_atalho(base + Vector2(8 + i * PASSO_ATALHO, 22), str(SLOTS[i][0]), str(SLOTS[i][1]), dica, combos)
	if not itens.is_empty():
		var outro := base + Vector2(largura_skills + espaco, 0)
		_fundo_barra(outro, largura_itens, "Consumíveis", METAL)
		for i in itens.size():
			_atalho_item(outro + Vector2(8 + i * PASSO_ATALHO, 22), String(itens[i].acao), String(itens[i].tecla), dica)
	# O botão ocupa uma das laterais em janelas amplas. Em proporções estreitas fica acima da barra.
	var botao_y := -70 if vs.x - (base.x + largura_skills + espaco + largura_itens) > 168 else -153
	_bolsa.offset_top = botao_y
	_bolsa.offset_bottom = botao_y + 38
	if player.kit and player.kit.desenhar_mecanica(_canvas, Rect2(cx - 112, base.y - 12, 224, 7)):
		var legenda: String = player.kit.legenda_mecanica()
		if legenda != "":
			_legenda(Vector2(cx, base.y - 20), legenda, 13)
	if boss_visible:
		_barra_chefe(vs, cx)
	if _subiu_t > 0.0:
		var a := clampf(_subiu_t, 0.0, 1.0)
		_contorno(Vector2(cx - 200, vs.y * 0.3), "NÍVEL %d" % _subiu_nivel, 40, Color(1, 0.85, 0.4, a), 400, HORIZONTAL_ALIGNMENT_CENTER)
	if vista:
		_legenda(Vector2(cx, 150), "A Vista", 18, Color(0.6, 0.9, 1.0))
	if prompt != "":
		_legenda(Vector2(cx, vs.y * 0.66), "[G]  " + prompt, 15)
	var aviso_y := 219.0 if not player.estados.is_empty() else 166.0
	for aviso: Array in _toasts:
		var col := MARFIM
		col.a = clampf(float(aviso[1]), 0.0, 1.0)
		var x := 20.0
		if aviso.size() > 2 and aviso[2] != "":
			ICONES_ITENS.desenhar(_canvas, String(aviso[2]), Rect2(x, aviso_y - 17, 22, 22), false, false)
			x += 27
		_canvas.draw_multiline_string_outline(_font, Vector2(x, aviso_y), str(aviso[0]), HORIZONTAL_ALIGNMENT_LEFT, 382, 13, 2, 3, FUNDO)
		_canvas.draw_multiline_string(_font, Vector2(x, aviso_y), str(aviso[0]), HORIZONTAL_ALIGNMENT_LEFT, 382, 13, 2, col)
		var altura := _font.get_multiline_string_size(str(aviso[0]), HORIZONTAL_ALIGNMENT_LEFT, 382, 13, 2).y
		aviso_y += maxf(24.0, altura + 5.0)
	var guia := "R  Mecânica     P  Ficha     K  Habilidades     J  Diário     V  Vista     C  Guarda-roupa     Esc  Pausa"
	_legenda(Vector2(cx, vs.y - 6), guia, 11)

func _largura_moldura(n: int) -> float:
	return 16 + TAMANHO_ATALHO.x + (n - 1) * PASSO_ATALHO

func _fundo_barra(base: Vector2, largura: float, titulo: String, cor: Color) -> void:
	_moldura(Rect2(base, Vector2(largura, 84)))
	_canvas.draw_rect(Rect2(base + Vector2(9, 8), Vector2(3, 8)), cor)
	_texto(base + Vector2(18, 16), titulo, 12, MARFIM)

## Retrato e kit ficam juntos para preservar os marcadores próprios de cada classe.
func _painel_estado(origem: Vector2) -> void:
	var ficha: Dictionary = Personagem.data
	var nivel := int(ficha.nivel)
	var cor_classe := player.kit.cor() if player.kit else METAL
	_moldura(Rect2(origem, Vector2(LARGURA_ESTADO, ALTURA_ESTADO)))
	var retrato := Rect2(origem + Vector2(10, 10), Vector2(68, 68))
	_canvas.draw_rect(retrato, Color("#29454a"))
	if player.retrato:
		_canvas.draw_texture_rect(player.retrato, retrato, false)
	_canvas.draw_rect(retrato, cor_classe, false, 1)
	_texto(origem + Vector2(8, 97), "Nv. %d" % nivel, 15, METAL, 72, HORIZONTAL_ALIGNMENT_CENTER)
	var nome := player.display_name
	_texto(origem + Vector2(90, 24), _nome_no_painel(nome), 17, MARFIM, 198)
	var titulo := Personagem.titulo_classe()
	var subtitulo := titulo
	if nome == titulo:
		var arma := Inventario.no_slot("arma")
		subtitulo = Catalogo.nome(String(arma.id)) if not arma.is_empty() else String(Personagem.classe_atual().get("arma", ""))
	_texto(origem + Vector2(90, 41), subtitulo, 12, cor_classe, 202)
	var vida := Rect2(origem + Vector2(90, 46), Vector2(202, 14))
	_faixa(vida, float(player.hp) / maxf(1.0, player.max_hp), Color("#a84e46"))
	_contorno(vida.position + Vector2(1, 12), "Vida   %d / %d" % [player.hp, player.max_hp], 11, MARFIM, vida.size.x - 2, HORIZONTAL_ALIGNMENT_CENTER)
	if player.kit:
		player.kit.desenhar_hud(_canvas, Rect2(origem + Vector2(90, 69), Vector2(199, 13)))
	var limite := nivel >= Personagem.nivel_teto()
	var xp_total := Personagem.xp_para_proximo()
	var progresso := float(ficha.xp) / maxf(xp_total, 1) if not limite else 1.0
	var xp := "XP    %d / %d" % [ficha.xp, xp_total]
	if limite:
		xp = "Nível máximo" if nivel >= Personagem.nivel_maximo() else "Limite de XP desta fase"
	_texto(origem + Vector2(90, 100), xp, 11, AGUA, 202)
	_faixa(Rect2(origem + Vector2(90, 106), Vector2(202, 3)), progresso, METAL)
	var talentos := int(ficha.get("pontos_talento", 0)) if nivel >= Personagem.nivel_da_vertente() and not Personagem.vertentes().is_empty() else 0
	var pontos := PackedStringArray()
	if int(ficha.pontos_atributo) > 0:
		pontos.append("%d %s [P]" % [ficha.pontos_atributo, "atributo" if ficha.pontos_atributo == 1 else "atributos"])
	if int(ficha.pontos_habilidade) > 0:
		pontos.append("%d %s [K]" % [ficha.pontos_habilidade, "habilidade" if ficha.pontos_habilidade == 1 else "habilidades"])
	if talentos > 0:
		pontos.append("%d %s [K]" % [talentos, "talento" if talentos == 1 else "talentos"])
	if not pontos.is_empty():
		var linha_pontos := "   ·   ".join(pontos)
		var w := _font.get_string_size(linha_pontos, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 16
		_canvas.draw_rect(Rect2(origem + Vector2(0, 119), Vector2(w, 20)), VIDRO)
		_texto(origem + Vector2(8, 133), linha_pontos, 11, METAL)
	_estados_jogador(origem + Vector2(4, 144))

## Estados no jogador (Escudo, Protegido, Lento...): icone e segundos que faltam. O
## nome aparece com o mouse por cima.
func _estados_jogador(p: Vector2) -> void:
	var i := 0
	for id in player.estados:
		if not Estados.DADOS.has(id):
			continue
		var area := Rect2(p + Vector2(i * 30, 0), Vector2(24, 24))
		_canvas.draw_rect(area.grow(2.0), Color(0.04, 0.10, 0.13, 0.85))
		if not Estados.desenhar_icone(_canvas, id, area):
			var cor: Color = Estados.DADOS[id].cor
			_canvas.draw_circle(area.get_center(), 10.0, cor.darkened(0.45))
			_canvas.draw_arc(area.get_center(), 10.0, 0, TAU, 20, cor, 1.5)
			_texto(area.position + Vector2(0, 17), Estados.nome(id).left(1), 13, MARFIM, 24, HORIZONTAL_ALIGNMENT_CENTER)
		var resta := float(player.estados[id].get("t", 0.0))
		if resta < 60.0:
			_contorno(area.position + Vector2(0, 36), "%d" % ceili(resta), 10, MARFIM, 24, HORIZONTAL_ALIGNMENT_CENTER)
		if area.grow(2.0).has_point(_canvas.get_local_mouse_position()):
			_legenda(area.get_center() + Vector2(0, 46), Estados.nome(id), 12)
		i += 1

## Titulo da missao, objetivo e dinheiro.
func _painel_missao(q: Vector2) -> float:
	var largura := LARGURA_MISSAO - 30
	var titulo := quest_title
	var meta := objective if objective != "" else "Siga a estrada"
	var altura_titulo := _font.get_multiline_string_size(titulo, HORIZONTAL_ALIGNMENT_LEFT, largura, 16, 2).y
	var altura_meta := _font.get_multiline_string_size(meta, HORIZONTAL_ALIGNMENT_LEFT, largura, 14, 3).y
	var linha := 16 + altura_titulo + altura_meta + 9
	var altura := linha + 31
	_moldura(Rect2(q, Vector2(LARGURA_MISSAO, altura)))
	_canvas.draw_multiline_string(_font, q + Vector2(15, 22), titulo, HORIZONTAL_ALIGNMENT_LEFT, largura, 16, 2, METAL)
	_canvas.draw_multiline_string(_font, q + Vector2(15, 26 + altura_titulo), meta, HORIZONTAL_ALIGNMENT_LEFT, largura, 14, 3, CLARO)
	_canvas.draw_line(q + Vector2(13, linha), q + Vector2(LARGURA_MISSAO - 13, linha), BORDA)
	var x := 15.0
	for id in ["reis", "lume"]:
		var ico := ICONES_ITENS.textura(id)
		if ico:
			_canvas.draw_texture_rect(ico, Rect2(q + Vector2(x, linha + 4), Vector2(20, 20)), false)
			x += 24.0
		var saldo := "%d %s" % [WorldState.item_count(id), "réis" if id == "reis" else "lume"]
		_texto(q + Vector2(x, linha + 19), saldo, 12, AGUA)
		x += _font.get_string_size(saldo, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 18.0
	return altura

func _barra_chefe(vs: Vector2, cx: float) -> void:
	var largura := minf(392.0, vs.x - 810.0)
	var y := 59.0
	if largura < 240:
		largura = minf(410, vs.x - 80)
		y = 157.0
	var titulo := boss_name + ("  ·  " + boss_subtitulo if boss_subtitulo != "" else "")
	_legenda(Vector2(cx, y - 10), titulo, 15)
	var rosto: Texture2D = RETRATOS_CHEFE.get(boss_name)
	if rosto:
		_canvas.draw_texture_rect(rosto, Rect2(cx - largura / 2 - 45, y - 22, 42, 42), false)
	_faixa(Rect2(cx - largura / 2, y, largura, 9), boss_ratio, Color("#a95870"))

func _fundo_atalho(pos: Vector2, tecla: String, ativo: bool) -> Rect2:
	var r := Rect2(pos, TAMANHO_ATALHO)
	_canvas.draw_rect(r, Color("#234349") if ativo else Color("#1c3033"))
	_canvas.draw_rect(r, BORDA if ativo else Color("#435754"), false, 1)
	_canvas.draw_rect(Rect2(pos + Vector2(1, 41), Vector2(r.size.x - 2, 14)), Color("#162a2e"))
	_texto(pos + Vector2(0, 52), tecla, 11, METAL if ativo else AGUA, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	return Rect2(pos + Vector2(7, 2), Vector2(36, 36))

func _atalho(pos: Vector2, acao: String, tecla: String, dica_pos: Vector2, combos: Array = []) -> void:
	var aberto := Personagem.slot_aberto(acao)
	var id := Personagem.habilidade_no_slot(acao) if aberto else ""
	var area := _fundo_atalho(pos, tecla, id != "")
	var hover := Rect2(pos, TAMANHO_ATALHO).has_point(_canvas.get_local_mouse_position())
	if not aberto:
		var nivel := int(Personagem.slot_info(acao).get("nivel", 1))
		_canvas.draw_arc(pos + Vector2(25, 12), 4, PI, TAU, 10, AGUA, 1.5)
		_canvas.draw_rect(Rect2(pos + Vector2(20, 12), Vector2(10, 7)), AGUA)
		_texto(pos + Vector2(0, 34), "Nv. %d" % nivel, 11, AGUA, 50, HORIZONTAL_ALIGNMENT_CENTER)
		if hover:
			_legenda(dica_pos, "%s a partir do nível %d" % ["Suprema da vertente" if acao == "suprema" else "Técnica", nivel], 13)
		return
	if id.is_empty():
		_texto(pos + Vector2(0, 28), "—", 16, BORDA, 50, HORIZONTAL_ALIGNMENT_CENTER)
		if hover:
			_legenda(dica_pos, "Equipe uma habilidade na ficha [K]", 13)
		return
	var nome := str(Personagem.habilidade(id).get("nome", id))
	if not desenhar_icone(_canvas, id, area):
		_canvas.draw_multiline_string(_font, pos + Vector2(3, 13), nome, HORIZONTAL_ALIGNMENT_CENTER, 44, 10, 3, MARFIM)
	var cd := player.estado_recarga(id)
	_recarga(pos, cd)
	if int(cd.cargas_max) > 1:
		_contorno(pos + Vector2(0, 13), str(int(cd.cargas)), 11, MARFIM, 46, HORIZONTAL_ALIGNMENT_RIGHT)
	var combo := _combo_para(id, combos)
	if not combo.is_empty():
		_canvas.draw_rect(Rect2(pos, TAMANHO_ATALHO), METAL, false, 2.0)
		_contorno(pos + Vector2(0, -4), "combo %.1f" % float(combo.restante), 10, METAL, 50, HORIZONTAL_ALIGNMENT_CENTER)
	if hover:
		_legenda(dica_pos, nome if combo.is_empty() else "%s · combo de %s" % [nome, combo.get("origem", "")], 14)

func _recarga(pos: Vector2, cd: Dictionary) -> void:
	if cd.pronta or float(cd.total) <= 0:
		return
	var altura := 40 * clampf(float(cd.restante) / float(cd.total), 0, 1)
	_canvas.draw_rect(Rect2(pos + Vector2(1, 41 - altura), Vector2(48, altura)), Color("#0a181cd6"))
	_contorno(pos + Vector2(0, 28), "%.1f" % cd.restante, 14, MARFIM, 50, HORIZONTAL_ALIGNMENT_CENTER)

## O combo aberto cuja segunda habilidade e esta (por id, escala ou tipo), ou {}.
func _combo_para(id: String, combos: Array) -> Dictionary:
	if combos.is_empty():
		return {}
	var h := Personagem.habilidade(id)
	for c in combos:
		var seg := String(c.get("segunda", ""))
		if seg == "" or seg == id or seg == String(h.get("escala", "")) or seg == String(h.get("tipo", "")):
			return c
	return {}

## Um atalho de consumivel (1 a 4): icone, quantidade e recarga do Inventario.
func _atalho_item(pos: Vector2, acao: String, tecla: String, dica_pos: Vector2) -> void:
	var id := Inventario.item_no_atalho(acao)
	var area := _fundo_atalho(pos, tecla, id != "")
	var hover := Rect2(pos, TAMANHO_ATALHO).has_point(_canvas.get_local_mouse_position())
	if id.is_empty():
		_texto(pos + Vector2(0, 28), "—", 16, BORDA, 50, HORIZONTAL_ALIGNMENT_CENTER)
		if hover:
			_legenda(dica_pos, "Atribua um consumível à tecla %s no inventário [I]" % tecla, 13)
		return
	var qtd := Inventario.quantidade(id)
	ICONES_ITENS.desenhar(_canvas, id, area, qtd <= 0, false)
	_recarga(pos, Inventario.recarga(id))
	_contorno(pos + Vector2(0, 14), str(qtd), 12, MARFIM if qtd > 0 else Color("#f6a79c"), 47, HORIZONTAL_ALIGNMENT_RIGHT)
	if hover:
		_legenda(dica_pos, "%s · %d na bolsa" % [Catalogo.nome(id), qtd], 14)

## Efeitos temporarios (comidas, garrafadas de efeito, procs dos itens e conjuntos): nome,
## acumulos e segundos, um embaixo do outro, alinhados a direita em `canto` (topo direito).
func _efeitos_temporarios(canto: Vector2) -> void:
	var y := canto.y
	var n := 0
	for b in Inventario.buffs:
		if n >= 6:
			break
		var nome := String(b.get("nome", "Efeito"))
		if nome == "":
			nome = "Efeito"
		if int(b.get("acumulos", 1)) > 1:
			nome += " ×%d" % int(b.acumulos)
		var t := float(b.get("t", 0.0))
		var total := maxf(0.01, float(b.get("max_t", t)))
		var tempo := "%d s" % ceili(t) if total > 1.5 else ""
		var texto := nome + ("   " + tempo if tempo != "" else "")
		var w := _font.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 20.0
		var r := Rect2(canto.x - w, y, w, 22)
		_canvas.draw_rect(r, Color("#22373af2"))
		_canvas.draw_rect(Rect2(r.position.x, r.end.y - 3, r.size.x * clampf(t / total, 0.0, 1.0), 3), METAL)
		_texto(r.position + Vector2(10, 15), nome, 12, MARFIM)
		if tempo != "":
			_texto(r.position + Vector2(0, 15), tempo, 12, AGUA, r.size.x - 10, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 26
		n += 1
