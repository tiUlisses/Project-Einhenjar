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
var _toasts: Array = []  # [texto, tempo]
var _canvas: Control
var _font: Font

const SLOTS := [["hab_1", "Q", "Tiro de\nRolamento"], ["hab_2", "E", "Leque de\nChumbo"],
	["hab_3", "F", "Cartucho\nde Lume"], ["esquiva", "Espaço", "Esquiva"], ["pocao", "1", "Garrafada"]]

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

func _process(delta: float) -> void:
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
	for i in Player.MAX_AMMO:
		var x := cx - w / 2 + i * 16
		var full := i < player.ammo and not player.reloading
		var c := Color(1.0, 0.7, 0.2) if player.empowered > 0 else Color(0.9, 0.85, 0.7)
		_canvas.draw_rect(Rect2(x, ay, 10, 14), c if full else Color(0.25, 0.25, 0.25))
	_text(Vector2(cx - w / 2 + 100, ay + 12), "Pólvora" + ("  REFORÇADA" if player.empowered > 0 else ""), 12,
		Color(1.0, 0.75, 0.3) if player.empowered > 0 else Color(0.8, 0.8, 0.8))
	if player.reloading:
		var rw := 220.0
		var rr := Rect2(cx - rw / 2, by - 150, rw, 10)
		_canvas.draw_rect(rr.grow(2), Color(0, 0, 0, 0.8))
		_canvas.draw_rect(Rect2(rr.position.x + rw * Player.PERFECT_FROM, rr.position.y, rw * (Player.PERFECT_TO - Player.PERFECT_FROM), 10), Color(0.85, 0.65, 0.15, 0.7))
		var px := rr.position.x + rw * player.reload_progress()
		_canvas.draw_rect(Rect2(px - 2, rr.position.y - 4, 4, 18), Color.WHITE)
		_text(Vector2(rr.position.x - 100, rr.position.y - 8), "Recarregando: aperte R na faixa dourada", 12, Color(1, 0.85, 0.5), HORIZONTAL_ALIGNMENT_CENTER, rw + 200)
	# --- habilidades
	var sw := 64.0
	var total := SLOTS.size() * (sw + 8) - 8
	for i in SLOTS.size():
		var slot: Array = SLOTS[i]
		var r := Rect2(cx - total / 2 + i * (sw + 8), by - 66, sw, sw)
		_canvas.draw_rect(r.grow(2), Color(0.75, 0.6, 0.3, 0.9))
		_canvas.draw_rect(r, Color(0.08, 0.08, 0.1, 0.95))
		var cd: Array = player.cds[slot[0]]
		_text(r.position + Vector2(0, 30), slot[2].split("\n")[0], 11, Color(0.85, 0.85, 0.85), HORIZONTAL_ALIGNMENT_CENTER, sw)
		if slot[2].contains("\n"):
			_text(r.position + Vector2(0, 43), slot[2].split("\n")[1], 11, Color(0.85, 0.85, 0.85), HORIZONTAL_ALIGNMENT_CENTER, sw)
		if cd[0] > 0.0:
			var k: float = cd[0] / cd[1]
			_canvas.draw_rect(Rect2(r.position.x, r.position.y + sw * (1.0 - k), sw, sw * k), Color(0, 0, 0, 0.7))
			_text(r.position + Vector2(0, 38), "%.1f" % cd[0], 16, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, sw)
		_text(r.position + Vector2(4, 14), slot[1], 12, Color(1, 0.8, 0.4))
		if slot[0] == "pocao":
			_text(r.position + Vector2(0, 60), "x%d" % player.potions, 12, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, sw - 4)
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
		_text(Vector2(cx - bw / 2, 32), boss_name + " — Faminto da Avareza", 16, Color(0.95, 0.8, 0.4), HORIZONTAL_ALIGNMENT_CENTER, bw)
		_canvas.draw_rect(br.grow(2), Color(0, 0, 0, 0.85))
		_canvas.draw_rect(Rect2(br.position, Vector2(bw * boss_ratio, 18)), Color(0.55, 0.12, 0.5))
	# --- interacao
	if prompt != "":
		_text(Vector2(cx - 200, vs.y * 0.62), "[G] " + prompt, 16, Color(1, 0.9, 0.6), HORIZONTAL_ALIGNMENT_CENTER, 400)
	# --- avisos
	for i in _toasts.size():
		var t: Array = _toasts[i]
		var a := clampf(t[1], 0.0, 1.0)
		_text(Vector2(24, 150 + i * 24), t[0], 15, Color(1, 0.92, 0.75, a))
	# --- ajuda curta
	_text(Vector2(16, vs.y - 16), "WASD/botão direito: andar · Mouse: mirar · Clique: atirar · C: guarda-roupa · Esc: controles", 12, Color(0.7, 0.7, 0.7))
