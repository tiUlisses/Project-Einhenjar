class_name EditorAparencia
extends VBoxContainer
## Editor das pecas em camadas (traje, cabelo, chapeu, rosto, pescoco, costas e
## mascote), das tintas e do tom de pele. Le o catalogo data/cosmeticos.json.
##
## Usado pelo guarda-roupa (tecla C, tudo liberado na demo) e pela criacao de
## personagem (so as pecas iniciais e o cosmetico da origem, via `filtro`).
## Quando a arte nova entrar, so o catalogo e o LayeredSprite mudam: este editor
## continua montando um `look` = {encaixe: id, "tinta": {encaixe: "#hex"}, "pele": int}.

signal mudou(look: Dictionary)

const GOLD := Color(0.93, 0.76, 0.38)
const PALE := Color(0.88, 0.86, 0.8)
const GREY := Color(0.6, 0.6, 0.62)
const ORIGEM_COR := {"inicial": Color(0.6, 0.75, 0.6), "loja": Color(0.95, 0.75, 0.35), "conquista": Color(0.55, 0.7, 0.95), "evento": Color(0.9, 0.5, 0.75)}

var catalogo: Dictionary = {}
var look: Dictionary = {}
## filtro(item) -> bool: quais itens do catalogo aparecem.
var filtro: Callable = func(_item): return true
## rotulo(item) -> [texto, cor] para a etiqueta de origem de cada peca (opcional).
var rotulo: Callable = Callable()
var mostrar_mascote := true
var tamanho_fonte := 15

var _rows := {}

func _ready() -> void:
	add_theme_constant_override("separation", 6)
	if catalogo.is_empty():
		catalogo = carregar_catalogo()
	_build()
	refresh()

static func carregar_catalogo() -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/cosmeticos.json"))
	return d if typeof(d) == TYPE_DICTIONARY else {"encaixes": [], "itens": [], "tintas": [], "peles": []}

func itens(encaixe: String) -> Array:
	return catalogo.get("itens", []).filter(func(i): return i.encaixe == encaixe and filtro.call(i))

func encaixes() -> Array:
	return catalogo.get("encaixes", []).filter(func(e): return mostrar_mascote or e.id != "mascote")

func set_look(novo: Dictionary) -> void:
	look = novo.duplicate(true)
	refresh()

## Troca pecas que o filtro nao aceita mais pela padrao (ou nenhuma).
func sanear(padrao: Dictionary) -> void:
	for enc in encaixes():
		var lista := itens(enc.id)
		if lista.is_empty():
			continue
		var cur := _current(enc.id)
		if lista.any(func(i): return i.id == cur):
			continue
		var p: String = str(padrao.get(enc.id, ""))
		if not lista.any(func(i): return i.id == p):
			p = lista[0].id
		_set_peca(enc.id, p)
	refresh()

func _build() -> void:
	for enc in encaixes():
		_slot_row(enc)
	add_child(_label("Tom de pele", tamanho_fonte, PALE))
	var peles := HBoxContainer.new()
	add_child(peles)
	var nomes: Array = catalogo.get("peles", [])
	for i in LayeredSprite.PELES.size():
		var c: Color = Color(0.98, 0.8, 0.68) * LayeredSprite.PELES[i]
		c.a = 1.0
		var nome: String = nomes[i] if i < nomes.size() else str(i)
		peles.add_child(_swatch(c, nome, func(): look.pele = i; _emit()))

func _slot_row(enc: Dictionary) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	add_child(box)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	box.add_child(line)
	var title := _label(enc.nome, tamanho_fonte, PALE)
	title.custom_minimum_size = Vector2(80, 0)
	line.add_child(title)
	line.add_child(_button("◀", func(): ciclar(enc.id, -1)))
	var nome := _label("", tamanho_fonte, Color.WHITE)
	nome.custom_minimum_size = Vector2(200, 0)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.add_child(nome)
	line.add_child(_button("▶", func(): ciclar(enc.id, 1)))
	var tag := _label("", 12, GREY)
	line.add_child(tag)
	_rows[enc.id] = {"nome": nome, "tag": tag}
	if enc.get("tingivel", false):
		var tintas := HBoxContainer.new()
		tintas.add_theme_constant_override("separation", 3)
		var sp := Control.new()
		sp.custom_minimum_size = Vector2(88, 0)
		tintas.add_child(sp)
		for t in catalogo.get("tintas", []):
			var c: Color = Color(t.cor) if t.cor != null else Color(0.5, 0.5, 0.5)
			var sw := _swatch(c, t.nome, func(): tingir(enc.id, t.cor))
			sw.custom_minimum_size = Vector2(22, 16)
			if t.cor == null:
				sw.text = "×"
			tintas.add_child(sw)
		box.add_child(tintas)

func _current(enc: String) -> String:
	return str(look.get(enc, ""))

func _set_peca(enc: String, id: String) -> void:
	if enc == "mascote":
		look["mascote"] = id  # o mascote fica salvo mesmo vazio
	elif id == "":
		look.erase(enc)
	else:
		look[enc] = id

func ciclar(enc: String, passo: int) -> void:
	var lista := itens(enc)
	if lista.is_empty():
		return
	var idx := 0
	for i in lista.size():
		if lista[i].id == _current(enc):
			idx = i
	_set_peca(enc, lista[posmod(idx + passo, lista.size())].id)
	refresh()
	_emit()

func tingir(enc: String, cor) -> void:
	if not look.has("tinta"):
		look.tinta = {}
	if cor == null:
		look.tinta.erase(enc)
	else:
		look.tinta[enc] = cor
	_emit()

func refresh() -> void:
	for enc in _rows:
		var cur := _current(enc)
		var achou := false
		for it in itens(enc):
			if it.id == cur:
				achou = true
				_rows[enc].nome.text = it.nome
				var tag: Label = _rows[enc].tag
				var r: Array = rotulo.call(it) if rotulo.is_valid() else []
				if r.is_empty():
					r = rotulo_padrao(it)
				tag.text = r[0]
				tag.add_theme_color_override("font_color", r[1])
		if not achou:
			_rows[enc].nome.text = "—"
			_rows[enc].tag.text = ""

static func rotulo_padrao(it: Dictionary) -> Array:
	var cor: Color = ORIGEM_COR.get(it.get("origem", ""), GREY)
	match it.get("origem", ""):
		"loja":
			return ["loja · %d Estrelas" % int(it.get("preco", 0)), cor]
		"conquista", "evento":
			return ["%s · %s" % [it.origem, it.get("requisito", "")], cor]
	return ["inicial", cor]

func _emit() -> void:
	mudou.emit(look.duplicate(true))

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
