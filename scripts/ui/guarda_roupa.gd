class_name GuardaRoupa
extends CanvasLayer
## Guarda-roupa (C) para trocar cabelo, traje, acessórios, tintas e mascote.
## Lista vem de data/cosmeticos.json. Mostra a origem de cada item (inicial, loja,
## conquista, evento) para validar a ideia de monetizacao; na demo tudo esta liberado.
## As linhas de pecas, tintas e pele sao o EditorAparencia (o mesmo da criacao de personagem).

signal fechou

const GOLD := Color(0.93, 0.76, 0.38)
const PALE := Color(0.88, 0.86, 0.8)
const GREY := Color(0.6, 0.6, 0.62)

var player: Player
var catalogo: Dictionary
var look: Dictionary
var mascote := ""
const PreviaFigurino := preload("res://scripts/ui/previa_figurino.gd")
const Figurino := preload("res://scripts/ui/figurino.gd")
var _preview: PreviaFigurino
var _dir := 2
var _t := 0.0
var _pet_preview: LayeredSprite
var _editor: EditorAparencia
var _aviso_chapeu := Label.new()
var _cabelo := OptionButton.new()
var _roupa := OptionButton.new()

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	catalogo = EditorAparencia.carregar_catalogo()
	look = WorldState.aparencia()
	mascote = look.get("mascote", "")
	_build()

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
	var opcoes: Dictionary = Figurino.OPCOES[player.classe_id]
	_seletor(left, "Cabelo", _cabelo, opcoes.cabelos, player.cabelo)
	_seletor(left, "Traje", _roupa, opcoes.roupas, player.roupa)
	var stage := Control.new()
	stage.custom_minimum_size = Vector2(300, 310)
	left.add_child(stage)
	var bgp := ColorRect.new()
	bgp.color = Color(0.2, 0.19, 0.22)
	bgp.size = stage.custom_minimum_size
	stage.add_child(bgp)
	_preview = PreviaFigurino.new()
	_preview.position = Vector2(150, 268)
	_preview.scale = Vector2(2.6, 2.6)
	stage.add_child(_preview)
	_preview.visual.seguir_inventario()
	_pet_preview = LayeredSprite.new()
	_pet_preview.position = Vector2(62, 281)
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
	_editor = EditorAparencia.new()
	_editor.catalogo = catalogo
	_editor.look = _look_com_mascote()
	_editor.mudou.connect(func(l: Dictionary):
		look = l
		mascote = l.get("mascote", "")
		_apply())
	right.add_child(_editor)
	_aviso_chapeu.text = "O chapéu de palha está equipado. Retire-o na mochila (I) para exibir o adorno escolhido aqui."
	_aviso_chapeu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso_chapeu.add_theme_font_size_override("font_size", 13)
	_aviso_chapeu.add_theme_color_override("font_color", PALE)
	right.add_child(_aviso_chapeu)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	right.add_child(_label("Legenda: inicial · loja (Estrelas) · conquista · evento. Na demo tudo está liberado.", 12, GREY))
	right.add_child(foot)
	foot.add_child(_button("Restaurar padrão", _restaurar))
	foot.add_child(_button("Fechar (C)", close))
	_apply()
	_refresh_rows()

func _seletor(pai: Control, titulo: String, lista: OptionButton, opcoes: Array, atual: int) -> void:
	var linha := HBoxContainer.new()
	pai.add_child(linha)
	linha.add_child(_label(titulo, 15, PALE))
	for opcao in opcoes:
		lista.add_item(opcao)
	lista.select(atual)
	linha.add_child(lista)
	lista.item_selected.connect(func(_i: int):
		player.escolher_figurino(_cabelo.selected, _roupa.selected)
		_preview.figurino(player.classe_id, player.cabelo, player.roupa))

func _restaurar() -> void:
	look = WorldState.APARENCIA_PADRAO.duplicate(true)
	mascote = ""
	_cabelo.select(0)
	_roupa.select(0)
	player.escolher_figurino(0, 0)
	_apply()
	_refresh_rows()

func _look_com_mascote() -> Dictionary:
	var l := look.duplicate(true)
	l.mascote = mascote
	return l

## Atualiza os nomes das pecas depois de mudar `look`/`mascote` por fora.
func _refresh_rows() -> void:
	if _editor:
		_editor.set_look(_look_com_mascote())

func _apply() -> void:
	look.mascote = mascote
	_preview.figurino(player.classe_id, player.cabelo, player.roupa)
	_preview.set_look(look)
	var equipado := String(Inventario.no_slot("chapeu").get("id", ""))
	_aviso_chapeu.visible = equipado == Actor.VisualEquipamento.CHAPEU_DE_PALHA and look.get("topo", "") != "chapeu_palha"
	if mascote != "":
		_pet_preview.set_single("fauna/" + mascote)
		_pet_preview.visible = true
	else:
		_pet_preview.visible = false
	WorldState.set_aparencia(look)

func _process(delta: float) -> void:
	_t += delta
	var walk := 1 + int(_t * 7.0) % 4
	_preview.tocar(_dir, "andar", delta)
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
