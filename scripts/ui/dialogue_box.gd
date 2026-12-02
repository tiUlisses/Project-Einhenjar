class_name DialogueBox
extends CanvasLayer
## Caixa de dialogo com efeito de maquina de escrever e escolhas.
## Uso: var escolha := await dialogue_box.play("id")

signal _advanced
signal _chosen(choice: String)

var db: Dictionary = {}
var active := false
var _panel: PanelContainer
var _name: Label
var _text: RichTextLabel
var _hint: Label
var _choices: VBoxContainer
var _typing := false
var _retrato: TextureRect
const RETRATOS := {
	"Tia Simoa": preload("res://assets/interface/tia_simoa.png"),
	"Joana Quitéria": preload("res://assets/interface/joana.png"),
	"Francisco, o Dragão do Mar": preload("res://assets/interface/dragao.png"),
	"Jangadeiro": preload("res://assets/interface/jangadeiro.png"),
	"O Cobrador": preload("res://assets/interface/cobrador.png"),
}

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	db = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogos.json"))
	_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#172e33f8")
	sb.border_color = Color("#c5a46d")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = -420
	_panel.offset_right = 420
	_panel.offset_top = -210
	_panel.offset_bottom = -40
	add_child(_panel)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 16)
	_panel.add_child(fila)
	_retrato = TextureRect.new()
	_retrato.custom_minimum_size = Vector2(96, 96)
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fila.add_child(_retrato)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 8)
	fila.add_child(vb)
	_name = Label.new()
	_name.add_theme_color_override("font_color", Color(0.95, 0.75, 0.35))
	_name.add_theme_font_size_override("font_size", 18)
	vb.add_child(_name)
	_text = RichTextLabel.new()
	_text.fit_content = true
	_text.bbcode_enabled = true
	_text.custom_minimum_size = Vector2(0, 60)
	_text.add_theme_font_size_override("normal_font_size", 17)
	_text.add_theme_color_override("default_color", Color(0.92, 0.9, 0.85))
	vb.add_child(_text)
	_choices = VBoxContainer.new()
	vb.add_child(_choices)
	_hint = Label.new()
	_hint.text = "Enter, Espaço ou clique para continuar"
	_hint.add_theme_font_size_override("font_size", 12)
	_hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vb.add_child(_hint)
	_panel.visible = false

func play(id: String) -> String:
	var d: Dictionary = db.get(id, {})
	if d.is_empty():
		push_warning("dialogo inexistente: " + id)
		return ""
	active = true
	_panel.visible = true
	Events.dialogue_requested.emit(id)
	for line in d.get("linhas", []):
		_show_line(line)
		await _advanced
	var choice := ""
	var opts: Array = d.get("escolhas", [])
	if opts.size() > 0:
		_hint.text = "Escolha uma opção (clique ou teclas 1 e 2)"
		for i in opts.size():
			var b := Button.new()
			b.text = "%d. %s" % [i + 1, opts[i].texto]
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			var oid: String = opts[i].id
			b.pressed.connect(func(): _chosen.emit(oid))
			_choices.add_child(b)
		choice = await _chosen
		for c in _choices.get_children():
			c.queue_free()
		_hint.text = "Enter, Espaço ou clique para continuar"
	_panel.visible = false
	active = false
	Events.dialogue_finished.emit(id, choice)
	return choice

func _show_line(line: Dictionary) -> void:
	var who: String = line.get("quem", "")
	_retrato.texture = RETRATOS.get(who) as Texture2D
	_retrato.visible = _retrato.texture != null
	_name.text = who if who != "" else "—"
	_name.add_theme_color_override("font_color", Color(0.95, 0.75, 0.35) if who != "" else Color(0.6, 0.7, 0.8))
	_text.text = line.get("texto", "")
	if who == "":
		_text.text = "[i]" + _text.text + "[/i]"
	_text.visible_ratio = 0.0
	_typing = true
	var tw := create_tween()
	tw.tween_property(_text, "visible_ratio", 1.0, clampf(_text.get_parsed_text().length() / 55.0, 0.3, 2.5))
	tw.finished.connect(func(): _typing = false)

func _unhandled_input(event: InputEvent) -> void:
	if not active or _choices.get_child_count() > 0:
		if active and event is InputEventKey and event.pressed and not event.echo:
			var n: int = event.physical_keycode - KEY_1
			if n >= 0 and n < _choices.get_child_count():
				_choices.get_child(n).pressed.emit()
				get_viewport().set_input_as_handled()
		return
	var adv := false
	if event is InputEventKey and event.pressed and not event.echo:
		adv = event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_G]
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		adv = true
	if adv:
		get_viewport().set_input_as_handled()
		if _typing:
			_text.visible_ratio = 1.0
			_typing = false
		else:
			_advanced.emit()
