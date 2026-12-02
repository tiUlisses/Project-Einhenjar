class_name Hud
extends CanvasLayer
## Interface do jogo, com as molduras do Codex (assets/interface): painel de estado
## (retrato, vida, recurso da classe, XP), painel da missao, barra de atalhos com os
## icones das tecnicas, atalhos de item, efeitos temporarios, barra do chefe, avisos e a
## dica de interacao.
##
## O recurso e a mecanica sao desenhados pelo kit da classe (Kit.desenhar_hud e
## Kit.desenhar_mecanica): cargas da Polvora e faixa da recarga, Folego, Mana e a faixa
## do Diapasao, Foco, Graca. Icone de cada habilidade: campo "icone" da habilidade em
## data/classe_<id>.json (indice na prancha tecnicas_anime.png, 4x4 de 128 px); sem
## icone, o atalho mostra o nome (pedido de arte em docs/arte/pedidos/).
## Barra: Q, E, F, T (nivel 10), Espaco e Z (suprema da vertente, nivel 20). A direita, os
## atalhos de consumivel 1 a 4 (Inventario.atalhos(): icone, quantidade e recarga; o 1 e a
## Garrafada). A tecla da segunda habilidade de um combo aberto (conjuntos) acende. Os efeitos
## temporarios (Inventario.buffs) ficam embaixo do painel da missao, com nome e tempo.

var player: Player
var quest_title := "Terra da Luz: A Greve do Porto"
var objective := ""
var prompt := ""
var boss_name := ""
var boss_ratio := 0.0
var boss_visible := false
var boss_subtitulo := "Faminto da Avareza"
var vista := false
var _toasts: Array = []  # [texto, tempo]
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
const PASSO_ATALHO := 70.0
const ESTADO := preload("res://assets/interface/estado.png")
const MISSAO := preload("res://assets/interface/missao.png")
const BARRA := preload("res://assets/interface/barra.png")
const ATALHO := preload("res://assets/interface/atalho.png")
const TECNICAS := preload("res://assets/interface/tecnicas_anime.png")
const ESQUIVA := preload("res://assets/interface/esquiva_anime.png")
## Retratos de chefe (a barra mostra o rosto ao lado do nome).
const RETRATOS_CHEFE := {"O Cobrador": preload("res://assets/interface/cobrador.png")}
const MARFIM := Color("#f4e5c3")
const METAL := Color("#ebc888")
const AGUA := Color("#a8c6b9")
const FUNDO := Color("#172d32")

func _ready() -> void:
	layer = 10
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_hud)
	add_child(_canvas)
	if player.has_signal("aparencia_alterada"):
		player.aparencia_alterada.connect(_canvas.queue_redraw)
	_font = ThemeDB.fallback_font
	Events.objective_changed.connect(func(t): objective = t)
	Events.toast.connect(func(t): _toasts.append([t, 3.5]))
	Events.boss_bar.connect(func(n, r, v):
		boss_name = n
		boss_ratio = r
		boss_visible = v)
	Events.loot_picked.connect(func(pid, item, amt):
		if pid == Session.local_player_id:
			_toasts.append(["+%d %s" % [amt, Catalogo.nome(String(item))], 2.5]))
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

## Indice do icone da habilidade na prancha de tecnicas (-1 = sem icone ainda).
static func icone_de(id: String) -> int:
	if id == "pocao":
		return ICONE_GARRAFADA
	return int(Personagem.habilidade(id).get("icone", -1))

## O icone como textura (arvore e ficha). null = habilidade ainda sem icone (pedido de arte).
static func textura_icone(id: String) -> Texture2D:
	if id == "esquiva":
		return ESQUIVA
	var i := icone_de(id)
	if i < 0:
		return null
	var t := AtlasTexture.new()
	t.atlas = TECNICAS
	t.region = Rect2((i % 4) * 128, floori(i / 4.0) * 128, 128, 128)
	return t

## Desenha o icone da habilidade em `area` (Esquiva tem o proprio). Devolve false sem icone.
static func desenhar_icone(c: CanvasItem, id: String, area: Rect2) -> bool:
	if id == "esquiva":
		c.draw_texture_rect(ESQUIVA, area, false)
		return true
	var i := icone_de(id)
	if i < 0:
		return false
	c.draw_texture_rect_region(TECNICAS, area, Rect2((i % 4) * 128, floori(i / 4.0) * 128, 128, 128))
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

func _legenda(centro: Vector2, s: String, tamanho: int, cor := MARFIM) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	var r := Rect2(centro.x - w / 2 - 10, centro.y - tamanho - 4, w + 20, tamanho + 12)
	_canvas.draw_rect(r, Color("#22373af2"))
	_texto(Vector2(r.position.x, centro.y + 1), s, tamanho, cor, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)

func _nome_no_painel(nome: String) -> String:
	if nome == _nome_inteiro:
		return _nome_curto
	_nome_inteiro = nome
	_nome_curto = nome
	if _font.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x <= 177:
		return nome
	while not _nome_curto.is_empty() and _font.get_string_size(_nome_curto + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > 177:
		_nome_curto = _nome_curto.left(-1)
	_nome_curto += "…"
	return _nome_curto

func _draw_hud() -> void:
	if not is_instance_valid(player):
		return
	var vs := _canvas.size
	var cx := vs.x * 0.5
	_painel_estado(Vector2(24, 21))
	_painel_missao(Vector2(vs.x - 398, 21))
	_efeitos_temporarios(Vector2(vs.x - 24, 21 + MISSAO.get_height() + 8))
	# barra de atalhos (habilidades no centro, itens a direita)
	var largura_barra := _largura_moldura(SLOTS.size())
	var base := Vector2(cx - largura_barra * 0.5, vs.y - 91)
	_canvas.draw_texture_rect(BARRA, Rect2(base, Vector2(largura_barra, BARRA.get_height())), false)
	var combos: Array = Inventario.efeitos.combos_abertos() if Inventario.efeitos != null else []
	for i in SLOTS.size():
		_atalho(base + Vector2(14 + i * PASSO_ATALHO, 9), str(SLOTS[i][0]), str(SLOTS[i][1]), Vector2(cx, base.y - 12), combos)
	var itens: Array = Inventario.atalhos()
	if not itens.is_empty():
		var largura_itens := _largura_moldura(itens.size())
		var base_itens := Vector2(base.x + largura_barra + 10.0, base.y)
		_canvas.draw_texture_rect(BARRA, Rect2(base_itens, Vector2(largura_itens, BARRA.get_height())), false)
		for i in itens.size():
			_atalho_item(base_itens + Vector2(14 + i * PASSO_ATALHO, 9), String(itens[i].acao), String(itens[i].tecla), Vector2(base_itens.x + largura_itens * 0.5, base.y - 12))
	# mecanica da classe (faixa da recarga, do Diapasao...) logo acima da barra
	if player.kit and player.kit.desenhar_mecanica(_canvas, Rect2(cx - 112, base.y - 15, 224, 7)):
		var legenda: String = player.kit.legenda_mecanica()
		if legenda != "":
			_legenda(Vector2(cx, base.y - 28), legenda, 13)
	if boss_visible:
		_barra_chefe(vs, cx)
	if _subiu_t > 0.0:
		var a := clampf(_subiu_t, 0.0, 1.0)
		_contorno(Vector2(cx - 200, vs.y * 0.3), "NÍVEL %d" % _subiu_nivel, 40, Color(1, 0.85, 0.4, a), 400, HORIZONTAL_ALIGNMENT_CENTER)
	if vista:
		_legenda(Vector2(cx, 150), "A Vista", 18, Color(0.6, 0.9, 1.0))
	if prompt != "":
		_legenda(Vector2(cx, vs.y * 0.66), "[G]  " + prompt, 15)
	for i in _toasts.size():
		var aviso: Array = _toasts[i]
		var cor := MARFIM
		cor.a = clampf(aviso[1], 0.0, 1.0)
		_contorno(Vector2(28, 200 + 23 * i), aviso[0], 14, cor)
	_legenda(Vector2(cx, vs.y - 6), "R  Mecânica   ·   P  Ficha   ·   K  Habilidades   ·   I  Inventário   ·   J  Diário   ·   V  Vista   ·   C  Guarda-roupa   ·   Esc  Pausa", 11)

## Largura da moldura da barra para `n` atalhos (a arte original tem 5).
func _largura_moldura(n: int) -> float:
	return float(BARRA.get_width()) + (n - 5) * PASSO_ATALHO

## Retrato, nome, vida, recurso da classe, XP e pontos para gastar.
func _painel_estado(origem: Vector2) -> void:
	_canvas.draw_texture(ESTADO, origem)
	if player.retrato:
		_canvas.draw_texture_rect(player.retrato, Rect2(origem + Vector2(7, 7), Vector2(74, 74)), false)
	_texto(origem + Vector2(89, 23), _nome_no_painel(player.display_name), 16, MARFIM)
	_faixa(Rect2(origem + Vector2(89, 31), Vector2(177, 12)), float(player.hp) / maxf(1.0, player.max_hp), Color("#aa5649"))
	var vida := "%d / %d" % [player.hp, player.max_hp]
	var centro_vida := origem + Vector2(89, 41)
	_canvas.draw_string_outline(_font, centro_vida, vida, HORIZONTAL_ALIGNMENT_CENTER, 177, 11, 3, FUNDO)
	_texto(centro_vida, vida, 11, MARFIM, 177, HORIZONTAL_ALIGNMENT_CENTER)
	if player.kit:
		player.kit.desenhar_hud(_canvas, Rect2(origem + Vector2(89, 54), Vector2(177, 14)))
	var ficha: Dictionary = Personagem.data
	var xp_total := Personagem.xp_para_proximo()
	var progresso := float(ficha.xp) / xp_total if xp_total > 0 else 1.0
	_faixa(Rect2(origem + Vector2(89, 79), Vector2(177, 4)), progresso, METAL)
	_legenda(Vector2(origem.x + 86, origem.y + 105), "Nível %d · %d XP" % [ficha.nivel, ficha.xp], 12)
	var talentos := int(ficha.get("pontos_talento", 0)) if int(ficha.nivel) >= Personagem.nivel_da_vertente() and not Personagem.vertentes().is_empty() else 0
	if int(ficha.pontos_atributo) > 0 or int(ficha.pontos_habilidade) > 0 or talentos > 0:
		var pisca := 0.65 + 0.35 * absf(sin(Time.get_ticks_msec() / 300.0))
		var pontos := "+%d P  ·  +%d K" % [ficha.pontos_atributo, ficha.pontos_habilidade]
		if talentos > 0:
			pontos += "  ·  +%d talento%s" % [talentos, "s" if talentos > 1 else ""]
		_legenda(Vector2(origem.x + 213 + (40 if talentos > 0 else 0), origem.y + 105), pontos, 12, Color(1, 0.88, 0.55, pisca))
	_estados_jogador(origem + Vector2(8, 122))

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
func _painel_missao(q: Vector2) -> void:
	_canvas.draw_texture(MISSAO, q)
	var titulo := quest_title.to_upper()
	if _font.get_string_size(titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x > 341:
		titulo = quest_title
	_texto(q + Vector2(16, 24), titulo, 15, METAL, 341)
	var meta := objective if objective != "" else "Siga a estrada"
	_canvas.draw_multiline_string(_font, q + Vector2(16, 47), meta, HORIZONTAL_ALIGNMENT_LEFT, 341, 14, 2, MARFIM)
	_texto(q + Vector2(16, 83), "%d réis   ·   %d lume" % [WorldState.item_count("reis"), WorldState.item_count("lume")], 12, AGUA)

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

## Um atalho: tecla, icone (ou nome), recarga e cargas. Passar o mouse mostra o nome.
## A tecla da segunda habilidade de um combo aberto (Inventario.efeitos) acende.
func _atalho(pos: Vector2, acao: String, tecla: String, dica_pos: Vector2, combos: Array = []) -> void:
	_canvas.draw_texture(ATALHO, pos)
	_texto(pos + Vector2(0, 47), tecla, 11, METAL, 54, HORIZONTAL_ALIGNMENT_CENTER)
	if not Personagem.slot_aberto(acao):
		var info := Personagem.slot_info(acao)
		_texto(pos + Vector2(0, 28), "Nv %d" % int(info.get("nivel", 1)), 12, AGUA, 54, HORIZONTAL_ALIGNMENT_CENTER)
		if acao == "suprema" and Rect2(pos, Vector2(54, 50)).has_point(_canvas.get_local_mouse_position()):
			_legenda(dica_pos, "Suprema da vertente: abre no nível %d" % int(info.get("nivel", 20)), 14)
		return
	var id := Personagem.habilidade_no_slot(acao)
	if id.is_empty():
		_texto(pos + Vector2(0, 28), "Livre", 12, AGUA, 54, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var nome := str(Personagem.habilidade(id).get("nome", id))
	var area := Rect2(pos + Vector2(9, 4), Vector2(36, 36))
	if not desenhar_icone(_canvas, id, area):
		_canvas.draw_multiline_string(_font, pos + Vector2(3, 16), nome, HORIZONTAL_ALIGNMENT_CENTER, 48, 10, 3, MARFIM)
	var cd := player.estado_recarga(id)
	if not cd.pronta and float(cd.total) > 0:
		var altura := 40.0 * clampf(float(cd.restante) / float(cd.total), 0.0, 1.0)
		_canvas.draw_rect(Rect2(pos + Vector2(4, 43 - altura), Vector2(46, altura)), Color(0.04, 0.10, 0.13, 0.81))
		_texto(pos + Vector2(0, 30), "%.1f" % cd.restante, 14, Color.WHITE, 54, HORIZONTAL_ALIGNMENT_CENTER)
	if int(cd.cargas_max) > 1:
		_texto(pos + Vector2(0, 16), str(int(cd.cargas)), 11, MARFIM, 47, HORIZONTAL_ALIGNMENT_RIGHT)
	var combo := _combo_para(id, combos)
	if not combo.is_empty():
		var brilho := 0.55 + 0.45 * absf(sin(Time.get_ticks_msec() / 160.0))
		_canvas.draw_rect(Rect2(pos + Vector2(2, 2), Vector2(50, 50)), Color(1.0, 0.82, 0.35, brilho), false, 3.0)
		_contorno(pos + Vector2(0, -4), "combo %.1f" % float(combo.restante), 10, Color(1.0, 0.88, 0.5), 54, HORIZONTAL_ALIGNMENT_CENTER)
	if Rect2(pos, Vector2(54, 50)).has_point(_canvas.get_local_mouse_position()):
		_legenda(dica_pos, nome if combo.is_empty() else "%s · combo de %s" % [nome, combo.get("origem", "")], 14)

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
	_canvas.draw_texture(ATALHO, pos)
	_texto(pos + Vector2(0, 47), tecla, 11, METAL, 54, HORIZONTAL_ALIGNMENT_CENTER)
	var id := Inventario.item_no_atalho(acao)
	if id.is_empty():
		_texto(pos + Vector2(0, 28), "Livre", 12, AGUA, 54, HORIZONTAL_ALIGNMENT_CENTER)
		if Rect2(pos, Vector2(54, 50)).has_point(_canvas.get_local_mouse_position()):
			_legenda(dica_pos, "Atalho %s livre: escolha um consumível no inventário (I)" % tecla, 14)
		return
	var qtd := Inventario.quantidade(id)
	var area := Rect2(pos + Vector2(9, 4), Vector2(36, 36))
	ICONES_ITENS.desenhar(_canvas, id, area, qtd <= 0, false)
	var cd := Inventario.recarga(id)
	if not cd.pronta and float(cd.total) > 0:
		var altura := 40.0 * clampf(float(cd.restante) / float(cd.total), 0.0, 1.0)
		_canvas.draw_rect(Rect2(pos + Vector2(4, 43 - altura), Vector2(46, altura)), Color(0.04, 0.10, 0.13, 0.81))
		_texto(pos + Vector2(0, 30), "%.1f" % cd.restante, 14, Color.WHITE, 54, HORIZONTAL_ALIGNMENT_CENTER)
	_contorno(pos + Vector2(0, 16), str(qtd), 11, MARFIM if qtd > 0 else Color(1, 0.55, 0.5), 47, HORIZONTAL_ALIGNMENT_RIGHT)
	if Rect2(pos, Vector2(54, 50)).has_point(_canvas.get_local_mouse_position()):
		_legenda(dica_pos, "%s (%d)" % [Catalogo.nome(id), qtd], 14)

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
