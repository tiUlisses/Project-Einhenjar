class_name Hud
extends CanvasLayer
## Interface: vida, polvora/recarga ativa, habilidades, objetivo, chefe, avisos.

var player: Player
var quest_title := "Terra da Luz: A Greve do Porto"
var objective := ""
var prompt := ""
var boss_name := ""
var boss_ratio := 0.0
var boss_visible := false
var boss_subtitulo := "Faminto da Avareza"  # a Prova de Oficio troca para o Automato
var vista := false     # o jogador esta segurando a Vista
var _toasts: Array = []  # [texto, tempo]
var _canvas: Control
var _font: Font

## Ordem das teclas na barra (as habilidades vem da ficha: Personagem.habilidade_no_slot).
const ORDEM_BARRA := ["hab_1", "hab_2", "hab_3", "hab_4", "esquiva"]
var _subiu_t := 0.0     # tempo restante do aviso grande de nivel
var _subiu_nivel := 0

func _ready() -> void:
	layer = 10
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_hud)
	add_child(_canvas)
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

func _text(pos: Vector2, s: String, size := 14, col := Color(0.92, 0.9, 0.85), align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	_canvas.draw_string_outline(_font, pos, s, align, width, size, 4, Color(0, 0, 0, 0.85))
	_canvas.draw_string(_font, pos, s, align, width, size, col)

func _draw_hud() -> void:
	if player == null:
		return
	var vs := _canvas.get_viewport_rect().size
	var cx := vs.x / 2.0
	var by := vs.y - 24.0
	# --- vida
	var w := 360.0
	var hp_r := Rect2(cx - w / 2, by - 92, w, 16)
	_canvas.draw_rect(hp_r.grow(2), Color(0, 0, 0, 0.8))
	_canvas.draw_rect(Rect2(hp_r.position, Vector2(w * float(player.hp) / player.max_hp, 16)), Color(0.72, 0.16, 0.14))
	_text(Vector2(cx - w / 2, by - 79), "%d / %d" % [player.hp, player.max_hp], 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, w)
	# --- polvora (cargas) e recarga ativa
	var ay := by - 112
	for i in player.max_ammo:
		var x := cx - w / 2 + i * 16
		var full := i < player.ammo and not player.reloading
		var c := Color(1.0, 0.7, 0.2) if player.empowered > 0 else Color(0.9, 0.85, 0.7)
		_canvas.draw_rect(Rect2(x, ay, 10, 14), c if full else Color(0.25, 0.25, 0.25))
	_text(Vector2(cx - w / 2 + player.max_ammo * 16 + 4, ay + 12), "Pólvora" + ("  REFORÇADA" if player.empowered > 0 else ""), 12,
		Color(1.0, 0.75, 0.3) if player.empowered > 0 else Color(0.8, 0.8, 0.8))
	if player.reloading:
		var rw := 220.0
		var rr := Rect2(cx - rw / 2, by - 150, rw, 10)
		_canvas.draw_rect(rr.grow(2), Color(0, 0, 0, 0.8))
		_canvas.draw_rect(Rect2(rr.position.x + rw * player.perfect_from, rr.position.y, rw * (player.perfect_to - player.perfect_from), 10), Color(0.85, 0.65, 0.15, 0.7))
		var px := rr.position.x + rw * player.reload_progress()
		_canvas.draw_rect(Rect2(px - 2, rr.position.y - 4, 4, 18), Color.WHITE)
		_text(Vector2(rr.position.x - 100, rr.position.y - 8), "Recarregando: aperte R na faixa dourada", 12, Color(1, 0.85, 0.5), HORIZONTAL_ALIGNMENT_CENTER, rw + 200)
	# --- nivel e XP (logo abaixo da vida)
	var ficha: Dictionary = Personagem.data
	var xp_total := Personagem.xp_para_proximo()
	var xr := Rect2(cx - w / 2, by - 74, w, 5)
	_canvas.draw_rect(xr.grow(1), Color(0, 0, 0, 0.8))
	if xp_total > 0:
		_canvas.draw_rect(Rect2(xr.position, Vector2(w * clampf(float(ficha.xp) / xp_total, 0.0, 1.0), 5)), Color(0.95, 0.75, 0.3))
	_text(Vector2(cx - w / 2 - 62, by - 79), "Nv %d" % ficha.nivel, 15, Color(1, 0.85, 0.45))
	if int(ficha.pontos_atributo) > 0 or int(ficha.pontos_habilidade) > 0:
		var pisca := 0.6 + 0.4 * absf(sin(Time.get_ticks_msec() / 300.0))
		var partes: Array = []
		if int(ficha.pontos_atributo) > 0:
			partes.append("+%d atributo (P)" % int(ficha.pontos_atributo))
		if int(ficha.pontos_habilidade) > 0:
			partes.append("+%d habilidade (K)" % int(ficha.pontos_habilidade))
		_text(Vector2(cx + w / 2 + 10, by - 79), " · ".join(partes), 12, Color(1, 0.85, 0.4, pisca))
	# --- habilidades (seguem a barra da ficha) e a Garrafada
	var sw := 64.0
	var n := ORDEM_BARRA.size() + 1
	var total := n * (sw + 8) - 8
	for i in n:
		var r := Rect2(cx - total / 2 + i * (sw + 8), by - 66, sw, sw)
		if i < ORDEM_BARRA.size():
			_slot_habilidade(r, ORDEM_BARRA[i])
		else:
			_slot_pocao(r)
	# --- objetivo
	var qx := vs.x - 440.0
	_canvas.draw_rect(Rect2(qx - 12, 16, 440, 64), Color(0, 0, 0, 0.55))
	_text(Vector2(qx, 38), quest_title, 15, Color(0.95, 0.75, 0.35))
	_text(Vector2(qx, 62), "• " + objective, 13)
	# --- reis
	_text(Vector2(qx, 100), "Réis: %d   Lume: %d" % [WorldState.item_count("reis"), WorldState.item_count("lume")], 13, Color(0.9, 0.8, 0.5))
	# --- chefe
	if boss_visible:
		var bw := 560.0
		var br := Rect2(cx - bw / 2, 40, bw, 18)
		var titulo := boss_name + (" — " + boss_subtitulo if boss_subtitulo != "" else "")
		_text(Vector2(cx - bw / 2, 32), titulo, 16, Color(0.95, 0.8, 0.4), HORIZONTAL_ALIGNMENT_CENTER, bw)
		_canvas.draw_rect(br.grow(2), Color(0, 0, 0, 0.85))
		_canvas.draw_rect(Rect2(br.position, Vector2(bw * boss_ratio, 18)), Color(0.55, 0.12, 0.5))
	# --- aviso grande de nivel
	if _subiu_t > 0.0:
		var a := clampf(_subiu_t, 0.0, 1.0)
		_text(Vector2(cx - 200, vs.y * 0.3), "NÍVEL %d" % _subiu_nivel, 40, Color(1, 0.85, 0.4, a), HORIZONTAL_ALIGNMENT_CENTER, 400)
	# --- interacao
	if prompt != "":
		_text(Vector2(cx - 200, vs.y * 0.62), "[G] " + prompt, 16, Color(1, 0.9, 0.6), HORIZONTAL_ALIGNMENT_CENTER, 400)
	# --- avisos
	for i in _toasts.size():
		var t: Array = _toasts[i]
		var a := clampf(t[1], 0.0, 1.0)
		_text(Vector2(24, 150 + i * 24), t[0], 15, Color(1, 0.92, 0.75, a))
	# --- Vista
	if vista:
		_text(Vector2(cx - 200, 120), "A Vista", 18, Color(0.6, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 400)
	# --- ajuda curta
	_text(Vector2(16, vs.y - 16), "WASD/botão direito: andar · Mouse: mirar · Clique: atirar · V (segurar): Vista · J: diário · P: ficha · K: habilidades · C: guarda-roupa · Esc: controles", 12, Color(0.7, 0.7, 0.7))

func _moldura(r: Rect2, ativa: bool) -> void:
	_canvas.draw_rect(r.grow(2), Color(0.75, 0.6, 0.3, 0.9) if ativa else Color(0.35, 0.33, 0.3, 0.9))
	_canvas.draw_rect(r, Color(0.08, 0.08, 0.1, 0.95))

func _nome_em_duas_linhas(r: Rect2, nome: String, col: Color) -> void:
	var partes := nome.split(" ")
	var l1 := ""
	var l2 := ""
	for p in partes:
		if l2 == "" and (l1 + " " + p).strip_edges().length() <= 9:
			l1 = (l1 + " " + p).strip_edges()
		else:
			l2 = (l2 + " " + p).strip_edges()
	_text(r.position + Vector2(0, 30), l1, 11, col, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	if l2 != "":
		_text(r.position + Vector2(0, 43), l2, 11, col, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)

func _slot_habilidade(r: Rect2, acao: String) -> void:
	var info := Personagem.slot_info(acao)
	var tecla: String = info.get("tecla", "?")
	if not Personagem.slot_aberto(acao):
		_moldura(r, false)
		_text(r.position + Vector2(0, 36), "Nv %d" % int(info.get("nivel", 1)), 13, Color(0.55, 0.55, 0.55), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		_text(r.position + Vector2(4, 14), tecla, 12, Color(0.5, 0.5, 0.5))
		return
	var id := Personagem.habilidade_no_slot(acao)
	_moldura(r, id != "")
	_text(r.position + Vector2(4, 14), tecla, 12, Color(1, 0.8, 0.4))
	if id == "":
		_text(r.position + Vector2(0, 38), "vazio", 11, Color(0.5, 0.5, 0.5), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		return
	_nome_em_duas_linhas(r, Personagem.habilidade(id).get("nome", id), Color(0.85, 0.85, 0.85))
	var e := player.estado_recarga(id)
	if not e.pronta and e.total > 0.0:
		var k: float = e.restante / e.total
		_canvas.draw_rect(Rect2(r.position.x, r.position.y + r.size.y * (1.0 - k), r.size.x, r.size.y * k), Color(0, 0, 0, 0.7))
		_text(r.position + Vector2(0, 38), "%.1f" % e.restante, 16, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	if e.cargas_max > 1:
		_text(r.position + Vector2(0, 60), "x%d" % e.cargas, 12, Color(0.7, 0.9, 1.0), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 4)

func _slot_pocao(r: Rect2) -> void:
	_moldura(r, true)
	_text(r.position + Vector2(4, 14), "1", 12, Color(1, 0.8, 0.4))
	_nome_em_duas_linhas(r, "Garrafada", Color(0.85, 0.85, 0.85))
	var e := player.estado_recarga("pocao")
	if not e.pronta and e.total > 0.0:
		var k: float = e.restante / e.total
		_canvas.draw_rect(Rect2(r.position.x, r.position.y + r.size.y * (1.0 - k), r.size.x, r.size.y * k), Color(0, 0, 0, 0.7))
	_text(r.position + Vector2(0, 60), "x%d" % player.potions, 12, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 4)
