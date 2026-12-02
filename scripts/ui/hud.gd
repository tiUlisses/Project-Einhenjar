class_name Hud
extends CanvasLayer
## Vida, recurso da escola, técnicas, objetivo da greve e barra do chefe.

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

var _subiu_t := 0.0
var _subiu_nivel := 0
const SLOTS_ENSAIO := [["hab_1", "Q"], ["hab_2", "E"], ["hab_3", "F"], ["esquiva", "Espaço"], ["pocao", "1"]]
const SLOTS_CAMPANHA := [["hab_1", "Q"], ["hab_2", "E"], ["hab_3", "F"], ["hab_4", "T"], ["esquiva", "Espaço"], ["pocao", "1"]]
var _tecnicas: Texture2D
var _esquiva: Texture2D

func _ready() -> void:
	layer = 10
	_tecnicas = Actor.carregar_textura("res://assets/interface/tecnicas_anime.png")
	_esquiva = Actor.carregar_textura("res://assets/interface/esquiva_anime.png")
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_hud)
	add_child(_canvas)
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
			_toasts.append(["+%d %s" % [amt, Items.name_of(item)], 2.5]))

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

const ESTADO := preload("res://assets/interface/estado.png")
const MISSAO := preload("res://assets/interface/missao.png")
const BARRA := preload("res://assets/interface/barra.png")
const ATALHO := preload("res://assets/interface/atalho.png")
const COBRADOR := preload("res://assets/interface/cobrador.png")
const MARFIM := Color("#f4e5c3")
const METAL := Color("#ebc888")
const AGUA := Color("#a8c6b9")
const FUNDO := Color("#172d32")

func _texto(p: Vector2, s: String, tamanho: int, cor: Color, largura := -1.0, alin := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	_canvas.draw_string(_font, p, s, alin, largura, tamanho, cor)

func _faixa(r: Rect2, fracao: float, cor: Color) -> void:
	_canvas.draw_rect(r.grow(1.0), Color("#927c58"))
	_canvas.draw_rect(r, Color("#0e2227"))
	var preenchido := Rect2(r.position, Vector2(r.size.x * clampf(fracao, 0.0, 1.0), r.size.y))
	_canvas.draw_rect(preenchido, cor)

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
	var origem := Vector2(24, 21)
	_canvas.draw_texture(ESTADO, origem)
	_canvas.draw_texture_rect(player.retrato, Rect2(origem + Vector2(7, 7), Vector2(74, 74)), false)
	var escola: Dictionary = Player.CLASSES[player.classe_id]
	_texto(origem + Vector2(89, 23), _nome_no_painel(player.display_name), 16, MARFIM)
	_faixa(Rect2(origem + Vector2(89, 31), Vector2(177, 12)), float(player.hp) / player.max_hp, Color("#aa5649"))
	var vida := "%d / %d" % [player.hp, player.max_hp]
	var centro_vida := origem + Vector2(89, 41)
	_canvas.draw_string_outline(_font, centro_vida, vida, HORIZONTAL_ALIGNMENT_CENTER, 177, 11, 3, FUNDO)
	_texto(centro_vida, vida, 11, MARFIM, 177, HORIZONTAL_ALIGNMENT_CENTER)
	if player.classe_id == "atirador":
		for i in player.max_ammo:
			var x := 89 + i * 11
			var cor := METAL if i < player.ammo and not player.reloading else Color("#52615a")
			_canvas.draw_rect(Rect2(origem + Vector2(x, 54), Vector2(5, 11)), cor)
			_canvas.draw_rect(Rect2(origem + Vector2(x - 1, 66), Vector2(7, 2)), cor)
		_texto(origem + Vector2(161, 66), "Reforçada" if player.empowered > 0 else "Pólvora", 12, METAL if player.empowered > 0 else AGUA)
	else:
		_faixa(Rect2(origem + Vector2(89, 54), Vector2(94, 7)), player.energia_classe / player.energia_maxima(), escola.cor)
		_texto(origem + Vector2(191, 64), "%s %d" % [escola.recurso, floori(player.energia_classe)], 12, AGUA)
	var ficha: Dictionary = Personagem.data
	var xp_total := Personagem.xp_para_proximo()
	var progresso := float(ficha.xp) / xp_total if xp_total > 0 else 1.0
	_faixa(Rect2(origem + Vector2(89, 79), Vector2(177, 4)), progresso, METAL)
	_legenda(Vector2(origem.x + 86, origem.y + 105), "Nível %d · %d XP" % [ficha.nivel, ficha.xp], 12)
	if int(ficha.pontos_atributo) > 0 or int(ficha.pontos_habilidade) > 0:
		var pontos := "+%d P  ·  +%d K" % [ficha.pontos_atributo, ficha.pontos_habilidade]
		_legenda(Vector2(origem.x + 213, origem.y + 105), pontos, 12)
	if _subiu_t > 0:
		_legenda(Vector2(cx, vs.y * 0.3), "Nível %d" % _subiu_nivel, 28)
	var q := Vector2(vs.x - 398, 21)
	_canvas.draw_texture(MISSAO, q)
	_texto(q + Vector2(16, 24), quest_title.to_upper(), 15, METAL)
	var meta := objective
	_canvas.draw_multiline_string(_font, q + Vector2(16, 47), meta, HORIZONTAL_ALIGNMENT_LEFT, 341, 14, 2, MARFIM)
	_texto(q + Vector2(16, 83), "%d réis   ·   %d lume" % [WorldState.item_count("reis"), WorldState.item_count("lume")], 12, AGUA)
	var slots := SLOTS_ENSAIO if WorldState.ensaio else SLOTS_CAMPANHA
	var largura_barra := float(BARRA.get_width()) + (slots.size() - 5) * 70.0
	var base := Vector2(cx - largura_barra * 0.5, vs.y - 91)
	_canvas.draw_texture_rect(BARRA, Rect2(base, Vector2(largura_barra, BARRA.get_height())), false)
	for i in slots.size():
		var pos := base + Vector2(14 + i * 70, 9)
		_atalho(pos, str(slots[i][0]), str(slots[i][1]), Vector2(cx, base.y - 12))
	if player.reloading:
		var r := Rect2(cx - 112, base.y - 15, 224, 7)
		_faixa(r, 0, METAL)
		_canvas.draw_rect(Rect2(r.position + Vector2(r.size.x * player.perfect_from, 0), Vector2(r.size.x * (player.perfect_to - player.perfect_from), 7)), METAL)
		_canvas.draw_rect(Rect2(r.position.x + r.size.x * player.reload_progress() - 2, r.position.y - 3, 4, 13), Color.WHITE)
		_legenda(Vector2(cx, base.y - 28), "R   Recarga perfeita", 13)
	if boss_visible:
		var largura := minf(392.0, vs.x - 810.0)
		var y := 59.0
		if largura < 240:
			largura = minf(410, vs.x - 80)
			y = 157.0
		_legenda(Vector2(cx, y - 10), boss_name + (" · " + boss_subtitulo if not boss_subtitulo.is_empty() else ""), 15)
		if boss_name == "O Cobrador":
			_canvas.draw_texture_rect(COBRADOR, Rect2(cx - largura / 2 - 45, y - 22, 42, 42), false)
		_faixa(Rect2(cx - largura / 2, y, largura, 9), boss_ratio, Color("#a95870"))
	if vista:
		_legenda(Vector2(cx, 120), "A Vista", 18)
	if prompt != "":
		_legenda(Vector2(cx, vs.y * 0.66), "[G]  " + prompt, 15)
	for i in _toasts.size():
		var aviso: Array = _toasts[i]
		var cor := MARFIM
		cor.a = clampf(aviso[1], 0.0, 1.0)
		_canvas.draw_string_outline(_font, Vector2(28, 158 + 23 * i), aviso[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, FUNDO)
		_texto(Vector2(28, 158 + 23 * i), aviso[0], 14, cor)
	_legenda(Vector2(159, vs.y - 31), "P  Ficha   ·   K  Habilidades   ·   J  Diário   ·   Esc", 12)

func _legenda(centro: Vector2, s: String, tamanho: int) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	var r := Rect2(centro.x - w / 2 - 10, centro.y - tamanho - 4, w + 20, tamanho + 12)
	_canvas.draw_rect(r, Color("#22373af2"))
	_texto(Vector2(r.position.x, centro.y + 1), s, tamanho, MARFIM, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)


func _atalho(pos: Vector2, acao: String, tecla: String, dica_pos: Vector2) -> void:
	_canvas.draw_texture(ATALHO, pos)
	_texto(pos + Vector2(0, 47), tecla, 11, METAL, 54, HORIZONTAL_ALIGNMENT_CENTER)
	if acao != "pocao" and not WorldState.ensaio and not Personagem.slot_aberto(acao):
		var info := Personagem.slot_info(acao)
		_texto(pos + Vector2(0, 28), "Nv %d" % int(info.nivel), 12, AGUA, 54, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var id := "pocao" if acao == "pocao" else player.habilidade_no_slot(acao)
	if id.is_empty():
		_texto(pos + Vector2(0, 28), "Livre", 12, AGUA, 54, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var area := Rect2(pos + Vector2(9, 4), Vector2(36, 36))
	var nome := str(Personagem.habilidade(id).get("nome", id))
	var indice := 15 if acao == "pocao" else player.indice_arte(id)
	if acao == "pocao":
		nome = "Garrafada"
	elif WorldState.ensaio and indice >= 0 and indice < 15:
		nome = Player.CLASSES[player.classe_id].habilidades[indice % 3]
	if id == "esquiva" and _esquiva:
		_canvas.draw_texture_rect(_esquiva, area, false)
	elif indice >= 0 and _tecnicas:
		var fonte := Rect2((indice % 4) * 128, floori(indice / 4.0) * 128, 128, 128)
		_canvas.draw_texture_rect_region(_tecnicas, area, fonte)
	else:
		_canvas.draw_multiline_string(_font, pos + Vector2(3, 16), nome, HORIZONTAL_ALIGNMENT_CENTER, 48, 10, 3, MARFIM)
	if Rect2(pos, Vector2(54, 50)).has_point(_canvas.get_local_mouse_position()) and not player.reloading:
		_legenda(dica_pos, nome, 14)
	var cd := player.estado_recarga(id)
	if not cd.pronta and float(cd.total) > 0:
		var altura := 40.0 * clampf(float(cd.restante) / float(cd.total), 0.0, 1.0)
		_canvas.draw_rect(Rect2(pos + Vector2(4, 43 - altura), Vector2(46, altura)), Color(0.04, 0.10, 0.13, 0.81))
		_texto(pos + Vector2(0, 30), "%.1f" % cd.restante, 14, Color.WHITE, 54, HORIZONTAL_ALIGNMENT_CENTER)
	if acao == "pocao" or int(cd.cargas_max) > 1:
		var quantidade := player.potions if acao == "pocao" else int(cd.cargas)
		_texto(pos + Vector2(0, 16), str(quantidade), 11, MARFIM, 47, HORIZONTAL_ALIGNMENT_RIGHT)
