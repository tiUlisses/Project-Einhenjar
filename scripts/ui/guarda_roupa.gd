class_name GuardaRoupa
extends CanvasLayer
## Guarda-roupa (tecla C): troca cosmeticos, tintas e tom de pele do jogador ao vivo.
## Lista vem de data/cosmeticos.json. Mostra a origem de cada item (inicial, loja,
## conquista, evento) para validar a ideia de monetizacao; na demo tudo esta liberado.

signal fechou

const GOLD := Color(0.93, 0.76, 0.38)
const PALE := Color(0.88, 0.86, 0.8)
const GREY := Color(0.6, 0.6, 0.62)
const ORIGEM_COR := {"inicial": Color(0.6, 0.75, 0.6), "loja": Color(0.95, 0.75, 0.35), "conquista": Color(0.55, 0.7, 0.95), "evento": Color(0.9, 0.5, 0.75)}

var player: Player
var catalogo: Dictionary
var look: Dictionary
var mascote := ""
var _preview: LayeredSprite
var _dir := 2
var _rows := {}
var _t := 0.0
var _pet_preview: LayeredSprite

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	catalogo = JSON.parse_string(FileAccess.get_file_as_string("res://data/cosmeticos.json"))
	look = WorldState.aparencia()
	mascote = look.get("mascote", "")
	_build()

func _itens(encaixe: String) -> Array:
	return catalogo.itens.filter(func(i): return i.encaixe == encaixe)

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.08, 0.1, 0.96)
	sb.border_color = GOLD
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", sb)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-450, -300)
	panel.custom_minimum_size = Vector2(900, 600)
	bg.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)

	var root := HBoxContainer.new()
	root.add_theme_constant_override("separation", 24)
	panel.add_child(root)

	# --- previa
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(300, 0)
	root.add_child(left)
	left.add_child(_label("Guarda-roupa", 26, GOLD))
	var stage := Control.new()
	stage.custom_minimum_size = Vector2(300, 400)
	left.add_child(stage)
	var bgp := ColorRect.new()
	bgp.color = Color(0.2, 0.19, 0.22)
	bgp.size = Vector2(300, 400)
	stage.add_child(bgp)
	_preview = LayeredSprite.new()
	_preview.position = Vector2(150, 360)
	_preview.scale = Vector2(2.6, 2.6)
	stage.add_child(_preview)
	_pet_preview = LayeredSprite.new()
	_pet_preview.position = Vector2(62, 372)
	_pet_preview.scale = Vector2(1.6, 1.6)
	stage.add_child(_pet_preview)
	var girar := HBoxContainer.new()
	girar.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_child(girar)
	girar.add_child(_button("◀ Girar", func(): _dir = (_dir + 1) % 8))
	girar.add_child(_button("Girar ▶", func(): _dir = (_dir + 7) % 8))

	# --- opcoes
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 6)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(right)
	for enc in catalogo.encaixes:
		_slot_row(right, enc)
	right.add_child(_label("Tom de pele", 15, PALE))
	var peles := HBoxContainer.new()
	right.add_child(peles)
	for i in LayeredSprite.PELES.size():
		var c: Color = Color(0.98, 0.8, 0.68) * LayeredSprite.PELES[i]
		c.a = 1.0
		peles.add_child(_swatch(c, catalogo.peles[i], func(): look.pele = i; _apply()))
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	right.add_child(_label("Legenda: inicial · loja (Estrelas) · conquista · evento. Na demo tudo está liberado.", 12, GREY))
	right.add_child(foot)
	foot.add_child(_button("Restaurar padrão", func(): look = WorldState.APARENCIA_PADRAO.duplicate(true); mascote = ""; _apply(); _refresh_rows()))
	foot.add_child(_button("Fechar (C)", close))
	_apply()
	_refresh_rows()

func _slot_row(parent: Control, enc: Dictionary) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	parent.add_child(box)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	box.add_child(line)
	var title := _label(enc.nome, 15, PALE)
	title.custom_minimum_size = Vector2(80, 0)
	line.add_child(title)
	line.add_child(_button("◀", func(): _cycle(enc.id, -1)))
	var nome := _label("", 15, Color.WHITE)
	nome.custom_minimum_size = Vector2(200, 0)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.add_child(nome)
	line.add_child(_button("▶", func(): _cycle(enc.id, 1)))
	var tag := _label("", 12, GREY)
	line.add_child(tag)
	_rows[enc.id] = {"nome": nome, "tag": tag}
	if enc.tingivel:
		var tintas := HBoxContainer.new()
		tintas.add_theme_constant_override("separation", 3)
		var sp := Control.new()
		sp.custom_minimum_size = Vector2(88, 0)
		tintas.add_child(sp)
		for t in catalogo.tintas:
			var c: Color = Color(t.cor) if t.cor != null else Color(0.5, 0.5, 0.5)
			var sw := _swatch(c, t.nome, func(): _dye(enc.id, t.cor))
			sw.custom_minimum_size = Vector2(22, 16)
			if t.cor == null:
				sw.text = "×"
			tintas.add_child(sw)
		box.add_child(tintas)

func _current(enc: String) -> String:
	return mascote if enc == "mascote" else str(look.get(enc, ""))

func _cycle(enc: String, step: int) -> void:
	var itens := _itens(enc)
	var idx := 0
	for i in itens.size():
		if itens[i].id == _current(enc):
			idx = i
	var it: Dictionary = itens[posmod(idx + step, itens.size())]
	if enc == "mascote":
		mascote = it.id
	elif it.id == "":
		look.erase(enc)
	else:
		look[enc] = it.id
	_apply()
	_refresh_rows()

func _dye(enc: String, cor) -> void:
	if not look.has("tinta"):
		look.tinta = {}
	if cor == null:
		look.tinta.erase(enc)
	else:
		look.tinta[enc] = cor
	_apply()

func _refresh_rows() -> void:
	for enc in _rows:
		var cur := _current(enc)
		for it in _itens(enc):
			if it.id == cur:
				_rows[enc].nome.text = it.nome
				var tag: Label = _rows[enc].tag
				match it.origem:
					"loja": tag.text = "loja · %d Estrelas" % it.preco
					"conquista", "evento": tag.text = "%s · %s" % [it.origem, it.get("requisito", "")]
					_: tag.text = "inicial"
				tag.add_theme_color_override("font_color", ORIGEM_COR.get(it.origem, GREY))

func _apply() -> void:
	look.mascote = mascote
	_preview.set_look(look)
	if mascote != "":
		_pet_preview.set_single("fauna/" + mascote)
		_pet_preview.visible = true
	else:
		_pet_preview.visible = false
	if player:
		player.apply_look(look)
	WorldState.set_aparencia(look)

func _process(delta: float) -> void:
	_t += delta
	var walk := 1 + int(_t * 7.0) % 4
	_preview.frame = _dir * 8 + walk
	_pet_preview.frame = _dir * 8 + walk

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("guarda_roupa") or event.is_action_pressed("pausa"):
		close()
		get_viewport().set_input_as_handled()

func close() -> void:
	fechou.emit()
	queue_free()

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

func _swatch(c: Color, tip: String, cb: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(30, 22)
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	var st := StyleBoxFlat.new()
	st.bg_color = c
	st.set_corner_radius_all(3)
	st.border_color = Color(0, 0, 0)
	st.set_border_width_all(1)
	b.add_theme_stylebox_override("normal", st)
	var hv := st.duplicate()
	hv.border_color = GOLD
	hv.set_border_width_all(2)
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("pressed", hv)
	b.pressed.connect(cb)
	return b
